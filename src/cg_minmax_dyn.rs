// The `min`/`max` (Dyn) `Expr::Call` arm of `cg_expr_inner`,
// extracted from hbc.rs in round 123 (2026-12-09). Split of src/hbc.rs,
// same method as rounds 14-122: the code moved verbatim.
// This is the single arm L15729-15731 (3 lines, 2 names), confirmed by
// ~/workspace/hr-gate123/audit123.py -- the figure inherited from the
// round-122 note was exact.
// Separability audit (before touching anything; audit123.py): the arm
// is the only top-level arm of the `cg_expr_inner` match (73 arms)
// whose guard mentions "min" or "max". The other
// `is_builtin(id, "min")` / `is_builtin(id, "max")` mentions in hbc.rs
// (L6186 type_expr admission, L13734 apply_moves, L15022/L15024
// fold_int constant folding, L15101/L15107 cg_expr, L16708 expr_ty)
// are in other functions, not this match.
// `cg_bit_misc_builtins` DOES handle non-Dyn min/max (its `} else if
// is_builtin(id, "min") || is_builtin(id, "max") {` chain): that
// dispatcher's arm sits at L15894, AFTER this arm, so a Dyn min/max
// still hits this arm first and a statically typed min/max still
// falls through to the bit_misc arm -- the same order argument as
// round 122 established for `abs` vs `cg_num_at_builtins`. One
// dispatch arm placed exactly where the arm stood preserves it
// (after the `cg_abs_dyn` dispatcher, before the `str` Dyn arm).
// 0 `return` / 0 `break` / 0 `continue`; 0 closures; braces 1/1 in
// the span. The `cg_expr_inner` match DOES close as the last
// statement of the function (fn ends L15949) -- moot here anyway,
// since the body has 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ONE time (`is_builtin(id, "max")` chooses
// the comparison direction), so -- like round 121 -- the dispatcher
// takes an `id` parameter.
// (b) the guard ALSO inspects the whole call expression through
// `expr_ty(e, env, sigs)` (which itself needs `env` and `sigs`), so
// `handles` is the FIRST five-parameter `handles`:
// `handles(id: &str, args: &[Expr], e: &Expr, env: &[CgLocal],
// sigs: &[Sig]) -> bool`, preserving the exact guard semantics
// (round-114 precedent for args/env/sigs-inspecting guards,
// extended to `e` because `expr_ty` is called on the whole call;
// round 120 already passed `e` to a dispatcher builtin, but this is
// the first `handles` that needs it). The dispatch arm passes
// `id,args,e,env,sigs` to `handles`.
// (c) the parentheses around the `||` in the guard are SEMANTICALLY
// required (`&&` binds tighter than `||`), so they stay in `handles`
// verbatim -- `unused_parens` does not fire for required parens
// (round-55 lesson: only gratuitous parens in `if` position warn).
// (d) the body uses `args` 2, `env` 1, `sigs` 1, `strs` 1, `out` 1 and
// `target` 1 times each -- every parameter is used, so NONE carries
// the `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
// (round-76 lesson); `handles` takes `&[Expr]` (round-99 precedent).
// (e) the body uses bare `e` ZERO times, so the dispatcher builtin
// needs NO extra `e` parameter (round-77/79/80/84 lesson) -- only
// `handles` takes `e`.
// (f) the helper `cg_dyn_minmax` stays in hbc.rs (L29207) and is
// called via `super::`, exactly like `cg_dyn_abs` stayed behind in
// round 122 and `cg_default_setter` / `cg_default_value` in round
// 121. Only the one arm moves. The inverse check below proves the
// arm body appears verbatim in the module.
// (g) `cg_dyn_minmax`, `expr_ty` and `is_builtin` are imported by
// name via `use super::{...}` (precedent: `cg_abs_dyn` imports
// `cg_dyn_abs` and `expr_ty` the same way); `CgLocal`, `Expr`, `Sig`,
// `Target` and `Ty` likewise. `expr_ty`/`Ty` are used only by
// `handles` (the guard).
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L6186 admits
// `min`/`max` with exactly two arguments; a numeric Dyn on either
// side makes the result `Ty::Dyn` (a numeric Dyn on either side: the
// comparison is by kind at run time and the result is the chosen
// operand as a Dyn cell), and mixed numeric types also type Dyn.
// `expr_ty` at L16708 returns `Ty::Dyn` when either argument types
// Dyn or the types are mixed. So the arm is exercised whenever the
// call types Dyn -- in BOTH gate modes, with no target gate on this
// path. Mixed typed args (e.g. `Min(1, 1.0)`) ALSO hit this arm:
// `minmax_mixed_tys` makes them Dyn.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate123/cov-before/, covcheck123.py, both modes):
// 7 probes -- Dyn int min (`PRIVATE a := 3, b := 7`, `Min(a, b)` ->
// 3), Dyn int max (`Max(a, b)` -> 7), Dyn float (`PRIVATE x := 1.5,
// y := 2.5`, `Min(x, y)` -> 1.5, the double path), Dyn mixed
// (`PRIVATE a := 3, x := 1.5`, `Min(a, x)` -> 1.5), Dyn bool and Dyn
// string bad tags (`PRIVATE t := .T., f := .F.`, `Min(t, f)` and
// `PRIVATE s := "hi"`, `Min(s, 1)` -> "Type error: NIL used as a
// number", rc 1) -- all with the 13 Dyn-specific `.Lmm_` label
// definitions in the .s (emitted only by `cg_dyn_minmax`) -- plus the
// negative control `LOCAL a := 3, b := 7`, `Min(a, b)` -> 3 with ZERO
// Dyn-specific labels, proving it selects the `cg_bit_misc_builtins`
// arm instead -- and 8 existing fixtures (mixed-minmax/memory.prg 4
// sites = 52 labels, dyn-numeric-args/programs/values.prg 30 sites =
// 390, dyn-numeric-args/programs/throws.prg 2 sites = 26,
// rt2/o_max.prg 1 site = 13, an RT-2 error-expectation fixture whose
// rc 1 / empty stdout / stderr byte-identical to `o_max.err` is the
// EXPECTED outcome, not a failure: `Max(NIL, 1)` hits the arm,
// t1068_minmax_mixed_neg.prg 1 site = 13, `Min(1, 1.0)` -> 1,
// fd1/ok/h10_dynarg_ik12.prg and h10_dynarg_im7.prg 1 site each = 13,
// val-local-store/retag.prg 2 sites = 26). Coverage re-verified
// identical on the after binary (cov-after/ byte-identical to
// cov-before/, including the .run files).
// Classifier correction (rounds 108/110/114/118 lesson, applied
// here): the non-Dyn bit_misc arm ALSO emits `.Lmm_done` /
// `.Lmm_first` (src/cg_bit_misc_builtins.rs:98,105), so a first pass
// counting every `.Lmm_` label misclassified typed fixtures (t1066,
// hk473, hk474, t1067: 12 `.Lmm_` defs, all done/first) as Dyn
// coverage. The classifier counts only the 13 Dyn-specific labels
// (eval, chk, af, ai, ad, bf, bi, bd, dbl, second, err, catch, end);
// one Dyn site emits exactly 13. The next inline arm after the
// splice is printed by move123.py.
use super::{cg_dyn_minmax, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `min`/`max` builtin, it takes exactly two
/// arguments, and the whole call types as `Dyn` -- exactly the
/// original guard, verbatim: `(is_builtin(id, "min") ||
/// is_builtin(id, "max")) && args.len() == 2 &&
/// expr_ty(e, env, sigs) == Ty::Dyn`. The parentheses around the
/// `||` are required (`&&` binds tighter than `||`).
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_abs_dyn` dispatcher, before the `str` Dyn arm, and
/// before the `cg_bit_misc_builtins` dispatcher at L15894, so a Dyn
/// min/max still hits this arm first).
pub(crate) fn handles(id: &str, args: &[Expr], e: &Expr, env: &[CgLocal], sigs: &[Sig]) -> bool {
    (is_builtin(id, "min") || is_builtin(id, "max")) && args.len() == 2 && expr_ty::expr_ty(e, env, sigs) == Ty::Dyn
}

/// Codegen for `Min`/`Max` over Dyn values: the moved arm, verbatim.
/// Both operands become owned snapshots (left to right); integer tags
/// compare as integers, float tags as doubles (NaN loses to the
/// second operand), and any other tag is a clean type error
/// (`jmp hbc_type_error` via `.Lmm_err`); the result is the chosen
/// operand's Dyn cell.
pub(crate) fn cg_minmax_dyn_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_dyn_minmax(is_builtin(id,"max"),&args[0],&args[1],env,sigs,strs,out,target);
}
