// foreach_lv_int_ok_dispatch,
// extracted from hbc.rs in round
// 325 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-324: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// foreach_lv_int_ok, one level
// shallower here). The inverse
// check in move325.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// Re-measured on the tree with
// rounds 317-324 accumulated
// locally on 48f759d1
// (push-prep9; rounds 307-316
// confirmed pushed as remote
// main 0d5839d, tree
// identical): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, operr_helper,
// mark_settime_argv,
// foreach_lv_int_ok and
// borrow_expr_ok tie at 28 lines
// as the largest remaining whole
// bodies, then win_thread_helpers,
// val_quiet_arg, operr_rewrite,
// fold_case_chr and
// compute_int_only at 27.
// foreach_lv_int_ok is taken
// first of the tie as the
// smallest blast radius: a pure
// structural predicate over the
// body statements, two free
// names, no shared state.
// What it does: a fixed-size
// integer-array `for each`
// variable materializes a plain
// i64 copy (tag-0 pair) every
// iteration, so reads are
// ordinary values; the only
// forbidden forms are stores
// THROUGH the variable name. The
// nested targets helper spots an
// inline assignment, ++/-- or
// indexed compound assignment to
// the name inside an expression
// (recursing through sequences);
// the statement walk rejects an
// assignment, LOCAL or STATIC
// declaration, array store/grow/
// shrink/insert/delete (plain and
// sub-array forms) naming the
// variable, an IF/WHILE whose
// condition targets it or whose
// branches fail recursively, a
// FOR reusing it as loop
// variable or targeting it in
// bounds/step or body, a nested
// FOR EACH (single or multi)
// reusing it as loop variable or
// failing in its body, and a
// print, return-value or call
// statement whose expression
// targets it. Everything else
// is allowed. A false verdict
// makes both callers reject with
// the named borrowed-loop-
// variable limitation; most
// direct store forms are in fact
// rejected earlier by the
// read-only-slot checker, and
// this predicate is the second
// gate (reached e.g. by ASize,
// AIns, ADel on the variable and
// by nested reuse of it).
// AUDIT: the return type is
// bool; the body is one tail
// expression (the all() walk)
// with no explicit return, break
// or continue, and the wrapper
// is a tail call returning that
// bool exact. One nested fn,
// targets, and the match closure
// capturing name by reference
// move with the body; the five
// self-recursive calls (IF both
// branches, WHILE, FOR, FOR EACH
// and FOR EACH multi bodies)
// resolve to the hbc.rs wrapper
// via super::, the arrangement
// of rounds 308 and 321, so each
// recursion level passes through
// the wrapper unchanged. No
// thread-local or static is read
// or written, directly or
// through a callee: the body
// reads only the statements and
// the name passed in, and no
// declaration moves.
// Free names via super::: the
// types Expr and Stmt, and the
// fn foreach_lv_int_ok itself
// for the self-calls. The call
// sites (the fixed-array arm of
// the FOR EACH check in
// check_stmts, and the same arm
// in check_stmt_foreach_multi_
// loop) keep calling the hbc.rs
// wrapper with name and
// signature exact.
// DESIGN (whole body as one
// helper): the targets helper
// and the statement walk are one
// store-through-the-name check;
// splitting targets out would
// publish a partial predicate
// for no gain. The whole-body
// input is already exactly the
// caller's: body statements and
// loop-variable name in, verdict
// out.
// EQUIVALENCE: the same body and
// name yield the same verdict,
// recursing in the same order,
// as before.

use super::{foreach_lv_int_ok, Expr, Stmt};

pub(crate) fn foreach_lv_int_ok_dispatch(stmts: &[Stmt], name: &str) -> bool {
fn targets(e: &Expr, name: &str) -> bool {
    match e {
        Expr::Set(v, _) => v == name,
        Expr::Inc(v, _, _) => v == name,
        Expr::IdxCompound(v, _, _, _) => v == name,
        Expr::Seq(es) => es.iter().any(|e| targets(e, name)),
        _ => false,
    }
}
stmts.iter().all(|s| match s {
    Stmt::Assign(_, id, _) | Stmt::Local(_, id, _) | Stmt::Static(_, id, _) => id != name,
    Stmt::ArrSet(_, id, _, _) | Stmt::AAdd(_, id, _) | Stmt::ASize(_, id, _) => id != name,
    Stmt::AIns(_, id, _) | Stmt::ADel(_, id, _) => id != name,
    Stmt::AAddSub(_, id, _, _) | Stmt::ASizeSub(_, id, _, _) => id != name,
    Stmt::AAddSub2(_, id, _, _, _) | Stmt::ASizeSub2(_, id, _, _, _) => id != name,
    Stmt::AAddSub3(_, id, _, _, _, _) | Stmt::ASizeSub3(_, id, _, _, _, _) => id != name,
    Stmt::If(_, c, a, b) => !targets(c, name) && foreach_lv_int_ok(a, name) && foreach_lv_int_ok(b, name),
    Stmt::While(_, c, b) => !targets(c, name) && foreach_lv_int_ok(b, name),
    Stmt::For(_, lv, a, bnd, c, b) => lv != name && !targets(a, name) && !targets(bnd, name) && !targets(c,name) && foreach_lv_int_ok(b, name),
    Stmt::ForEach(_, lv, _, b, _) => lv != name && foreach_lv_int_ok(b, name),
    Stmt::ForEachMulti(_, vs, _, b, _) => vs.iter().all(|lv| lv != name) && foreach_lv_int_ok(b, name),
    Stmt::Print(_, es, _) => es.iter().all(|e| !targets(e, name)),
    Stmt::Ret(_, Some(e)) => !targets(e, name),
    Stmt::CallStmt(_, e) => !targets(e, name),
    _ => true,
})
}
