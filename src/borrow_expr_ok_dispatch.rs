// borrow_expr_ok_dispatch,
// extracted from hbc.rs in round
// 326 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-325: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// borrow_expr_ok, one level
// shallower here). The inverse
// check in move326.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// Re-measured on the tree with
// rounds 317-325 accumulated
// locally on 48f759d1
// (push-prep9; rounds 307-316
// confirmed pushed as remote
// main 0d5839d, tree
// identical): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, operr_helper,
// mark_settime_argv and
// borrow_expr_ok tie at 28 lines
// as the largest remaining whole
// bodies, then win_thread_helpers,
// val_quiet_arg, operr_rewrite,
// fold_case_chr and
// compute_int_only at 27.
// borrow_expr_ok is taken first
// of the tie as the smallest
// blast radius: a pure structural
// predicate over one expression,
// three free names, no shared
// state of its own (operr_helper
// reads the SYNTH_MAIN
// thread-local and the macro-fail
// statics; mark_settime_argv
// mutates the whole Prog).
// What it does: a parameter some
// call site feeds as `a[i]` is
// borrowed -- the callee holds
// the child cell's address only
// for the call -- so the
// expression whitelist rejects
// every form that would let the
// borrow escape or be reseated:
// a bare Var naming the
// parameter, an inline
// assignment to it, or any of
// those nested inside a sequence,
// an indexed compound assignment
// (index and right side), a
// binary or comparison operand,
// a call argument, an index
// expression (the indexed base
// itself is the borrow, so
// p[i]..p[i][j][k][l] reads are
// clean) or an array literal.
// Two call forms are clean by
// name: len(p) and ValType(p)
// with exactly one argument,
// which read only the length or
// the tag. Every other
// expression form is clean. A
// false verdict makes the
// borrowed-parameter post-pass
// reject with the named
// borrowed-from-its-caller
// limitation; many escape forms
// are in fact rejected earlier
// by the type and extraction
// checkers, and this predicate
// is the second gate (reached
// e.g. by passing the parameter
// on to another function).
// AUDIT: the return type is
// bool; the body is one match
// tail expression with two
// explicit `return true` exits
// in the Call arm (the len and
// ValType one-argument cases),
// no break or continue. Those
// returns exit the dispatch fn
// with the same true the
// original returned, and the
// wrapper is a tail call
// returning that bool exact, so
// both exits are equivalent.
// The three all() closures
// (sequence, call arguments,
// array literal) capturing pname
// by reference move with the
// body; the eighteen
// self-recursive calls resolve
// to the hbc.rs wrapper via
// super::, the arrangement of
// rounds 308, 321 and 325, so
// each recursion level passes
// through the wrapper unchanged.
// No thread-local or static
// declaration moves, and none is
// read or written directly: the
// only shared state touched is
// inside is_builtin (the
// USER_FUNC_NAMES set in
// builtin_names), called in the
// same order and number of
// times as before.
// Free names via super::: the
// type Expr, the fn is_builtin,
// and borrow_expr_ok itself for
// the self-calls. The call sites
// (all in
// borrow_stmts_ok_dispatch,
// which already imports the
// hbc.rs wrapper by name) keep
// calling the wrapper with name
// and signature exact.
// DESIGN (whole body as one
// helper): the match arms are
// one whitelist; splitting the
// Call arm out would publish a
// partial predicate for no
// gain. The whole-body input is
// already exactly the caller's:
// expression and parameter name
// in, verdict out.
// EQUIVALENCE: the same
// expression and name yield the
// same verdict, recursing in the
// same order, as before.

use super::{borrow_expr_ok, is_builtin, Expr};

pub(crate) fn borrow_expr_ok_dispatch(e: &Expr, pname: &str) -> bool {
match e {
    Expr::Seq(es) => es.iter().all(|e| borrow_expr_ok(e, pname)),
    // a[i] op= e on a local fixed array: no borrow escapes through an
    // i64 cell; the index and right side must still be borrow-clean.
    Expr::IdxCompound(_, ie, _, re) => borrow_expr_ok(ie, pname) && borrow_expr_ok(re, pname),
    // Writing the borrowed parameter itself through an inline
    // assignment would reseat the borrow: not borrow-clean.
    Expr::Set(v, r) => *v != pname && borrow_expr_ok(r, pname),
    Expr::Var(v) => v != pname,
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => borrow_expr_ok(a, pname) && borrow_expr_ok(b, pname),
    Expr::Call(id, args) => {
        if is_builtin(id, "len") && args.len() == 1 && matches!(&args[0], Expr::Var(v) if v == pname) {
            return true; // len(p) borrows for the length only
        }
        if is_builtin(id, "valtype") && args.len() == 1 && matches!(&args[0], Expr::Var(v) if v == pname) {
            return true; // ValType(p) reads the tag only (hk88)
        }
        args.iter().all(|a| borrow_expr_ok(a, pname))
    }
    Expr::Index(_, ie) => borrow_expr_ok(ie, pname), // p[i] read: the base is the borrow itself
    Expr::Index2(_, a, b) => borrow_expr_ok(a, pname) && borrow_expr_ok(b, pname),
    Expr::Index3(_, a, b, c) => borrow_expr_ok(a, pname) && borrow_expr_ok(b, pname) && borrow_expr_ok(c, pname),
    Expr::Index4(_, a, b, c, d) => borrow_expr_ok(a, pname) && borrow_expr_ok(b, pname) && borrow_expr_ok(c, pname) && borrow_expr_ok(d, pname),
    Expr::ArrLit(es) => es.iter().all(|e| borrow_expr_ok(e, pname)),
    _ => true,
}
}
