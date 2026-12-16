// retain_readonly_argv_dispatch,
// extracted from hbc.rs in round
// 341 (2026-12-16). Split of
// src/hbc.rs, same method as
// rounds 14-340: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// retain_readonly_argv, one level
// shallower here). The inverse
// check in move341.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// FIFTH round of batch 337-346,
// accumulated uncommitted on
// e2cfbbc9 plus the rounds
// 337-340 patch (push-prep11;
// rounds 327-336 confirmed pushed
// as remote main cb68eac, tree
// identical to e2cfbbc9). Push
// preparation comes at batch
// close, after round 346.
// Re-measured on that tree (hbc.rs
// 9,973 lines; census341.log in
// ~/workspace/hr-gate341/): below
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
// retain_readonly_argv,
// collect_dyn_index_roots and
// collect_blocks_expr tie at 22.
// retain_readonly_argv goes next
// as the smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences
// raw pointers under unsafe;
// expr_mentions is called from all
// over the checker and codegen;
// data_store_check writes the
// DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO;
// the finalize_threads pair
// rewrites the whole emitted
// assembly for threaded programs,
// and its Windows leg is only
// reached on the Windows target;
// receiver_pin_class reads the
// CLASSES table and is called from
// the checker, the pin pass and
// method-results;
// collect_dyn_index_roots is
// recursive inside the print
// borrow check and
// collect_blocks_expr is called
// from all over the block
// collector. This proof has
// exactly two call sites, the
// hb_SToD and ft_SetTime argv
// marking passes, and only ever
// shrinks the argv set they hand
// it.
// What it does: keep only the
// argv parameters nothing in Main
// can write, borrow or capture.
// It walks every statement and
// expression once (visit_stmts_ref)
// collecting blocked names in a
// RefCell set: statement write
// targets (stmt_write_targets)
// except the exact initial-default
// statement, Expr::Set/Inc/ByRef
// names, and any argv name
// mentioned inside a block
// literal, a send or an @byref
// call, whose dynamic address
// could reach it; an ordinary
// call mention does not block.
// Survivors stay in argv, and the
// callers rename only their
// hb_SToD / ft_SetTime calls.
// AUDIT: the return type is unit
// and the body has no return,
// break or continue, so the
// wrapper tail call is exact on
// every path. Two closures move
// with the body, capturing the
// blocked RefCell, initial_default
// and argv by reference exactly
// as before; no nested fn moves.
// No recursion. No thread-local
// or static is read or written
// directly and no declaration
// moves; shared state is touched
// only inside the callees. Free
// names via super::: the fns
// visit_stmts_ref,
// stmt_write_targets and
// expr_mentions, and the types
// Func, Stmt and Expr. argv is
// retained in place through the
// same calls in the same order.
// The two call sites keep calling
// the hbc.rs wrapper with name
// and signature exact, so the
// callers are unchanged.
// DESIGN (whole body as one
// helper): the statement scan,
// the expression scan and the
// final retain share one blocked
// set and one argv borrow;
// splitting either closure out
// would publish a partial proof
// for no gain. The whole-body
// input is already exactly the
// callers': Main, the argv set
// and the optional initial
// default in, argv shrunk in
// place.
// EQUIVALENCE: the same names are
// blocked by the same writes,
// borrows and dynamic mentions,
// the same initial default is
// exempted by pointer identity,
// and the same survivors remain
// in argv, exactly as before.

use super::{expr_mentions, stmt_write_targets, visit_stmts_ref, Expr, Func, Stmt};

pub(crate) fn retain_readonly_argv_dispatch(f: &Func, argv: &mut std::collections::HashSet<String>, initial_default: Option<&Stmt>) {
let blocked = std::cell::RefCell::new(std::collections::HashSet::<String>::new());
visit_stmts_ref(&f.stmts, &mut |st| {
    if !initial_default.is_some_and(|first| std::ptr::eq(first, st)) {
        blocked.borrow_mut().extend(stmt_write_targets(st).into_iter().map(str::to_string));
    }
}, &mut |e| match e {
    Expr::Set(name, _) | Expr::Inc(name, ..) | Expr::ByRef(name) => {
        blocked.borrow_mut().insert(name.clone());
    }
    Expr::BlockLit(..) | Expr::Send(..) | Expr::Call(..) => {
        let dynamic_address = matches!(e, Expr::BlockLit(..) | Expr::Send(..))
            || matches!(e, Expr::Call(id, _) if id.starts_with("@byref"));
        if dynamic_address {
            blocked.borrow_mut().extend(argv.iter().filter(|name| expr_mentions(e, name)).cloned());
        }
    }
    _ => {}
});
let blocked = blocked.into_inner();
argv.retain(|name| !blocked.contains(name));
}
