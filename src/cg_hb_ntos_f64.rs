// The `hb_ntos` (F64) `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 126 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-125: the code moved verbatim.
// This is the single arm L15735-15740 pre-move (6 lines, 1 name),
// confirmed by ~/workspace/hr-gate126/audit126.py -- the figure
// inherited from the round-125 note was exact.
// Separability audit (before touching anything; audit126.py): the arm
// is the only top-level arm of the `cg_expr_inner` match whose guard
// is `is_builtin(id, "hb_ntos") && expr_ty(&args[0], env, sigs) ==
// Ty::F64`. The other `hb_ntos` mentions in hbc.rs are in other
// functions (the checker admission L7737, `cg_ntos_dyn` L16095,
// `expr_ty` L16805) or in the sibling arms of this same match (the
// `hb_ntos` Dyn arm L15737, the generic `str`/`hb_ntos` arm L15741).
// No dispatcher module claims `hb_ntos`: zero code mentions of
// `"hb_ntos"` in src/cg_*.rs. One dispatch arm placed exactly where
// the arm stood preserves the order (after the `cg_str_f64`
// dispatcher, before the `hb_ntos` Dyn arm, the `cg_hb_cstr`
// dispatcher and the generic `str`/`hb_ntos` arm), so a Dyn `hb_ntos`
// still hits the Dyn arm first, a float `hb_ntos` still hits this
// arm, and a statically typed integer `hb_ntos` still falls through
// to the generic arm -- the same order argument as round 122
// established for `abs` vs `cg_num_at_builtins`.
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
// (b) the body uses `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 2
// and `target` 1 times each -- every parameter is used, so NONE
// carries the `_` prefix. `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson); `handles` takes `&[Expr]`
// (round-99 precedent).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) the helper `cg_str_f64` is its own module since round 164
// (src/cg_str_f64_helper.rs) and is called module-qualified,
// exactly like `cg_str_dyn` in round 161. Only the one arm moves.
// The inverse check below proves the arm body appears verbatim in
// the module.
// (e) the module `cg_str_f64_helper` is imported via
// `use super::{...}` and the helper is called module-qualified
// (round-160 lesson (2)); `expr_ty` and `is_builtin` are imported
// by name (precedent: `cg_str_dyn` imports `cg_str_dyn`, `expr_ty`
// and `is_builtin` the same way); `CgLocal`,
// `Expr`, `Sig`, `Target` and `Ty` likewise -- `Ty` because
// `handles` itself compares against `Ty::F64` (precedent:
// `cg_abs_dyn`, `cg_str_dyn`, `cg_minmax_dyn` import `Ty` the same
// way). `expr_ty` and `is_builtin` are used only by `handles` (the
// guard).
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7737 admits
// `hb_ntos` with exactly 1 argument of type I64 | F64 | Dyn;
// `expr_ty` returns `Ty::StrOwn` for `hb_ntos`. So the arm is
// exercised whenever the first argument types F64 -- in BOTH gate
// modes, with no target gate on this path.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate126/cov-before/, covcheck126.py, both modes):
// 8 probes -- f64 literal (`hb_ntos(3.14159)` -> "3.14159", 1
// `call hbc_trim` + 1 `call hbc_str_f64`), f64 Var (`LOCAL f :=
// 1.5`, `hb_ntos(f)` -> "1.5", 1 trim), negative float
// (`hb_ntos(-2.5)` -> "-2.5", 1 trim), f64 expression (`hb_ntos(f
// + 1.0)` -> "2.5", 1 trim) -- plus the negative controls `LOCAL n
// := 42`, `hb_ntos(n)` -> "42" with ZERO trim/str_f64 calls
// (generic arm) and 2 negative compile controls rejected with the
// named error (`hb_ntos(n, 2)` "`hb_ntos` takes one argument in
// this increment", `hb_ntos("hi")` "expects a numeric argument")
// -- plus the Dyn controls `PRIVATE d := 1.5` / `PRIVATE n := 42`
// (Dyn arm: `.Lntf`/`.Lnti` labels present, 1 each) and the Dyn
// bad-tag probe (`PRIVATE s := "hi"` -> "Type error: NIL used as a
// number" + Callstack, rc 1) -- and 4 fixtures (c2-hbntos.prg 0
// trim, round_probes_owned.prg 3 trim / 6 str_f64, round_probes_
// fixes.prg 2 trim / 6 str_f64 / 2 `.Lntf`, val_spec_adapted.prg 15
// trim / 198 str_f64 / 1 `.Lntf`, runs rc 1 by design: after 50
// passing cases it hits the documented "Limit: Val() of a number
// with an integer part above 2^53", line 383).
// Marker note (rounds 108/110/114/118/123 lesson): the marker is
// `call hbc_trim` -- the generic arm calls `hbc_str_int_plain`
// and emits no trim. But the Dyn arm's float branch ALSO trims, so
// trim alone does not distinguish THIS arm from the Dyn arm in
// programs with Dyn values; the Dyn probes are pinned by their
// `.Lntf`/`.Lnti` labels instead. `call hbc_freestr` is NOT a clean
// marker (5 in the F64 probes -- the arm emits 1, the `?` output
// path the rest -- and 12 in the Dyn probes, from
// `cg_dyn_stack_release`). val_spec_adapted's 17 `hb_ntos` sites
// reconcile as 2 int (generic) + 14 F64 (10 float literals + 3
// divisions + `Sqrt(2)`) + 1 Dyn (`Show`'s untyped parameter `r`);
// trim = 14 + 1 = 15. Coverage re-verified identical on the after
// binary (cov-after/ byte-identical to cov-before/, including the
// .run files). The next inline arm after the splice is printed by
// move126.py.
use super::{cg_str_f64_helper, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `hb_ntos` builtin and the first argument
/// types F64 -- exactly the original guard, verbatim:
/// `is_builtin(id, "hb_ntos") && expr_ty(&args[0], env, sigs) ==
/// Ty::F64`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_str_f64` dispatcher, before the `hb_ntos` Dyn arm,
/// the `cg_hb_cstr` dispatcher and the generic `str`/`hb_ntos` arm,
/// so a Dyn `hb_ntos` still hits the Dyn arm first and a typed
/// integer `hb_ntos` still falls through to the generic arm).
pub(crate) fn handles(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig]) -> bool {
    is_builtin(id, "hb_ntos") && expr_ty::expr_ty(&args[0], env, sigs) == Ty::F64
}

/// Codegen for `hb_ntos` over a float: the moved arm, verbatim. The
/// `Str()` default image of the float is produced with `cg_str_f64`
/// and then trimmed with `hbc_trim`; the untrimmed string is freed
/// with `hbc_freestr`.
pub(crate) fn cg_hb_ntos_f64_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // hb_ntos of a float (clean-room Round increment): the Str()
    // default image with spaces trimmed.
    cg_str_f64_helper::cg_str_f64(args,env,sigs,strs,out,target);
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $3, %edx\n    call hbc_trim\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
}
