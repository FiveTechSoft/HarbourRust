// mark_dynplus_rec_dispatch,
// extracted from hbc.rs in round 291
// (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-290: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// mark_dynplus_rec, one level shallower
// here). No exempt lines: no blank lines,
// no column-0 lines, no line ending with
// a backslash (so no backslash
// continuation can be touched), no
// odd-quote lines and no raw or multiline
// string literals. The inverse check in
// move291.py re-indents and compares 0
// lines different, before writing hbc.rs.
// Re-measured after round 290:
// mark_dynplus_rec is 50 lines (one-line
// signature, 48-line body, closing
// brace); compute_param_mut is 48 and
// date_static_cond 46; real_main 393,
// check_stmts 935 and emit_asm_inner
// 3,357 remain pending. The whole-body
// candidates around 50 lines are now
// exhausted down to compute_param_mut.
// One production call site, the
// mark_dynplus wrapper beside it in
// hbc.rs, which keeps the name and
// signature exact, so every mark_dynplus
// caller (print items, Dyn assignment,
// DATA stores, conditions, return,
// Dyn-parameter call arguments and the
// numeric-builtin route through
// dyn_num_arg_ty) is unchanged. No unit
// test calls it directly. The body
// recurses seven times (comparison,
// logical and arithmetic children);
// those calls resolve to the hbc.rs
// wrapper via the super:: import below,
// exactly as the production caller does
// (round-289 precedent).
// The span is the Dyn-marking walk: a
// comparison or logical node keeps its
// children's marks; a '+', '-' or '*'
// node whose operands type Dyn/Dyn or
// mixed Dyn/numeric (and no DBF use)
// marks itself and keeps its children's
// marks, a string/Dyn '+' keeps only the
// children's, and any other arithmetic
// parent un-marks the children it
// inserted, so no owned Dyn string
// temporary reaches an integer
// conversion. The two type_expr calls
// are speculative and the moved flags
// are snapshot/restored around them,
// verbatim, so the speculation still
// leaves no trace.
// DESIGN (whole body as one helper): the
// child walk, the speculative typing and
// the mark/un-mark decision are one
// recursion sharing the inserted-id
// list; splitting them would publish
// that list for no gain. The whole-body
// input is already exactly the caller's:
// the expression, environment and
// signatures in, the inserted ids out.
// EQUIVALENCE: every statement runs in
// the original order exactly once;
// nothing is evaluated in the caller
// beyond passing the same arguments.
// The three returns are the function's
// own early exits (comparison, logical
// binary, logical not) and move with
// the whole body, so each still leaves
// the function with the same value;
// there is no break and no continue.
// The strish/dynt closures capture
// nothing, as before.
// Thread-local audit: DYNPLUS_NODES is
// inserted into and removed from here;
// its declaration stays in hbc.rs
// because dynplus_marked reads it and
// parse_units_dispatch clears it, so the
// users do not all move together
// (lessons 30/285/287/289/290).
// DBF_USED is only read here (once, in
// the Dyn/Dyn decision); its declaration
// likewise stays in hbc.rs because
// emit_asm_inner, expr_ty, cg_bin_expr
// and type_expr_bin_cmp also read it.
// Both are reached via super:: in the
// same order and the same number of
// times as before.
// Free names via super::: types Expr,
// Local, Sig and Ty, fns mark_dynplus_rec
// (the wrapper, for the recursion),
// mul_mixed_tys and type_expr, and
// thread-locals DBF_USED and
// DYNPLUS_NODES.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{mark_dynplus_rec, mul_mixed_tys, type_expr, Expr, Local, Sig, Ty, DBF_USED, DYNPLUS_NODES};

pub(crate) fn mark_dynplus_rec_dispatch(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Vec<usize> {
let mut ins: Vec<usize> = Vec::new();
// A comparison accepts Dyn cells on either side (its helpers dispatch on the tags), so arithmetic operands keep their marks.
if let Expr::Cmp(_, a, b) = e {
    ins.extend(mark_dynplus_rec(a, env, sigs, n));
    ins.extend(mark_dynplus_rec(b, env, sigs, n));
    return ins;
}
if let Expr::LAnd(a, b) | Expr::LOr(a, b) = e {
    ins.extend(mark_dynplus_rec(a, env, sigs, n));
    ins.extend(mark_dynplus_rec(b, env, sigs, n));
    return ins;
}
if let Expr::LNot(a) = e {
    ins.extend(mark_dynplus_rec(a, env, sigs, n));
    return ins;
}
if let Expr::Bin(mop @ ('+' | '-' | '*'), a, b) = e {
    let mut kids = mark_dynplus_rec(a, env, sigs, n);
    kids.extend(mark_dynplus_rec(b, env, sigs, n));
    // The two type_expr calls below are SPECULATIVE: they only feed the
    // route decision. type_expr is not pure - typing a call marks its heap
    // arguments moved, and the real typing pass visits these nodes again
    // and would see a use-after-move (oracle regression: F( G( s ) + "y", 1 )
    // with a Dyn parameter). Snapshot and restore the moved flags so the
    // speculation leaves no trace; the marks in DYNPLUS_NODES stay (they
    // are the point of the walk). Evidence collection into sigs is
    // monotone and idempotent, so it needs no restore.
    let saved_moved: Vec<bool> = env.iter().map(|v| v.moved).collect();
    let ta = type_expr(a, env, sigs, n);
    let tb = type_expr(b, env, sigs, n);
    for (v, s) in env.iter_mut().zip(saved_moved.iter()) { v.moved = *s; }
    let strish = |t: &Result<Ty, String>| matches!(t, Ok(Ty::Str | Ty::StrOwn));
    let dynt = |t: &Result<Ty, String>| matches!(t, Ok(Ty::Dyn));
    let mixed = matches!((&ta, &tb), (Ok(x), Ok(y)) if mul_mixed_tys(*mop, *x, *y));
    let dd = !DBF_USED.with(|v| v.get()) && ((dynt(&ta) && dynt(&tb)) || mixed);
    let sd = *mop == '+' && ((strish(&ta) && dynt(&tb)) || (dynt(&ta) && strish(&tb)));
    if dd {
        ins.extend(kids);
        let id = e as *const Expr as usize;
        DYNPLUS_NODES.with(|v| v.borrow_mut().insert(id));
        ins.push(id);
    } else if sd {
        ins.extend(kids);
    } else {
        DYNPLUS_NODES.with(|v| { let mut m = v.borrow_mut(); for k in kids { m.remove(&k); } });
    }
}
ins
}
