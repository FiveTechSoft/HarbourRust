// The `Expr::Nil` arm of `cg_expr_inner`, extracted from hbc.rs in
// round 138 (2026-12-09). Split of src/hbc.rs, same method as rounds
// 14-137: the code moved verbatim. This is the single arm L15624-L15627
// pre-move (4 lines: 1 guard, 2 body lines, 1 closing line), confirmed
// by ~/workspace/hr-gate138/audit138.py -- the figure inherited from the
// round-137 note (L15624 post-splice) was exact.
// Separability audit (before touching anything; audit138.py): the arm
// is a single contiguous run among the tail arms of `cg_expr_inner`,
// found by exact guard text; the guard text occurs exactly once in
// all of hbc.rs. 0 `return` / 0 `break` / 0 `continue`; ZERO closures.
// Braces 1/1 in the span: one structural pair; the comment and the
// string literal carry no braces (unlike round 137, there is no `{}` format
// placeholder here). The body uses `out` 1 time, and NONE of
// env/sigs/strs/target, no bare `e`, no `args` -- so the dispatcher
// takes only (out). Free names: none beyond the parameters (one comment
// plus one `out.push_str(...)` line with a plain string literal), so the
// module needs NO `use super::{...}` line at all.
// Forced deviations from the usual dispatcher shape:
// (a) the guard is the pattern itself -- `Expr::Nil` with no extra
// condition -- so `handles` takes NO parameters and returns true
// (cg_send / cg_int precedent: `handles()` with no args). The dispatch
// arm is placed exactly where the arm stood -- after the `Float`/
// `FloatV` unreachable arm, before the `Str` unreachable arm --
// preserving match order. No other arm in `cg_expr_inner` matches
// `Expr::Nil` (guard uniqueness above), and no other module holds an
// `Expr::Nil => {` arm (audit138.py lists all 21 `Expr::Nil` mentions
// in src/cg_*.rs: nested inspections of Call arguments, matches! tests
// and one-liner arms in other functions -- never a top-level arm
// matching the bare `Expr::Nil` node this arm matches).
// (b) `Expr::Nil` is a unit variant (hbc.rs enum L955: `Nil,`), so the
// dispatcher takes NO value parameter -- only `out: &mut String`.
// (c) the dispatcher takes NO env/sigs/strs/target -- the body never
// uses them -- so none carries the `_` prefix.
// (d) exhaustivity (E0004, round-137 lesson): match arms with guards
// do not count towards exhaustivity, and no later arm matches
// `Expr::Nil` (audit138.py checks the tail: no later Nil arm, no
// wildcard), so a catch-all `Expr::Nil => unreachable!("nil handled
// by cg_nil"),` follows the dispatch arm -- the exact precedent of
// the `Int` catch-all added in round 137. It is truly unreachable:
// `handles()` returns true unconditionally. It emits nothing: the arm
// can only be reached when the guard fails, which never happens.
// Coverage note: the arm emits the Dyn tag/payload pair
// `mov $1, %eax` / `xor %edx, %edx`. The pair is NOT unique in a
// whole .s: `mov $1, %eax` also comes from runtime helpers, and the
// main epilogue emits the identical pair right before `.Lret_main:`
// (the implicit return-NIL of main), and cg_afill_array_builtins.rs
// emits the same pair for an AFill NIL element (round-123 lesson).
// The coverage classifier therefore counts the pair only where the
// next line is NOT `.Lret_main:`, in probes that never touch AFill.
// Probes in ~/workspace/hr-gate138/probes/: nil_value (`? NIL`, 1
// pair), nil_local (`local x := NIL` + `? x`, 1 pair -- the `? x`
// loads a Var, not Nil), nil_eq (`? NIL == NIL` / `? NIL == 0`,
// 3 pairs), nil_iif (`? IIf(.T., NIL, 1)`, 1 pair).
// The next arm after the splice is printed by move138.py.

/// True for every NIL literal -- exactly the original guard,
/// which is the pattern itself (`Expr::Nil` with no condition).
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `Float`/`FloatV` unreachable arm, before the `Str`
/// unreachable arm).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for NIL literals: the moved arm, verbatim -- the Dyn
/// tag/payload pair, rax=tag, rdx=payload.
pub(crate) fn cg_nil_builtin(out: &mut String) {
    // NIL: the Dyn tag/payload pair (probe n1) - rax=tag, rdx=payload
    out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");
}
