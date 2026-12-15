// fold_int_dispatch, extracted
// from hbc.rs in round 321
// (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-320: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of fold_int, one
// level shallower here). The
// inverse check in move321.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree with
// rounds 317-320 accumulated
// locally on 48f759d1
// (push-prep9; rounds 307-316
// confirmed pushed as remote
// main 0d5839d, tree
// identical): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its
// column-0 close), fold_int at
// 30 lines is the largest
// remaining whole body, then
// ty_name, scope_check and
// finalize_tag_kind_accessors at
// 29. It was deferred in round
// 320 for its recursion and
// Option return; both are
// audited below and separable.
// What it does: it constant-
// folds a pure integer
// expression, returning Some
// value or None. An integer
// literal parses; + - * fold
// recursively with checked
// arithmetic (overflow is
// None); a sequence folds its
// last element only (provenance
// only, prefix effects are never
// skipped by the caller);
// Min/Max of two foldable
// arguments fold; hb_BitSet and
// hb_BitReset fold when value
// and bit index fold and the
// bit is in 0..64 (hb_BitTest
// is excluded, it is logical);
// hb_BitAnd/Or/Xor fold over
// all arguments and hb_BitNot
// folds its one. Anything else
// is None. Callers use Some
// only as literal display
// provenance for the value.
// AUDIT: the return type is
// Option<i64>, not unit, and
// the wrapper is a tail call
// returning the dispatch result
// unchanged, so every exit is
// exact: the two explicit
// returns (None for a bit index
// outside 0..64, Some(!v) for
// hb_BitNot) return from the
// dispatch with the same value
// the wrapper then returns, and
// each ? on a recursive call
// propagates None the same way.
// No break or continue; the one
// for loop over bitop arguments
// moves whole. No closures and
// no nested fns. Recursion: the
// 13 self-calls resolve to the
// hbc.rs wrapper via super::
// (imported below), exactly as
// the external call sites do,
// the same arrangement as
// rewrite_field_expr in round
// 308. No direct thread-local
// or static access: shared state
// is touched only inside the
// callees is_builtin, is_bitop
// and is_bitindex, which read
// the USER_FUNC_NAMES
// thread-local declared in
// builtin_names.rs and
// re-exported by hbc.rs; they
// are called the same number of
// times in the same order, and
// no declaration moves. Free
// names, all via super:: --
// type Expr; fns fold_int (the
// wrapper, for the self-calls),
// is_bitindex, is_bitop and
// is_builtin. The three external
// call sites (cg_expr_dispatch,
// llvm_scalar and
// type_expr_call_evalval, the
// last via super::) keep
// calling the hbc.rs wrapper
// with name and signature
// exact.
// DESIGN (whole body as one
// helper): the match arms are
// one fold decision over one
// expression; splitting an arm
// out would publish the
// recursion for no gain. The
// whole-body input is already
// exactly the caller's: the
// expression in, the folded
// value or None out.
// EQUIVALENCE: the same
// expressions fold to the same
// values, and the same
// shared-state touches, as
// before.

use super::{fold_int, is_bitindex, is_bitop, is_builtin, Expr};

pub(crate) fn fold_int_dispatch(e: &Expr) -> Option<i64> {
match e {
    Expr::Call(id,args) if is_bitindex(id) && !is_builtin(id,"hb_bittest") => {
        let v = fold_int(&args[0])?;
        let bit = fold_int(&args[1])?;
        if !(0..64).contains(&bit) { return None; }
        let mask = 1i64 << bit;
        Some(if is_builtin(id,"hb_bitset") {v | mask} else {v & !mask})
    }
    Expr::Call(id, args) if is_bitop(id) => {
        let mut v = fold_int(&args[0])?;
        if is_builtin(id,"hb_bitnot") { return Some(!v); }
        for a in &args[1..] {
            let b = fold_int(a)?;
            v = if is_builtin(id,"hb_bitand") {v & b} else if is_builtin(id,"hb_bitor") {v | b} else {v ^ b};
        }
        Some(v)
    }
    Expr::Call(id, args) if (is_builtin(id, "min") || is_builtin(id, "max")) && args.len() == 2 => {
        let a = fold_int(&args[0])?; let b = fold_int(&args[1])?;
        Some(if is_builtin(id, "min") { a.min(b) } else { a.max(b) })
    }
    Expr::Seq(es) => fold_int(es.last().expect("nonempty")), // provenance only; NEVER skip prefix effects
    Expr::Int(t) => t.parse().ok(),
    Expr::Bin('+', a, b) => fold_int(a)?.checked_add(fold_int(b)?),
    Expr::Bin('-', a, b) => fold_int(a)?.checked_sub(fold_int(b)?),
    Expr::Bin('*', a, b) => fold_int(a)?.checked_mul(fold_int(b)?),
    _ => None,
}
}
