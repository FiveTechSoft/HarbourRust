// The `__mvexist` `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 118 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-117: the code moved verbatim.
// This is the single arm L15966-15971 (6 lines), confirmed
// by ~/workspace/hr-gate118/audit118.py -- the figure inherited from
// the round-117 note was exact.
// Separability audit (before touching anything; audit118.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (83 arms), filtered by the exact guard text
// `Expr::Call(id,args) if id=="__mvexist"=>{`. The other `__mvexist`
// mentions in hbc.rs (L7372 type_expr, L13920 apply_moves, L16863
// expr_ty) are in other functions, not this match (L7374 is only the
// `__mvExist` error string inside the type_expr check). No other
// dispatcher's `handles` mentions the name (checked programmatically
// over every src/*.rs; the hits in cg_mvput.rs are comments pointing
// at this round). One dispatch arm placed exactly where it stood
// preserves match order exactly. 0 `return` / 0 `break` / 0 `continue`;
// brace balance 2/2 (1/1 in the body); no nested fns; no
// `process::exit`; ZERO closures in the body (the `matches!` in the
// `let temp` line is a macro, round-109 lesson, and the `&&` there is
// a logical AND in an expression, not a closure -- round-105 lesson).
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16058, fn L16059, per audit118.py) -- moot
// here anyway, since the body has 0 returns. The name `cg_mvexist`
// has no double underscore, so no round-98 `non_snake_case` hazard.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-117 -- the
// dispatcher takes NO `id` parameter. The guard inspects ONLY `id`
// (`id=="__mvexist"`), so `handles` is the plain one-parameter form:
// `handles(id: &str) -> bool` (round-115 precedent).
// (b) the body uses `args` 3, `env` 2, `sigs` 2, `strs` 1, `out` 4 and
// `target` 1 times -- every parameter is used, so NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) body indent histogram {12: 4}: all 4 body lines start with 12
// spaces, so the dedent strips the usual 8 spaces per line (12 -> 4,
// the function-body level). The inverse check below proves 0 lines
// different.
// (e) `cg_value`, `cg_memvar_context` and `expr_ty` are imported by
// name via `use super::{...}` (precedent: `cg_asc_dyn` imports
// `cg_data_value` and `expr_ty`, `cg_fclose` imports `cg_expr` and
// `expr_ty`, all the same way); `CgLocal`, `Expr`, `Sig`, `Target`
// and `Ty` likewise.
// Reachability note (verified against the checker before writing
// this, round-102 lesson): `type_expr` at hbc.rs L7372 admits
// `__mvexist` with exactly one argument of type Str|StrOwn -- a Dyn
// argument is a compile error (unlike `__mvput`, which admits Dyn) --
// and returns `Ok(Ty::Bool)`; `expr_ty` at L16863 returns `Ty::Bool`.
// So this arm is reached exactly when the argument types `Ty::Str`
// or `Ty::StrOwn`, and `temp` is exactly the StrOwn non-Var case.
// Coverage on the before binary BEFORE the move
// (~/workspace/hr-gate118/cov-before/, covcheck118.py, all rc 0 in
// both modes, one probe per dimension): temp (`__mvExist("ab"+"cd")`
// -> .F., `call hbc_freestr` after `call hrmacro_exists` INSIDE the
// arm), non-temp literal (`__mvExist("nosuchvar123")` -> .F., no
// freestr in the arm), non-temp Var (`LOCAL s := "nosuchvar123"`,
// `__mvExist(s)` -> .F., no freestr in the arm) and exists (`PRIVATE
// greeting := "hola"`, `__mvExist("greeting")` -> .T.); plus the 2
// existing fixtures (private-shadow 1x `hrmacro_exists`, defaults 4x).
// Corrected against the .s (round-108/110/114 lesson): a whole-file
// search for `call hbc_freestr` ALSO matches the freestr the `?`
// output path emits later in the .s, so the classifier only counts a
// freestr between `call hrmacro_exists` and the arm's closing
// `add $32, %rsp`; defaults.prg has 4 `__mvExist` calls, not 2 (two
// per OutStd line, lines 2 and 4); and storage-oracle.prg is NOT
// coverage -- it is not in tests/manifest.txt and does not compile
// standalone (line 28 bare `Grand()` call rejected by the subset), so
// it never reaches the cg_expr_inner arm.
// The next inline arm after the splice is `&` (macro eval, MACRO-N1)
// -- a bigger study, no forcing.
// The arm right before the splice is the `cg_mvput` dispatcher.
use super::{cg_memvar_context, cg_value, expr_ty, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the macro-exists marker -- exactly the original
/// guard, verbatim: `id=="__mvexist"`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_mvput` dispatcher, before the `&` arm).
pub(crate) fn handles(id: &str) -> bool {
    id == "__mvexist"
}

/// Codegen for `__mvExist(name)` (macro memvar existence test): the
/// moved arm, verbatim. The name is evaluated with `cg_value`, the
/// memvar context is set, and `hrmacro_exists` answers 1/0. When the
/// name is an owned string temporary (`temp`: types `StrOwn` and is
/// not a `Var`), the temporary is freed with `hbc_freestr` after
/// saving the result.
pub(crate) fn cg_mvexist_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn&&!matches!(&args[0],Expr::Var(_));
    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rsi\n");cg_memvar_context(out);out.push_str("    call hrmacro_exists\n");
    if temp{out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n");}out.push_str("    add $32, %rsp\n");
}
