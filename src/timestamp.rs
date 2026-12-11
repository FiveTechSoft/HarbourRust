// Own MIT. Bounded scalar timestamp integration; tag16 remains shared arrays.
use super::*;

pub(super) fn family(id:&str)->bool { ["hb_datetime","hb_stot","hb_ttos","hb_ttod","hb_dtot","hb_isdatetime","hb_istimestamp","hb_ttoc","hb_dtoc"].iter().any(|b|is_builtin(id,b)) }
pub(super) fn result(id:&str)->Option<Ty>{
 if is_builtin(id,"hb_datetime")||is_builtin(id,"hb_stot")||is_builtin(id,"hb_dtot"){Some(Ty::Dyn)}
 else if is_builtin(id,"hb_ttos")||is_builtin(id,"hb_ttoc")||is_builtin(id,"hb_dtoc"){Some(Ty::StrOwn)}
 else if is_builtin(id,"hb_ttod"){Some(Ty::Date)}
 else if is_builtin(id,"hb_isdatetime")||is_builtin(id,"hb_istimestamp"){Some(Ty::Bool)}else{None}
}
pub(super) fn check(id:&str,args:&[Expr],env:&mut [Local],sigs:&mut Vec<Sig>,n:usize)->Result<Ty,String>{
 if is_builtin(id,"hb_datetime") {
  if !DECIMAL_LOCAL_PROFILE.with(|v|v.get())||MACRO_CONTEXT.with(|v|v.get()){return Err(format!("line {}: hb_DateTime requires ordinary Linux without threads or macros",n));}
  if args.len()>7||!args.iter().all(|a|matches!(a,Expr::Nil)||matches!(a,Expr::Int(v)if v.parse::<i32>().is_ok())){return Err(format!("line {}: hb_DateTime admits zero arguments or1..7 literal i32/NIL components",n));}
  return Ok(Ty::Dyn);
 }
 if format_builtin(id){return check_format(id,args,env,sigs,n);}
 if args.len()!=1{return Err(format!("line {}: {} takes exactly one argument in timestamp phase 1",n,id));}
 if !DECIMAL_LOCAL_PROFILE.with(|v|v.get())||MACRO_CONTEXT.with(|v|v.get()){return Err(format!("line {}: timestamp phase 1 requires ordinary Linux without threads or macros",n));}
 let t=type_expr(&args[0],env,sigs,n)?;
 if (is_builtin(id,"hb_isdatetime")||is_builtin(id,"hb_istimestamp")) && !matches!(t,Ty::Dyn|Ty::Date|Ty::I64|Ty::Bool|Ty::Str|Ty::StrOwn|Ty::F64|Ty::NumLocal){return Err(format!("line {}: timestamp predicates accept scalar values in phase 1",n));}
 if is_builtin(id,"hb_stot") {if !matches!(t,Ty::Str|Ty::StrOwn){return Err(format!("line {}: hb_SToT expects a string",n));}}
 else if !is_builtin(id,"hb_isdatetime")&&!is_builtin(id,"hb_istimestamp")&&!matches!(t,Ty::Date|Ty::Dyn){return Err(format!("line {}: {} expects a date or timestamp",n,id));}
 Ok(result(id).unwrap())
}
pub(super) fn emit(id:&str,args:&[Expr],env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target){
 if is_builtin(id,"hb_datetime") {
  if args.is_empty(){out.push_str("    call hbc_ts_now\n");}
  else {
   out.push_str("    sub $64,%rsp\n");
   for i in 0..7 {let v=match args.get(i){Some(Expr::Int(v))=>v.as_str(),_=>"0"};out.push_str(&format!("    movq ${v},{}(%rsp)\n",i*8));}
   out.push_str("    mov %rsp,%rdi\n    call hbc_ts_construct\n    add $64,%rsp\n");
  }
  out.push_str("    mov %rax,%rdx\n    mov $17,%eax\n");return;
 }
 if format_builtin(id){emit_format(id,args,env,sigs,strs,out,target);return;}
 let e=&args[0];let t=expr_ty::expr_ty(e,env,sigs);cg_value::cg_value(e,env,sigs,strs,out,target);
 if is_builtin(id,"hb_isdatetime")||is_builtin(id,"hb_istimestamp"){
  let release=t==Ty::Dyn&&dyn_expr_owned::dyn_expr_owned(e);
  let release_str=t==Ty::StrOwn&&!matches!(e,Expr::Var(_));
  if release_str{out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");}
  if release{out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");}
  if t==Ty::Dyn {out.push_str(if is_builtin(id,"hb_isdatetime"){"    cmp $11, %rax\n    sete %cl\n    cmp $17, %rax\n    sete %al\n    or %cl, %al\n    movzbq %al, %rax\n"}else{"    cmp $17, %rax\n    sete %al\n    movzbq %al, %rax\n"});}
  else{out.push_str(if t==Ty::Date&&is_builtin(id,"hb_isdatetime"){"    mov $1, %eax\n"}else{"    xor %eax, %eax\n"});}
  if release_str{out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    add $16, %rsp\n");}
  if release{out.push_str("    mov %rax, 16(%rsp)\n");cg_concat_drop::cg_concat_drop(out,0);out.push_str("    mov 16(%rsp), %rax\n    add $32, %rsp\n");}
  return;
 }
 if is_builtin(id,"hb_stot") {
  let temp=t==Ty::StrOwn&&!matches!(e,Expr::Var(_));
  out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_ts_parse\n    mov %rax, 8(%rsp)\n");
  if temp{out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
  out.push_str("    mov 8(%rsp), %rdx\n    mov $17, %eax\n    add $16, %rsp\n");return;
 }
 if t==Ty::Date {out.push_str("    mov %rax, %rdi\n    call hbc_ts_from_date\n");}
 else{
  if dyn_expr_owned::dyn_expr_owned(e){
   let k=fresh_lbl();
   out.push_str(&format!("    cmp $11, %rax\n    je .Ltstype{k}\n    cmp $17, %rax\n    je .Ltstype{k}\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"));
   cg_concat_drop::cg_concat_drop(out,0);
   out.push_str(&format!("    add $16, %rsp\n    jmp hbc_type_error\n.Ltstype{k}:\n"));
  }
  let k=fresh_lbl();out.push_str(&format!("    cmp $11, %rax\n    jne .Ltstamp{k}\n    mov %rdx, %rdi\n    call hbc_ts_from_date\n    jmp .Ltsready{k}\n.Ltstamp{k}:\n    cmp $17, %rax\n    jne hbc_type_error\n    mov %rdx, %rax\n.Ltsready{k}:\n"));
 }
 out.push_str("    mov %rax, %rdi\n");
 if is_builtin(id,"hb_ttos"){out.push_str("    call hbc_ts_string\n");}
 else if is_builtin(id,"hb_ttod"){out.push_str("    call hbc_ts_to_date\n");}
 else{out.push_str("    call hbc_ts_midnight\n    mov %rax, %rdx\n    mov $17, %eax\n");}
}

thread_local!{static ACTIVE:std::cell::Cell<bool>=const{std::cell::Cell::new(false)};static NAMES:std::cell::RefCell<std::collections::HashSet<(String,String)>>=std::cell::RefCell::new(std::collections::HashSet::new());}
pub(super) fn known(e:&Expr)->bool{match e{Expr::Call(id,_)=>is_builtin(id,"hb_datetime")||is_builtin(id,"hb_stot")||is_builtin(id,"hb_dtot"),Expr::Var(v)=>NAMES.with(|m|m.borrow().contains(&(CUR_FN.with(|f|f.borrow().clone()),v.clone()))),_=>false}}
pub(super) fn active()->bool{ACTIVE.with(|v|v.get())}
pub(super) fn init(fs:&[Func]){
 let mut fmt=false;let mut arr=false;for f in fs{visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|{if matches!(e,Expr::Call(id,_) if is_builtin(id,"hb_datetime")||is_builtin(id,"hb_stot")||is_builtin(id,"hb_dtot")){fmt=true;}if matches!(e,Expr::DArrNew){arr=true;}});}
 CONTAINERS.with(|v|v.set(fmt&&arr&&CLASSES.with(|c|c.borrow().is_empty())&&DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())));
 ACTIVE.with(|v|v.set(false));
 NAMES.with(|v|v.borrow_mut().clear());
 for f in fs{visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e|{if matches!(e,Expr::Call(id,_) if family(id)){ACTIVE.with(|v|v.set(true));}});}
 for f in fs{let prev=CUR_FN.with(|c|c.replace(f.name.clone()));
 loop {
  let before=NAMES.with(|m|m.borrow().len());
  visit_stmts_ref(&f.stmts,&mut |s|{if let Stmt::Local(_,v,e)|Stmt::Assign(_,v,e)=s {if known(e){NAMES.with(|m|m.borrow_mut().insert((f.name.clone(),v.clone())));}}},&mut |_|{});
  if NAMES.with(|m|m.borrow().len())==before{break;}
 }
 CUR_FN.with(|c|c.replace(prev));}

}
pub(super) const PRINT_HELPER:&str=r#"
.text
hbc_ts_print:
    push %rbp
    mov %rsp, %rbp
    sub $48, %rsp
    mov %esi, -4(%rbp)
    lea -40(%rbp), %rsi
    call hbc_ts_render
    mov %rax, %rdx
    lea -40(%rbp), %rax
    cmpl $2, -4(%rbp)
    je .Ltsprint_err
    cmpl $0, -4(%rbp)
    je .Ltsprint_raw
    call hbc_pstrt
    leave
    ret
.Ltsprint_raw:
    call hbc_print_str
    leave
    ret
.Ltsprint_err:
    call hbc_eprint_str
    leave
    ret
"#;

fn format_builtin(id:&str)->bool{is_builtin(id,"hb_ttoc")||is_builtin(id,"hb_dtoc")}
fn valid_mask(s:&str,time:bool)->bool{
 if s.len()>128||(!time&&s.len()>10)||!s.is_ascii(){return false;}
 let b=s.as_bytes();let mut i=0;let mut seen=std::collections::HashSet::new();
 while i<b.len(){let c=b[i].to_ascii_uppercase();let mut j=i+1;while j<b.len()&&b[j].to_ascii_uppercase()==c{j+=1;}let n=j-i;
 let ok=if time{match c{b'H'|b'M'|b'S'=>n==2,b'F'=>n==3,b'A'..=b'Z'=>false,_=>true}}else{match c{b'Y'=>n==2||n==4,b'M'|b'D'=>n==2,b'A'..=b'Z'=>false,_=>true}};
 if !ok{return false;}if c.is_ascii_alphabetic()&&!seen.insert(c){return false;}i=j;}true
}
fn check_format(id:&str,args:&[Expr],env:&mut [Local],sigs:&mut Vec<Sig>,n:usize)->Result<Ty,String>{
 let max=if is_builtin(id,"hb_dtoc"){2}else{3};
 if args.is_empty()||args.len()>max{return Err(format!("line {}: {} takes 1..{} arguments",n,id,max));}
 if !DECIMAL_LOCAL_PROFILE.with(|v|v.get())||MACRO_CONTEXT.with(|v|v.get()){return Err(format!("line {}: timestamp formats require ordinary Linux",n));}
 let t=type_expr(&args[0],env,sigs,n)?;
 if !matches!(t,Ty::Date|Ty::Dyn){return Err(format!("line {}: {} expects date/timestamp",n,id));}
 for(i,a)in args.iter().enumerate().skip(1){if !matches!(a,Expr::Str(s) if valid_mask(s,i==2)){return Err(format!("line {}: timestamp format subset requires literal ASCII masks <=128 bytes; date YYYY/YY MM DD, time HH MM SS fff, punctuation only",n));}}
 Ok(Ty::StrOwn)
}
fn emit_format(id:&str,args:&[Expr],env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target){
 let e=&args[0];let t=expr_ty::expr_ty(e,env,sigs);cg_value::cg_value(e,env,sigs,strs,out,target);
 if t==Ty::Date{out.push_str("    mov %rax, %rdi\n    call hbc_ts_from_date\n");}
 else{let k=fresh_lbl();out.push_str(&format!("    cmp $11, %rax\n    jne .Ltsfmtstamp{k}\n    mov %rdx, %rdi\n    call hbc_ts_from_date\n    jmp .Ltsfmtready{k}\n.Ltsfmtstamp{k}:\n    cmp $17, %rax\n    je .Ltsfmtvalid{k}\n"));
 if dyn_expr_owned::dyn_expr_owned(e){out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");cg_concat_drop::cg_concat_drop(out,0);out.push_str("    add $16, %rsp\n");}
 out.push_str(&format!("    jmp hbc_type_error\n.Ltsfmtvalid{k}:\n    mov %rdx, %rax\n.Ltsfmtready{k}:\n"));}
 out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n");
 let mut flags=0;
 if let Some(df)=args.get(1){cg_value::cg_value(df,env,sigs,strs,out,target);out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");}else{flags|=1;out.push_str("    movq $0, 8(%rsp)\n    movq $0, 16(%rsp)\n");}
 if let Some(tf)=args.get(2){cg_value::cg_value(tf,env,sigs,strs,out,target);out.push_str("    mov %rax, 24(%rsp)\n    mov %rdx, 32(%rsp)\n");}else{flags|=2;out.push_str("    movq $0, 24(%rsp)\n    movq $0, 32(%rsp)\n");}
 if is_builtin(id,"hb_dtoc"){flags|=4;}
 out.push_str(&format!("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    mov 32(%rsp), %r8\n    mov ${flags}, %r9d\n    call hbc_ts_format\n    add $48, %rsp\n"));
}

// Phase3 array bridge is independently bounded to timestamp programs without classes.
thread_local!{static CONTAINERS:std::cell::Cell<bool>=const{std::cell::Cell::new(false)};}
pub(super) fn containers()->bool{CONTAINERS.with(|v|v.get())}

// Compare only two timestamps. Mixed Date/timestamp has different Harbour
// coercions per operator and is a named runtime limit, not payload ordering.
pub(super) fn comparison_helpers(out:&mut String){
 // TYPES-6: tag 17 (timestamp) in the Dyn comparison helpers. mode 0 (`=`)
 // compares a 17-11 mix by DAY (oracle: TF = CToD(same day) is .T.); mode 1
 // (`==`) is exact: a 17-11 mix is .F. (oracle c10); mode 2 (ordering) also
 // compares the mix by day (oracle: TF < CToD(same day) is .F.). 17-17
 // compares the full payload in every mode. NIL against 17 is .F. for the
 // equality modes (oracle c6); a non-11/non-17 partner is hbc_type_error.
 for (h,mode) in [("hbc_dyn_eq",0),("hbc_dynxeq_dd",1),("hbc_dynxcmp",2)]{
  let k=fresh_lbl();let mut s=format!("{h}:\n    cmp $17, %rax\n    je .Ltscmp{k}\n    cmp $17, %rcx\n    jne .Ltscmpold{k}\n.Ltscmp{k}:\n");
  if mode!=2{s.push_str(&format!("    cmp $1, %rax\n    je .Ltscmpfalse{k}\n    cmp $1, %rcx\n    je .Ltscmpfalse{k}\n"));}
  s.push_str(&format!("    cmp $17, %rax\n    jne .Ltslhs{k}\n    cmp $17, %rcx\n    je .Ltsboth{k}\n"));
  // lhs 17, rhs must be 11: days are rhs=date_days(r8)+2440588, lhs=rdx>>32
  s.push_str(&format!("    cmp $11, %rcx\n    jne hbc_type_error\n    mov %rdx, %r10\n    shr $32, %r10\n    mov %r8, %rdi\n    push %r10\n    push %r11\n    call hbc_date_days\n    pop %r11\n    pop %r10\n    add $2440588, %rax\n    mov %rax, %r11\n    jmp .Ltsday{k}\n"));
  // rhs 17, lhs must be 11: days are lhs=date_days(rdx)+2440588, rhs=r8>>32
  s.push_str(&format!(".Ltslhs{k}:\n    cmp $11, %rax\n    jne hbc_type_error\n    mov %r8, %r11\n    shr $32, %r11\n    mov %rdx, %rdi\n    push %r10\n    push %r11\n    call hbc_date_days\n    pop %r11\n    pop %r10\n    add $2440588, %rax\n    mov %rax, %r10\n    jmp .Ltsday{k}\n"));
  s.push_str(&format!(".Ltsboth{k}:\n    cmp %r8, %rdx\n"));
  if mode==2{s.push_str(&format!("    je .Ltscmpzero{k}\n    jb .Ltscmpless{k}\n    mov $1, %eax\n    ret\n.Ltscmpless{k}:\n    mov $-1, %rax\n    ret\n.Ltscmpzero{k}:\n    xor %eax, %eax\n    ret\n"));}
  else{s.push_str(&format!("    sete %al\n    movzbq %al, %rax\n    ret\n"));}
  if mode==1{s.push_str(&format!(".Ltsday{k}:\n    jmp .Ltscmpfalse{k}\n"));}
  else if mode==0{s.push_str(&format!(".Ltsday{k}:\n    cmp %r11, %r10\n    sete %al\n    movzbq %al, %rax\n    ret\n"));}
  else{s.push_str(&format!(".Ltsday{k}:\n    cmp %r11, %r10\n    je .Ltscmpzero{k}\n    jb .Ltscmpless{k}\n    mov $1, %eax\n    ret\n"));}
  if mode!=2{s.push_str(&format!(".Ltscmpfalse{k}:\n    xor %eax, %eax\n    ret\n"));}
  s.push_str(&format!(".Ltscmpold{k}:\n    cmp $11, %rax\n    jne .Ltsdateok{k}\n    cmp $11, %rcx\n    jne .Ltsdateok{k}\n    xor %eax, %eax\n    xor %ecx, %ecx\n.Ltsdateok{k}:\n"));*out=out.replace(&format!("{h}:\n"),&s);
 }
}

pub(super) fn scalar_empty()->bool{active()&&DECIMAL_LOCAL_PROFILE.with(|v|v.get())&&!MACRO_CONTEXT.with(|v|v.get())}

pub(super) fn flat_mixed()->bool{scalar_empty()&&CLASSES.with(|c|!c.borrow().is_empty())&&!method_results::active()}

pub(super) fn object_lifetimes()->bool{scalar_empty()&&CLASSES.with(|c|!c.borrow().is_empty())}

// A flat cell can cross an ordinary Dyn boundary by value: existing
// codegen clones string/float payloads, while timestamp/Date are scalars.
// This proof adds no borrowed-variable storage or byref escape. Do not let
// a sibling argument change the collection while its element is borrowed.
pub(super) fn foreach_calls(body:&[Stmt],name:&str,collection:Option<&str>,sigs:&[Sig])->bool{
 fn ex(e:&Expr,name:&str,collection:Option<&str>,sigs:&[Sig])->bool{
  if collection.map_or(false,|n|expr_mentions(e,n)){return false;}
  let mut e=e.clone();
  let mut captures=false;
  visit_expr_mut(&mut e,0,&mut |e,_|{if matches!(e,Expr::BlockLit(..))&&expr_mentions(e,name){captures=true;}});
  if captures{return false;}
  visit_expr_mut(&mut e,0,&mut |e,_|{
   if let Expr::Call(id,args)=e{if USER_FUNC_NAMES.with(|v|v.borrow().contains(id)){
    if let Some(s)=sigs.iter().find(|s|s.name==*id){
     for(i,a)in args.iter_mut().enumerate(){
      if s.params.get(i)==Some(&Ty::Dyn)&&!byref_param(id,i)&&matches!(a,Expr::Var(n) if n==name){*a=Expr::Nil;}
     }
    }
   }}
  });
  !expr_mentions(&e,name)
 }
 body.iter().all(|s|match s{
  Stmt::Assign(_,n,e) if n!=name&&collection!=Some(n.as_str())=>ex(e,name,collection,sigs),
  Stmt::Print(_,ee,_)=>ee.iter().all(|e|ex(e,name,collection,sigs)),
  Stmt::If(_,c,a,b)=>ex(c,name,collection,sigs)&&foreach_calls(a,name,collection,sigs)&&foreach_calls(b,name,collection,sigs),
  _=>false,
 })
}

pub(super) const NOW_HELPER:&str=r#"
.text
hbc_ts_now:
    push %rbp
    mov %rsp,%rbp
    sub $32,%rsp
    xor %edi,%edi
    lea -16(%rbp),%rsi
    mov $228,%eax
    syscall
    test %rax,%rax
    jnz .Ltsnow_fail
    mov -16(%rbp),%rdi
    call hbc_tz_off
    add -16(%rbp),%rax
    cqto
    mov $86400,%ecx
    idiv %rcx
    test %rdx,%rdx
    jns .Ltsnow_positive
    dec %rax
    add $86400,%rdx
.Ltsnow_positive:
    mov %rax,-24(%rbp)
    imul $1000,%rdx,%rdx
    mov %rdx,-32(%rbp)
    mov -8(%rbp),%rax
    xor %edx,%edx
    mov $1000000,%ecx
    div %rcx
    add %rax,-32(%rbp)
    mov -24(%rbp),%rdi
    call hbc_date_from_days
    mov %rax,%rdi
    call hbc_ts_from_date
    or -32(%rbp),%rax
    leave
    ret
.Ltsnow_fail:
    xor %eax,%eax
    leave
    ret
"#;
