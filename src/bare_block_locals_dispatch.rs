// bare_block_locals_dispatch,
// extracted from hbc.rs in round
// 317 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-316: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// bare_block_locals, one level
// shallower here). The inverse
// check in move317.py re-indents
// and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree at
// 48f759d1 (push-prep9; rounds
// 307-316 confirmed pushed as
// remote main 0d5839d, tree
// identical): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its column-0
// close), two whole bodies tie
// at 32 lines: cg_data_value
// and bare_block_locals, then
// lift_thread_blocks at 31.
// Chosen from the tie as the
// smaller blast radius:
// cg_data_value is DATA-slot
// code generation with some
// fourteen free names including
// fresh_lbl and method_arrays;
// this one has six free names
// and no shared state of its
// own. cg_data_value is
// deferred to a later round.
// What it does: a bare LOCAL
// whose first mention in its
// function is a top-level
// assignment of a block is a
// block variable from its
// declaration (a Dyn slot
// cannot hold a code pointer).
// It first collects the names
// of functions whose last
// statement returns a block
// literal. Then, per function,
// for each NIL-initialized
// local it scans forward to
// the first statement that
// mentions the name; if that
// is an assignment to the name
// whose right-hand side does
// not mention it, a literal
// block (pure) moves up into
// the declaration and the
// assignment is removed, while
// a call to a block-returning
// user function (never the
// eval builtin) types the
// declaration through
// hbc_blocknil(call), which
// emits no code and no call,
// and the assignment itself
// stays, so the call still
// runs exactly once, at the
// assignment point. Any other
// first mention leaves the
// local as it was.
// AUDIT: no return, break or
// continue in the body (the
// returns_block name only
// matches the word); the
// function returns unit, so
// the wrapper tail call is
// exact. No closures or nested
// fn items. No direct
// thread-local or static
// access: shared state is read
// only inside is_builtin,
// stmt_mentions and
// expr_mentions, called the
// same number of times in the
// same short-circuit order,
// and their declarations stay
// where they were. Free names:
// Func, Stmt, Expr,
// stmt_mentions, expr_mentions
// and is_builtin, all via
// super::. The one call site
// (in parse_units_dispatch,
// once per program) keeps
// calling the hbc.rs wrapper
// with name and signature
// exact.
// DESIGN (whole body as one
// helper): the returns_block
// pre-pass and the per-local
// scan are one rewrite;
// splitting them would publish
// the name set for no gain.
// The whole-body input is
// already exactly the
// caller's: the function list
// in, rewritten in place.
// EQUIVALENCE: the same locals
// are scanned in the same
// order, the same first
// mentions decide, and the
// same declarations and
// removals result, as before.

use super::{expr_mentions, is_builtin, stmt_mentions, Expr, Func, Stmt};

pub(crate) fn bare_block_locals_dispatch(funcs: &mut Vec<Func>) {
let returns_block: std::collections::HashSet<String> = funcs.iter().filter(|f| matches!(f.stmts.last(), Some(Stmt::Ret(_, Some(Expr::BlockLit(..)))))).map(|f| f.name.to_ascii_lowercase()).collect();
for f in funcs.iter_mut() {
    let mut k = 0;
    while k < f.stmts.len() {
        if let Stmt::Local(n, v, Expr::Nil) = &f.stmts[k] {
            let (n, v) = (*n, v.clone());
            let mut j = k + 1;
            while j < f.stmts.len() && !stmt_mentions(&f.stmts[j], &v) { j += 1; }
            if j < f.stmts.len() {
                if let Stmt::Assign(_, av, rhs) = &f.stmts[j] {
                    if *av == v && !expr_mentions(rhs, &v) {
                        match rhs {
                            Expr::BlockLit(..) => {
                                let rhs = rhs.clone();
                                f.stmts[k] = Stmt::Local(n, v.clone(), rhs);
                                f.stmts.remove(j);
                            }
                            Expr::Call(cn, _) if returns_block.contains(&cn.to_ascii_lowercase()) && !is_builtin(cn, "eval") => {
                                let proto = rhs.clone();
                                f.stmts[k] = Stmt::Local(n, v.clone(), Expr::Call("hbc_blocknil".to_string(), vec![proto]));
                            }
                            _ => {}
                        }
                    }
                }
            }
        }
        k += 1;
    }
}
}
