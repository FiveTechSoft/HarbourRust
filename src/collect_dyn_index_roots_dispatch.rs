// collect_dyn_index_roots_dispatch,
// extracted from hbc.rs in round
// 342 (2026-12-16). Split of
// src/hbc.rs, same method as
// rounds 14-341: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// collect_dyn_index_roots, one
// level shallower here). The
// inverse check in move342.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// SIXTH round of batch 337-346,
// accumulated uncommitted on
// e2cfbbc9 plus the rounds
// 337-341 patch (push-prep11;
// rounds 327-336 confirmed pushed
// as remote main cb68eac, tree
// identical to e2cfbbc9). Push
// preparation comes at batch
// close, after round 346.
// Re-measured on that tree (hbc.rs
// 9,955 lines; census342.log in
// ~/workspace/hr-gate342/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, expr_mentions
// at 26, data_store_check and
// alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at
// 24, receiver_pin_class stands
// alone at 23, and
// collect_dyn_index_roots and
// collect_blocks_expr tie at 22.
// collect_dyn_index_roots goes
// next as the smaller blast
// radius: compute_int_only writes
// four thread-locals the checker
// reads program-wide and
// dereferences raw pointers under
// unsafe; expr_mentions is called
// from all over the checker and
// codegen; data_store_check
// writes the DATA_OBJ thread-local
// and alias_prepare writes
// ALIAS_INFO; the finalize_threads
// pair rewrites the whole emitted
// assembly for threaded programs,
// and its Windows leg is only
// reached on the Windows target;
// receiver_pin_class reads the
// CLASSES table and is called from
// the checker, the pin pass and
// method-results;
// collect_blocks_expr is called
// from all over the block
// collector. This collector has
// exactly one call site outside
// itself, the Print-statement
// borrow check in check_stmts, and
// only ever appends Dyn root names
// to the vector that check hands
// it.
// What it does: collect the Dyn
// roots whose cells an output
// expression reads, so the caller
// can reject an assignment to any
// of them inside the same output
// statement (a borrowed
// {tag, payload} pair is pushed
// for the render; a Set frees the
// owner under it). A name is added
// only for Expr::Index(id, ie)
// where env holds id with Ty::Dyn,
// deduped against out, and the
// index expression is then walked;
// Seq/ArrLit elements, Bin/Cmp/
// LAnd/LOr sides, LNot, Call
// arguments, the IdxCompound
// index and right-hand side, the
// Set right-hand side and the
// Index2/3/4 index expressions are
// walked recursively. Every other
// shape collects nothing, and the
// Index2/3/4 and IdxCompound roots
// themselves are never added.
// AUDIT: the return type is unit
// and the body has no return,
// break or continue, so the
// wrapper tail call is exact on
// every path. One closure moves
// with the body, the env scan
// capturing id by reference
// exactly as before; no nested fn
// moves. Recursion goes through
// super::collect_dyn_index_roots,
// the hbc.rs wrapper, in the same
// order and number of calls as
// before. No thread-local or
// static is read or written and
// no declaration moves. Free names
// via super::: the fn
// collect_dyn_index_roots itself
// and the types Expr, Local and
// Ty. out is appended to in place
// through the same pushes in the
// same order. The one external
// call site keeps calling the
// hbc.rs wrapper with name and
// signature exact, so the caller
// is unchanged.
// DESIGN (whole body as one
// helper): the root test, the
// dedup and every recursion arm
// share one env and one out
// vector; splitting an arm out
// would publish a partial
// collector for no gain. The
// whole-body input is already
// exactly the caller's: one print
// item expression and the checker
// env in, borrowed Dyn roots
// appended to out.
// EQUIVALENCE: the same Dyn roots
// are collected in the same order,
// deduped the same way, from the
// same expression shapes, and the
// same shapes collect nothing,
// exactly as before.

use super::{collect_dyn_index_roots, Expr, Local, Ty};

pub(crate) fn collect_dyn_index_roots_dispatch(e: &Expr, env: &[Local], out: &mut Vec<String>) {
match e {
    Expr::Index(id, ie) => {
        if env.iter().any(|v| v.name == *id && v.ty == Ty::Dyn) && !out.contains(id) {
            out.push(id.clone());
        }
        collect_dyn_index_roots(ie, env, out);
    }
    Expr::Seq(es) | Expr::ArrLit(es) => { for x in es { collect_dyn_index_roots(x, env, out); } }
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => {
        collect_dyn_index_roots(a, env, out); collect_dyn_index_roots(b, env, out);
    }
    Expr::LNot(a) => collect_dyn_index_roots(a, env, out),
    Expr::Call(_, args) => { for a in args { collect_dyn_index_roots(a, env, out); } }
    Expr::IdxCompound(_, i, _, r) => { collect_dyn_index_roots(i, env, out); collect_dyn_index_roots(r, env, out); }
    Expr::Set(_, r) => collect_dyn_index_roots(r, env, out),
    Expr::Index2(_, a, b) => { collect_dyn_index_roots(a, env, out); collect_dyn_index_roots(b, env, out); }
    Expr::Index3(_, a, b, c) => { collect_dyn_index_roots(a, env, out); collect_dyn_index_roots(b, env, out); collect_dyn_index_roots(c, env, out); }
    Expr::Index4(_, a, b, c, d) => { collect_dyn_index_roots(a, env, out); collect_dyn_index_roots(b, env, out); collect_dyn_index_roots(c, env, out); collect_dyn_index_roots(d, env, out); }
    _ => {}
}
}
