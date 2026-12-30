// Experimental scalar-only LLVM IR lowering. Shares the existing checked AST.
use super::*;
// Pure ASCII constant trees only. Chr's existing helper emits n & 255;
// restricting inputs to 0..127 avoids inventing a byte/Unicode convention.
fn borrowed_constant(e:&Expr)->Option<String>{match e {
 Expr::Str(s)=>Some(s.clone()),
 Expr::Bin('+',a,b)=>Some(borrowed_constant(a)?+&borrowed_constant(b)?),
 Expr::Call(n,args) if is_builtin(n,"chr")&&args.len()==1=>{
  if let Expr::Int(v)=&args[0]{let n=v.parse::<u8>().ok()?;if n<128{return Some((n as char).to_string())}}
  None
 },
 _=>None
}}
// Narrow only an unobserved NIL prefix: the first mention after the sole
// function-body declaration must be a direct store from an earlier string
// local. No branch or loop establishes this fact, and no use in a condition,
// initializer, address, capture or return can be skipped. Later statements
// still pass through the normal typed string-local checker and emitter.
pub(crate) fn dominated_nil_strings(f:&Func)->std::collections::BTreeSet<String>{
 let mut proved=std::collections::BTreeSet::new();
 if !LLVM_STRING_COPY.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return proved;}
 let mut declarations=std::collections::BTreeMap::new();
 visit_stmts_ref(&f.stmts,&mut |s|if let Stmt::Local(_,n,_)|Stmt::Static(_,n,_)=s {
  *declarations.entry(n.clone()).or_insert(0usize)+=1;
 },&mut |_|{});
 let mut strings=std::collections::BTreeSet::new();
 let mut pending=std::collections::BTreeSet::<String>::new();
 for (idx,s) in f.stmts.iter().enumerate(){
  if let Stmt::Assign(_,dst,Expr::Var(src))=s {
   if pending.contains(dst) && strings.contains(src) {
    proved.insert(dst.clone());
    strings.insert(dst.clone());
   }
  }
  pending.retain(|n|!stmt_mentions(s,n));
  if let Stmt::Local(_,n,e)=s {
   if declarations[n]!=1 || f.params.contains(n) {continue;}
   if matches!(e,Expr::Nil) && !stmts_mention(&f.stmts[..idx],n) {
    pending.insert(n.clone());
   } else if borrowed_constant(e).is_some() {
    strings.insert(n.clone());
   }
  }
 }
 proved
}
// A bare local whose sole store is an unconditional literal can omit its
// unobservable NIL prefix. The first mention of the local must be an
// unconditional assignment to it, with no control flow in between, so the
// NIL value is never observed; reads after that assignment are ordinary
// reads of an initialized slot (a bare discarded read included, which is how
// expanded HB_SYMBOL_UNUSED reaches here). An integer literal leaves the
// slot reserved without an initializer; a string literal presets it to an
// empty owned string through owned_preset, and both keep the NIL unobserved.
fn discarded_literal_slots(f:&Func)->std::collections::BTreeMap<String,bool>{
 let mut slots=std::collections::BTreeMap::new();
 if !LLVM_STRING_COPY.with(|v|v.get()) || uses_macro_runtime() {return slots;}
 for (i,decl) in f.stmts.iter().enumerate(){
  let Stmt::Local(_,name,Expr::Nil)=decl else{continue;};
  if f.params.contains(name) || stmts_mention(&f.stmts[..i],name){continue;}
  let rest=&f.stmts[i+1..];
  let mut proved=None;
  for st in rest {
   if stmt_mentions(st,name) {
    if let Stmt::Assign(_,dst,value)=st {
     if dst==name && matches!(value,Expr::Int(_)|Expr::Str(_)) { proved=Some(matches!(value,Expr::Str(_))); }
    }
    break;
   }
   // A branch, loop or return between the declaration and the first mention
   // leaves a path on which the NIL value is read.
   if matches!(st,Stmt::If(..)|Stmt::While(..)|Stmt::For(..)|Stmt::ForEach(..)|Stmt::ForEachMulti(..)|Stmt::Switch(..)|Stmt::Try(..)|Stmt::CatchBind(..)|Stmt::Break(..)|Stmt::Exit(..)|Stmt::Loop(..)|Stmt::Ret(..)) { break; }
  }
  if let Some(is_string)=proved { slots.insert(name.clone(),is_string); }
 }
 slots
}
// Conservative structural proof, including unreachable statements. Unknown
// statement forms are never evidence for a NIL-only function.
fn nil_only_body(ss:&[Stmt])->Option<bool>{
 let mut terminates=false;
 for s in ss {let ends=match s {
  Stmt::Ret(_,None)=>true,
  Stmt::Ret(_,Some(_))=>return None,
  Stmt::If(_,_,a,b)=>{let a=nil_only_body(a)?;let b=nil_only_body(b)?;a&&b},
  Stmt::While(_,_,b)|Stmt::For(_,_,_,_,_,b)=>{nil_only_body(b)?;false},
  Stmt::Local(..)|Stmt::Assign(..)|Stmt::Print(..)|Stmt::CallStmt(..)|Stmt::ArrSet(..)|Stmt::Exit(_)|Stmt::Loop(_)=>false,
  _=>return None
 };terminates|=ends;}
 Some(terminates)
}
// Check every expression, including dead arms and post-return code. Discard
// context propagates only through sequence prefixes and lazy IIF arms.
fn effect_uses(e:&Expr,discard:bool,voids:&std::collections::BTreeSet<String>,proc_stack:bool)->Result<(),String>{
 match e {
  Expr::Call(n,args)=>{
   if !proc_stack && (is_builtin(n,"procname")||is_builtin(n,"procline")) && !(args.is_empty()||matches!(&args[..],[Expr::Int(v)]if v=="0")){return Err("LLVM scalar: ProcName/ProcLine ancestor or dynamic level is not supported".into())}
   if voids.contains(n)&&!discard{return Err(format!("LLVM scalar: NIL-only effect call `{}` cannot be used as a value",n))}
   for(i,a)in args.iter().enumerate(){effect_uses(a,discard&&is_builtin(n,"iif")&&i>0,voids,proc_stack)?;}
  },
  Expr::Seq(es)=>for(i,a)in es.iter().enumerate(){effect_uses(a,discard||i+1<es.len(),voids,proc_stack)?;},
  Expr::Bin(_,a,b)|Expr::Cmp(_,a,b)|Expr::LAnd(a,b)|Expr::LOr(a,b)=>{effect_uses(a,false,voids,proc_stack)?;effect_uses(b,false,voids,proc_stack)?;},
  Expr::LNot(a)|Expr::Index(_,a)=>effect_uses(a,false,voids,proc_stack)?,
  Expr::IdxCompound(_,a,_,b)=>{effect_uses(a,false,voids,proc_stack)?;effect_uses(b,false,voids,proc_stack)?;},
  Expr::Set(_,r)=>effect_uses(r,discard,voids,proc_stack)?,
  Expr::ArrLit(es)|Expr::BlockLit(_,_,es)=>for a in es{effect_uses(a,false,voids,proc_stack)?;},
  Expr::Index2(_,a,b)=>{effect_uses(a,false,voids,proc_stack)?;effect_uses(b,false,voids,proc_stack)?;},
  Expr::Index3(_,a,b,c)=>for e in [a,b,c]{effect_uses(e,false,voids,proc_stack)?;},
  Expr::Index4(_,a,b,c,d)=>for e in [a,b,c,d]{effect_uses(e,false,voids,proc_stack)?;},
  Expr::HashLit(es)=>for(a,b)in es{effect_uses(a,false,voids,proc_stack)?;effect_uses(b,false,voids,proc_stack)?;},
  Expr::Send(a,_,args)=>{effect_uses(a,false,voids,proc_stack)?;for e in args{effect_uses(e,false,voids,proc_stack)?;}},
  Expr::FloatV(..)|Expr::Float(..)|Expr::Int(_)|Expr::Str(_)|Expr::Var(_)|Expr::Inc(..)|Expr::ByRef(_)|Expr::RefEval(_)|Expr::FuncRef(_)|Expr::DArrNew|Expr::SelfObj|Expr::SelfGet(_)|Expr::Nil|Expr::Log(_)=>{}
 }Ok(())
}
fn check_effect_uses(ss:&[Stmt],voids:&std::collections::BTreeSet<String>,proc_stack:bool)->Result<(),String>{
 for s in ss {match s {
  Stmt::CallStmt(_,e)=>effect_uses(e,true,voids,proc_stack)?,
  Stmt::Local(_,_,e)|Stmt::Assign(_,_,e)|Stmt::Ret(_,Some(e))=>effect_uses(e,false,voids,proc_stack)?,
  Stmt::Print(_,es,_)=>for e in es{effect_uses(e,false,voids,proc_stack)?;},
  Stmt::If(_,e,a,b)=>{effect_uses(e,false,voids,proc_stack)?;check_effect_uses(a,voids,proc_stack)?;check_effect_uses(b,voids,proc_stack)?;},
  Stmt::While(_,e,b)=>{effect_uses(e,false,voids,proc_stack)?;check_effect_uses(b,voids,proc_stack)?;},
  Stmt::For(_,_,a,b,c,body)=>{effect_uses(a,false,voids,proc_stack)?;effect_uses(b,false,voids,proc_stack)?;effect_uses(c,false,voids,proc_stack)?;check_effect_uses(body,voids,proc_stack)?;},
  Stmt::ArrSet(_,_,a,b)=>{effect_uses(a,false,voids,proc_stack)?;effect_uses(b,false,voids,proc_stack)?;},
  Stmt::Ret(_,None)|Stmt::Exit(_)|Stmt::Loop(_)=>{},
  _=>return Err("LLVM scalar: statement outside effect-use proof".into())
 }}Ok(())
}
// A source decimal can be rendered without making it an LLVM value type.
// FloatV is folded arithmetic, not a source literal, and is not admitted.
fn print_decimal(e:&Expr)->Option<(u64,u32)>{
 let Expr::Float(text,dec)=e else{return None;};
 if *dec==0 {return None;}
 let value=float_lit::harbour_parse_f64(text)?;
 Some((value.to_bits(),(float_lit::float_literal_width(text,value)<<16)|u32::from(*dec)))
}
fn immutable_print_decimals(f:&Func)->std::collections::BTreeMap<String,(u64,u32)>{
 let mut locals=std::collections::BTreeMap::new();
 if !LLVM_STRING_COPY.with(|v|v.get()) || THREADS.with(|v|v.get()) || uses_macro_runtime()
    || EXTERNS.with(|v|!v.borrow().is_empty()) {return locals;}
 fn solely_printed(ss:&[Stmt],name:&str)->bool{
  ss.iter().all(|s|match s {
   Stmt::Print(_,items,_)=>items.iter().all(|e| matches!(e,Expr::Var(n) if n==name)||!expr_mentions(e,name)),
   Stmt::If(_,c,a,b)=>!expr_mentions(c,name)&&solely_printed(a,name)&&solely_printed(b,name),
   Stmt::While(_,c,b)=>!expr_mentions(c,name)&&solely_printed(b,name),
   Stmt::For(_,n,a,b,c,body)=>n!=name&&[a,b,c].iter().all(|e|!expr_mentions(e,name))&&solely_printed(body,name),
   _=>!stmt_mentions(s,name),
  })
 }
 for (i,s) in f.stmts.iter().enumerate(){
  let Stmt::Local(_,n,e)=s else{continue;};
  if f.params.contains(n)||stmts_mention(&f.stmts[..i],n)||!solely_printed(&f.stmts[i+1..],n){continue;}
  if let Some(parts)=print_decimal(e){locals.insert(n.clone(),parts);}
 }
 locals
}
#[derive(Clone, Copy, PartialEq, Eq)]
enum Output { Formatted, Raw, Stderr }
#[derive(Clone)]
struct Ir { print_decimals: std::collections::BTreeMap<String,(u64,u32)>, discard_slots: std::collections::BTreeMap<String,bool>, closed_block: Option<(String,Vec<Expr>)>, literal_effect: Option<(String,String)>, trace_texts: std::collections::BTreeMap<String,usize>, strings: std::collections::BTreeMap<String,String>, windows: bool, voids: std::collections::BTreeSet<String>, void_return: bool, out: String, n: usize, label: usize, vars: std::collections::BTreeMap<String,String>, arrays: std::collections::BTreeMap<String,String>, asz: std::collections::BTreeMap<String,usize>, globals: Vec<String>, allocas: Vec<String>, sig_names: std::collections::BTreeSet<String>, bool_returns: std::collections::BTreeSet<String>, bools: std::collections::BTreeSet<String>, traced: bool, frame: String, proc_stack: bool, proc_frame: String, fname: String, current_line: usize, loops: Vec<(String,String)>, owned: std::collections::BTreeMap<String,(String,String,String)>, owned_preset: std::collections::BTreeSet<String> }
impl Ir {
 fn tmp(&mut self)->String { self.n+=1; format!("%v{}",self.n) }
 fn line(&mut self,s:String){self.out.push_str(&format!("  {}\n",s));}
 fn lab(&mut self)->String {self.label+=1; format!("bb{}",self.label)}
 fn block(&mut self,l:&str){self.out.push_str(&format!("{}:\n",l));}
 fn ptr(&mut self,n:&str)->Result<String,String>{self.vars.get(n).cloned().ok_or(format!("LLVM scalar: unknown local {}",n))}
 fn proc_line(&self)->usize {
  PROC_LINES.with(|m|m.borrow().get(self.current_line.saturating_sub(1)).copied()).unwrap_or(self.current_line)
 }
 fn proc_field(&mut self,frame:&str,index:usize)->String {
  let addr=self.tmp();
  self.line(format!("{} = getelementptr %ll_proc_frame, ptr {}, i32 0, i32 {}",addr,frame,index));
  addr
 }
 fn link_proc(&mut self){
  if !self.proc_stack{return}
  // Separate from the panic chain: no-trace builds still have language frames.
  let name=self.fname.to_ascii_uppercase();
  let k=self.globals.len();
  self.globals.push(format!("@str{} = private constant [{} x i8] c\"{}\"",k,name.len(),name.bytes().map(|b|format!("\\{:02X}",b)).collect::<String>()));
  let frame=self.tmp();
  self.line(format!("{} = alloca %ll_proc_frame",frame));
  let prev=self.tmp();self.line(format!("{} = load ptr, ptr @ll_proc_top",prev));
  self.line(format!("store ptr {}, ptr {}",prev,frame));
  let ptr=self.proc_field(&frame,1);self.line(format!("store ptr @str{}, ptr {}",k,ptr));
  let len=self.proc_field(&frame,2);self.line(format!("store i64 {}, ptr {}",name.len(),len));
  self.proc_frame=frame;
  self.line(format!("store ptr {}, ptr @ll_proc_top",self.proc_frame));
 }
 fn proc_lookup(&mut self,args:&[Expr])->Result<String,String>{
  let level=match args {
   []=>"0".into(),[expr]=>self.expr(expr)?,
   _=>return Err("LLVM scalar: expected one I64 ProcName/ProcLine level".into())
  };
  let depth=self.tmp();
  self.line(format!("{} = trunc i64 {} to i32",depth,level));
  let frame=self.tmp();
  self.line(format!("{} = call ptr @ll_proc_at(i32 {})",frame,depth));
  Ok(frame)
 }
 fn read_proc_field(&mut self,frame:&str,index:usize)->String {
  let addr=self.proc_field(frame,index);
  let value=self.tmp();self.line(format!("{} = load {}, ptr {}",value,if index==1{"ptr"} else {"i64"},addr));
  value
 }
 fn proc_mark(&mut self,line:usize) {
  self.current_line=line;
  let frame=self.proc_frame.clone();let loc=self.proc_field(&frame,3);
  self.line(format!("store i64 {}, ptr {}",self.proc_line(),loc));
 }
 fn trace_at(&mut self,line:usize) {
  self.current_line=line;
  if self.proc_stack {self.proc_mark(line);}
  if !self.traced{return}
  let (path,original)=TRACE_ORIGINS.with(|m|m.borrow().get(line.saturating_sub(1)).cloned()).unwrap_or_else(||("<unknown>".into(),line));
  let text=format!("  at {} ({}:{})\n",self.fname,path,original);
  // Each call still writes the volatile pointer and length. Interning only
  // reuses the immutable bytes. The caller may omit the one redundant
  // statement-zero call described in emit.
  let k=if let Some(&k)=self.trace_texts.get(&text){k}else{
   let k=self.globals.len();self.globals.push(format!("@str{} = private constant [{} x i8] c\"{}\"",k,text.len(),text.as_bytes().iter().map(|b|format!("\\{:02X}",b)).collect::<String>()));
   self.trace_texts.insert(text.clone(),k);k
  };
  let p=self.tmp();self.line(format!("{} = getelementptr [3 x i64], ptr {}, i64 0, i64 1",p,self.frame));self.line(format!("store volatile ptr @str{}, ptr {}",k,p));
  let q=self.tmp();self.line(format!("{} = getelementptr [3 x i64], ptr {}, i64 0, i64 2",q,self.frame));self.line(format!("store volatile i64 {}, ptr {}",text.len(),q));
 }
 fn unlink(&mut self){
  if self.proc_stack {
   let prev=self.tmp();self.line(format!("{} = load ptr, ptr {}",prev,self.proc_frame));
   self.line(format!("store ptr {}, ptr @ll_proc_top",prev));
  }
  if self.traced {let p=self.tmp();self.line(format!("{} = load ptr, ptr {}",p,self.frame));self.line(format!("store volatile ptr {}, ptr @hbc_trace_top",p));}}
 fn slot(&mut self,n:&str,idx:&str)->Result<String,String>{
  let base=self.arrays.get(n).cloned().ok_or(format!("LLVM scalar: indexed access `{}` is not a fixed I64 array",n))?;
  let k=self.asz[n];
  let lo=self.tmp();self.line(format!("{} = icmp slt i64 {}, 1",lo,idx));
  let hi=self.tmp();self.line(format!("{} = icmp sgt i64 {}, {}",hi,idx,k));
  let bad=self.tmp();self.line(format!("{} = or i1 {}, {}",bad,lo,hi));
  let b=self.lab();let g=self.lab();self.line(format!("br i1 {}, label %{}, label %{}",bad,b,g));
  self.block(&b);self.line("call void @rt_bound_error()".into());self.line("unreachable".into());self.block(&g);
  let m=self.tmp();self.line(format!("{} = sub i64 {}, 1",m,idx));
  let p=self.tmp();self.line(format!("{} = getelementptr [{} x i64], ptr {}, i64 0, i64 {}",p,k,base,m));
  Ok(p)
 }
 // Resolve only lexical immutable borrowed bindings and pure concat trees.
 // This is compile-time data,not allocation or a runtime string expression.
 fn borrowed_constant_tree(&self,e:&Expr)->Option<String>{match e {
  Expr::Var(v)=>self.strings.get(v).cloned(),
  Expr::Bin('+',a,b)=>Some(self.borrowed_constant_tree(a)?+&self.borrowed_constant_tree(b)?),
  e=>borrowed_constant(e)
 }}
 // Project constant leaves to logical scalars while retaining lazy IIf
 // conditions. Unknown leaves are not inspected or evaluated as strings.
 fn empty_selection(&self,e:&Expr)->Option<Expr>{
  if let Some(text)=self.borrowed_constant_tree(e){return Some(Expr::Log(text.bytes().all(|b|matches!(b,9|10|13|32))))}
  if let Expr::Call(n,a)=e {if is_builtin(n,"iif") && a.len()==3 {
   return Some(Expr::Call(n.clone(),vec![a[0].clone(),self.empty_selection(&a[1])?,self.empty_selection(&a[2])?]))
  }}None
 }
 // At projects a selected haystack to an I64 offset. The needle is pure
 // constant bytes, so no condition is duplicated or reordered across args.
 fn at_haystack_selection(&self,needle:&str,e:&Expr)->Option<Expr>{
  if let Some(text)=self.borrowed_constant_tree(e){
   let pos=if needle.is_empty(){0}else{text.as_bytes().windows(needle.len()).position(|w|w==needle.as_bytes()).map(|i|i+1).unwrap_or(0)};
   return Some(Expr::Int(pos.to_string()))
  }
  if let Expr::Call(n,a)=e {if is_builtin(n,"iif") && a.len()==3 {
   return Some(Expr::Call(n.clone(),vec![a[0].clone(),self.at_haystack_selection(needle,&a[1])?,self.at_haystack_selection(needle,&a[2])?]))
  }}None
 }
 // Rat projects a selected haystack to an I64 offset. The needle is pure
 // constant bytes, so no condition is duplicated or reordered across args.
 fn rat_haystack_selection(&self,needle:&str,e:&Expr)->Option<Expr>{
  if let Some(text)=self.borrowed_constant_tree(e){
   let pos=if needle.is_empty(){0}else{text.as_bytes().windows(needle.len()).rposition(|w|w==needle.as_bytes()).map(|i|i+1).unwrap_or(0)};
   return Some(Expr::Int(pos.to_string()))
  }
  if let Expr::Call(n,a)=e {if is_builtin(n,"iif") && a.len()==3 {
   return Some(Expr::Call(n.clone(),vec![a[0].clone(),self.rat_haystack_selection(needle,&a[1])?,self.rat_haystack_selection(needle,&a[2])?]))
  }}None
 }
 // Exact equality against a constant can observe selected constant bytes
 // as logical leaves, without constructing a runtime string value.
 fn exact_selection(&self,text:&str,e:&Expr)->Option<Expr>{
  if let Some(other)=self.borrowed_constant_tree(e){return Some(Expr::Log(text.as_bytes()==other.as_bytes()))}
  if let Expr::Call(n,a)=e {if is_builtin(n,"iif") && a.len()==3 {
   return Some(Expr::Call(n.clone(),vec![a[0].clone(),self.exact_selection(text,&a[1])?,self.exact_selection(text,&a[2])?]))
  }}None
 }
 // Asc observes a selected constant leaf as an I64 byte, not a string ABI.
 fn asc_selection(&self,e:&Expr)->Option<Expr>{
  if let Some(text)=self.borrowed_constant_tree(e){return Some(Expr::Int(text.as_bytes().first().copied().unwrap_or(0).to_string()))}
  if let Expr::Call(n,a)=e {if is_builtin(n,"iif") && a.len()==3 {
   return Some(Expr::Call(n.clone(),vec![a[0].clone(),self.asc_selection(&a[1])?,self.asc_selection(&a[2])?]))
  }}None
 }
 // Reject any non-ASCII first-byte leaf before lowering, even dead arms.
 fn char_selection(&self,n:&str,e:&Expr)->Option<Expr>{
  if let Some(text)=self.borrowed_constant_tree(e){
   let first=text.as_bytes().first().copied();
   if first.map_or(false,|b|!b.is_ascii()){return None}
   let yes=first.map_or(false,|b|if is_builtin(n,"isdigit"){b.is_ascii_digit()}else if is_builtin(n,"isalpha"){b.is_ascii_alphabetic()}else if is_builtin(n,"isupper"){b.is_ascii_uppercase()}else{b.is_ascii_lowercase()});
   return Some(Expr::Log(yes))
  }
  if let Expr::Call(id,a)=e {if is_builtin(id,"iif") && a.len()==3 {
   return Some(Expr::Call(id.clone(),vec![a[0].clone(),self.char_selection(n,&a[1])?,self.char_selection(n,&a[2])?]))
  }}None
 }
 fn expr(&mut self,e:&Expr)->Result<String,String>{
  Ok(match e {
   Expr::Seq(es)=>{
    let mut value=None;
    for (i,item) in es.iter().enumerate() {if i+1<es.len(){self.effect(item)?;}else{value=Some(self.expr(item)?);}}
    value.ok_or("LLVM scalar: empty sequence")?
   },
   Expr::Int(v)=>v.clone(), Expr::Log(v)=>if *v {"1".into()}else{"0".into()},
   Expr::Var(n)=>{if self.owned.contains_key(n){return Err(format!("LLVM scalar: owned string `{}` is only a value in assignment, concat and print",n))}if self.strings.contains_key(n){return Err("LLVM scalar: borrowed constant string only allowed as a direct print item".into())}if self.arrays.contains_key(n){return Err(format!("LLVM scalar: whole-array value `{}` unsupported",n))}let p=self.ptr(n)?;let v=self.tmp();self.line(format!("{} = load i64, ptr {}",v,p));v},
   Expr::Index(n,ie)=>{let ie=self.expr(ie)?;let p=self.slot(n,&ie)?;let v=self.tmp();self.line(format!("{} = load i64, ptr {}",v,p));v},
   Expr::Bin(op,a,b) if matches!(op,'+'|'-'|'*')=>{let a=self.expr(a)?;let b=self.expr(b)?;let v=self.tmp();self.line(format!("{} = {} i64 {}, {}",v,match op {'+'=>"add",'-'=>"sub",_=>"mul"},a,b));v},
   Expr::LNot(a)=>{
    let c=self.cond(a)?;
    let neg=self.tmp();self.line(format!("{} = xor i1 {}, true",neg,c));
    let r=self.tmp();self.line(format!("{} = zext i1 {} to i64",r,neg));r
   },
   Expr::LAnd(a,b)|Expr::LOr(a,b)=>{
    // Branch before lowering the RHS: calls, increments and errors must
    // occur only when the existing backend would evaluate that operand.
    let c=self.cond(a)?;
    let rhs=self.lab();let short=self.lab();let end=self.lab();
    let slot=self.tmp();self.allocas.push(format!("  {} = alloca i64\n",slot));
    let is_and=matches!(e,Expr::LAnd(..));
    self.line(format!("br i1 {}, label %{}, label %{}",c,if is_and{&rhs}else{&short},if is_and{&short}else{&rhs}));
    self.block(&short);self.line(format!("store i64 {}, ptr {}",if is_and{0}else{1},slot));self.line(format!("br label %{}",end));
    self.block(&rhs);let c=self.cond(b)?;let v=self.tmp();self.line(format!("{} = zext i1 {} to i64",v,c));self.line(format!("store i64 {}, ptr {}",v,slot));self.line(format!("br label %{}",end));
    self.block(&end);let r=self.tmp();self.line(format!("{} = load i64, ptr {}",r,slot));r
   },
   Expr::Cmp(CmpOp::Contains,a,b) if matches!(&**b,Expr::Call(id,args) if is_builtin(id,"iif") && args.len()==3)=>{
    let needle=self.borrowed_constant_tree(a).ok_or("LLVM scalar: contains requires two immutable borrowed constant strings")?;
    let pos=self.at_haystack_selection(&needle,b).ok_or("LLVM scalar: contains requires two immutable borrowed constant strings")?;
    self.expr(&Expr::Cmp(CmpOp::Gt,Box::new(pos),Box::new(Expr::Int("0".into()))))?
   },
   Expr::Cmp(CmpOp::Contains,a,b)=>{
    let needle=self.borrowed_constant_tree(a).ok_or("LLVM scalar: contains requires two immutable borrowed constant strings")?;
    let haystack=self.borrowed_constant_tree(b).ok_or("LLVM scalar: contains requires two immutable borrowed constant strings")?;
    if !needle.is_empty() && haystack.as_bytes().windows(needle.len()).any(|w|w==needle.as_bytes()){"1".into()}else{"0".into()}
   },
   Expr::Cmp(op,a,b) if matches!(op,CmpOp::Eq|CmpOp::Ne|CmpOp::EqEq) && matches!(&**a,Expr::Nil) && matches!(&**b,Expr::Nil)=>{
    if matches!(op,CmpOp::Ne){"0".into()}else{"1".into()}
   },
   Expr::Cmp(op,a,b) if matches!(op,CmpOp::Eq|CmpOp::Ne|CmpOp::EqEq) && (
    (matches!(&**a,Expr::Nil) && self.borrowed_constant_tree(b).is_some()) ||
    (matches!(&**b,Expr::Nil) && self.borrowed_constant_tree(a).is_some())
   )=>{if matches!(op,CmpOp::Ne){"1".into()}else{"0".into()}},
   Expr::Cmp(CmpOp::EqEq,a,b) if self.borrowed_constant_tree(b).is_some() && matches!(&**a,Expr::Call(n,args) if is_builtin(n,"iif") && args.len()==3)=>{
    // The right constant is pure. Project the left selection without moving
    // any effects across arguments or adding a runtime string value.
    let text=self.borrowed_constant_tree(b).unwrap();
    let scalar=self.exact_selection(&text,a).ok_or("LLVM scalar: exact string comparison requires immutable borrowed constants on both sides")?;
    self.expr(&scalar)?
   },
   Expr::Cmp(CmpOp::EqEq,a,b) if self.borrowed_constant_tree(a).is_some() && matches!(&**b,Expr::Call(n,args) if is_builtin(n,"iif") && args.len()==3)=>{
    let text=self.borrowed_constant_tree(a).unwrap();
    let scalar=self.exact_selection(&text,b).ok_or("LLVM scalar: exact string comparison requires immutable borrowed constants on both sides")?;
    self.expr(&scalar)?
   },
   Expr::Cmp(CmpOp::EqEq,a,b) if {
    self.borrowed_constant_tree(a).is_some() || self.borrowed_constant_tree(b).is_some()
   }=>{
    let a=self.borrowed_constant_tree(a).ok_or("LLVM scalar: exact string comparison requires immutable borrowed constants on both sides")?;
    let b=self.borrowed_constant_tree(b).ok_or("LLVM scalar: exact string comparison requires immutable borrowed constants on both sides")?;
    if a.as_bytes()==b.as_bytes(){"1".into()}else{"0".into()}
   },
   Expr::Cmp(op,a,b) if matches!(op,CmpOp::Eq|CmpOp::Ne|CmpOp::EqEq) && (matches!(&**a,Expr::Nil)^matches!(&**b,Expr::Nil))=>{
    // The checked other operand must lower as an existing I64/logical scalar.
    // Evaluate it even though the different-type equality result is constant.
    // NIL itself has no LLVM value or storage representation.
    let other=if matches!(&**a,Expr::Nil){b}else{a};self.expr(other)?;
    if matches!(op,CmpOp::Ne){"1".into()}else{"0".into()}
   },
   Expr::Cmp(op,a,b)=>{let a=self.expr(a)?;let b=self.expr(b)?;let v=self.tmp();self.line(format!("{} = icmp {} i64 {}, {}",v,match op{CmpOp::Eq|CmpOp::EqEq=>"eq",CmpOp::Ne=>"ne",CmpOp::Lt=>"slt",CmpOp::Le=>"sle",CmpOp::Gt=>"sgt",CmpOp::Ge=>"sge",_=>return Err("LLVM scalar: comparison unsupported".into())},a,b));let r=self.tmp();self.line(format!("{} = zext i1 {} to i64",r,v));r},
   Expr::Call(n,args) if is_builtin(n,"rat") && args.len()==2 && matches!(&args[1],Expr::Call(id,a) if is_builtin(id,"iif") && a.len()==3)=>{
    let needle=self.borrowed_constant_tree(&args[0]).ok_or("LLVM scalar: Rat only on immutable borrowed constant strings")?;
    let scalar=self.rat_haystack_selection(&needle,&args[1]).ok_or("LLVM scalar: Rat only on immutable borrowed constant strings")?;
    self.expr(&scalar)?
   },
   Expr::Call(n,args) if is_builtin(n,"rat") && args.len()==2=>{
    let needle=self.borrowed_constant_tree(&args[0]).ok_or("LLVM scalar: Rat only on immutable borrowed constant strings")?;
    let haystack=self.borrowed_constant_tree(&args[1]).ok_or("LLVM scalar: Rat only on immutable borrowed constant strings")?;
    // Count byte offsets and allow overlapping matches. Empty is absent.
    if needle.is_empty(){"0".into()}else{haystack.as_bytes().windows(needle.len()).rposition(|w|w==needle.as_bytes()).map(|i|i+1).unwrap_or(0).to_string()}
   },
   Expr::Call(n,args) if is_builtin(n,"at") && args.len()==2 && matches!(&args[1],Expr::Call(id,a) if is_builtin(id,"iif") && a.len()==3)=>{
    let needle=self.borrowed_constant_tree(&args[0]).ok_or("LLVM scalar: At only on immutable borrowed constant strings")?;
    let scalar=self.at_haystack_selection(&needle,&args[1]).ok_or("LLVM scalar: At only on immutable borrowed constant strings")?;
    self.expr(&scalar)?
   },
   Expr::Call(n,args) if is_builtin(n,"at") && args.len()==2=>{
    let needle=self.borrowed_constant_tree(&args[0]).ok_or("LLVM scalar: At only on immutable borrowed constant strings")?;
    let haystack=self.borrowed_constant_tree(&args[1]).ok_or("LLVM scalar: At only on immutable borrowed constant strings")?;
    // Harbour positions count bytes, including embedded NUL. An empty
    // needle is absent, unlike the usual empty-substring convention.
    if needle.is_empty(){"0".into()}else{haystack.as_bytes().windows(needle.len()).position(|w|w==needle.as_bytes()).map(|i|i+1).unwrap_or(0).to_string()}
   },
   Expr::Call(n,args) if is_builtin(n,"int") && args.len()==1=>{
    // Existing LLVM scalar expressions are I64. Do not erase evaluation:
    // calls, sequence effects and checked increments execute exactly once.
    self.expr(&args[0])?
   },
   Expr::Call(n,args) if ["isdigit","isalpha","isupper","islower"].iter().any(|b|is_builtin(n,b)) && args.len()==1 && matches!(&args[0],Expr::Call(id,a) if is_builtin(id,"iif") && a.len()==3) && self.char_selection(n,&args[0]).is_some()=>{
    let scalar=self.char_selection(n,&args[0]).unwrap();self.expr(&scalar)?
   },
   Expr::Call(n,args) if ["isdigit","isalpha","isupper","islower"].iter().any(|b|is_builtin(n,b)) && args.len()==1=>{
    let text=self.borrowed_constant_tree(&args[0]);
    let text=text.ok_or("LLVM scalar: character predicate requires immutable borrowed constant string")?;
    let first=text.as_bytes().first().copied();
    if first.map_or(false,|b|!b.is_ascii()){return Err("LLVM scalar: non-ASCII character predicate unsupported".into())}
    let yes=first.map_or(false,|b|if is_builtin(n,"isdigit"){b.is_ascii_digit()}else if is_builtin(n,"isalpha"){b.is_ascii_alphabetic()}else if is_builtin(n,"isupper"){b.is_ascii_uppercase()}else{b.is_ascii_lowercase()});
    if yes{"1".into()}else{"0".into()}
   },
   Expr::Call(n,args) if is_builtin(n,"asc") && args.len()==1 && matches!(&args[0],Expr::Call(id,a) if is_builtin(id,"iif") && a.len()==3) && self.asc_selection(&args[0]).is_some()=>{
    let scalar=self.asc_selection(&args[0]).unwrap();self.expr(&scalar)?
   },
   Expr::Call(n,args) if is_builtin(n,"asc") && args.len()==1=>{
    let text=self.borrowed_constant_tree(&args[0]);
    match text {Some(text)=>text.as_bytes().first().copied().unwrap_or(0).to_string(),None=>return Err("LLVM scalar: Asc only on immutable borrowed constant strings".into())}
   },
   Expr::Call(n,args) if is_builtin(n,"empty") && args.len()==1 && matches!(&args[0],Expr::Call(id,a) if is_builtin(id,"iif") && a.len()==3) && self.empty_selection(&args[0]).is_some()=>{
    let scalar=self.empty_selection(&args[0]).unwrap();self.expr(&scalar)?
   },
   Expr::Call(n,args) if is_builtin(n,"empty") && args.len()==1=>{
    // A procedure name is either an identifier, PROCNAME, or empty; none
    // of its nonempty forms is whitespace. No string value is materialized.
    if self.proc_stack {
     if let Expr::Call(id,depth)=&args[0] {
      if is_builtin(id,"procname") {
       let frame=self.proc_lookup(depth)?;
       let len=self.read_proc_field(&frame,2);
       let empty=self.tmp();self.line(format!("{} = icmp eq i64 {}, 0",empty,len));
       let result=self.tmp();self.line(format!("{} = zext i1 {} to i64",result,empty));
       return Ok(result);
      }
     }
    }
    // Observing a literal NIL needs no scalar sentinel or NIL value ABI.
    if matches!(&args[0],Expr::Nil){return Ok("1".into())}
    if let Expr::Var(v)=&args[0]{if let Some(k)=self.asz.get(v){return Ok(if *k==0{"1".into()}else{"0".into()})}}
    let text=self.borrowed_constant_tree(&args[0]);
    if let Some(text)=text {return Ok(if text.bytes().all(|b|matches!(b,9|10|13|32)){"1".into()}else{"0".into()})}
    let v=self.expr(&args[0])?;let c=self.tmp();self.line(format!("{} = icmp eq i64 {}, 0",c,v));let r=self.tmp();self.line(format!("{} = zext i1 {} to i64",r,c));r
   },
   Expr::Call(n,args) if is_bitop(n)=>{
    let mut v=self.expr(&args[0])?;
    if is_builtin(n,"hb_bitnot") {let r=self.tmp();self.line(format!("{} = xor i64 {}, -1",r,v));r}
    else {
     for arg in &args[1..] {let b=self.expr(arg)?;let r=self.tmp();self.line(format!("{} = {} i64 {}, {}",r,if is_builtin(n,"hb_bitand"){"and"}else if is_builtin(n,"hb_bitor"){"or"}else{"xor"},v,b));v=r;}
     v
    }
   },
   Expr::Call(n,args) if is_bitindex(n)=>{
    let v=self.expr(&args[0])?;
    let bit=match &args[1]{Expr::Int(s)=>s.parse::<u32>().map_err(|_|"LLVM scalar: invalid bit index")?,_=>return Err("LLVM scalar: nonliteral bit index".into())};
    if bit>=64{return Err("LLVM scalar: invalid bit index".into())}
    let mask=1u64<<bit;
    if is_builtin(n,"hb_bittest"){
     let a=self.tmp();self.line(format!("{} = and i64 {}, {}",a,v,mask));let b=self.tmp();self.line(format!("{} = icmp ne i64 {}, 0",b,a));let r=self.tmp();self.line(format!("{} = zext i1 {} to i64",r,b));r
    } else {let r=self.tmp();self.line(format!("{} = {} i64 {}, {}",r,if is_builtin(n,"hb_bitset"){"or"}else{"and"},v,if is_builtin(n,"hb_bitset"){mask}else{!mask}));r}
   },
   Expr::Call(n,args) if (is_builtin(n,"min")||is_builtin(n,"max")) && args.len()==2=>{
    let a=self.expr(&args[0])?;let b=self.expr(&args[1])?;
    let c=self.tmp();self.line(format!("{} = icmp {} i64 {}, {}",c,if is_builtin(n,"min"){"sle"}else{"sge"},a,b));
    let r=self.tmp();self.line(format!("{} = select i1 {}, i64 {}, i64 {}",r,c,a,b));r
   },
   Expr::Call(n,args) if is_builtin(n,"len") && args.len()==1 && matches!(&args[0],Expr::Call(id,a) if is_builtin(id,"iif") && a.len()==3) && self.printable_constant_tree(&args[0])=>{
    // Reuse lazy constant-only selection, observing its byte length only.
    // The pointer is not exposed as a general string value or stored object.
    self.print_constant_selection(&args[0])?.1
   },
   Expr::Call(n,args) if is_builtin(n,"len") && args.len()==1=>{match &args[0] {
    Expr::Var(v) if self.asz.contains_key(v)=>self.asz[v].to_string(),
    // Owned slots are lexical, with a proved first store for bare LOCALs.
    // The stored byte count already follows each replacement. No pointer
    // access, allocation or read of bytes is needed, even for empty strings.
    Expr::Var(v) if LLVM_STRING_COPY.with(|flag|flag.get()) && self.owned.contains_key(v)=>{
     let len=self.owned[v].1.clone();
     let value=self.tmp();self.line(format!("{} = load i64, ptr {}",value,len));value
    },
    e if self.borrowed_constant_tree(e).is_some()=>self.borrowed_constant_tree(e).unwrap().as_bytes().len().to_string(),
    _=>return Err("LLVM scalar: len() only on fixed I64 arrays or borrowed constant strings".into())
   }},
   Expr::Call(n,args) if is_builtin(n,"procline") && (args.is_empty() || matches!(&args[..], [Expr::Int(v)] if v=="0"))=>self.proc_line().to_string(),
   Expr::Call(n,args) if self.proc_stack && is_builtin(n,"procline")=>{
    let frame=self.proc_lookup(args)?;self.read_proc_field(&frame,3)
   },
   Expr::Inc(n,delta,prefix)=>{let ptr=self.ptr(n)?;let old=self.tmp();self.line(format!("{} = load i64, ptr {}",old,ptr));let pair=self.tmp();self.line(format!("{} = call {{i64,i1}} @llvm.sadd.with.overflow.i64(i64 {}, i64 {})",pair,old,delta));let next=self.tmp();let ov=self.tmp();self.line(format!("{} = extractvalue {{i64,i1}} {}, 0",next,pair));self.line(format!("{} = extractvalue {{i64,i1}} {}, 1",ov,pair));let bad=self.lab();let good=self.lab();self.line(format!("br i1 {}, label %{}, label %{}",ov,bad,good));self.block(&bad);self.line("call void @rt_inc_error()".into());self.line("unreachable".into());self.block(&good);self.line(format!("store i64 {}, ptr {}",next,ptr));if *prefix {next}else{old}},
   Expr::Call(n,args) if is_builtin(n,"iif") && args.len()==3=>{let c=self.cond(&args[0])?;let t=self.lab();let f=self.lab();let end=self.lab();let slot=self.tmp();self.allocas.push(format!("  {} = alloca i64\n",slot));self.line(format!("br i1 {}, label %{}, label %{}",c,t,f));self.block(&t);let a=self.expr(&args[1])?;self.line(format!("store i64 {}, ptr {}",a,slot));self.line(format!("br label %{}",end));self.block(&f);let b=self.expr(&args[2])?;self.line(format!("store i64 {}, ptr {}",b,slot));self.line(format!("br label %{}",end));self.block(&end);let r=self.tmp();self.line(format!("{} = load i64, ptr {}",r,slot));r},
   Expr::Call(n,_) if self.voids.contains(n)=>return Err(format!("LLVM scalar: NIL-only effect call `{}` cannot be used as a value",n)),
   Expr::Call(n,args) if self.sig_names.contains(n)=>{let mut aa=Vec::new();for a in args {aa.push(format!("i64 {}",self.expr(a)?));}let r=self.tmp();self.line(format!("{} = call i64 @ll_{}({})",r,n,aa.join(", ")));r},
   Expr::IdxCompound(n,ie,op,rhs)=>{
    if !matches!(op,'+'|'-'|'*'){return Err("LLVM scalar: indexed compound operator unsupported".into())}
    if !self.arrays.contains_key(n){return Err("LLVM scalar: indexed compound assignment requires fixed I64 array".into())}
    // Index once and bounds before RHS. Load the cell AFTER RHS, as
    // Harbour does: nested writes participate in the outer operation.
    let idx=self.expr(ie)?;let p=self.slot(n,&idx)?;
    let rhs=self.expr(rhs)?;
    let old=self.tmp();self.line(format!("{} = load i64, ptr {}",old,p));
    let value=self.tmp();
    self.line(format!("{} = {} i64 {}, {}",value,match op {'+'=>"add",'-'=>"sub",_=>"mul"},old,rhs));
    self.line(format!("store i64 {}, ptr {}",value,p));value
   },
   Expr::Set(n,rhs)=>{
    let logical=self.isbool(rhs);let v=self.expr(rhs)?;let p=self.ptr(n)?;
    self.line(format!("store i64 {}, ptr {}",v,p));
    if logical{self.bools.insert(n.clone());}else{self.bools.remove(n);}v
   },
   _=>return Err(format!("LLVM scalar: expression unsupported: {:?}",e))
  })
 }
 // A discarded NIL effect has no scalar value or storage representation.
 fn effect(&mut self,e:&Expr)->Result<(),String>{
  match e {
   Expr::Nil=>Ok(()),
   Expr::Str(_) if LLVM_CLOSED_SEQUENCES.with(|v|v.get())=>Ok(()),
   Expr::Call(n,_) if self.literal_effect.as_ref().is_some_and(|(f,_)|f==n)=>{
    self.line(format!("call void @ll_{}()",n));Ok(())
   },
   Expr::Call(n,args) if self.voids.contains(n)=>{
    let mut aa=Vec::new();for a in args{aa.push(format!("i64 {}",self.expr(a)?));}
    self.line(format!("call void @ll_{}({})",n,aa.join(", ")));Ok(())
   },
   Expr::Seq(es)=>{for e in es{self.effect(e)?;}Ok(())},
   Expr::Set(..)=>{self.expr(e)?;Ok(())},
   Expr::Call(n,args) if is_builtin(n,"outerr") && self.linux_console() && cfg!(target_arch="x86_64")=>self.print_items(args,true,Output::Stderr),
   Expr::Call(n,args) if is_builtin(n,"outstd")=>self.print_items(args,true,Output::Raw),
   Expr::Call(n,args) if is_builtin(n,"qout") || is_builtin(n,"qqout")=>self.print_items(args,!is_builtin(n,"qout"),Output::Formatted),
   Expr::Call(n,args) if is_builtin(n,"iif") && args.len()==3=>{
    let c=self.cond(&args[0])?;let t=self.lab();let f=self.lab();let end=self.lab();
    self.line(format!("br i1 {}, label %{}, label %{}",c,t,f));
    self.block(&t);self.effect(&args[1])?;self.line(format!("br label %{}",end));
    self.block(&f);self.effect(&args[2])?;self.line(format!("br label %{}",end));self.block(&end);Ok(())
   },
   _=>{self.expr(e)?;Ok(())}
  }
 }
 fn isbool(&self,e:&Expr)->bool {match e {Expr::Set(_,rhs)=>self.isbool(rhs),Expr::Seq(es)=>es.last().map(|e|self.isbool(e)).unwrap_or(false),Expr::Log(_)|Expr::Cmp(..)|Expr::LNot(_)|Expr::LAnd(..)|Expr::LOr(..)=>true,Expr::Var(n)=>self.bools.contains(n),Expr::Call(n,_) if self.bool_returns.contains(n)=>true,Expr::Call(n,_) if is_builtin(n,"hb_bittest")||is_builtin(n,"empty")||["isdigit","isalpha","isupper","islower"].iter().any(|b|is_builtin(n,b))=>true,Expr::Call(n,a) if is_builtin(n,"iif") && a.len()==3=>self.isbool(&a[1]),Expr::Call(n,a) if (is_builtin(n,"min")||is_builtin(n,"max")) && a.len()==2=>self.isbool(&a[0]),_=>false}}
 fn cond(&mut self,e:&Expr)->Result<String,String>{let v=self.expr(e)?;let c=self.tmp();self.line(format!("{} = icmp ne i64 {}, 0",c,v));Ok(c)}
 fn linux_console(&self)->bool {cfg!(target_os="linux") && !self.windows && !THREADS.with(|v|v.get())}
 // Print-only tree proof checks both arms before any selection lowering.
 fn printable_constant_tree(&self,e:&Expr)->bool {
  (LLVM_CLOSED_SEQUENCES.with(|v|v.get()) && matches!(e, Expr::Seq(es) if matches!(es.split_last(),Some((last,prefix)) if prefix.iter().all(|x|matches!(x,Expr::Str(_))) && self.printable_constant_tree(last)))) || self.borrowed_constant_tree(e).is_some() || matches!(e,Expr::Call(n,a) if is_builtin(n,"iif") && a.len()==3 && self.printable_constant_tree(&a[1]) && self.printable_constant_tree(&a[2]))
 }
 fn print_constant_selection(&mut self,e:&Expr)->Result<(String,String),String>{
  if LLVM_CLOSED_SEQUENCES.with(|v|v.get()) {
   if let Expr::Seq(es)=e {if let Some((last,prefix))=es.split_last(){if prefix.iter().all(|x|matches!(x,Expr::Str(_))){return self.print_constant_selection(last);}}}
  }
  if let Some(text)=self.borrowed_constant_tree(e){
   let k=self.globals.len();let bytes=text.as_bytes();
   self.globals.push(format!("@str{} = private constant [{} x i8] c\"{}\"",k,bytes.len(),bytes.iter().map(|b|format!("\\{:02X}",b)).collect::<String>()));
   return Ok((format!("@str{}",k),bytes.len().to_string()))
  }
  if let Expr::Call(n,a)=e {if is_builtin(n,"iif") && a.len()==3 {
   let pslot=self.tmp();let lslot=self.tmp();
   self.allocas.push(format!("  {} = alloca ptr\n  {} = alloca i64\n",pslot,lslot));
   let c=self.cond(&a[0])?;let t=self.lab();let f=self.lab();let end=self.lab();
   self.line(format!("br i1 {}, label %{}, label %{}",c,t,f));self.block(&t);
   let (tp,tl)=self.print_constant_selection(&a[1])?;
   self.line(format!("store ptr {}, ptr {}",tp,pslot));self.line(format!("store i64 {}, ptr {}",tl,lslot));
   self.line(format!("br label %{}",end));self.block(&f);
   let (fp,fl)=self.print_constant_selection(&a[2])?;
   self.line(format!("store ptr {}, ptr {}",fp,pslot));self.line(format!("store i64 {}, ptr {}",fl,lslot));
   self.line(format!("br label %{}",end));self.block(&end);
   let p=self.tmp();self.line(format!("{} = load ptr, ptr {}",p,pslot));
   let len=self.tmp();self.line(format!("{} = load i64, ptr {}",len,lslot));
   return Ok((p,len))
  }}
  Err("LLVM scalar: print-only selection requires immutable constant leaves".into())
 }
 // Owned string value (B-str slice): a slot-based local keeps three i64
 // cells (data pointer, explicit byte length, owned flag). Literal leaves
 // borrow immutable global bytes (flag 0, never freed); concat goes through
 // hbc_strcat and yields a fresh owned allocation (flag 1). The length is
 // explicit at every use, so embedded NUL bytes are ordinary content.
 // A string-local Var leaf is readable only as the assignment target itself
 // (self-concat reads the previous value before the free); aliases to other
 // string locals stay outside this route, like the borrowed route.
 fn strval(&mut self, target:&str, e:&Expr) -> Result<(String,String,bool),String> {
  if let Some(t)=borrowed_constant(e).or_else(||self.borrowed_constant_tree(e)) {
   let k=self.globals.len();let bytes=t.as_bytes();
   self.globals.push(format!("@str{} = private constant [{} x i8] c\"{}\"",k,bytes.len(),bytes.iter().map(|b|format!("\\{:02X}",b)).collect::<String>()));
   return Ok((format!("@str{}",k),bytes.len().to_string(),false));
  }
  match e {
   Expr::Var(n) if self.owned.contains_key(n) || self.strings.contains_key(n) => {
    if n!=target {return Err(format!("LLVM scalar: string alias `{}` outside this increment",n));}
    let (ps,ls,_)=self.owned[n].clone();
    let p=self.tmp();self.line(format!("{} = load ptr, ptr {}",p,ps));
    let l=self.tmp();self.line(format!("{} = load i64, ptr {}",l,ls));
    Ok((p,l,false))
   },
   Expr::Bin(op,a,b) if *op=='+' => {
    let (ap,al,aown)=self.strval(target,a)?;
    let (bp,bl,bown)=self.strval(target,b)?;
    let r=self.tmp();
    self.line(format!("{} = call ptr @rt_strcat(ptr {}, i64 {}, ptr {}, i64 {})",r,ap,al,bp,bl));
    // Intermediate owned results are consumed by the concat: free them once
    // the fresh string exists. Borrowed operands (constants, locals) are
    // never freed here.
    if aown {self.line(format!("call void @rt_freestr(ptr {})",ap));}
    if bown {self.line(format!("call void @rt_freestr(ptr {})",bp));}
    let h=self.tmp();self.line(format!("{} = getelementptr i8, ptr {}, i64 -8",h,r));
    let l=self.tmp();self.line(format!("{} = load i64, ptr {}",l,h));
    Ok((r,l,true))
   },
   _=>Err(format!("LLVM scalar: string value shape unsupported: {:?}",e)),
  }
 }
 // Print-position read-only variant of strval: any string local leaf is a
 // borrow (no target, no ownership transfer); concat intermediates are freed
 // by the Bin arm, and the outermost owned result is returned for the caller
 // to free after printing.
 fn print_string_concat(&self, e:&Expr) -> bool {
  // All-constant trees are folded by the borrowed arm before this runs, so a
  // match here always involves at least one string local leaf.
  fn leaf(slf: &Ir, x:&Expr) -> bool {
   borrowed_constant(x).is_some() || slf.borrowed_constant_tree(x).is_some()
    || matches!(x,Expr::Var(n) if slf.owned.contains_key(n) || slf.strings.contains_key(n))
  }
  match e {
   Expr::Bin(op,a,b) if *op=='+' => (leaf(self,a) || self.print_string_concat(a)) && (leaf(self,b) || self.print_string_concat(b)),
   _=>false,
  }
 }
 // Closed output-only trees, with at least one procedure-name leaf. Do not
 // admit local storage, a string return/call ABI, or arbitrary string leaves.
 fn proc_print_tree(e:&Expr)->Option<bool> {
  match e {
   Expr::Call(n,_) if is_builtin(n,"procname")=>Some(true),
   Expr::Call(n,args) if is_builtin(n,"hb_eol") && args.is_empty()=>Some(false),
   Expr::Str(_)=>Some(false),
   Expr::Bin('+',a,b)=>Some(Self::proc_print_tree(a)? | Self::proc_print_tree(b)?),
   _=>None,
  }
 }
 fn print_strval(&mut self, e:&Expr, proc_tree:bool) -> Result<(String,String,bool),String> {
  let text=if proc_tree && matches!(e,Expr::Call(n,args) if is_builtin(n,"hb_eol") && args.is_empty()) {
   Some("\n".into())
  } else {borrowed_constant(e).or_else(||self.borrowed_constant_tree(e))};
  if let Some(t)=text {
   let k=self.globals.len();let bytes=t.as_bytes();
   self.globals.push(format!("@str{} = private constant [{} x i8] c\"{}\"",k,bytes.len(),bytes.iter().map(|b|format!("\\{:02X}",b)).collect::<String>()));
   return Ok((format!("@str{}",k),bytes.len().to_string(),false));
  }
  match e {
   Expr::Call(n,args) if proc_tree && is_builtin(n,"procname")=>{
    let frame=self.proc_lookup(args)?;
    let ptr=self.read_proc_field(&frame,1);let len=self.read_proc_field(&frame,2);
    Ok((ptr,len,false))
   },
   Expr::Var(n) if self.owned.contains_key(n) => {
    let (ps,ls,_)=self.owned[n].clone();
    let p=self.tmp();self.line(format!("{} = load ptr, ptr {}",p,ps));
    let l=self.tmp();self.line(format!("{} = load i64, ptr {}",l,ls));
    Ok((p,l,false))
   },
   Expr::Bin(op,a,b) if *op=='+' => {
    let (ap,al,aown)=self.print_strval(a,proc_tree)?;
    let (bp,bl,bown)=self.print_strval(b,proc_tree)?;
    let r=self.tmp();
    self.line(format!("{} = call ptr @rt_strcat(ptr {}, i64 {}, ptr {}, i64 {})",r,ap,al,bp,bl));
    if aown {self.line(format!("call void @rt_freestr(ptr {})",ap));}
    if bown {self.line(format!("call void @rt_freestr(ptr {})",bp));}
    let h=self.tmp();self.line(format!("{} = getelementptr i8, ptr {}, i64 -8",h,r));
    let l=self.tmp();self.line(format!("{} = load i64, ptr {}",l,h));
    Ok((r,l,true))
   },
   _=>Err(format!("LLVM scalar: print string shape unsupported: {:?}",e)),
  }
 }
 fn free_owned(&mut self) {
  for (_,(ps,_,fs)) in self.owned.clone().iter() {
   let f=self.tmp();self.line(format!("{} = load i64, ptr {}",f,fs));
   let c=self.tmp();self.line(format!("{} = icmp ne i64 {}, 0",c,f));
   let fr=self.lab();let done=self.lab();
   self.line(format!("br i1 {}, label %{}, label %{}",c,fr,done));
   self.block(&fr);
   let p=self.tmp();self.line(format!("{} = load ptr, ptr {}",p,ps));
   self.line(format!("call void @rt_freestr(ptr {})",p));
   self.line(format!("br label %{}",done));
   self.block(&done);
  }
 }
 fn print_items(&mut self,es:&[Expr],inline:bool,output:Output)->Result<(),String>{
  self.print_items_impl(es,inline,output,false)
 }
 fn print_items_impl(&mut self,es:&[Expr],inline:bool,output:Output,statement:bool)->Result<(),String>{
  let raw=output!=Output::Formatted;
  let stderr=output==Output::Stderr;
  // Evaluate every item before emitting the outer newline or separator.
  let mut vals=Vec::new();
  let mut decimal_items=std::collections::BTreeMap::new();
  let mut print_temps: Vec<(usize,String)>=Vec::new();
  for e in es {
   if self.proc_stack && output==Output::Formatted && Self::proc_print_tree(e)==Some(true) {
    let (v,l,own)=self.print_strval(e,true)?;
    vals.push((v.clone(),Some(l),false));
    if own {print_temps.push((vals.len()-1,v));}
    continue;
   }
   if statement && !raw && LLVM_PRINT_CURDIR.with(|v|v.get()) && llvm_print_curdir_item(e) {
    let pair=self.tmp();self.line(format!("{pair} = call {{ptr, i64}} @hbc_curdir_linux()"));
    let data=self.tmp();self.line(format!("{data} = extractvalue {{ptr, i64}} {pair}, 0"));
    let len=self.tmp();self.line(format!("{len} = extractvalue {{ptr, i64}} {pair}, 1"));
    print_temps.push((vals.len(),data.clone()));vals.push((data,Some(len),false));continue
   }
   if statement && !raw && self.linux_console() && LLVM_PRINT_OS.with(|flag| flag.get()) && llvm_print_os_item(e) {
    let pair=self.tmp();self.line(format!("{pair} = call {{ptr, i64}} @hbc_os_uname_linux()"));
    let data=self.tmp();self.line(format!("{data} = extractvalue {{ptr, i64}} {pair}, 0"));
    let len=self.tmp();self.line(format!("{len} = extractvalue {{ptr, i64}} {pair}, 1"));
    print_temps.push((vals.len(),data.clone()));vals.push((data,Some(len),false));continue
   }
   if statement && LLVM_STRING_COPY.with(|v|v.get()) && self.linux_console() && !uses_macro_runtime()
      && EXTERNS.with(|v|v.borrow().is_empty()) {
    let decimal=match e {Expr::Var(n)=>self.print_decimals.get(n).copied(), _=>print_decimal(e)};
    if let Some(parts)=decimal {
     decimal_items.insert(vals.len(),parts);
     vals.push((String::new(),None,false));
     continue;
    }
   }
   let borrowed=match e {
    // A literal NIL is rendered as fixed bytes only in direct print position.
    // It gains no scalar value, local storage or selection/argument ABI.
    Expr::Nil=>Some(Expr::Str("NIL".into())),
    Expr::Call(n,args) if is_builtin(n,"hb_eol")&&args.is_empty()=>Some(Expr::Str(if self.windows{"\r\n"}else{"\n"}.into())),
    _=>self.borrowed_constant_tree(e).map(Expr::Str)
   };
   if let Expr::Var(n)=e { if let Some((ps,ls,_))=self.owned.get(n).cloned() {
    let p=self.tmp();self.line(format!("{} = load ptr, ptr {}",p,ps));
    let l=self.tmp();self.line(format!("{} = load i64, ptr {}",l,ls));
    vals.push((p,Some(l),false));continue
   }}
   let e=borrowed.as_ref().unwrap_or(e);
   // Print-position string concatenation (B-str): leaves are constants,
   // borrowed or owned string locals, all read-only (no ownership moves, no
   // aliases). The owned result is a temporary printed and then freed below,
   // after its own item prints; list order and the evaluate-all-before-print
   // protocol are unchanged.
   if self.print_string_concat(e) {
    let (v,l,own)=self.print_strval(e,false)?;
    vals.push((v.clone(),Some(l),false));
    if own { print_temps.push((vals.len()-1,v)); }
    continue
   }
   // Nested print-only selection evaluates only the selected conditions.
   // Every leaf is statically borrowed, so no string value ABI is needed.
   if (matches!(e,Expr::Call(n,a) if is_builtin(n,"iif") && a.len()==3) || (LLVM_CLOSED_SEQUENCES.with(|v|v.get()) && matches!(e,Expr::Seq(_)))) && self.printable_constant_tree(e){
    let (p,len)=self.print_constant_selection(e)?;vals.push((p,Some(len),false));continue
   }
   if self.isbool(e){
    let c=self.cond(e)?;let k=self.globals.len();
    self.globals.push(format!("@str{} = private constant [3 x i8] c\".T.\"",k));
    self.globals.push(format!("@str{} = private constant [3 x i8] c\".F.\"",k+1));
    let p=self.tmp();self.line(format!("{} = select i1 {}, ptr @str{}, ptr @str{}",p,c,k,k+1));
    vals.push((p,Some("3".to_string()),false));continue
   }
   match e {
    Expr::Str(s)=>{
     let k=self.globals.len();
     let text=s.as_str();
     let bytes=text.as_bytes();
     self.globals.push(format!("@str{} = private constant [{} x i8] c\"{}\"",k,bytes.len(),bytes.iter().map(|b|format!("\\{:02X}",b)).collect::<String>()));
     vals.push((format!("@str{}",k),Some(bytes.len().to_string()),false));
    },
    _=>{
     // LLVM scalar cells do not carry the native integer display-width
     // stamp. Do not guess it for a variable, call result or arithmetic
     // expression; that would misalign an otherwise valid OutErr item.
     if stderr && !(matches!(e,Expr::Int(_))
         || matches!(e,Expr::Call(n,args) if is_builtin(n,"len") && args.len()==1)) {
      return Err("LLVM scalar: OutErr integer items require a literal or supported Len()".into());
     }
     let v=self.expr(e)?;
     let literal=fold_int(e).is_some() || matches!(e,Expr::Call(n,_) if is_builtin(n,"procline"));
     vals.push((v,None,literal));
    }
   }
  }
  // Linux-host Linux AOT shares the existing native GTSTD renderer.
  // Its screen/flush state spans statements; raw OutStd stays outside it.
  // Other hosts/targets retain their prior trailing-space-hold protocol.
  if self.linux_console() && !raw {self.line("call void @rt_console_begin()".into());}
  if !inline{
   // Windows (Harbour 3.2 GTCGI) writes the held spaces at the newline;
   // Linux keeps the measured drop. Same split as the default backend.
   if self.windows {self.line("call void @rt_pflush()".into());}else if !self.linux_console(){self.line("call void @rt_pdrop()".into());}
   self.line("call void @rt_nl()".into());
  }
  else if raw && !stderr && !self.linux_console(){self.line("call void @rt_pdrop()".into());}
  for(i,(v,len,lit))in vals.iter().enumerate(){
   if i>0{self.line(if stderr {"call void @rt_esep()".into()}else if raw || self.linux_console(){"call void @rt_sep()".into()}else{"call void @rt_psep()".into()});}
   if let Some((bits,meta))=decimal_items.get(&i){
    self.line(format!("call void @rt_print_decimal(double 0x{:016X}, i64 {})",bits,meta));
   } else if let Some(n)=len{
    let printer=match output {Output::Formatted=>"pstrt",Output::Raw=>"str",Output::Stderr=>"estr"};
    self.line(format!("call void @rt_{}(ptr {}, i64 {})",printer,v,n));
   }
   else{
    if !raw && !self.linux_console(){self.line("call void @rt_pflush()".into());}
    self.line(format!("call void @rt_{}{}(i64 {})",if stderr {"e"} else {""},if *lit{"int"}else{"computed"},v));
   }
   for (ti,tv) in print_temps.iter() { if *ti==i { self.line(format!("call void @rt_freestr(ptr {})",tv)); } }
  }
  if self.linux_console() && !raw {self.line("call void @rt_console_end()".into());}
  Ok(())
 }
 fn check_dead(&self,ss:&[Stmt])->Result<(),String>{
  // Reuse the exact lowering checks with the same locals and enclosing
  // loop destinations, but discard all generated unreachable IR.
  if !ss.is_empty(){let mut probe=self.clone();probe.stmts(ss)?;}
  Ok(())
 }
 fn stmts(&mut self,ss:&[Stmt])->Result<bool,String>{self.stmts_with_entry_mark(ss,false)}
 fn stmts_with_entry_mark(&mut self,ss:&[Stmt],marked:bool)->Result<bool,String>{
  // Block-local names may be reused with another type in disjoint arms.
  // Outer variables retain their frontend-checked type; local classifications
  // must not leak into the sibling arm or enclosing block.
  let bindings=(self.vars.clone(),self.arrays.clone(),self.asz.clone(),self.bools.clone(),self.strings.clone(),self.owned.clone());
  let result=self.stmts_inner(ss,marked);
  (self.vars,self.arrays,self.asz,self.bools,self.strings,self.owned)=bindings;
  result
 }
 fn stmts_inner(&mut self,ss:&[Stmt],marked:bool)->Result<bool,String>{for (si,s) in ss.iter().enumerate(){if !marked || si!=0 {self.trace_at(stmt_line(s));}match s {
  Stmt::Local(_,n,Expr::BlockLit(..)) if self.closed_block.as_ref().is_some_and(|(name,_)|name==n)=>{},
  Stmt::CallStmt(_,Expr::Call(id,args)) if is_builtin(id,"eval") && matches!(args.as_slice(),[Expr::Var(v)] if self.closed_block.as_ref().is_some_and(|(name,_)|name==v))=>{
   let effects=self.closed_block.as_ref().unwrap().1.clone();
   for e in &effects {self.effect(e)?;}
  },
  Stmt::Local(_,n,Expr::Float(..)) if self.print_decimals.contains_key(n)=>{},
  Stmt::Local(_,n,e) if self.owned_preset.contains(n) =>{
   let ps=self.tmp();let ls=self.tmp();let fs=self.tmp();
   self.allocas.push(format!("  {} = alloca ptr\n  {} = alloca i64\n  {} = alloca i64\n",ps,ls,fs));
   // A proved bare LOCAL still starts with no value or allocation. The
   // first straight-line store dominates every read. A return before that
   // store sees the zero ownership flag and has nothing to release.
   let (vp,vl,own)=if matches!(e,Expr::Nil) {("null".into(),"0".into(),false)} else {self.strval(n,e)?};
   self.line(format!("store ptr {}, ptr {}",vp,ps));
   self.line(format!("store i64 {}, ptr {}",vl,ls));
   self.line(format!("store i64 {}, ptr {}",if own{"1"}else{"0"},fs));
   self.owned.insert(n.clone(),(ps,ls,fs));
  },
  Stmt::Local(_,n,e) if matches!(e,Expr::Bin('+',_,_)) && self.borrowed_constant_tree(e).is_some()=>{
   // A pure concat reads its leaves without moving them. Direct aliases
   // remain outside this route: frontend heap move policy is unchanged.
   let text=self.borrowed_constant_tree(e).unwrap();self.strings.insert(n.clone(),text);
  },
  Stmt::Local(_,n,e) if borrowed_constant(e).is_some()=>{
   // Pure constant tree only, borrowed from immutable global bytes.
   // No address, alias, reassignment, return or argument use is admitted.
   self.strings.insert(n.clone(),borrowed_constant(e).unwrap());
  },
  Stmt::CallStmt(_,Expr::Var(n)) if self.discard_slots.contains_key(n)=>{},
  Stmt::Local(_,n,Expr::Nil) if self.discard_slots.get(n)==Some(&false)=>{
   let p=self.tmp();self.allocas.push(format!("  {} = alloca i64\n",p));self.vars.insert(n.clone(),p);
  },
  Stmt::Local(_,n,e)=>{
   // Physical slots are unique per declaration and live in the entry block;
   // only initialization executes here (including inside repeated loops).
   let p=self.tmp();
   // Same frontend-only counter exception as the default backend, not NIL coercion.
   if matches!(e,Expr::Nil) && bare_local_is_for_counter(ss,si,n){
    self.allocas.push(format!("  {} = alloca i64\n",p));
    self.line(format!("store i64 0, ptr {}",p));self.vars.insert(n.clone(),p);
    continue
   }
   if LLVM_CLOSED_SEQUENCES.with(|v|v.get()) && matches!(e,Expr::Nil) {
    self.allocas.push(format!("  {} = alloca i64\n",p));self.vars.insert(n.clone(),p);continue
   }
   if let Expr::ArrLit(items)=e {
    if items.iter().any(|e|matches!(e,Expr::Log(_)|Expr::ArrLit(_)|Expr::DArrNew)){
     return Err("LLVM scalar: tagged logical/mixed or nested array literals unsupported".into())
    }
    let k=items.len();self.allocas.push(format!("  {} = alloca [{} x i64]\n",p,k));
    // Initializers cannot refer to their own undeclared binding (frontend).
    for (i,item) in items.iter().enumerate(){
     let v=self.expr(item)?;let q=self.tmp();
     self.line(format!("{} = getelementptr [{} x i64], ptr {}, i64 0, i64 {}",q,k,p,i));
     self.line(format!("store i64 {}, ptr {}",v,q));
    }
    self.arrays.insert(n.clone(),p);self.asz.insert(n.clone(),k);
   } else {
    let logical=self.isbool(e);let v=self.expr(e)?;
    self.allocas.push(format!("  {} = alloca i64\n",p));
    self.line(format!("store i64 {}, ptr {}",v,p));self.vars.insert(n.clone(),p);
    if logical{self.bools.insert(n.clone());}
   }
  },
  Stmt::Assign(_,n,Expr::ArrLit(items)) if self.arrays.contains_key(n)=>{
   // A literal containing logicals is Ty::DArr in the checked frontend,
   // with tagged cells, not a stack I64 array. Do not erase its tags.
   if items.iter().any(|e|matches!(e,Expr::Log(_))){
    return Err("LLVM scalar: tagged logical/mixed array literals unsupported".into())
   }
   let k=self.asz[n];
   if items.len()!=k {return Err(format!("LLVM scalar: array `{}` literal size {} does not match its declaration {}",n,items.len(),k))}
   let base=self.arrays[n].clone();
   for (i,item) in items.iter().enumerate() {
    let v=self.expr(item)?;
    let p=self.tmp();self.line(format!("{} = getelementptr [{} x i64], ptr {}, i64 0, i64 {}",p,k,base,i));
    self.line(format!("store i64 {}, ptr {}",v,p));
   }
  },
  Stmt::Assign(_,n,e) if self.owned.contains_key(n)=>{
   // s := s is the identity: no load, no free, no store.
   if !matches!(e,Expr::Var(v) if v==n) {
    let (vp,vl,own)=match e {
     // A runtime slot can hold either borrowed bytes or a heap allocation.
     // Copy its bytes before clearing the target; never borrow its buffer.
     Expr::Var(src) if LLVM_STRING_COPY.with(|v| v.get()) && self.owned.contains_key(src) => {
      let (sp,sl,_)=self.owned[src].clone();
      let p=self.tmp();self.line(format!("{} = load ptr, ptr {}",p,sp));
      let len=self.tmp();self.line(format!("{} = load i64, ptr {}",len,sl));
      let copy=self.tmp();self.line(format!("{} = call ptr @rt_strcpy(ptr {}, i64 {})",copy,p,len));
      (copy,len,true)
     },
     // Read-only literals and immutable bindings can keep borrowed bytes.
     _=>self.strval(n,e)?,
    };
    let (ps,ls,fs)=self.owned[n].clone();
    // Compute before freeing: a self-concat reads the previous value first.
    let of=self.tmp();self.line(format!("{} = load i64, ptr {}",of,fs));
    let c=self.tmp();self.line(format!("{} = icmp ne i64 {}, 0",c,of));
    let fr=self.lab();let done=self.lab();
    self.line(format!("br i1 {}, label %{}, label %{}",c,fr,done));
    self.block(&fr);
    let op=self.tmp();self.line(format!("{} = load ptr, ptr {}",op,ps));
    self.line(format!("call void @rt_freestr(ptr {})",op));
    self.line(format!("br label %{}",done));
    self.block(&done);
    self.line(format!("store ptr {}, ptr {}",vp,ps));
    self.line(format!("store i64 {}, ptr {}",vl,ls));
    self.line(format!("store i64 {}, ptr {}",if own{"1"}else{"0"},fs));
   }
  },
  Stmt::Assign(_,n,e)=>{if self.strings.contains_key(n){return Err("LLVM scalar: borrowed constant string reassignment unsupported".into())}if self.arrays.contains_key(n){return Err(format!("LLVM scalar: whole-array assignment `{}` unsupported",n))}let logical=self.isbool(e);if logical{self.bools.insert(n.clone());}let v=self.expr(e)?;if LLVM_CLOSED_SEQUENCES.with(|v|v.get()) {if logical{self.bools.insert(n.clone());}else{self.bools.remove(n);}}let p=self.ptr(n)?;self.line(format!("store i64 {}, ptr {}",v,p));},
  Stmt::Ret(_,e)=>{if self.void_return{if e.is_some(){return Err("LLVM scalar: value return in NIL-only effect function".into())}self.free_owned();self.unlink();self.line("ret void".into());}else{let v=if let Some(e)=e{self.expr(e)?}else{"0".into()};self.free_owned();self.unlink();self.line(format!("ret i64 {}",v));}self.check_dead(&ss[si+1..])?;return Ok(true)},
  Stmt::Print(_,es,inline)=>{self.print_items_impl(es,*inline,Output::Formatted,true)?;},
  Stmt::If(_,c,a,b)=>{let c=self.cond(c)?;let t=self.lab();let f=self.lab();let end=self.lab();self.line(format!("br i1 {}, label %{}, label %{}",c,t,f));self.block(&t);let ta=self.stmts(a)?;if !ta{self.line(format!("br label %{}",end));}self.block(&f);let tb=self.stmts(b)?;if !tb{self.line(format!("br label %{}",end));}if ta&&tb{self.check_dead(&ss[si+1..])?;return Ok(true)}self.block(&end);},
  Stmt::While(_,c,b)=>{let h=self.lab();let body=self.lab();let end=self.lab();self.line(format!("br label %{}",h));self.block(&h);self.trace_at(stmt_line(s));let c=self.cond(c)?;self.line(format!("br i1 {}, label %{}, label %{}",c,body,end));self.block(&body);self.loops.push((h.clone(),end.clone()));let done=self.stmts(b)?;self.loops.pop();if !done{self.line(format!("br label %{}",h));}self.block(&end);},
  Stmt::For(_,n,a,b,step,ss)=>{
   let outer_vars=self.vars.clone();let a=self.expr(a)?;
   let p=if let Some(p)=self.vars.get(n){p.clone()}else{let p=self.tmp();self.allocas.push(format!("  {} = alloca i64\n",p));self.vars.insert(n.clone(),p.clone());p};
   self.line(format!("store i64 {}, ptr {}",a,p));
   let h=self.lab();let body=self.lab();let inc=self.lab();let store=self.lab();let end=self.lab();
   self.line(format!("br label %{}",h));self.block(&h);
   // TO precedes STEP at every condition; STEP may have effects on counter.
   // The procedure line of repeated TO/STEP calls is outside this cut.
   if self.proc_stack {
    let mut calls=false;
    for expr in [b,step] {visit_expr_ref(expr,&mut |e|calls |= matches!(e,Expr::Call(..)));}
    if calls {return Err("LLVM scalar: procedure stack with calls in FOR TO/STEP is not supported".into());}
   }
   let bound=self.expr(b)?;let delta=self.expr(step)?;
   let v=self.tmp();self.line(format!("{} = load i64, ptr {}",v,p));
   let pos=self.tmp();self.line(format!("{} = icmp sge i64 {}, 0",pos,delta));
   let up=self.tmp();self.line(format!("{} = icmp sle i64 {}, {}",up,v,bound));
   let down=self.tmp();self.line(format!("{} = icmp sge i64 {}, {}",down,v,bound));
   let c=self.tmp();self.line(format!("{} = select i1 {}, i1 {}, i1 {}",c,pos,up,down));
   self.line(format!("br i1 {}, label %{}, label %{}",c,body,end));self.block(&body);
   self.loops.push((inc.clone(),end.clone()));let done=self.stmts(ss)?;self.loops.pop();
   if !done{self.line(format!("br label %{}",inc));}self.block(&inc);
   // NEXT observes STEP again, including when entered by LOOP. EXIT skips it.
   let delta=self.expr(step)?;let v=self.tmp();self.line(format!("{} = load i64, ptr {}",v,p));
   let pair=self.tmp();self.line(format!("{} = call {{i64,i1}} @llvm.sadd.with.overflow.i64(i64 {}, i64 {})",pair,v,delta));
   let next=self.tmp();let ov=self.tmp();self.line(format!("{} = extractvalue {{i64,i1}} {}, 0",next,pair));self.line(format!("{} = extractvalue {{i64,i1}} {}, 1",ov,pair));
   self.line(format!("br i1 {}, label %{}, label %{}",ov,end,store));self.block(&store);
   self.line(format!("store i64 {}, ptr {}",next,p));self.line(format!("br label %{}",h));self.block(&end);self.vars=outer_vars;
  },
  Stmt::ArrSet(_,n,ie,e)=>{
   if !self.arrays.contains_key(n){return Err(format!("LLVM scalar: array write `{}` outside fixed I64 arrays unsupported",n))}
   let v=self.expr(e)?;
   let idx=self.expr(ie)?;
   let p=self.slot(n,&idx)?;
   self.line(format!("store i64 {}, ptr {}",v,p));
  },
  Stmt::Exit(_)|Stmt::Loop(_)=>{
   let (cont,end)=self.loops.last().cloned().ok_or("LLVM scalar: EXIT/LOOP outside loop")?;
   self.line(format!("br label %{}",if matches!(s,Stmt::Exit(_)){end}else{cont}));
   // This block is terminated, not a function return: surrounding IF/loop
   // lowering still emits any reachable merge or exit block.
   self.check_dead(&ss[si+1..])?;return Ok(true)
  },
  Stmt::CallStmt(_,e)=>{self.effect(e)?;},
  _=>return Err(format!("LLVM scalar: statement unsupported: {:?}",s))
 }}Ok(false)}
}
// Closed print-only programs: prove every statement and call, rather than
// looking for known escape forms in an otherwise unrestricted program.
fn literal_effect_binding(funcs:&[Func], sigs:&[Sig], voids:&std::collections::BTreeSet<String>) -> Option<(String,String)> {
 if !LLVM_STRING_COPY.with(|v|v.get()) || THREADS.with(|v|v.get()) || uses_macro_runtime() || EXTERNS.with(|names|!names.borrow().is_empty()) {return None;}
 let mut parameterized=funcs.iter().filter(|f|!f.params.is_empty());
 let callee=parameterized.next()?;
 let [param]=callee.params.as_slice() else {return None;};
 if parameterized.next().is_some() || !voids.contains(&callee.name) {return None;}
 let sig=sigs.iter().find(|s|s.name==callee.name)?;
 if !matches!(sig.params.as_slice(),[Ty::Dyn|Ty::Str|Ty::StrOwn]) || sig.borrowed.iter().chain(&sig.aview).chain(&sig.arr_moved).any(|v|*v) {return None;}
 let mut literal:Option<&String>=None;
 for f in funcs {
  if f.init || f.name.ends_with("$exit") {return None;}
  let permits_item=|e:&Expr| match e {
   Expr::Str(_)|Expr::Nil|Expr::Int(_)|Expr::Log(_)=>true,
   Expr::Var(n)=>f.name==callee.name && n==param,
   Expr::Call(n,args) if is_builtin(n,"len")=> matches!(args.as_slice(),[Expr::Var(v)] if f.name==callee.name && v==param),
   Expr::Call(n,args) if is_builtin(n,"procline")=>args.is_empty(),
   _=>false,
  };
  for st in &f.stmts {match st {
   Stmt::Print(_,items,_) if items.iter().all(permits_item)=>{},
   Stmt::CallStmt(_,Expr::Call(n,args)) if ["qout","qqout","outstd","outerr"].iter().any(|b|is_builtin(n,b)) && args.iter().all(permits_item)=>{},
   Stmt::CallStmt(_,Expr::Call(n,args)) if n==&callee.name=>{
    let [Expr::Str(bytes)]=args.as_slice() else {return None;};
    if literal.is_some_and(|previous|previous!=bytes) {return None;}
    literal=Some(bytes);
   },
   Stmt::CallStmt(_,Expr::Call(n,args)) if args.is_empty() && voids.contains(n)=>{},
   Stmt::Ret(_,None)=>{},
   _=>return None,
  }}
 }
 Some((callee.name.clone(),literal?.clone()))
}
// A function-body local used only by discarded Eval statements
// does not need a runtime block. Prove its whole lexical lifetime first.
fn closed_output_block(f:&Func)->Option<(String,Vec<Expr>)>{
 if !LLVM_STRING_COPY.with(|v|v.get()) || THREADS.with(|v|v.get()) || uses_macro_runtime()
    || EXTERNS.with(|names|!names.borrow().is_empty()) || USER_FUNC_NAMES.with(|names|names.borrow().contains("eval")){return None;}
 fn permitted_uses(ss:&[Stmt],name:&str,seen:&mut bool)->bool {
  ss.iter().all(|s|match s {
   Stmt::CallStmt(_,Expr::Call(n,args)) if is_builtin(n,"eval") && matches!(args.as_slice(),[Expr::Var(v)] if v==name)=>{*seen=true;true},
   Stmt::If(_,cond,a,b)=>!expr_mentions(cond,name)&&permitted_uses(a,name,seen)&&permitted_uses(b,name,seen),
   Stmt::While(_,cond,body)=>!expr_mentions(cond,name)&&permitted_uses(body,name,seen),
   Stmt::For(_,v,start,end,step,body)=>v!=name && [start,end,step].iter().all(|e|!expr_mentions(e,name))&&permitted_uses(body,name,seen),
   _=>!stmt_mentions(s,name),
  })
 }
 for (i,s) in f.stmts.iter().enumerate(){
  let Stmt::Local(_,name,Expr::BlockLit(_,params,body))=s else {continue;};
  if !params.is_empty() || body.is_empty() || f.params.contains(name) || stmts_mention(&f.stmts[..i],name){continue;}
  if !body.iter().all(|e|matches!(e,Expr::Call(n,args) if is_output_call(n) && args.iter().all(|a|matches!(a,Expr::Str(_)|Expr::Int(_)|Expr::Log(_)|Expr::Nil)))) {continue;}
  let mut seen=false;
  if permitted_uses(&f.stmts[i+1..],name,&mut seen) && seen {return Some((name.clone(),body.clone()));}
 }
 None
}
// A parameterless function whose body is a single RETURN of an all-strings
// array literal has no observable effect when EVERY call site in the
// program discards the result. The value crosses the function boundary
// only nominally, so purity is structural: any capture, index, measure,
// escape, non-literal element or extra reference keeps the current
// rejection. The frontend's DArrS typing of the exact body is required as
// well, so the elision never invents the classification.
fn discarded_arrlit_returns(funcs:&[Func], sigs:&[Sig]) -> std::collections::BTreeSet<String> {
 let mut out=std::collections::BTreeSet::new();
 if !LLVM_STRING_COPY.with(|v|v.get()) || THREADS.with(|v|v.get()) || uses_macro_runtime() || EXTERNS.with(|names|!names.borrow().is_empty()) {return out;}
 for f in funcs {
  if f.name=="main" || f.init || f.name.ends_with("$exit") || !f.params.is_empty() {continue;}
  let [Stmt::Ret(_,Some(Expr::ArrLit(items)))]=f.stmts.as_slice() else {continue;};
  if items.is_empty() || !items.iter().all(|e|matches!(e,Expr::Str(_))) {continue;}
  if !sigs.iter().any(|s|s.name==f.name && s.ret==Some(Ty::DArrS)) {continue;}
  let mut calls=0usize; let mut discards=0usize; let mut other_ref=false;
  for g in funcs {
   visit_stmts_ref(&g.stmts,&mut |st:&Stmt| {
    if let Stmt::CallStmt(_,Expr::Call(n,args))=st { if n==&f.name && args.is_empty() {discards+=1;} }
   },&mut |e:&Expr| match e {
    Expr::Call(n,_) if n==&f.name=>calls+=1,
    Expr::FuncRef(n) if n==&f.name=>other_ref=true,
    _=>{},
   });
  }
  if !other_ref && calls>0 && calls==discards {out.insert(f.name.clone());}
 }
 out
}
pub fn emit(funcs:&[Func],sigs:&[Sig],target:Target,traced:bool)->Result<String,String>{
 if LLVM_CLOSED_SEQUENCES.with(|v|v.get()) {llvm_closed_sequences::validate(funcs)?;}
 let mut voids:std::collections::BTreeSet<String>=funcs.iter().filter(|f|f.name!="main"&&sigs.iter().any(|s|s.name==f.name&&s.ret==Some(Ty::Dyn))&&nil_only_body(&f.stmts)==Some(true)).map(|f|f.name.clone()).collect();
 let darrlits=discarded_arrlit_returns(funcs,sigs);
 for n in &darrlits {voids.insert(n.clone());}
 // Preserve the old constant ProcLine(0) path and the IR of programs
 // without stack queries. Start with closed Linux x86-64 function calls.
 let mut proc_stack=false;
 let mut blocks=false;
 for f in funcs {
  visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|match e {
   Expr::Call(n,args) if is_builtin(n,"procname") || (is_builtin(n,"procline") && !(args.is_empty()||matches!(&args[..],[Expr::Int(v)] if v=="0")))=>proc_stack=true,
   Expr::BlockLit(..)=>blocks=true,
   _=>{},
  });
 }
 proc_stack &= target==Target::Linux && cfg!(all(target_os="linux",target_arch="x86_64"));
 if proc_stack && (blocks || THREADS.with(|v|v.get()) || uses_macro_runtime() || EXTERNS.with(|v|!v.borrow().is_empty()) || funcs.iter().any(|f|f.init || f.name.contains("__br"))) {
  return Err("LLVM scalar: ProcName/ProcLine stack queries require closed, single-threaded function calls".into());
 }
 for f in funcs{check_effect_uses(&f.stmts,&voids,proc_stack)?;}
 let literal_effect=literal_effect_binding(funcs,sigs,&voids);
 for s in sigs{if (!literal_effect.as_ref().is_some_and(|(f,_)|f==&s.name) && !s.params.iter().all(|t|matches!(t,Ty::I64|Ty::Bool))) || (!matches!(s.ret,None|Some(Ty::I64)|Some(Ty::Bool))&&!voids.contains(&s.name)){return Err("LLVM scalar: only I64/logical scalar signatures supported".into())}}
 let mut ir=Ir{print_decimals:Default::default(),discard_slots:Default::default(),closed_block:None,literal_effect,trace_texts:Default::default(),strings:Default::default(),windows:matches!(target,Target::Windows),voids,void_return:false,out:String::new(),n:0,label:0,vars:Default::default(),arrays:Default::default(),asz:Default::default(),globals:Vec::new(),allocas:Vec::new(),sig_names:funcs.iter().map(|f|f.name.clone()).collect(),bool_returns:sigs.iter().filter(|s|matches!(s.ret,Some(Ty::Bool))).map(|s|s.name.clone()).collect(),bools:Default::default(),traced,frame:String::new(),proc_stack,proc_frame:String::new(),fname:String::new(),current_line:0,loops:Vec::new(),owned:Default::default(),owned_preset:Default::default()};
 for f in funcs{ir.print_decimals=immutable_print_decimals(f);ir.discard_slots=discarded_literal_slots(f);ir.closed_block=closed_output_block(f);ir.strings.clear();ir.vars.clear();ir.arrays.clear();ir.asz.clear();ir.bools.clear();ir.allocas.clear();ir.owned.clear();
 // Slot-based string locals (B-str slice): a local whose sole declaration
 // initializes it from a constant string tree and that is assigned again
 // somewhere in the same function needs a runtime representation (borrowed
 // constants are print-only and cannot be reassigned). One declaration per
 // name: a shadowing second declaration keeps the name on prior paths.
 {
  // Depth-tracking prescan: only a top-level (depth-0) declaration may own a
  // slot; a Local inside any block/loop would drop its owner on the
  // block-exit map restore without a cleanup point.
  fn prescan(ss:&[Stmt], depth:usize, decls:&mut std::collections::BTreeMap<String,(usize,usize)>, inits:&mut std::collections::BTreeMap<String,Expr>, assigns:&mut std::collections::BTreeSet<String>) {
   fn sub(st:&Stmt)->Vec<&[Stmt]> {
    match st {
     Stmt::If(_,_,a,b)=>vec![a.as_slice(),b.as_slice()],
     Stmt::While(_,_,b)|Stmt::ForEach(_,_,_,b,_)|Stmt::ForEachMulti(_,_,_,b,_)=>vec![b.as_slice()],
     Stmt::For(_,_,_,_,_,b)=>vec![b.as_slice()],
     Stmt::Switch(_,_,arms,other)=>{let mut v:Vec<&[Stmt]>=arms.iter().map(|(_,_,b)|b.as_slice()).collect();if let Some((_,b))=other{v.push(b);}v},
     Stmt::Try(_,b,c,f)=>{let mut v=vec![b.as_slice()];if let Some((_,b))=c{v.push(b.as_slice());}if let Some(b)=f{v.push(b.as_slice());}v},
     _=>vec![],
    }
   }
   for st in ss {
    match st {
     Stmt::Local(_,n,e)=>{ let d=decls.entry(n.clone()).or_insert((0,usize::MAX)); d.0+=1; if depth==0 {d.1=0;} inits.entry(n.clone()).or_insert_with(||e.clone()); },
     Stmt::Assign(_,n,_)=>{ assigns.insert(n.clone()); },
     _=>{}
    }
    for b in sub(st) { prescan(b, depth+1, decls, inits, assigns); }
   }
  }
  let mut decls: std::collections::BTreeMap<String,(usize,usize)> = Default::default();
  let mut inits: std::collections::BTreeMap<String,Expr> = Default::default();
  let mut assigns: std::collections::BTreeSet<String> = Default::default();
  prescan(&f.stmts, 0, &mut decls, &mut inits, &mut assigns);
  ir.owned_preset = decls.iter()
   .filter(|(n,c)| c.0==1 && c.1==0 && assigns.contains(*n))
   .filter(|(n,_)| { let e=&inits[*n]; borrowed_constant(e).is_some() || (matches!(e,Expr::Bin('+',_,_)) && ir.borrowed_constant_tree(e).is_some()) })
   .map(|(n,_)| n.clone()).collect();
  ir.owned_preset.extend(dominated_nil_strings(f));
  ir.owned_preset.extend(ir.discard_slots.iter().filter(|(_,string)|**string).map(|(n,_)|n.clone()));
  if ir.windows && !ir.owned_preset.is_empty() { return Err("LLVM scalar: owned string locals are measured on Linux only in this increment".into()); }
 }
 let specialized=ir.literal_effect.as_ref().is_some_and(|(name,_)|name==&f.name);
 if specialized {
  ir.strings.insert(f.params[0].clone(),ir.literal_effect.as_ref().unwrap().1.clone());
 }
 let elided=darrlits.contains(&f.name);
 let params=if specialized {&[][..]} else {f.params.as_slice()};
ir.fname=f.name.clone();ir.void_return=ir.voids.contains(&f.name);let begin=ir.out.len();ir.out.push_str(&format!("define {}{} @ll_{}({}) {{\nentry:\n",if specialized{"internal "}else{""},if ir.void_return{"void"}else{"i64"},f.name,params.iter().enumerate().map(|(i,_)|format!("i64 %arg{}",i)).collect::<Vec<_>>().join(", ")));if traced {ir.frame=ir.tmp();ir.line(format!("{} = alloca [3 x i64]",ir.frame));let old=ir.tmp();ir.line(format!("{} = load ptr, ptr @hbc_trace_top",old));ir.line(format!("store ptr {}, ptr {}",old,ir.frame));let text=ir.tmp();let len=ir.tmp();ir.line(format!("{} = getelementptr [3 x i64], ptr {}, i64 0, i64 1",text,ir.frame));ir.line(format!("{} = getelementptr [3 x i64], ptr {}, i64 0, i64 2",len,ir.frame));ir.line(format!("store ptr null, ptr {}",text));ir.line(format!("store i64 0, ptr {}",len));ir.line(format!("store volatile ptr {}, ptr @hbc_trace_top",ir.frame));}
 // Main is entered once; preserve its layout. In other functions, keep
 // the entry mark and omit the duplicate for statement zero only. The
 // intervening parameter setup contains only i64 allocas and stores;
 // nested blocks retain their own marks and every frame remains linked.
 ir.link_proc();
 ir.trace_at(f.stmts.first().map(stmt_line).unwrap_or(0));
 for n in params{let p=ir.tmp();ir.line(format!("{} = alloca i64",p));ir.vars.insert(n.clone(),p);}for(i,p)in params.iter().enumerate(){if matches!(sigs.iter().find(|s|s.name==f.name).unwrap().params[i],Ty::Bool){ir.bools.insert(p.clone());}let ptr=ir.ptr(p)?;ir.line(format!("store i64 %arg{}, ptr {}",i,ptr));}if !if elided {false} else {ir.stmts_with_entry_mark(&f.stmts,traced && f.name!="main")?}{ir.free_owned();ir.unlink();ir.line(if ir.void_return{"ret void".into()}else{"ret i64 0".into()});}let idx=begin+ir.out[begin..].find("entry:\n").unwrap()+7;ir.out.insert_str(idx,&ir.allocas.concat());ir.out.push_str("}\n");}
 // The experimental AOT linker includes the trace global in this executable; no DSO runtime.
 let copy_decl=if ir.out.contains("call ptr @rt_strcpy(") {"declare ptr @rt_strcpy(ptr, i64)\n"} else {""};
 let curdir_decl=if ir.out.contains("@hbc_curdir_linux()") {"declare {ptr, i64} @hbc_curdir_linux()\n"} else {""};
 let os_decl=if ir.out.contains("@hbc_os_uname_linux()") {"declare {ptr, i64} @hbc_os_uname_linux()\n"} else {""};
 let decimal_decl=if ir.out.contains("call void @rt_print_decimal(") {"declare void @rt_print_decimal(double, i64)\n"} else {""};
 let err_decl=[("estr","ptr, i64"),("esep",""),("eint","i64"),("ecomputed","i64")].iter()
  .filter(|(name,_)|ir.out.contains(&format!("call void @rt_{}(",name)))
  .map(|(name,args)|format!("declare void @rt_{}({})\n",name,args)).collect::<String>();
 let proc_ir=if proc_stack {include_str!("llvm_scalar_proc.ll")}else{""};
 Ok(format!("{proc_ir}{}\n{}\n{copy_decl}{decimal_decl}{curdir_decl}{os_decl}{err_decl}@hbc_trace_top = external dso_local global ptr\ndeclare void @rt_inc_error() noreturn\ndeclare void @rt_bound_error() noreturn\ndeclare void @rt_console_begin()\ndeclare void @rt_console_end()\ndeclare void @rt_nl()\ndeclare void @rt_sep()\ndeclare void @rt_str(ptr, i64)\ndeclare void @rt_pstrt(ptr, i64)\ndeclare void @rt_pflush()\ndeclare void @rt_pdrop()\ndeclare void @rt_psep()\ndeclare void @rt_int(i64)\ndeclare void @rt_computed(i64)\ndeclare ptr @rt_strcat(ptr, i64, ptr, i64)\ndeclare void @rt_freestr(ptr)\ndeclare {{i64,i1}} @llvm.sadd.with.overflow.i64(i64,i64)\n",ir.globals.join("\n"),ir.out))
}
