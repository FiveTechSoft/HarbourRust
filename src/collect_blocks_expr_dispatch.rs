// collect_blocks_expr_dispatch,
// extracted from hbc.rs in round
// 343 (2026-12-16). Split of
// src/hbc.rs, same method as
// rounds 14-342: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// collect_blocks_expr, one level
// shallower here). The inverse
// check in move343.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// SEVENTH round of batch 337-346,
// accumulated uncommitted on
// e2cfbbc9 plus the rounds
// 337-342 patch (push-prep11;
// rounds 327-336 confirmed pushed
// as remote main cb68eac, tree
// identical to e2cfbbc9). Push
// preparation comes at batch
// close, after round 346.
// Re-measured on that tree (hbc.rs
// 9,937 lines; census343.log in
// ~/workspace/hr-gate343/): below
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
// collect_blocks_expr stands alone
// at 22. collect_blocks_expr goes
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
// method-results. This collector
// is called only from the
// already-extracted
// collect_blocks_stmts_dispatch,
// for each statement expression,
// and only ever appends block
// literals to the vector that
// caller hands it.
// What it does: collect every
// block literal in an expression
// tree in deterministic order, so
// each collected block is emitted
// once as an hbc_blk_N function.
// A Send walks its receiver and
// arguments and returns; SelfObj
// and SelfGet return at once; Seq
// elements, Bin/Cmp sides, Call
// arguments, ArrLit elements,
// Index/Index2 index expressions
// and the Set right-hand side are
// walked recursively; a BlockLit
// is pushed (id, params, body
// cloned) and its body then
// walked, so nested blocks are
// collected after their owner.
// Every other shape walks
// nothing.
// Measured quirks kept: a block
// literal under LNot, LAnd, LOr,
// an Index3/Index4 index or an
// IdxCompound right-hand side is
// never collected, so the emitted
// assembly references an
// undefined hbc_blk_N and the
// link fails (linkfail probes);
// an AEval block is collected but
// inlined by codegen, emitting no
// hbc_blk_N label; block literals
// as array or hash elements are
// rejected by the checker before
// collection matters.
// AUDIT: the return type is unit
// and the two early returns (Send
// and SelfObj/SelfGet) return unit
// exactly as the wrapper tail
// call does, so every path is
// exact; no break or continue. No
// closure and no nested fn moves.
// Recursion goes through
// super::collect_blocks_expr, the
// hbc.rs wrapper, in the same
// order and number of calls as
// before. No thread-local or
// static is read or written and
// no declaration moves. Free names
// via super::: the fn
// collect_blocks_expr itself and
// the type Expr. out is appended
// to in place through the same
// push in the same order. Every
// external call site, all in
// collect_blocks_stmts_dispatch,
// keeps calling the hbc.rs
// wrapper with name and signature
// exact, so the caller is
// unchanged.
// DESIGN (whole body as one
// helper): the Send/Self guards,
// the BlockLit push and every
// recursion arm share one out
// vector and one traversal order;
// splitting an arm out would
// publish a partial collector for
// no gain. The whole-body input
// is already exactly the
// caller's: one expression in,
// its block literals appended to
// out.
// EQUIVALENCE: the same block
// literals are collected in the
// same order from the same
// expression shapes, and the same
// shapes collect nothing, exactly
// as before.

use super::{collect_blocks_expr, Expr};

pub(crate) fn collect_blocks_expr_dispatch(e: &Expr, out: &mut Vec<(usize, Vec<String>, Vec<Expr>)>) {
if let Expr::Send(o, _, args) = e {
    collect_blocks_expr(o, out);
    for a in args { collect_blocks_expr(a, out); }
    return;
}
if matches!(e, Expr::SelfObj | Expr::SelfGet(_)) { return; }
match e {
    Expr::Seq(es) => { for x in es { collect_blocks_expr(x, out); } }
    Expr::BlockLit(id, ps, body) => {
        out.push((*id, ps.clone(), body.clone()));
        for e in body { collect_blocks_expr(e, out); }
    }
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => { collect_blocks_expr(a, out); collect_blocks_expr(b, out); }
    Expr::Call(_, args) => { for a in args { collect_blocks_expr(a, out); } }
    Expr::ArrLit(es) => { for e in es { collect_blocks_expr(e, out); } }
    Expr::Index(_, ie) => collect_blocks_expr(ie, out),
    Expr::Index2(_, ie, ie2) => { collect_blocks_expr(ie, out); collect_blocks_expr(ie2, out); }
    Expr::Set(_, r) => collect_blocks_expr(r, out),
    _ => {}
}
}
