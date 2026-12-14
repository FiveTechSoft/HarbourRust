// mark_stod_argv_dispatch,
// extracted from hbc.rs in round
// 315 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-314: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// mark_stod_argv, one level
// shallower here). The inverse
// check in move315.py re-indents
// and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree after
// round 314 (eval_hints_fn
// split, uncommitted on
// f1f1a1be with rounds 307-314;
// remote main 906d01f7): below
// the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its column-0
// close), the largest whole
// body is mark_stod_argv at 33
// lines, then
// proc_metadata_needed,
// cg_data_value and
// bare_block_locals tied at 32.
// Deferred in rounds 313/314 for
// blast radius; taken now that
// it stands alone without a
// tie, and the audit below
// shows clean whole-body
// separation.
// What it does: it proves which
// Main parameters are untouched
// entry arguments so hb_SToD on
// them can take the borrowed
// Dyn argv path. It bails when
// hb_stod is user-defined or
// external, or when any
// function or method calls or
// references Main; it then
// collects Main's parameters,
// exempts the one recognised
// initial default (an
// IIf(param == NIL,
// DToS(Date()), param)
// assignment as the first
// statement after any
// SET DATE FORMAT mask calls,
// and only with the default
// iif/dtos/date/set builtins),
// lets retain_readonly_argv
// drop every parameter that is
// written, captured or passed
// by reference, and renames the
// surviving hb_SToD(param)
// call sites in Main to the
// internal argv name.
// AUDIT: three early returns
// (user/external hb_stod,
// Main called or referenced,
// and the let-else when there
// is no Main), all equivalent
// in this dispatch function,
// which keeps the exact
// signature and unit return;
// no break or continue.
// Closures capture only body
// locals (main_called, the
// parameter and statement
// searches, and argv in the
// renaming visitor), in the
// same order; no nested fns,
// no recursion, and no direct
// thread-local or static
// access. Free names: Prog,
// Expr, Stmt, CmpOp,
// visit_stmts_ref,
// visit_stmts_mut,
// retain_readonly_argv and the
// builtin_names and expr_shape
// modules, all via super:: in
// the same order and number of
// times; their declarations
// stay where they were. The
// one call site in
// real_main_prepare keeps
// calling the hbc.rs wrapper
// with name and signature
// exact.
// DESIGN (whole body as one
// helper): the guards, the
// default recognition, the
// retain step and the rename
// share prog, argv and the
// recognised default; splitting
// them would publish that
// state for no gain. The
// whole-body input is already
// exactly the caller's: the
// program in, renamed in
// place.
// EQUIVALENCE: the same guards
// bail in the same order, the
// same default is recognised
// or not, retain_readonly_argv
// sees the same parameters and
// default, and the same call
// sites are renamed, as
// before.

use super::{builtin_names, expr_shape, retain_readonly_argv, visit_stmts_mut, visit_stmts_ref, CmpOp, Expr, Prog, Stmt};

pub(crate) fn mark_stod_argv_dispatch(prog: &mut Prog) {
if prog.funcs.iter().any(|f| f.name == "hb_stod")
    || prog.externs.iter().any(|(_, name)| name == "hb_stod") { return; }
let mut main_called = false;
for f in prog.funcs.iter().chain(prog.methods.iter().map(|m| &m.f)) {
    visit_stmts_ref(&f.stmts, &mut |_| {}, &mut |e| {
        if matches!(e, Expr::Call(id, _) | Expr::FuncRef(id) if id == "main") { main_called = true; }
    });
}
if main_called { return; }
let default_builtins = !prog.funcs.iter().any(|f| matches!(f.name.as_str(), "iif" | "dtos" | "date" | "set"))
    && !prog.externs.iter().any(|(_, name)| matches!(name.as_str(), "iif" | "dtos" | "date" | "set"));
let Some(f) = prog.funcs.iter_mut().find(|f| f.name == "main") else { return; };
let mut argv: std::collections::HashSet<_> = f.params.iter().cloned().collect();
let date_default = f.stmts.iter().find(|st| !matches!(st,
    Stmt::CallStmt(_, Expr::Call(id, args)) if id == "set"
    && matches!(args.as_slice(), [Expr::Int(setting), mask]
        if setting == "4" && expr_shape::standard_date_mask(mask).is_some())))
    .filter(|st| default_builtins && matches!(st,
    Stmt::Assign(_, name, Expr::Call(id, args)) if id == "iif" && argv.contains(name)
    && matches!(args.as_slice(), [Expr::Cmp(CmpOp::EqEq, left, right), Expr::Call(render, dt), Expr::Var(else_name)]
        if matches!(left.as_ref(), Expr::Var(v) if v == name) && matches!(right.as_ref(), Expr::Nil)
        && else_name == name && render == "dtos"
        && matches!(dt.as_slice(), [Expr::Call(now, empty)] if now == "date" && empty.is_empty()))));
retain_readonly_argv(f, &mut argv, date_default);
visit_stmts_mut(&mut f.stmts, &mut |e, _| {
    if let Expr::Call(id, args) = e {
        if id == "hb_stod" && matches!(args.as_slice(), [Expr::Var(name)] if argv.contains(name)) {
            *id = builtin_names::INTERNAL_STOD_ARGV.to_string();
        }
    }
});
}
