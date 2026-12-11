// The `__defaultnil` / `hb_default` / `hb_defaultvalue` `Expr::Call`
// arms of `cg_expr_inner`, extracted from hbc.rs in round 121
// (2026-12-09). Split of src/hbc.rs, same method as rounds 14-120:
// the code moved verbatim.
// This is the two-arm run L15725-15726 (2 one-liner arms, 3 names),
// confirmed by ~/workspace/hr-gate121/audit121.py -- the figures
// inherited from the round-120 note were exact (L15725 `__defaultnil`
// / `hb_default`, L15726 `hb_defaultvalue`).
// Separability audit (before touching anything; audit121.py): the run
// is two adjacent one-liner arms, the only top-level arms of the
// `cg_expr_inner` match (74 arms) whose guards mention these names.
// The other mentions in hbc.rs (L6124/6132/6136/6141 type_expr
// admission, L7257/7279/7759 dyn_shape checks in other builtins,
// L13728/13729 apply_moves, L16700/16701 expr_ty, L17041 extern mask,
// L29290 inside `cg_default_setter` itself) are in other functions,
// not this match. No previous dispatcher's `handles` mentions any of
// the three names in code (checked programmatically over every
// src/cg_*.rs, comments excluded; the hits in cg_ctod.rs, cg_fclose.rs
// and friends are header comments pointing at this round). One
// dispatch arm placed exactly where the first arm stood preserves
// match order exactly (after the `cg_valtype` dispatcher, before the
// `abs` Dyn arm).
// 0 `return` / 0 `break` / 0 `continue`; 0 closures; braces 2/2 in
// the span. The `cg_expr_inner` match DOES close as the last
// statement of the function (fn ends L15950) -- moot here anyway,
// since the bodies have 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the run's first arm uses `id` once (`cg_default_setter(id,
// ...)`), so -- unlike rounds 82-89, 91, 93-99, 101-104, 106-107 and
// 109-120 -- the dispatcher DOES take `id: &str`. The second arm
// uses `id` 0 times, but the dispatcher needs `id` anyway to choose
// between the setter and the value branch, exactly as the original
// match order did (setter guard first, value guard second).
// (b) the bodies use `args` 2, `env` 1, `sigs` 1, `strs` 1, `out` 1
// and `target` 1 times each -- every parameter is used, so NONE
// carries the `_` prefix. `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson).
// (c) the bodies use bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) the helpers `cg_default_setter` and `cg_default_value` stay in
// hbc.rs (L29282 and L29253) and are called via `super::`, exactly
// like `cg_iif_tagged` / `cg_dyn_abs` / `cg_str_dyn` stayed behind
// for the earlier dispatcher rounds. Only the two one-liner arms
// move; the dispatcher body is the if/else chain over the two arm
// bodies, verbatim, in original match order. The inverse check below
// proves both arm bodies appear verbatim in the module.
// (e) `cg_default_setter`, `cg_default_value` and `is_builtin` are
// imported by name via `use super::{...}` (precedent: `cg_asc_dyn`
// imports `cg_data_value` and `expr_ty`, `cg_fclose` imports
// `cg_expr` and `expr_ty`, all the same way); `CgLocal`, `Expr`,
// `Sig` and `Target` likewise.
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L6124 admits the
// setters only under DECIMAL_LOCAL_PROFILE without threads/macros,
// with exactly 2 args, the first `@{ordinary Dyn local}` (typed,
// caller-byref, static and read-only slots are rejected by name),
// the second a typed scalar, NIL, a Dyn variable, or a nested
// `hb_defaultvalue`; L6136 admits `hb_defaultvalue` with exactly 2
// args of the same shapes. `expr_ty` at L16700/16701 returns
// `Ty::Dyn` for all three. The setter result is NIL, not the
// selected value (comment above `cg_default_setter`). `hb_default`
// stores the fallback when the kinds differ (I64/F64 normalize to
// number, Str/StrOwn to character) and keeps the slot when they
// match; `__defaultnil` stores only when the slot is NIL.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate121/cov-before/, covcheck121.py, both modes):
// 6 probes -- setter nil (`__defaultNIL(@x,7)`, x:=nil -> 7,
// `.Lds_store`/`.Lds_keep` in the .s), setter keep (x:=2 -> 2),
// hb_default mismatch (x:="keep" -> 7), hb_default keep (x:=2 ->
// 2), value (`hb_defaultValue(2,7)` -> 2, `(nil,7)` -> 7, `("a","b")`
// -> "a", `(1.5,7)` -> 1.5, `.Ldf_first`/`.Ldf_done` in the .s) and
// value-limit (Dyn array var -> "Limit: hb_defaultValue supports
// scalar values only in this increment", rc 1, `.Ldf_limit` in the
// .s) -- plus 2 negative controls (`__defaultNIL(x,7)` without `@`
// rejected with "scalar default setters require @ordinary_Dyn_local",
// `hb_defaultValue(7)` rejected with "takes exactly two arguments")
// and the 6 existing fixtures (tests/default-setters/memory.prg,
// memory-short.prg, copy-control.prg and tests/dyn-string-slice,
// dyn-string-unary, dyn-substr memory.prg), all compiling with arm
// labels in the .s and running rc 0 (memory fixtures print
// hb_memcheck 0). Coverage re-verified identical on the after binary
// (cov-after/ byte-identical to cov-before/, including the .run
// files). The next inline arm after the splice is printed by
// move121.py.
use super::{cg_default_setter, cg_default_value, is_builtin, CgLocal, Expr, Sig, Target};
/// True when `id` is one of the scalar-default names -- exactly the
/// union of the two original guards, verbatim:
/// `is_builtin(id, "__defaultnil") || is_builtin(id, "hb_default")`
/// and `is_builtin(id, "hb_defaultvalue")`.
/// Positional: the dispatcher must stay exactly where the first arm
/// stood (after the `cg_valtype` dispatcher, before the `abs` Dyn arm).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "__defaultnil") || is_builtin(id, "hb_default") || is_builtin(id, "hb_defaultvalue")
}

/// Codegen for the scalar default setters and `hb_defaultValue`
/// (oracle default-value family): `__defaultNIL(@x, fallback)` and
/// `hb_default(@x, fallback)` store the fallback in the Dyn slot when
/// it is NIL (nil-only) or when its kind differs (hb_default), and
/// `hb_defaultValue(a, b)` returns the first value when the kinds
/// match, else the fallback. The result of a setter is NIL, not the
/// selected value. Non-scalar Dyn values hit the `.Ldf_limit` /
/// `.Lds_limit` scalar-only limit at runtime.
pub(crate) fn cg_default_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if is_builtin(id, "__defaultnil") || is_builtin(id, "hb_default") {
        cg_default_setter(id,&args[0],&args[1],env,sigs,strs,out,target);
    } else {
        cg_default_value(&args[0],&args[1],env,sigs,strs,out,target);
    }
}
