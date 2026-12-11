// The `Expr::Log` arm of `cg_expr_inner`, extracted from hbc.rs in
// round 139 (2026-12-09). Split of src/hbc.rs, same method as rounds
// 14-138: the code moved verbatim. This is the single arm L15628-L15630
// pre-move (3 lines: 1 guard, 1 body line, 1 closing line), confirmed
// by ~/workspace/hr-gate139/audit139.py -- the figure inherited from
// the round-138 note (L15628 post-splice) was exact.
// Separability audit (before touching anything; audit139.py): the arm
// is a single contiguous run among the tail arms of `cg_expr_inner`,
// found by exact guard text restricted to the cg_expr_inner span --
// the guard text `Expr::Log(b) => {` occurs TWICE in all of hbc.rs
// (L15628 here, L17716 in cg_cond_jump, a different function with a
// different body: `mov ${}, %eax / test %rax, %rax / jnz {true_label}`;
// round-136 lesson). 0 `return` / 0 `break` / 0 `continue`; ZERO
// closures. Braces 4/4 in the span: one structural pair, the `{}` format
// placeholder, and the two brace pairs of `if *b { 1 } else { 0 }`.
// The body uses `out` 1 and `b` 1 times, and NONE of env/sigs/strs/target,
// no bare `e`, no `args` -- so the dispatcher takes only (b, out). Free
// names: none beyond the parameters (one `out.push_str(&format!(...))`
// line; `format!` needs no import), so the module needs NO
// `use super::{...}` line at all.
// Forced deviations from the usual dispatcher shape:
// (a) the guard is the pattern itself -- `Expr::Log(b)` with no extra
// condition -- so `handles` takes NO parameters and returns true
// (cg_send / cg_int / cg_nil precedent: `handles()` with no args). The
// dispatch arm is placed exactly where the arm stood -- after the `Str`
// unreachable arm, before the `LNot` Dyn-guarded arm -- preserving
// match order. No other arm in `cg_expr_inner` matches `Expr::Log`
// (guard uniqueness above), and no other module holds an
// `Expr::Log(b) => {` arm (audit139.py lists all 14 `Expr::Log`
// mentions in src/cg_*.rs: the only other `Expr::Log(b)` arm is the
// one-liner in cg_afill_array_builtins.rs:53, matching `&args[1]` -- a
// Call argument, never the bare `Expr::Log` node this arm matches).
// (b) `Expr::Log` payload is bool (hbc.rs enum L960: `Log(bool),`), so
// the dispatcher takes `b: &bool` -- the verbatim body derefs it
// (`if *b { 1 } else { 0 }`) and the call site passes `b: &bool`.
// (c) the dispatcher takes NO env/sigs/strs/target -- the body never
// uses them -- so none carries the `_` prefix.
// (d) exhaustivity (E0004, round-137 lesson): match arms with guards
// do not count towards exhaustivity, and no later arm matches
// `Expr::Log` (audit139.py checks the tail: no later Log arm, no
// wildcard), so a catch-all `Expr::Log(_) => unreachable!("log handled
// by cg_log"),` follows the dispatch arm -- the exact precedent of
// the `Int` catch-all added in round 137 and the `Nil` one in round
// 138. It is truly unreachable: `handles()` returns true
// unconditionally. It emits nothing: the arm can only be reached when
// the guard fails, which never happens.
// Coverage note: the arm emits `mov $1, %rax` for .T. and
// `mov $0, %rax` for .F. -- one line per logical literal. The lines
// are NOT unique in a whole .s in general (`mov $1, %rax` is also
// what cg_int emits for Int("1") and what the LAnd/LOr/Cmp arm emits
// for its materialized true), so the probes are chosen so the whole-.s
// counts are exact and mode-stable (verified on the before binary,
// both modes): log_true `mov $1, %rax`=1, log_false `mov $0, %rax`=1,
// log_local `mov $1, %rax`=1, log_eq `mov $1, %rax`=5 (3 Log + 2 Cmp
// materializations) and `mov $0, %rax`=1, log_iif `mov $0, %eax`=1 --
// the OTHER Log arm (cg_cond_jump, untouched) -- and `mov $1, %rax`=1
// (Int 1 in the IIf true branch). Probes in ~/workspace/hr-gate139/
// probes/: log_true (`? .T.`, "\n.T."), log_false (`? .F.`, "\n.F."),
// log_local (`local x := .T.` + `? x`, "\n.T."), log_eq
// (`? .T. == .T.` / `? .T. == .F.`, "\n.T.\n.F."), log_iif
// (`? IIf(.F., 1, 2)`, "\n         2" -- `? <number>` right-aligns
// in a 10-wide field, round-135 lesson).
// The next arm after the splice is printed by move139.py.

/// True for every logical literal -- exactly the original guard,
/// which is the pattern itself (`Expr::Log(b)` with no condition).
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `Str` unreachable arm, before the `LNot` Dyn-guarded arm).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for logical literals: the moved arm, verbatim -- `mov $1,
/// %rax` for .T., `mov $0, %rax` for .F.
pub(crate) fn cg_log_builtin(b: &bool, out: &mut String) {
    out.push_str(&format!("    mov ${}, %rax\n", if *b { 1 } else { 0 }));
}
