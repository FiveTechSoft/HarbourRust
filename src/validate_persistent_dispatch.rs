// validate_persistent_dispatch,
// extracted from hbc.rs in round
// 311 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-310: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// validate_persistent, one level
// shallower here). The inverse
// check in move311.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No
// blank, exempt, backslash-ending
// or raw-string lines in the body.
// Re-measured on the tree after
// round 310 (str_dyn_fail_helper
// split, uncommitted on f1f1a1be
// with rounds 307-310; remote
// main 906d01f7): below the
// pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main (447-line span to its
// column-0 close), this fn is the
// largest whole body at 36 lines,
// no tie, then cg_sarr_index 35.
// It was deferred in round 310
// for blast radius (the
// persistent-root escape
// validator run over every
// function, two nested recursive
// fns, eleven free names); taken
// now that it stands alone, after
// the audit below showed it
// separates cleanly whole-body.
// What it does: collects the
// persistent roots of one
// function -- NIL-initialized
// STATICs that are not module
// Obj/RefDyn statics, plus the
// root parameters discovered for
// it -- then walks every
// statement (nested ex/walk)
// rejecting any use that would
// let a whole root escape, alias
// or be borrowed: scalar/index
// uses, printing the whole root,
// root-to-root assignment,
// ArrSet on a root, and byref at
// a root position (or
// hb_threadonce) stay allowed;
// anything else that mentions a
// root is the named persistent
// error, with the statement line.
// AUDIT: the two nested fns ex
// and walk are fn items (they
// cannot capture; roots arrives
// as a parameter), mutually
// recursive only through each
// other and themselves, and move
// whole. Seven closures, all
// capturing only body locals
// (f, roots, id). Two returns,
// both inside moved code (the
// closure in ex's Call arm and
// walk's Err return), so they
// keep their targets; no
// break/continue. No thread-
// local or static is touched
// directly: the shared state
// (module_static kind, root
// params/positions) is reached
// through the same helper calls,
// in the same order and number,
// whose declarations stay in
// hbc.rs. One call site
// (real_main_prepare, once per
// function) and its import are
// untouched via the 3-line
// wrapper with the signature
// intact.
// DESIGN (whole body as one
// helper): roots, ex and walk
// share the root set and each
// other; splitting them would
// publish that set and the two
// walkers for no gain. The
// whole-body input is already
// exactly the caller's: the
// function in, the verdict out.
// EQUIVALENCE: the same roots
// are collected in the same
// order, the same ex/walk
// recursion visits the same
// statements and expressions,
// the same helper calls read the
// same shared state, and the
// same first failure returns the
// same error text; nothing is
// evaluated in the caller beyond
// passing the same reference.
// Free names via super::: the
// types Func, Stmt, Expr and Ty;
// the module module_static; and
// the fns root_param,
// root_position, is_builtin,
// expr_mentions, stmt_mentions
// and stmt_line (their
// declarations / re-exports stay
// in hbc.rs).

use super::{
    expr_mentions, is_builtin, module_static, root_param, root_position,
    stmt_line, stmt_mentions, Expr, Func, Stmt, Ty,
};

pub(crate) fn validate_persistent_dispatch(f:&Func)->Result<(),String> {
use std::collections::HashSet;
let mut roots:HashSet<String>=f.stmts.iter().filter_map(|s|if let Stmt::Static(_,id,Expr::Nil)=s {if matches!(module_static::kind(&f.name,id),Some(Ty::Obj(_)|Ty::RefDyn)){None}else{Some(id.clone())}}else{None}).collect();
for p in &f.params {if root_param(&f.name,p){roots.insert(p.clone());}}
fn ex(e:&Expr,roots:&HashSet<String>,whole:bool)->bool {match e {
    Expr::Var(v)=>!roots.contains(v)||whole,
    Expr::ByRef(v)|Expr::Inc(v,..)=>!roots.contains(v),
    Expr::Set(v,r)=>!roots.contains(v)&&ex(r,roots,false),
    Expr::Index(_,i)=>ex(i,roots,false),
    Expr::Call(id,args)=>args.iter().enumerate().all(|(i,e)|{
        if let Expr::ByRef(v)=e {if roots.contains(v)&&(root_position(id,i)||(is_builtin(id,"hb_threadonce")&&i==0)){return true;}}
        ex(e,roots,is_builtin(id,"valtype")||is_builtin(id,"len")||is_builtin(id,"hb_isarray"))
    }),
    Expr::Seq(es)|Expr::ArrLit(es)=>es.iter().all(|e|ex(e,roots,false)),
    // Hash literal keys/values follow the ArrLit rule: scalar-producing parts (root[i], len(root), call results) may be stored; a whole root cell, or an expression that merely mentions one, may not be (the literal copies tag/payload without retaining an array payload).
    Expr::HashLit(ps)=>ps.iter().all(|(k,v)|ex(k,roots,false)&&ex(v,roots,false)),
    Expr::Bin(_,a,b)|Expr::Cmp(_,a,b)|Expr::LAnd(a,b)|Expr::LOr(a,b)=>ex(a,roots,false)&&ex(b,roots,false),
    Expr::LNot(a)=>ex(a,roots,false),
    _=>roots.iter().all(|r|!expr_mentions(e,r)),
}}
fn walk(ss:&[Stmt],roots:&HashSet<String>)->Result<(),String> {
    for st in ss {let ok=match st {
        Stmt::Assign(_,dst,Expr::Var(src)) if roots.contains(dst) && roots.contains(src)=>true,
        Stmt::Static(_,_,e)|Stmt::Local(_,_,e)|Stmt::Assign(_,_,e)|Stmt::Ret(_,Some(e))|Stmt::CallStmt(_,e)=>ex(e,roots,false),
        Stmt::Print(_,es,_)=>es.iter().all(|e|ex(e,roots,true)),
        Stmt::ArrSet(_,id,i,e) if roots.contains(id)=>ex(e,roots,false)&&ex(i,roots,false),
        Stmt::If(_,c,a,b)=>{walk(a,roots)?;walk(b,roots)?;ex(c,roots,false)},
        Stmt::While(_,c,b)=>{walk(b,roots)?;ex(c,roots,false)},
        Stmt::For(_,_,a,b,c,body)=>{walk(body,roots)?;ex(a,roots,false)&&ex(b,roots,false)&&ex(c,roots,false)},
        Stmt::Switch(_,c,arms,other)=>{for(_,_,b)in arms{walk(b,roots)?;}if let Some((_,b))=other{walk(b,roots)?;}ex(c,roots,false)},
        _=>roots.iter().all(|r|!stmt_mentions(st,r)),
    };if !ok {return Err(format!("line {}: persistent tagged STATIC cannot escape, alias, borrow, or use an effectful index in this increment",stmt_line(st)));}}
    Ok(())
}
walk(&f.stmts,&roots)
}
