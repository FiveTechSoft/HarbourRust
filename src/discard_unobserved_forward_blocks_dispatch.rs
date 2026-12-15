// discard_unobserved_forward_blocks_dispatch,
// extracted from hbc.rs in round
// 320 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-319: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// discard_unobserved_forward_blocks,
// one level shallower here). The
// inverse check in move320.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree with
// rounds 317-319 accumulated
// locally on 48f759d1
// (push-prep9; rounds 307-316
// confirmed pushed as remote
// main 0d5839d, tree
// identical): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its
// column-0 close), fold_int and
// discard_unobserved_forward_blocks
// tie at 30 lines as the largest
// remaining whole bodies, then
// ty_name, scope_check and
// finalize_tag_kind_accessors at
// 29. This one is taken first:
// unit return, one call site,
// and no self-recursion, against
// fold_int's recursive calls and
// Option return.
// What it does: it scans one
// function body for a LOCAL
// whose value is a codeblock
// literal with a single binary
// arithmetic expression (only
// + - *, variables and parseable
// integer literals). When every
// other statement of the body is
// scalar (a LOCAL of another name
// holding an integer or NIL, a
// print of integers and variables
// other than the block's name,
// or a bare return), and the
// expression reads at least one
// name that is not a block
// parameter and every such read
// is declared as an integer
// LOCAL after the block, the
// block value is replaced by NIL:
// the block is never observed,
// and discarding it keeps the
// checker from rejecting its
// forward capture. Anything else
// is left untouched.
// AUDIT: no return, break or
// continue leaves the function;
// the continues in the body
// continue the same for loop,
// which moves whole. The
// function returns unit, so the
// wrapper tail call is exact.
// The nested fn arithmetic and
// the scalar_statement closure
// (capturing name by reference)
// move with the body. No direct
// thread-local or static access:
// shared state is touched only
// inside the callee free_vars,
// called the same number of
// times in the same order, and
// its declaration stays where it
// was. Free names, all via
// super:: -- types Expr and
// Stmt; fn free_vars. The single
// call site, in
// real_main_prepare via super::,
// keeps calling the hbc.rs
// wrapper with name and
// signature exact.
// DESIGN (whole body as one
// helper): the arithmetic test,
// the scalar-statement screen
// and the forward-read test are
// one discard decision over one
// body; splitting a screen out
// would publish the name/value
// pairing for no gain. The
// whole-body input is already
// exactly the caller's: the
// statement list in, rewritten
// in place.
// EQUIVALENCE: the same blocks
// discarded to NIL in the same
// order, and the same
// shared-state touches, as
// before.

use super::{free_vars, Expr, Stmt};

pub(crate) fn discard_unobserved_forward_blocks_dispatch(body: &mut [Stmt]) {
fn arithmetic(e: &Expr) -> bool {
    match e {
        Expr::Var(_) => true,
        Expr::Int(n) => n.parse::<i64>().is_ok(),
        Expr::Bin('+' | '-' | '*', x, y) => arithmetic(x) && arithmetic(y),
        _ => false,
    }
}
for i in 0..body.len() {
    let (before, rest) = body.split_at_mut(i);
    let Some((Stmt::Local(_, name, value), after)) = rest.split_first_mut() else { continue };
    let Expr::BlockLit(_, params, expressions) = value else { continue };
    let [expression @ Expr::Bin(..)] = expressions.as_slice() else { continue };
    if !arithmetic(expression) { continue; }
    let scalar_statement = |s: &Stmt| match s {
        Stmt::Local(_, id, Expr::Int(_) | Expr::Nil) => id != name,
        Stmt::Print(_, items, _) => items.iter().all(|e| matches!(e, Expr::Int(_)) || matches!(e, Expr::Var(v) if v != name)),
        Stmt::Ret(_, None) => true,
        _ => false,
    };
    if !before.iter().chain(after.iter()).all(scalar_statement) { continue; }
    let mut reads = Vec::new();
    free_vars(expression, &mut reads);
    reads.retain(|v| !params.contains(v));
    if !reads.is_empty() && reads.iter().all(|v| after.iter().any(|s| matches!(s, Stmt::Local(_, id, Expr::Int(_)) if id == v))) {
        *value = Expr::Nil;
    }
}
}
