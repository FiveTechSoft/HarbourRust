// The `Expr::Int` arm of `cg_expr_inner`, extracted from hbc.rs in
// round 137 (2026-12-09). Split of src/hbc.rs, same method as rounds
// 14-136: the code moved verbatim. This is the single arm L15620-L15622
// pre-move (3 lines: 1 guard, 1 body line, 1 closing line), confirmed
// by ~/workspace/hr-gate137/audit137.py -- the figure inherited from
// the round-136 note (L15620) was exact.
// Separability audit (before touching anything; audit137.py): the arm
// is a single contiguous run among the tail arms of `cg_expr_inner`,
// found by exact guard text; the guard text occurs exactly once in
// all of hbc.rs. 0 `return` / 0 `break` / 0 `continue`; ZERO closures.
// Braces 2/2 in the span: one structural pair (guard + close) plus
// the `{}` placeholder in the format string `mov ${}, %rax`. The body
// uses `out` 1 and `v` 1 times, and NONE of env/sigs/strs/target, no
// bare `e`, no `args` -- so the dispatcher takes only (v, out). Free
// names: none beyond the parameters (one `out.push_str(&format!(...))`
// line; `format!` needs no import, `String`/`&str` are prelude), so
// the module needs NO `use super::{...}` line at all.
// Forced deviations from the usual dispatcher shape:
// (a) the guard is the pattern itself -- `Expr::Int(v)` with no extra
// condition -- so `handles` takes NO parameters and returns true
// (cg_send precedent: `handles()` with no args). The dispatch arm is
// placed exactly where the arm stood -- after the `FuncRef`
// unreachable arm, before the `Float`/`FloatV` unreachable arm --
// preserving match order. No other arm in `cg_expr_inner` matches
// `Expr::Int` (guard uniqueness above), and every other `Expr::Int`
// mention in src/cg_*.rs is a nested inspection of a Call argument
// or a Bin operand inside a Call-arm body (audit137.py lists all
// 21); those arms match `Expr::Call`, never the bare `Expr::Int`
// node this arm matches.
// (b) `Expr::Int` payload is `String` (hbc.rs enum), so the
// dispatcher takes `v: &str`; the call site passes `v: &String` and
// deref-coerces. No `&String` needed here: the verbatim body only
// formats `v`, it never clones it into a key (round-136 lesson).
// (c) the dispatcher takes NO env/sigs/strs/target -- the body never
// uses them -- so none carries the `_` prefix.
// (d) exhaustivity (E0004, found by the first build of this round):
// match arms with guards do not count towards exhaustivity, and no
// later arm matches `Expr::Int`, so the guarded dispatch arm alone
// leaves `&Expr::Int(_)` uncovered. A catch-all
// `Expr::Int(_) => unreachable!("int handled by cg_int"),` follows
// the dispatch arm -- the exact precedent of the `Send` catch-all
// (`Expr::Send(_, _, _) => unreachable!("send handled by cg_send")`)
// that follows the `cg_send` dispatch arm. It is truly unreachable:
// `handles()` returns true unconditionally. It emits nothing: the
// arm can only be reached when the guard fails, which never happens.
// The next arm after the splice is printed by move137.py.
// compiler-folded ones -- `424242 + 1` folds to `Expr::Int("424243")`
// and emits `mov $424243, %rax` through this arm (verified on the
// before binary). Probes in ~/workspace/hr-gate137/probes/:
// int_value (`? 424242`, source literal), int_expr (`? 424242 + x`,
// Bin operand, not foldable), int_fold (`? 424242 + 1`, folded
// literal), int_neg (`? -7`, negative literal).
// The next arm after the splice is printed by move137.py.

/// True for every integer literal -- exactly the original guard,
/// which is the pattern itself (`Expr::Int(v)` with no condition).
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `FuncRef` unreachable arm, before the `Float`/`FloatV`
/// unreachable arm).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for integer literals: the moved arm, verbatim -- load the
/// literal text into %rax.
pub(crate) fn cg_int_builtin(v: &str, out: &mut String) {
    out.push_str(&format!("    mov ${}, %rax\n", v));
}
