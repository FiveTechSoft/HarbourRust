// The `hb_ntos` (Dyn) `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 127 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-126: the code moved verbatim.
// This is the single arm L15737-15739 pre-move (3 lines, 1 name),
// confirmed by ~/workspace/hr-gate127/audit127.py -- the figure
// inherited from the round-126 note was exact.
// Separability audit (before touching anything; audit127.py): the arm
// is the only top-level arm of the `cg_expr_inner` match whose guard
// is `is_builtin(id, "hb_ntos") && expr_ty(&args[0], env, sigs) ==
// Ty::Dyn`. The other `hb_ntos` mentions in hbc.rs are in other
// functions (the checker admission L7738, `cg_ntos_dyn` L16095,
// `expr_ty` L16801) or in the sibling arms of this same match (the
// `hb_ntos` F64 dispatcher L15736, the generic `str`/`hb_ntos` arm
// L15741). The only other CODE mention of `"hb_ntos"` in src/cg_*.rs
// is the F64 dispatcher's `handles` (cg_hb_ntos_f64.rs L108), whose
// guard requires `Ty::F64` -- disjoint from this arm's `Ty::Dyn`, so
// no overlap. One dispatch arm placed exactly where the arm stood
// preserves the order (after the `cg_hb_ntos_f64` dispatcher, before
// the `cg_hb_cstr` dispatcher and the generic `str`/`hb_ntos` arm),
// so a float `hb_ntos` still hits the F64 arm first, a Dyn `hb_ntos`
// still hits this arm, and a statically typed integer `hb_ntos`
// still falls through to the generic arm -- the same order argument
// as round 122 established for `abs` vs `cg_num_at_builtins`.
// 0 `return` / 0 `break` / 0 `continue`; 0 closures; braces 1/1 in
// the span. The `cg_expr_inner` match DOES close as the last
// statement of the function (fn ends L15942) -- moot here anyway,
// since the body has 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so --
// like rounds 82-89, 91, 93-99, 101-104, 106-107, 109-120 and 122
// -- the dispatcher takes NO `id` parameter. But the guard ALSO
// inspects `args`/`env`/`sigs` through `expr_ty`, so `handles` is
// the four-parameter `handles`: `handles(id: &str, args: &[Expr],
// env: &[CgLocal], sigs: &[Sig]) -> bool`, preserving the exact
// guard semantics (round-114/122 precedent for args-inspecting
// guards). The dispatch arm passes `id,args,env,sigs` to `handles`.
// (b) the body uses `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 1
// and `target` 1 times each -- every parameter is used, so NONE
// carries the `_` prefix. `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson); `handles` takes `&[Expr]`
// (round-99 precedent).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) the helper `cg_ntos_dyn` moved whole to
// src/cg_ntos_dyn_helper.rs in round 159 (2026-12-10) and is called
// via that module path, exactly like `cg_dyn_abs` stayed behind in
// round 122 and `cg_str_dyn` in round 124. Only the one arm moved.
// The inverse check below proves the arm body appears verbatim in
// the module.
// (e) the helper module `cg_ntos_dyn_helper`, `expr_ty` and
// `is_builtin` are imported by name via `use super::{...}`
// (precedent: `cg_str_dyn` imports `cg_str_dyn`, `expr_ty` and
// `is_builtin` the same way); `CgLocal`,
// `Expr`, `Sig`, `Target` and `Ty` likewise -- `Ty` because
// `handles` itself compares against `Ty::Dyn` (precedent:
// `cg_abs_dyn`, `cg_str_dyn`, `cg_minmax_dyn` import `Ty` the same
// way). `expr_ty` and `is_builtin` are used only by `handles` (the
// guard).
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7738 admits
// `hb_ntos` with exactly 1 argument of type I64 | F64 | Dyn;
// `expr_ty` returns `Ty::StrOwn` for `hb_ntos`. So the arm is
// exercised whenever the first argument types Dyn -- in BOTH gate
// modes, with no target gate on this path. The helper dispatches on
// the runtime payload tag: tag 0/9 int (`.Lnti`, `hbc_str_int_plain`),
// tag 5 float (`.Lntf`, `hbc_float_unpack` + `hbc_str_f64` +
// `hbc_trim` + `hbc_freestr`), any other tag jumps to the plain
// `hbc_type_error` (`.Lntd` joins the two good paths).
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate127/cov-before/, covcheck127.py, both modes):
// 7 probes -- Dyn int (`PRIVATE n := 42`, `hb_ntos(n)` -> "42", 1
// `.Lnti`/`.Lntf`/`.Lntd` each), Dyn float (`PRIVATE f := 1.5` ->
// "1.5"), Dyn bad tag (`PRIVATE s := "hi"` -> "Type error: NIL used
// as a number" + Callstack, rc 1), Dyn via function return
// (`hb_ntos(GetN())` -> "42" and `hb_ntos(GetF())` -> "1.5", the
// untyped function returning a PRIVATE memvar) -- plus the negative
// controls `LOCAL n := 42` -> "42" and `LOCAL f := 1.5` -> "1.5"
// with ZERO `.Lnt*` labels (generic and F64 arms) and 2 negative
// compile controls rejected with the named error (`hb_ntos(n, 2)`
// "`hb_ntos` takes one argument in this increment", `hb_ntos("hi")`
// "`hb_ntos` expects a numeric argument in this increment") -- plus
// 4 fixtures (c2-hbntos.prg 0 trim / 0 `.Lnt*`, round_probes_
// owned.prg 3 trim / 6 str_f64 / 0 `.Lnt*`, round_probes_fixes.prg
// 2 trim / 6 str_f64 / 2 `.Lntf`/`.Lnti`/`.Lntd`, val_spec_adapted.
// prg 15 trim / 198 str_f64 / 1 `.Lntf`/`.Lnti`/`.Lntd`, runs rc 1
// by design: after 50 passing cases it hits the documented "Limit:
// Val() of a number with an integer part above 2^53", line 383).
// Marker note (rounds 108/110/114/118/123 lesson): the marker is
// the `.Lnt*` labels -- unique to `cg_ntos_dyn` (grep over
// src/*.rs: no other emitter). All three branch labels are emitted
// in the .s for every Dyn site whatever the runtime tag is, so
// label counts pin the ARM while the runtime stdout/rc pin the
// BRANCH taken (int vs float vs bad tag). `call hbc_trim` / `call
// hbc_str_f64` are emitted by the float-branch code, statically
// present for every Dyn site, so they are asserted as present (1
// each) for Dyn probes, not as branch discriminators.
// Correction against the .s (found while writing the probes): a Dyn
// EXPRESSION argument does NOT hit this arm -- `hb_ntos(n + 1)`
// with `PRIVATE n` goes to the GENERIC arm (`hrmacro_lookup` +
// `hbc_dyn_to_i64` + `hbc_str_int_plain`): `expr_ty` of the `Bin`
// is I64, not Dyn, because the `+` on Dyn operands is codegenned
// with the operands converted to i64 first. And `hb_ntos(f * 2)`
// is a compile rejection ("`*` on a Dyn value outside a Dyn-aware
// consumer is a covered LIMIT (FD1)"). So the expression probes
// were replaced by the function-return probes above, which DO hit
// the Dyn arm. `hb_ntos(iif(.T., n, 0))` is also a compile
// rejection (mixed-type iif), and array elements must be integers
// or logicals in this increment, so neither is a Dyn-expression
// route either. Coverage re-verified identical on the after binary
// (cov-after/ byte-identical to cov-before/, including the .run
// files). The next inline arm after the splice is printed by
// move127.py.
use super::{cg_ntos_dyn_helper, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `hb_ntos` builtin and the first argument
/// types Dyn -- exactly the original guard, verbatim:
/// `is_builtin(id, "hb_ntos") && expr_ty(&args[0], env, sigs) ==
/// Ty::Dyn`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_hb_ntos_f64` dispatcher, before the `cg_hb_cstr`
/// dispatcher and the generic `str`/`hb_ntos` arm, so a float
/// `hb_ntos` still hits the F64 arm first and a typed integer
/// `hb_ntos` still falls through to the generic arm).
pub(crate) fn handles(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig]) -> bool {
    is_builtin(id, "hb_ntos") && expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn
}

/// Codegen for `hb_ntos` over a Dyn value: the moved arm, verbatim.
/// The helper dispatches on the runtime payload tag (int `.Lnti`,
/// float `.Lntf`, other tags the plain type error) and renders the
/// trimmed `Str()` default image.
pub(crate) fn cg_ntos_dyn_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_ntos_dyn_helper::cg_ntos_dyn(&args[0],env,sigs,strs,out,target);
}
