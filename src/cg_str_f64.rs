// The `str` (f64) `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 125 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-124: the code moved verbatim.
// This is the single arm L15733-15735 pre-move (3 lines, 1 name),
// confirmed by ~/workspace/hr-gate125/audit125.py -- the figure
// inherited from the round-124 note was exact.
// Separability audit (before touching anything; audit125.py): the arm
// is the only top-level arm of the `cg_expr_inner` match whose guard
// is `is_builtin(id, "str") && str_needs_f64(args, env, sigs)`.
// `str_needs_f64` (src/str_needs_f64.rs) is `args.len()==3 ||
// expr_ty(&args[0], env, sigs) == Ty::F64`: a float first argument,
// or any explicit dec argument. The other `str_needs_f64` mentions
// in src/str_needs_f64.rs (the definition) and src/cg_str_builtin_helper.rs (`cg_str_builtin`'s
// `strzero` branch) are in other functions, not this match. No
// dispatcher module claims `str` with `str_needs_f64`: the only code
// mention of `"str"` in src/cg_*.rs is cg_str_dyn.rs line 109, its
// own `handles` (the Dyn arm, which sits BEFORE this arm in match
// order and checks `expr_ty(&args[0], env, sigs) == Ty::Dyn` -- no
// overlap in practice: a Dyn first arg is taken by the Dyn arm
// first, and a 3-arg call with a Dyn first arg likewise).
// The `hb_ntos` F64 arm (L15735) also calls `cg_str_f64`, but it is
// a SEPARATE arm with its own guard (`hb_ntos` + F64 first arg) and
// stays behind; so does the `hb_ntos` Dyn arm (L15741), the
// `cg_hb_cstr` dispatcher and the generic `str`/`hb_ntos` arm
// (L15745). One dispatch arm placed exactly where the arm stood
// preserves the order (after the `cg_str_dyn` dispatcher, before the
// `hb_ntos` F64 arm), so a Dyn `str` still hits the Dyn arm first,
// a float/3-arg `str` still hits this arm, and a statically typed
// integer `str` still falls through to the generic arm -- the same
// order argument as round 122 established for `abs` vs
// `cg_num_at_builtins`.
// 0 `return` / 0 `break` / 0 `continue`; 0 closures; braces 1/1 in
// the span. The `cg_expr_inner` match DOES close as the last
// statement of the function (fn ends L15946) -- moot here anyway,
// since the body has 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so --
// like rounds 82-89, 91, 93-99, 101-104, 106-107, 109-120 and 122
// -- the dispatcher takes NO `id` parameter. But the guard ALSO
// inspects `args`/`env`/`sigs` through `str_needs_f64` (which itself
// calls `expr_ty`), so `handles` is the four-parameter `handles`:
// `handles(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig])
// -> bool`, preserving the exact guard semantics (round-114/122
// precedent for args-inspecting guards). The dispatch arm passes
// `id,args,env,sigs` to `handles`.
// (b) the body uses `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 1
// and `target` 1 times each -- every parameter is used, so NONE
// carries the `_` prefix. `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson); `handles` takes `&[Expr]`
// (round-99 precedent).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) the helper `cg_str_f64` is its own module since round 164
// (src/cg_str_f64_helper.rs) and is called module-qualified,
// exactly like `cg_str_dyn` in round 161. The predicate
// `str_needs_f64` is its own module since round 162
// (src/str_needs_f64.rs) and is called module-qualified. Only
// the one arm moves. The inverse check below proves the arm body
// appears verbatim in the module.
// (e) the module `cg_str_f64_helper` is imported via
// `use super::{...}` and the helper is called module-qualified
// (round-160 lesson (2)); `is_builtin` is imported by name
// (precedent: `cg_str_dyn` imports `cg_str_dyn`, `expr_ty` and
// `is_builtin` the same way);
// `str_needs_f64` is imported as a MODULE by the same line (text
// unchanged since round 125; round-160 lesson (2)) and only the
// call site in `handles` is module-qualified. `CgLocal`, `Expr`,
// `Sig` and `Target` likewise. `is_builtin` and `str_needs_f64`
// are used only by `handles` (the guard).
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7726 admits
// `str` with 1 to 3 arguments; `expr_ty` returns `Ty::StrOwn` for
// `str`. So the arm is exercised whenever the first argument types
// F64 or the call has 3 arguments -- in BOTH gate modes, with no
// target gate on this path.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate125/cov-before/, covcheck125.py, both modes):
// 6 probes -- f64 literal (`Str(3.14159)` -> "3.14159", 1
// `call hbc_str_f64`), f64 Var (`LOCAL f := 1.5`, `Str(f)` ->
// "1.5", 1 call, the `cg_f64_load` path), f64 width/dec
// (`Str(f, 6, 2)` -> "  1.50", 1 call), int 3-arg (`Str(5, 6, 2)`
// -> "  5.00", 1 call + 1 `cvtsi2sd %rax, %xmm0`, the non-F64
// first-arg path), negative float (`Str(-3.14159)` -> "-3.14159",
// 1 call), f64 expression (`Str(f + 1.0, 8, 2)` -> "    3.50",
// 1 call) -- plus the negative controls `LOCAL n := 42`,
// `Str(n)` -> "42" and `Str(n, 5)` -> "   42" with ZERO
// `hbc_str_f64` calls (generic arm) -- and 2 negative compile
// controls rejected with the named error (`Str(n, 1, 2, 3)`
// "`str` takes 1 to 3 arguments", `Str("hi")` "must be an integer
// or a float") -- and 7 fixtures (str-decimals/strfmt.prg 86
// calls, str-concat-assign/accumulate.prg 0, t1393/t1394/t1395/
// t1398 0 each, t1399 1).
// Marker note (rounds 108/110/114/118/123 lesson): the helper
// `cg_str_f64` emits only calls, no labels of its own, so the
// classifier counts `call hbc_str_f64`. The Dyn arm ALSO emits
// that call for a Dyn float kind, and the `hb_ntos` F64 arm also
// calls `cg_str_f64` -- so the marker only distinguishes THIS arm
// in programs with no Dyn values and no `hb_ntos` sites, which is
// true of every probe and fixture here. `StrZero` sites call
// `cg_str_f64` via `cg_str_builtin` (src/cg_str_builtin_helper.rs), not via this
// arm: strfmt.prg's pinned 86 = 81 `Str(` + 7 `StrZero(` sites
// minus the 2 two-arg int sites (`Str(-7, 1)` and
// `Str(hb_memcheck(), 3)`) that select the generic arm. Coverage
// re-verified identical on the after binary (cov-after/
// byte-identical to cov-before/, including the .run files). The
// next inline arm after the splice is printed by move125.py.
use super::{cg_str_f64_helper, is_builtin, str_needs_f64, CgLocal, Expr, Sig, Target};
/// True when `id` is the `str` builtin and the call needs the float
/// path -- exactly the original guard, verbatim: `is_builtin(id,
/// "str") && str_needs_f64(args, env, sigs)`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_str_dyn` dispatcher, before the `hb_ntos` F64 arm,
/// and before the generic `str`/`hb_ntos` arm, so a Dyn str still
/// hits the Dyn arm first and a typed integer str still falls
/// through to the generic arm).
pub(crate) fn handles(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig]) -> bool {
    is_builtin(id, "str") && str_needs_f64::str_needs_f64(args, env, sigs)
}

/// Codegen for `Str` over a float (or with an explicit dec): the
/// moved arm, verbatim. A float first argument is loaded with
/// `cg_f64_load`; any other first argument is evaluated and converted
/// with `cvtsi2sd`. Width and dec are evaluated once left to right;
/// `hbc_str_f64` applies the `Str()` sizing rules.
pub(crate) fn cg_str_f64_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_str_f64_helper::cg_str_f64(args,env,sigs,strs,out,target);
}
