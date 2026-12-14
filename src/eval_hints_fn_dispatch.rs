// eval_hints_fn_dispatch,
// extracted from hbc.rs in round
// 314 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-313: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// eval_hints_fn, one level
// shallower here). The inverse
// check in move314.py re-indents
// and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree after
// round 313 (fd2_scan_float_
// assigns split, uncommitted on
// f1f1a1be with rounds 307-313;
// remote main 906d01f7): below
// the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its column-0
// close), the largest whole
// bodies tie at 33:
// mark_stod_argv and
// eval_hints_fn, then
// proc_metadata_needed,
// cg_data_value and
// bare_block_locals tied at 32.
// Chosen: eval_hints_fn, the
// smaller blast radius of the
// tie (precedent 308).
// mark_stod_argv rewrites the
// whole Prog (three early
// returns, closures over the
// funcs/methods, visit_stmts_ref
// and visit_stmts_mut,
// retain_readonly_argv,
// expr_shape and builtin_names)
// and stays for a later round.
// What it does: the per-function
// half of CLOSURE-2, the Eval
// string-parameter hints. A
// first visit_stmts_ref pass
// records block literals bound
// by Local or Assign (name to
// block id, id to arity) and
// Local string/integer literal
// names; a second pass over
// Eval call sites types each
// block parameter from its
// arguments (string literal, or
// a recorded literal local, is
// Str; anything else is I64),
// marking a position in
// conflict when call sites
// disagree. It then publishes
// into the EVAL_HINT thread-
// local: the name map (a name
// already bound to a different
// block id is reported through
// the ambiguous set, which the
// caller eval_hints removes
// after every function) and,
// only when some parameter is
// not I64, the hint vector with
// conflicted and unseen
// positions forced to I64.
// AUDIT: no return, break or
// continue in the moved code.
// Two closures, both passed to
// visit_stmts_ref and capturing
// only body locals by mutable
// reference, in the same order;
// no nested fns, no recursion.
// The one shared-state access
// is the single EVAL_HINT.with
// publish at the end; the
// thread-local declaration, its
// clearing and the ambiguous
// removal stay in hbc.rs in
// eval_hints, reached here via
// super:: in the same order and
// number of times. Free names:
// Func, Stmt, Expr, Ty,
// visit_stmts_ref, is_builtin
// and EVAL_HINT, all via
// super::. The one call site in
// eval_hints keeps calling the
// hbc.rs wrapper with name and
// signature exact.
// DESIGN (whole body as one
// helper): the two passes share
// the vars, arity and lit maps
// and the publish step consumes
// hint and conflict; splitting
// them would publish those maps
// for no gain. The whole-body
// input is already exactly the
// caller's: one function in,
// the ambiguous set out.
// EQUIVALENCE: the same
// bindings and literal names
// are recorded in the same
// visit order, the same Eval
// sites type the same
// positions, the same conflicts
// force I64, and the same
// publish writes EVAL_HINT and
// ambiguous exactly once per
// function, as before.

use super::{is_builtin, visit_stmts_ref, Expr, Func, Stmt, Ty, EVAL_HINT};

pub(crate) fn eval_hints_fn_dispatch(f: &Func, ambiguous: &mut std::collections::HashSet<String>) {
let mut vars: std::collections::HashMap<String, usize> = std::collections::HashMap::new();
let mut arity: std::collections::HashMap<usize, usize> = std::collections::HashMap::new();
let mut lit: std::collections::HashMap<String, Ty> = std::collections::HashMap::new();
visit_stmts_ref(&f.stmts, &mut |st| match st {
    Stmt::Local(_, v, Expr::BlockLit(id, ps, _)) | Stmt::Assign(_, v, Expr::BlockLit(id, ps, _)) => { vars.insert(v.clone(), *id); arity.insert(*id, ps.len()); }
    Stmt::Local(_, v, Expr::Str(_)) => { lit.insert(v.clone(), Ty::Str); }
    Stmt::Local(_, v, Expr::Int(_)) => { lit.insert(v.clone(), Ty::I64); }
    _ => {}
}, &mut |_| {});
let mut hint: std::collections::HashMap<usize, Vec<Option<Ty>>> = std::collections::HashMap::new();
let mut conflict: std::collections::HashSet<(usize, usize)> = std::collections::HashSet::new();
visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
    if let Expr::Call(id, args) = e {
        if is_builtin(id, "eval") && !args.is_empty() {
            let bid = match &args[0] { Expr::BlockLit(i, ps, _) => { arity.insert(*i, ps.len()); Some(*i) }, Expr::Var(v) => vars.get(v).copied(), _ => None };
            if let Some(bid) = bid {
                let k = arity.get(&bid).copied().unwrap_or(0);
                let h = hint.entry(bid).or_insert_with(|| vec![None; k]);
                for (i, a) in args[1..].iter().enumerate().take(k) {
                    let t = match a { Expr::Str(_) => Ty::Str, Expr::Var(v) => lit.get(v).copied().unwrap_or(Ty::I64), _ => Ty::I64 };
                    match h[i] { None => h[i] = Some(t), Some(o) if o != t => { conflict.insert((bid, i)); } _ => {} }
                }
            }
        }
    }
});
EVAL_HINT.with(|m| {
    let mut m = m.borrow_mut();
    for (v, id) in vars { if let Some(o) = m.1.insert(v.clone(), id) { if o != id { ambiguous.insert(v); } } }
    for (bid, h) in hint { let tys: Vec<Ty> = h.iter().enumerate().map(|(i, t)| if conflict.contains(&(bid, i)) { Ty::I64 } else { t.unwrap_or(Ty::I64) }).collect(); if tys.iter().any(|t| *t != Ty::I64) { m.0.insert(bid, tys); } }
});
}
