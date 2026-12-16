// mark_settime_argv_dispatch,
// extracted from hbc.rs in round
// 327 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-326: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// mark_settime_argv, one level
// shallower here). The inverse
// check in move327.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// First round of batch 327-336,
// accumulated uncommitted on
// b6d86578 (push-prep10; rounds
// 317-326 plus the Blood roadmap
// section confirmed pushed as
// remote main 07d8b75, tree
// identical to b6d86578).
// Re-measured on that tree
// (hbc.rs 10,076 lines;
// census327.log in
// ~/workspace/hr-gate327/):
// below the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, operr_helper and
// mark_settime_argv tie at 28
// lines as the largest remaining
// whole bodies, then
// win_thread_helpers,
// val_quiet_arg, operr_rewrite,
// fold_case_chr and
// compute_int_only at 27.
// mark_settime_argv is taken
// first of the tie as the
// smaller blast radius: no
// shared state of its own, one
// call site (real_main_prepare,
// native Linux only), and its
// only mutation is renaming
// proven ft_settime calls inside
// Main; operr_helper reads the
// SYNTH_MAIN thread-local and
// the macro-fail statics and its
// text is embedded in emitted
// programs generally.
// What it does: it proves one
// Main parameter is entry text
// without granting arbitrary Dyn
// arguments to ft_SetTime. The
// proof is withheld when the
// program defines or declares
// external ft_settime, iif or
// time, when any function or
// method calls or references
// Main, when there is no
// non-INIT Main, or when Main's
// first statement is not exactly
// name := IIf(name == NIL,
// Time(), name) for a parameter
// name. retain_readonly_argv
// then drops the name if
// anything later writes, borrows
// or captures it; only then are
// ft_settime(name) calls in Main
// renamed to the internal
// entry-text form the checker
// accepts for a Dyn variable.
// Every other ft_SetTime
// argument keeps the ordinary
// typed path (no argument, NIL
// or one string).
// AUDIT: the return type is
// unit; six early `return;`
// exits (shadowed name,
// Main called, no Main, no first
// statement, first statement not
// an assignment of a call, and
// default shape mismatch), no
// break or continue. Those
// returns exit the dispatch fn
// with the same unit the
// original returned, and the
// wrapper tail-calls it, so
// every exit is equivalent. The
// closures (name scans, the
// calls_main visitor capturing
// calls_main by mutable
// reference, and the renaming
// visitor capturing argv) move
// with the body, in the same
// order; the const NAMES table
// moves with it. No thread-local
// or static declaration moves,
// and none is read or written
// directly: shared state is
// touched only inside the
// callees (visit_stmts_ref,
// retain_readonly_argv,
// visit_stmts_mut), called in
// the same order and number of
// times as before, and the
// INTERNAL_SETTIME_ARGV constant
// is read from builtin_names
// exactly as before.
// Free names via super::: the
// types Prog, Expr, Stmt and
// CmpOp, the fns
// visit_stmts_ref,
// visit_stmts_mut and
// retain_readonly_argv, and the
// builtin_names module. The one
// call site in
// real_main_prepare keeps
// calling the hbc.rs wrapper
// with name and signature
// exact, so the caller is
// unchanged.
// DESIGN (whole body as one
// helper): the guard chain, the
// shape match, the readonly
// retention and the renaming
// are one proof; splitting a
// guard out would publish a
// partial proof for no gain. The
// whole-body input is already
// exactly the caller's: the
// program in, renamed in place.
// EQUIVALENCE: the same program
// gets the same renames, or the
// same withheld proof, as
// before.

use super::{builtin_names, retain_readonly_argv, visit_stmts_mut, visit_stmts_ref, CmpOp, Expr, Prog, Stmt};

pub(crate) fn mark_settime_argv_dispatch(prog: &mut Prog) {
const NAMES: &[&str] = &["ft_settime", "iif", "time"];
if prog.funcs.iter().any(|f| NAMES.contains(&f.name.as_str()))
    || prog.externs.iter().any(|(_, n)| NAMES.contains(&n.as_str())) { return; }
let mut calls_main = false;
for f in prog.funcs.iter().chain(prog.methods.iter().map(|m| &m.f)) {
    visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
        calls_main |= matches!(e, Expr::Call(id, _) | Expr::FuncRef(id) if id == "main");
    });
}
if calls_main { return; }
let Some(f) = prog.funcs.iter_mut().find(|f| f.name == "main" && !f.init) else { return; };
let Some(default) = f.stmts.first() else { return; };
let Stmt::Assign(_, name, Expr::Call(id, args)) = default else { return; };
if id != "iif" || !f.params.contains(name) || !matches!(args.as_slice(),
    [Expr::Cmp(CmpOp::EqEq, left, right), Expr::Call(clock, empty), Expr::Var(other)]
        if matches!(left.as_ref(), Expr::Var(v) if v == name) && matches!(right.as_ref(), Expr::Nil)
        && other == name && clock == "time" && empty.is_empty()) { return; }
let mut argv = std::collections::HashSet::from([name.clone()]);
retain_readonly_argv(f, &mut argv, Some(default));
visit_stmts_mut(&mut f.stmts, &mut |e, _| {
    if let Expr::Call(id, args) = e {
        if id == "ft_settime" && matches!(args.as_slice(), [Expr::Var(name)] if argv.contains(name)) {
            *id = builtin_names::INTERNAL_SETTIME_ARGV.into();
        }
    }
});
}
