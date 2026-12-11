// The `abs` (Dyn) `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 122 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-121: the code moved verbatim.
// This is the single arm L15727-15729 (3 lines, 1 name), confirmed
// by ~/workspace/hr-gate122/audit122.py -- the figure inherited from
// the round-121 note was exact.
// Separability audit (before touching anything; audit122.py): the arm
// is the only top-level arm of the `cg_expr_inner` match (73 arms)
// whose guard mentions "abs". The other `is_builtin(id, "abs")`
// mentions in hbc.rs (L7711 type_expr admission, L13814 apply_moves,
// L16772 expr_ty) are in other functions, not this match.
// `cg_num_at_builtins` DOES mention "abs" in code (its non-Dyn arm,
// `} else if is_builtin(id,"abs") {`): that dispatcher's arm sits at
// L15875, AFTER this arm, so a Dyn abs still hits this arm first and
// a statically typed abs still falls through to the num/at arm -- the
// round-58 audit already established this order, and one dispatch arm
// placed exactly where the arm stood preserves it (after the
// `cg_default_builtins` dispatcher, before the `min`/`max` Dyn arm).
// 0 `return` / 0 `break` / 0 `continue`; 0 closures; braces 1/1 in
// the span. The `cg_expr_inner` match DOES close as the last
// statement of the function (fn ends L15950) -- moot here anyway,
// since the body has 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-120 -- the
// dispatcher takes NO `id` parameter. But unlike all previous
// dispatchers except round 114, the guard ALSO inspects `args[0]`
// through `expr_ty` (which itself needs `env` and `sigs`), so
// `handles` is a four-parameter `handles`: `handles(id: &str, args:
// &[Expr], env: &[CgLocal], sigs: &[Sig]) -> bool`, preserving the
// exact guard semantics (round-114 precedent for args-inspecting
// guards, extended to `env`/`sigs` because `expr_ty` takes them; the
// `&&` needs no parentheses in `if` position, round-55 lesson). The
// dispatch arm passes `id,args,env,sigs` to `handles`.
// (b) the body uses `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 1 and
// `target` 1 times each -- every parameter is used, so NONE carries
// the `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
// (round-76 lesson); `handles` takes `&[Expr]` (round-99 precedent).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) the helper `cg_dyn_abs` stays in hbc.rs (L29185) and is called
// via `super::`, exactly like `cg_default_setter` /
// `cg_default_value` stayed behind in round 121 and `cg_iif_tagged`
// / `cg_str_dyn` in earlier rounds. Only the one arm moves. The
// inverse check below proves the arm body appears verbatim in the
// module.
// (e) `cg_dyn_abs`, `expr_ty` and `is_builtin` are imported by name
// via `use super::{...}` (precedent: `cg_asc_dyn` imports
// `cg_data_value` and `expr_ty`, `cg_fclose` imports `cg_expr` and
// `expr_ty`, all the same way); `CgLocal`, `Expr`, `Sig`, `Target`
// and `Ty` likewise. `is_builtin` and `expr_ty`/`Ty` are used only
// by `handles` (the guard).
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7711 admits `abs`
// with exactly one argument; a numeric argument types I64/F64/
// NumLocal/Dyn and the result type is preserved. `expr_ty` at L16772
// returns the operand type for `abs`. So the arm is exercised
// whenever the operand types Dyn -- in BOTH gate modes, with no
// target gate on this path.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate122/cov-before/, covcheck122.py, both modes):
// 4 probes -- Dyn int (`PRIVATE n := -5`, `Abs(n)` -> 5), Dyn float
// (`PRIVATE f := -1.5`, `Abs(f)` -> 1.5), Dyn bad tag (`PRIVATE s :=
// "hi"`, `Abs(s)` -> "Error BASE/1089  Argument error: ABS", rc 1,
// the `.Lab_e` branch) -- all with the `.Lab_i`/`.Lab_f`/`.Lab_e`
// labels in the .s (emitted only by `cg_dyn_abs`) -- plus the
// negative control `LOCAL n := -5`, `Abs(n)` -> 5 with ZERO `.Lab_`
// labels, proving it selects the `cg_num_at_builtins` arm instead --
// and the 3 existing fixtures (`tests/dyn-dyn-plus/context/c2-abs.prg`
// 1 site, `tests/dyn-numeric-args/programs/values.prg` 17 sites,
// `tests/rt2/o_abs.prg` 1 site, an RT-2 error-expectation fixture
// whose rc 1 / empty stdout / stderr byte-identical to `o_abs.err`
// is the EXPECTED outcome, not a failure: `Abs(NIL)` hits the same
// `.Lab_e` branch). Coverage re-verified identical on the after
// binary (cov-after/ byte-identical to cov-before/, including the
// .run files). The next inline arm after the splice is printed by
// move122.py.
use super::{cg_dyn_abs, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `abs` builtin and its first argument types as
/// `Dyn` -- exactly the original guard, verbatim: `is_builtin(id,
/// "abs") && expr_ty(&args[0], env, sigs) == Ty::Dyn`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_default_builtins` dispatcher, before the `min`/
/// `max` Dyn arm, and before the `cg_num_at_builtins` dispatcher at
/// L15875, so a Dyn abs still hits this arm first).
pub(crate) fn handles(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig]) -> bool {
    is_builtin(id, "abs") && expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn
}

/// Codegen for `Abs` over a Dyn value: the moved arm, verbatim. The
/// operand is an owned snapshot (released here); an integer tag stays
/// an integer, a float payload becomes a fresh owned heap float with
/// the same metadata, and any other tag is a clean type error
/// (`jmp hbc_type_error` via `.Lab_e`).
pub(crate) fn cg_abs_dyn_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_dyn_abs(&args[0],env,sigs,strs,out,target);
}
