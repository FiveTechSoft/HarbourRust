// prepare_variadic_headers_dispatch,
// extracted from hbc.rs in round 290
// (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-289: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// prepare_variadic_headers, one level
// shallower here). No exempt lines: no
// blank lines, no column-0 lines, no line
// ending with a backslash (so no backslash
// continuation can be touched), no odd-quote
// lines and no raw or multiline string
// literals. The inverse check in move290.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 289:
// prepare_variadic_headers and
// mark_dynplus_rec are both 50 lines
// (one-line signature, 48-line body,
// closing brace); real_main 393,
// check_stmts 935 and emit_asm_inner 3,357
// remain pending. Chosen over
// mark_dynplus_rec: one production call
// site and one thread-local here, against
// a recursive walk with speculative
// type_expr calls and two thread-locals
// there; both are whole-body separable,
// so the quieter audit goes first.
// One production call site, in
// real_main_prepare via super::, passing
// the ordinary-Linux gate computed there;
// the wrapper keeps the name and signature
// exact, so the caller is unchanged. No
// unit test calls it directly, and the
// body does not recurse (the nested
// snapshots helper rides along verbatim).
// The span is the variadic-header
// preparation pass: it clones the
// parser-recorded header arities, rejects
// the increment's unsupported shapes
// (non-ordinary-Linux, classes, methods,
// externs, function references, codeblocks,
// thread starts, eval), lowers a leading
// LOCAL hb_AParams() snapshot in each
// variadic function to an AAdd loop over
// PCount/hb_PValue unless the program
// defines its own hb_AParams (and rejects
// that lowering over user PCount/hb_PValue
// overrides), then pads each variadic
// function's parameter list with hidden
// ellipsis slots up to the widest direct
// call, capped at 64. The non-Linux and
// macro gates arrive as the caller's
// ordinary_linux flag, so the probes cover
// the Linux-reachable rejections (classes,
// blocks, threads, arity, snapshot
// overrides) and this note records the
// rest.
// Alternatives studied and left:
// mark_dynplus_rec (50) is next;
// real_main still needs a non-self-
// referential span; check_stmts still
// needs the enum-observe design;
// emit_asm_inner is the large remaining
// span.
// DESIGN (whole body as one helper): the
// arity scan, the snapshot lowering and
// the slot padding are one pass sharing
// the cloned arities map; splitting them
// would publish that map for no gain. The
// whole-body input is already exactly the
// caller's: the program in, rewritten in
// place, a Result out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing
// the same program and flag. The five
// returns are the function's own early
// exits (empty arities, the four named
// rejections) and move with the whole
// body, so each still leaves the function
// with the same value; there is no break,
// and the one continue is internal to the
// nested snapshots helper's own statement
// loop. The visit closures capture only
// body locals (bad, arities, snapshot), as
// before.
// Thread-local audit: VARIADIC_HEADERS is
// only read here (one .with clone at
// entry); its declaration stays in hbc.rs
// because function_body writes it,
// parse_units_dispatch clears it, and
// static_eval, type_expr_call_sigtail and
// real_main also read it, so the users do
// not all move together (lessons
// 30/285/287/289). It is read via super::
// in the same order, once, exactly as
// before.
// Free names via super::: types Expr,
// Prog and Stmt, fn visit_stmts_ref, and
// thread-local VARIADIC_HEADERS.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{visit_stmts_ref, Expr, Prog, Stmt, VARIADIC_HEADERS};

pub(crate) fn prepare_variadic_headers_dispatch(prog:&mut Prog, ordinary_linux:bool)->Result<(),String> {
let mut arities=VARIADIC_HEADERS.with(|v|v.borrow().clone());
if arities.is_empty(){return Ok(());}
if !ordinary_linux || !prog.classes.is_empty() || !prog.methods.is_empty() || !prog.externs.is_empty() {
    return Err("variadic headers require ordinary Linux without macros, classes or external functions in this increment".into());
}
let mut bad=false;
for f in &prog.funcs {visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e| {
    match e {
        Expr::FuncRef(_) | Expr::BlockLit(..)=>bad=true,
        Expr::Call(id,args)=>{
            if id.starts_with("hb_thread") || id=="eval" {bad=true;}
            if let Some(n)=arities.get_mut(id){*n=(*n).max(args.len());}
        }, _=>{}
    }
});}
if bad {return Err("variadic headers require direct calls without threads, function references or codeblocks in this increment".into());}
let user_aparams=prog.funcs.iter().any(|f|f.name=="hb_aparams");
if !user_aparams && prog.funcs.iter().any(|f|matches!(f.name.as_str(),"pcount"|"hb_pvalue")) {
    let mut snapshot=false;
    for f in &prog.funcs {if arities.contains_key(&f.name) {visit_stmts_ref(&f.stmts,&mut |st| {if matches!(st,Stmt::Local(_,_,Expr::Call(id,args))if id=="hb_aparams"&&args.is_empty()){snapshot=true;}},&mut |_|{});}}
    if snapshot {return Err("hb_AParams snapshot lowering cannot use overridden PCount or hb_PValue in this increment".into());}
}
fn snapshots(ss:&mut Vec<Stmt>,next:&mut usize) {
    let mut out=Vec::new();
    let mut declarations=true;
    for st in std::mem::take(ss) {
        if !matches!(st,Stmt::Local(..)|Stmt::Static(..)) {declarations=false;}
        if let Stmt::Local(n,id,Expr::Call(name,args))=&st {
            if declarations && name=="hb_aparams" && args.is_empty() {
                let(n,id)=(*n,id.clone());let counter=format!("$aparams{}",next);*next+=1;
                out.push(Stmt::Local(n,id.clone(),Expr::DArrNew));
                out.push(Stmt::Local(n,counter.clone(),Expr::Int("0".into())));
                out.push(Stmt::For(n,counter.clone(),Expr::Int("1".into()),Expr::Call("pcount".into(),vec![]),Expr::Int("1".into()),vec![Stmt::AAdd(n,id,Expr::Call("hb_pvalue".into(),vec![Expr::Var(counter)]))]));
                continue;
            }
        }
        out.push(st);
    }
    *ss=out;
}
for f in &mut prog.funcs {
    if !user_aparams && arities.contains_key(&f.name) {snapshots(&mut f.stmts,&mut 0);}
    if let Some(max)=arities.get(&f.name) {
        if *max>64 {return Err("variadic direct-call limit is 64 scalar arguments in this increment".into());}
        for i in f.params.len()..*max {f.params.push(format!("$ellipsis{}",i));}
    }
}
Ok(())
}
