// val_quiet_arg_dispatch,
// extracted from hbc.rs in round
// 330 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-329: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// val_quiet_arg, one level
// shallower here). The inverse
// check in move330.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// Fourth round of batch 327-336,
// accumulated uncommitted on
// b6d86578 plus rounds 327-329
// (push-prep10; rounds 317-326
// plus the Blood roadmap section
// confirmed pushed as remote
// main 07d8b75, tree identical
// to b6d86578).
// Re-measured on that tree plus
// rounds 327-329 (hbc.rs 10,005
// lines; census330.log in
// ~/workspace/hr-gate330/): below
// the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, four whole bodies tie at
// 27 lines: win_thread_helpers,
// val_quiet_arg, operr_rewrite
// and compute_int_only.
// val_quiet_arg goes first as
// the smallest blast radius of
// the four: a pure predicate
// over an expression and the
// local environment, with no
// shared state, no mutation and
// one call site, where
// operr_rewrite mutates the
// emitted output and mints
// labels, compute_int_only
// touches thread-locals and
// unsafe, and win_thread_helpers
// embeds thread helper text in
// emitted programs.
// What it does: it classifies an
// argument form that can neither
// raise nor free anything when
// evaluated and discarded -
// literals (NIL included), bare
// variable reads of concrete
// static type, aggregates of
// quiet elements, chr() over
// coercion-safe operands, and
// '+' over coercion-safe
// operands. Anything else
// (other calls, sends,
// arithmetic other than '+',
// assignments, index forms, a
// Dyn variable, a coercion of
// NIL) is not quiet. The one
// caller, the hb_ATokens arm in
// type_expr_call_sqrtatokens,
// requires every argument after
// an owned string temporary in
// argument 1 or 2 to be quiet
// (hb_eol() exempted there),
// because the temporary stays
// live across the later
// arguments with no unwind
// cleanup in this increment.
// AUDIT: the return type is
// bool and the body is a single
// match expression in tail
// position, so the wrapper tail
// call returns exactly what the
// original returned on every
// path. No return, break or
// continue anywhere in the body.
// No thread-local or static is
// read or written and no
// declaration moves. The free
// names are the types Expr and
// Local and the functions
// val_operand_concrete,
// is_builtin and val_quiet_arg
// itself (the aggregate arms
// recurse through the hbc.rs
// wrapper, exactly the function
// they called before), all
// through super:: in the same
// order and number of calls as
// before. The one call site
// keeps calling the hbc.rs
// wrapper with name and
// signature exact, so the caller
// is unchanged.
// DESIGN (whole body as one
// helper): the quiet forms are
// one classifier whose aggregate
// arms recurse into itself;
// splitting the aggregate arms
// from the leaf arms would
// publish half a classification
// for no gain. The whole-body
// input is already exactly the
// caller's: the expression and
// the environment in, quiet or
// not out.
// EQUIVALENCE: the same
// expression in the same
// environment is quiet, or not,
// exactly as before.

use super::{is_builtin, val_operand_concrete, val_quiet_arg, Expr, Local};

pub(crate) fn val_quiet_arg_dispatch(e: &Expr, env: &[Local]) -> bool {
match e {
    Expr::Str(_) | Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Log(_) | Expr::Nil => true,
    // A variable read cannot raise, but a DYNAMIC variable is not
    // quiet: the checker already rejects non-NIL Dyn/NumLocal
    // arguments, and a Dyn slot can hold a value whose discard
    // path (or later coercion) raises.
    Expr::Var(_) => val_operand_concrete(e, env),
    // Aggregate DISCARD evaluates each element without coercing
    // it, so elements need only be quiet - but an element that is
    // itself a coercion (e.g. {"x" + NIL}) must pass the operand
    // rule, which is what the recursive quiet check enforces.
    Expr::ArrLit(es) => es.iter().all(|x| val_quiet_arg(x, env)),
    Expr::HashLit(kvs) => kvs.iter().all(|(k, v)| val_quiet_arg(k, env) && val_quiet_arg(v, env)),
    // chr() is total ONCE ITS ARGUMENT IS AN INTEGER: every
    // integer maps to a one-byte string and the helper has no
    // error path. Its operands are coercions, so they must be
    // coercion-safe: chr(NIL + 1) is statically I64 yet the
    // NIL -> i64 conversion raises before chr runs.
    Expr::Call(id, xs) if is_builtin(id, "chr") => xs.iter().all(|x| val_operand_concrete(x, env)),
    // `+` is total over string and numeric operands (type errors
    // are static), so its evaluation cannot raise PROVIDED both
    // operands coerce without raising.
    Expr::Bin('+', a, b) => val_operand_concrete(a, env) && val_operand_concrete(b, env),
    _ => false,
}
}
