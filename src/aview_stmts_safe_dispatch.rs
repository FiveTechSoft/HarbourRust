// aview_stmts_safe_dispatch, extracted
// from hbc.rs in round 377
// (2026-12-19). Split of src/hbc.rs, same
// method as rounds 14-376: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// aview_stmts_safe, one level shallower
// here). The inverse check in
// move377.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank or exempt lines in the body;
// its two comment lines move with it, and
// the read-only-view comment above the
// signature stays in hbc.rs with the
// wrapper.
//
// FIRST round of batch 377-386,
// accumulated uncommitted on c3b9df8e
// (batch 367-376; push confirmed in
// remote main as 6a4e48f over f5b9cdf,
// by ls-remote at the start of this
// round). Rounds accumulate locally in
// this batch; push preparation comes at
// batch close, after round 386:
// transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs
// 9,398 lines; census377.log in
// ~/workspace/hr-gate377/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27
// and three bodies tie at 15:
// cg_sarr_root, cg_aview_whole and
// aview_stmts_safe. aview_stmts_safe
// goes next as the smallest blast
// radius of the tie: a pure whitelist
// over one statement list, no
// thread-local or static, no asm
// emission and no callee beyond
// aview_expr_safe and itself, where
// cg_sarr_root emits asm and reads
// CUR_FN through module_static,
// cg_aview_whole emits asm with an
// unreachable! arm, and compute_int_only
// writes four thread-locals the checker
// reads program-wide (FD1_OPEN,
// FD1_PENDING, FD2_DEPS, INT_ONLY_DATA)
// and dereferences raw store pointers
// under unsafe. Its one call site,
// aview_candidates_dispatch, keeps
// importing the hbc.rs wrapper through
// super:: with name and signature
// exact, so no caller changes; hbc.rs
// itself has no direct call site beyond
// the recursion, which resolves through
// the wrapper via super::.
//
// What it does: decide whether every
// statement in a candidate read-only
// array-view parameter's body is safe
// for the view contract. Local, Static
// and Assign to another name, Print in
// cell context, a value Return and a
// CallStmt are safe when their
// expressions are aview_expr_safe;
// a bare Return, Exit and Loop are
// safe outright; If, While and For
// recurse into their conditions,
// bounds, step and bodies (the For
// variable must not be the parameter);
// every other statement kind rejects
// conservatively. Measured bounds,
// kept as they are: with cell evidence
// a safe body pins the view and runs
// (local/static/assign to another
// name, cell classification prints,
// value and bare returns, exit/loop,
// forwarding whole or by cell to a
// safe leaf, if/while/for and their
// nesting), while evidence plus an
// intent-unsafe body is the named
// array-view rejection (assigning or
// shadowing the parameter, using it as
// the For variable, ForEach and
// multi-ForEach, Switch, Try, element
// set, AAdd/ASize/AIns/ADel/AFill, an
// unrelated memvar or hash statement,
// an unsafe branch or loop body at any
// depth, returning or printing the
// whole parameter, storing its cell or
// whole value, and forwarding to a
// mutating or escaping leaf); a direct
// print of a view cell and a
// whole-parameter ValType read are
// named rejections of their own.
//
// AUDIT: the return type is bool, and
// the all() over the statement list is
// the whole body: no return, break or
// continue. The one closure, the match
// over each statement, moves whole
// with its captures. The recursive
// calls in the If, While and For arms
// keep the name aview_stmts_safe and
// resolve via super:: to the hbc.rs
// wrapper, in the same order and
// number as before, short-circuiting
// identically (all() and && unchanged,
// For checking step, start, end, body
// in that order). No thread-local or
// static is read or written and no
// declaration moves; the free names
// are the Stmt and Sig types and the
// aview_expr_safe and aview_stmts_safe
// wrappers via super::.
//
// DESIGN (whole body as one helper):
// the arms are one whitelist over one
// statement list sharing the parameter,
// the signature table and the strict
// flag; splitting any arm out would
// publish a partial verdict whose
// caller could no longer pin the view.
// The whole-body input is already
// exactly the caller's: the statements,
// parameter, signatures and strict
// flag in, the safety verdict out.
//
// EQUIVALENCE: the same statements
// yield the same verdict in the same
// short-circuit order, the same
// aview bits are cleared by the
// fixed point, and the same view is
// pinned or the same named rejection
// fires, exactly as before.

use super::{aview_expr_safe, aview_stmts_safe, Sig, Stmt};

pub(crate) fn aview_stmts_safe_dispatch(ss: &[Stmt], p: &str, sigs: &[Sig], strict: bool) -> bool {
ss.iter().all(|s| match s {
    Stmt::Local(_,v,e) | Stmt::Static(_,v,e) | Stmt::Assign(_,v,e) => v != p && aview_expr_safe(e,p,sigs,strict,false,false),
    Stmt::Print(_,es,_) => es.iter().all(|e| aview_expr_safe(e,p,sigs,strict,false,true)),
    Stmt::Ret(_,Some(e)) => aview_expr_safe(e,p,sigs,strict,false,false),
    Stmt::Ret(_,None) | Stmt::Exit(_) | Stmt::Loop(_) => true,
    Stmt::CallStmt(_,e) => aview_expr_safe(e,p,sigs,strict,false,false),
    Stmt::If(_,c,a,b) => aview_expr_safe(c,p,sigs,strict,false,false) && aview_stmts_safe(a,p,sigs,strict) && aview_stmts_safe(b,p,sigs,strict),
    Stmt::While(_,c,b) => aview_expr_safe(c,p,sigs,strict,false,false) && aview_stmts_safe(b,p,sigs,strict),
    Stmt::For(_,v,a,b,c,ss) => v != p && aview_expr_safe(c,p,sigs,strict,false,false) && aview_expr_safe(a,p,sigs,strict,false,false) && aview_expr_safe(b,p,sigs,strict,false,false) && aview_stmts_safe(ss,p,sigs,strict),
    // Unhandled operations reject the candidate conservatively. This
    // whitelist does not modify the existing mutable-borrow contract.
    _ => false,
})
}
