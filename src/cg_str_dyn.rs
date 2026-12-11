// The `str` (Dyn) `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 124 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-123: the code moved verbatim.
// This is the single arm L15731-15733 (3 lines, 1 name), confirmed by
// ~/workspace/hr-gate124/audit124.py -- the figure inherited from the
// round-123 note was the arm's end line (L15733); the span start was
// re-measured here.
// Separability audit (before touching anything; audit124.py): the arm
// is the only top-level arm of the `cg_expr_inner` match whose guard
// is `is_builtin(id, "str") && expr_ty(&args[0], env, sigs) ==
// Ty::Dyn`. The other `is_builtin(id, "str")` mentions in hbc.rs
// (L7726 type_expr admission, L13889 apply_moves, L16048-16050
// check_str_num_args, L16807 expr_ty) are in other functions, not
// this match. NOTE: the audit's arm regex counts 73 arms with
// `=> {`, but this arm is the ONLY top-level Call arm written
// `=>{` (no space before the brace), so the true count of
// top-level Call arms is 74 -- the regex misses exactly this one.
// No dispatcher module claims "str": a code grep over src/cg_*.rs
// finds zero `"str"` mentions outside comments, so no previous
// `handles` can shadow it.
// The `str` f64 arm (L15733, `str_needs_f64`: 3 args or an F64
// first arg), the `hb_ntos` F64 arm, the `hb_ntos` Dyn arm, the
// `cg_hb_cstr` dispatcher and the generic `str`/`hb_ntos` arm
// (L15746) all sit AFTER this arm, so a Dyn `str` still hits this
// arm first, a float/3-arg `str` still falls through to the f64
// arm, and a statically typed integer `str` still falls through to
// the generic arm -- the same order argument as round 122
// established for `abs` vs `cg_num_at_builtins`. One dispatch arm
// placed exactly where the arm stood preserves it (after the
// `cg_minmax_dyn` dispatcher, before the `str` f64 arm).
// 0 `return` / 0 `break` / 0 `continue`; 0 closures; braces 1/1 in
// the span. The `cg_expr_inner` match DOES close as the last
// statement of the function (fn ends L15948) -- moot here anyway,
// since the body has 0 returns.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so --
// like rounds 82-89, 91, 93-99, 101-104, 106-107, 109-120 and 122
// -- the dispatcher takes NO `id` parameter. But the guard ALSO
// inspects `args[0]` through `expr_ty` (which itself needs `env`
// and `sigs`), so `handles` is the four-parameter `handles`:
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
// (d) the helper `cg_str_dyn` moved to its own module in round 161
// (src/cg_str_dyn_helper.rs) and is called via the module path,
// exactly like `cg_ntos_dyn` moved in round 159. Only the one arm moves.
// The inverse check below proves the arm body appears verbatim in
// the module.
// (e) `cg_str_dyn_helper`, `expr_ty` and `is_builtin` are imported by name
// via `use super::{...}` (precedent: `cg_abs_dyn` imports
// `cg_dyn_abs` and `expr_ty` the same way); `CgLocal`, `Expr`,
// `Sig`, `Target` and `Ty` likewise. `is_builtin` and
// `expr_ty`/`Ty` are used only by `handles` (the guard).
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7726 admits
// `str` with 1 to 3 arguments; `check_str_num_args` (L16046)
// admits a Dyn first argument for `str` (and sets the STR_DYN
// thread-local flag), width/dec must be I64; `expr_ty` at L16807
// returns `Ty::StrOwn` for `str`. So the arm is exercised
// whenever the first argument types Dyn -- in BOTH gate modes,
// with no target gate on this path.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate124/cov-before/, covcheck124.py, both modes):
// 8 probes -- Dyn int (`PRIVATE n := 42`, `Str(n)` -> "42", 6
// `.Lsd` label defs), Dyn float (`PRIVATE f := 1.5`, `Str(f)` ->
// "1.5", 6 defs), Dyn width (`PRIVATE n := 42`, `Str(n, 5)` ->
// "   42", 10 defs: the pad path -- a PRIVATE memvar IS owned),
// Dyn owned temp (`Str(n + 1, 5)` -> "   43", 10 defs), Dyn dec
// (`Str(f, 6, 2)` -> "  1.50", 9 defs: pad, no `.Lsdyw`), Dyn bad
// tag (`PRIVATE s := "hi"`, `Str(s)` -> "Error BASE/1099  Argument
// error: STR", rc 1, 6 defs) -- plus the negative controls `LOCAL
// n := 42`, `Str(n)` -> "42" with ZERO `.Lsd` labels (generic arm)
// and `LOCAL f := 1.5`, `Str(f)` -> "1.5" with ZERO labels (str f64
// arm) -- and 2 negative compile controls rejected with the named
// error (`Str(n, 1, 2, 3)` "`str` takes 1 to 3 arguments",
// `Str("hi")` "must be an integer or a float") -- and 4 fixtures
// (dyn-numeric-args/programs/values.prg 86 Dyn labels, 29 output
// lines; dyn-numeric-args/programs/strfx.prg 28 Dyn labels --
// width-first evaluation order and the TRY/catchable pad path;
// str-decimals/strfmt.prg 0 labels, the sibling f64 arm;
// str-concat-assign/programs/accumulate.prg 0 labels, typed).
// Label-classifier note (rounds 108/110/114/118/123 lesson):
// `.Lsdf_*` (macro-contract code, hbc.rs L16303-16325) shares the
// `.Lsd` prefix but is NOT a `cg_str_dyn` label, so the classifier
// counts only `.Lsdyn*`, `.Lsdev`, `.Lsdnp`, `.Lsdend`, `.Lsdyw`.
// The sibling arms emit NO `.Lsd` labels at all (cg_str_f64 only
// calls, the generic arm only calls, cg_ntos_dyn emits `.Lnt*`),
// so zero is a clean negative signal here. Coverage re-verified
// identical on the after binary (cov-after/ byte-identical to
// cov-before/, including the .run files). The next inline arm
// after the splice is printed by move124.py.
use super::{cg_str_dyn_helper, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `str` builtin and its first argument types as
/// `Dyn` -- exactly the original guard, verbatim: `is_builtin(id,
/// "str") && expr_ty(&args[0], env, sigs) == Ty::Dyn`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_minmax_dyn` dispatcher, before the `str` f64 arm,
/// and before the generic `str`/`hb_ntos` arm at L15746, so a Dyn
/// str still hits this arm first).
pub(crate) fn handles(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig]) -> bool {
    is_builtin(id, "str") && expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn
}

/// Codegen for `Str` over a Dyn value: the moved arm, verbatim. The
/// operand is evaluated once; width/dec run FIRST (their effects and
/// throws win over the kind error), an owned operand is protected by
/// a landing pad while they run, and an invalid kind then throws the
/// catchable type error under TRY (BASE/1099) or the plain type error
/// otherwise. Kinds 0/9/5 render (integer via `hbc_str_int_field`,
/// float via `hbc_str_f64`); any other kind is the error.
pub(crate) fn cg_str_dyn_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_str_dyn_helper::cg_str_dyn(args,env,sigs,strs,out,target);
}
