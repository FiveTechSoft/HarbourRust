// Experimental Windows COM extension: lower known COM receivers to the
// internal tagged stack ABI. No external bridge or linker.
use super::*;
use std::collections::HashSet;

const API: &[(&str,&str)] = &[
    ("createobject","hbccom_create"), ("comget","hbccom_get"),
    ("comcall","hbccom_invoke"), ("comset","hbccom_put"),
    ("comrelease","hbccom_release"), ("comerror","hbccom_error"),
    ("comreleaseall","hbccom_clear"),
];
const INTERNAL: &[&str] = &["hbccom_create","hbccom_invoke","hbccom_put",
    "hbccom_release","hbccom_error","hbccom_clear","hbccom_get"];
thread_local! { static COM_ACTIVE: std::cell::Cell<bool> = std::cell::Cell::new(false); }
pub(crate) fn active(_externs: &[String]) -> bool { COM_ACTIVE.with(|v| v.get()) }
fn api_name(name: &str, declared: &HashSet<String>) -> Option<&'static str> {
    if declared.contains(name) { return None; }
    API.iter().find(|(n,_)| *n == name).map(|(_,v)| *v)
}
fn receiver(e: &Expr, known: &HashSet<String>, declared: &HashSet<String>) -> bool {
    match e {
        Expr::Var(n) => known.contains(n),
        Expr::Call(n,_) => matches!(api_name(n,declared),Some("hbccom_create"|"hbccom_invoke"|"hbccom_get"))
            || matches!(n.as_str(),"hbccom_create"|"hbccom_invoke"|"hbccom_get"),
        Expr::Send(r,_,_) => receiver(r,known,declared),
        _ => false,
    }
}
fn transform_stmts(ss: &mut [Stmt], known: &HashSet<String>, declared: &HashSet<String>) {
    // Traverse expressions once, post-order. A chain stays marked by its
    // internal call name, and each receiver is evaluated once.
    visit_stmts_mut(ss,&mut |e,_| {
        match e {
            Expr::Call(n,_) => {
                if let Some(internal)=api_name(n,declared) { *n=internal.into(); }
            }
            Expr::Send(r,n,args) if receiver(r,known,declared) => {
                let mut a=vec![*r.clone(),Expr::Str(n.clone())];
                a.append(args);
                *e=Expr::Call("hbccom_invoke".into(),a);
            }
            _=>{}
        }
    });
    fn statements(ss: &mut [Stmt], known:&HashSet<String>, declared:&HashSet<String>) {
        for s in ss {
            match s {
                Stmt::SendSet(n,r,m,v) if receiver(r,known,declared) => {
                    *s=Stmt::CallStmt(*n,Expr::Call("hbccom_put".into(),
                        vec![r.clone(),Expr::Str(m.clone()),v.clone()]));
                }
                Stmt::SendStmt(n,e) if matches!(&*e,Expr::Call(id,_) if id.as_str()=="hbccom_invoke") => {
                    *s=Stmt::CallStmt(*n,e.clone());
                }
                Stmt::If(_,_,a,b)=>{statements(a,known,declared);statements(b,known,declared);}
                Stmt::While(_,_,b)|Stmt::For(_,_,_,_,_,b)|Stmt::ForEach(_,_,_,b,_)
                    |Stmt::ForEachMulti(_,_,_,b,_)=>statements(b,known,declared),
                Stmt::Switch(_,_,arms,other)=>{
                    for (_,_,b) in arms {statements(b,known,declared);}
                    if let Some((_,b))=other {statements(b,known,declared);}
                }
                Stmt::Try(_,b,c,fin)=>{
                    statements(b,known,declared);
                    if let Some((_,b))=c {statements(b,known,declared);}
                    if let Some(b)=fin {statements(b,known,declared);}
                }
                _=>{}
            }
        }
    }
    statements(ss,known,declared);
}
pub(crate) fn lower(p:&mut Prog, windows:bool, unsupported:bool)->Result<(),String>{
    let declared:HashSet<String>=p.funcs.iter().map(|f|f.name.clone())
        .chain(p.classes.iter().map(|c|c.name.clone()))
        .chain(p.externs.iter().map(|(_,n)|n.clone())).collect();
    let mut used=false;
    let mut reserved=declared.iter().any(|n| INTERNAL.contains(&n.as_str()));
    for f in p.funcs.iter().chain(p.methods.iter().map(|m| &m.f)) {
        visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e| {
            if let Expr::Call(n,_) = e {
                used |= api_name(n,&declared).is_some();
                reserved |= INTERNAL.contains(&n.as_str());
            }
        });
    }
    COM_ACTIVE.with(|v|v.set(false));
    if !used {return Ok(());}
    if reserved {return Err("reserved internal COM symbol".into());}
    if !windows || unsupported {return Err("COM requires ordinary Windows x64 executable output, not LLVM, --harbour-rdd or assembly output".into());}
    if !p.externs.is_empty(){return Err("COM increment cannot mix explicit EXTERNAL extensions".into());}
    for f in p.funcs.iter_mut().chain(p.methods.iter_mut().map(|m| &mut m.f)) {
        // Scope-local, conservative origin propagation. Ordinary Harbour
        // class receivers keep their existing dispatch. A COM value returned
        // by a user function requires explicit COMGET/COMCALL in this slice.
        let mut known=HashSet::new();
        loop {
            let before=known.len();
            visit_stmts_ref(&f.stmts,&mut |s| {
                if let Stmt::Local(_,n,e)|Stmt::Assign(_,n,e)=s {
                    if receiver(e,&known,&declared){known.insert(n.clone());}
                }
            },&mut |_|{});
            if known.len()==before {break;}
        }
        let mut mixed=false;
        visit_stmts_ref(&f.stmts,&mut |s| {
            if let Stmt::Local(_,n,e)|Stmt::Assign(_,n,e)=s {
                if known.contains(n) && !matches!(e,Expr::Nil) && !receiver(e,&known,&declared){mixed=true;}
            }
        },&mut |_|{});
        if mixed {return Err("COM receiver local has mixed non-COM assignments; use a separate local".into());}
        transform_stmts(&mut f.stmts,&known,&declared);
    }
    COM_ACTIVE.with(|v|v.set(true));
    Ok(())
}

// Reuse only the compiler's tagged argument marshaler, never the external
// Extend thunk or linker. The native runtime implements the same stack ABI.
pub(crate) fn register_native_names(names: &mut HashSet<String>) {
    if active(&[]) { names.extend(INTERNAL.iter().map(|n| (*n).to_owned())); }
}
pub(crate) fn is_native(id: &str) -> bool { active(&[]) && INTERNAL.contains(&id) }
pub(crate) fn runtime() -> &'static str { include_str!("hrcom_win.s") }

#[cfg(test)]
mod tests {
    use super::*;
    fn fun(stmts:Vec<Stmt>)->Func{
        Func{init:false,name:"main".into(),params:vec![],ret:None,stmts,dyn_names:Default::default()}
    }
    fn program(stmts:Vec<Stmt>)->Prog{
        Prog{funcs:vec![fun(stmts)],classes:vec![],methods:vec![],externs:vec![]}
    }
    fn create()->Expr{Expr::Call("createobject".into(),vec![Expr::Str("ADODB.Connection".into())])}
    #[test]
    fn com_lowering_and_aliases(){
        let mut p=program(vec![
            Stmt::Local(1,"o".into(),create()),
            Stmt::Local(2,"alias".into(),Expr::Var("o".into())),
            Stmt::Print(3,vec![Expr::Send(Box::new(Expr::Var("alias".into())),"version".into(),vec![])],false),
            Stmt::SendSet(4,Expr::Var("o".into()),"connectiontimeout".into(),Expr::Int("5".into())),
            Stmt::SendStmt(5,Expr::Send(Box::new(Expr::Var("o".into())),"close".into(),vec![])),
        ]);
        lower(&mut p,true,false).unwrap();
        assert!(active(&[]));
        assert!(p.externs.is_empty());
        let mut names = HashSet::new();
        register_native_names(&mut names);
        assert!(names.contains("hbccom_create"));
        assert!(matches!(&p.funcs[0].stmts[0],Stmt::Local(_,_,Expr::Call(n,_)) if n=="hbccom_create"));
        assert!(matches!(&p.funcs[0].stmts[2],Stmt::Print(_,v,_) if matches!(&v[0],Expr::Call(n,_) if n=="hbccom_invoke")));
        assert!(matches!(&p.funcs[0].stmts[3],Stmt::CallStmt(_,Expr::Call(n,_)) if n=="hbccom_put"));
        assert!(matches!(&p.funcs[0].stmts[4],Stmt::CallStmt(_,Expr::Call(n,_)) if n=="hbccom_invoke"));
    }
    #[test]
    fn native_runtime_assembles_with_internal_pe_writer() {
        let asm = format!(".text\n.globl _start\n_start:\ncall hbc_fn_hbccom_create\ncall hbc_fn_hbccom_get\ncall hbc_fn_hbccom_invoke\ncall hbc_fn_hbccom_put\ncall hbc_fn_hbccom_release\ncall hbc_fn_hbccom_error\ncall hbc_fn_hbccom_clear\ncall hbc_com_shutdown\ncall ExitProcess\nhbc_stralloc:\nret\nhbc_strcpy:\nret\nhbc_freestr:\nret\nhbc_float_new:\nret\n{}", runtime());
        let pe = super::super::hasm::assemble_pe(&asm).expect("native COM assembly");
        assert_eq!(&pe[..2], b"MZ");
        for name in [b"LoadLibraryA".as_slice(), b"GetProcAddress".as_slice(), b"WideCharToMultiByte".as_slice()] {
            assert!(pe.windows(name.len()).any(|w| w == name));
        }
        let pruned = super::super::prune::prune(&asm);
        assert!(super::super::hasm::assemble_pe(&pruned).is_ok());
    }
    #[test]
    fn com_lowering_leaves_ordinary_code(){
        let mut p=program(vec![Stmt::Print(1,vec![Expr::Int("42".into())],false)]);
        lower(&mut p,false,false).unwrap();
        assert!(!active(&[]));
        assert!(p.externs.is_empty());
    }
    #[test]
    fn com_rejects_nonwindows_and_mixed_local(){
        let mut p=program(vec![Stmt::Local(1,"o".into(),create())]);
        assert!(lower(&mut p,false,false).is_err());
        p.funcs[0].stmts.push(Stmt::Assign(2,"o".into(),Expr::Int("42".into())));
        assert!(lower(&mut p,true,false).is_err());
    }
}
