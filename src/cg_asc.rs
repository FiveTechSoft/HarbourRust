// The `asc` (non-Dyn) `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 115 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-114: the code moved verbatim.
// This is the single arm L15959-15967 (9 lines), confirmed
// by ~/workspace/hr-gate115/audit115.py -- the figure inherited from
// the round-114 note was exact.
// Separability audit (before touching anything; audit115.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `Expr::Call(id, args) if is_builtin(id, "asc") => {` (round-91
// lesson). `is_builtin` is exact case-insensitive equality, so the
// guard cannot match any other builtin. The other `is_builtin(id,
// "asc")` mentions in hbc.rs (L8117 type_expr, L10672 apply_moves,
// L13888 apply_moves, L16855 expr_ty) are in other functions, not
// this match. The sibling Dyn `asc` arm was already extracted in
// round 114, so its guard now lives in `cg_asc_dyn::handles` -- the
// audit's "sibling Dyn guard present in hbc.rs" check reads False for
// that reason, and the real positional fact is the arm directly
// BEFORE this one: the `cg_asc_dyn` dispatcher (L15958), which stays
// first, so a Dyn argument still takes the Dyn arm and a statically
// typed string still falls through to this one. The audit's
// same-line `"asc"` + `handles` search over every src/*.rs finds zero
// lines, and the only `handles` whose body matches `"asc"` is
// `cg_asc_dyn::handles` (its body line `is_builtin(id, "asc") && ...`
// is separate from its signature line). One dispatch arm placed
// exactly where it stood preserves match order exactly. 0 `return` /
// 0 `break` / 0 `continue`; brace balance 2/2; no nested
// fns; no `process::exit`; ZERO closures in the body (the `matches!`
// in the `let temp` line is a macro, round-109 lesson, and the `&&`
// there is a logical AND in an expression, not a closure -- round-105
// lesson). The audit flags 0 string-continuation lines: the three
// `push_str` string lines are each a single line with their own
// trailing newline (round-60 lesson); the audit's blanked-text
// `hbc_asc` / `hbc_freestr` "MISSING" markers live inside those
// string literals, which the stateful scanner blanks -- the raw span
// lines L15962/L15964 confirm both are present. The arm has a guard,
// so no final `unreachable!` arm is needed -- the match keeps its
// round-75 final `Expr::Call(_, _) => unreachable!(...)` arm. The
// single dispatch arm sits exactly where the arm stood (after the
// `cg_asc_dyn` dispatcher, before the `cg_strtran_space_builtins`
// dispatcher), so guard order is unchanged. The `cg_expr_inner`
// match DOES close as the last statement of the function (match
// closes L16082, fn L16083, per audit115.py) -- moot here anyway,
// since the body has 0 returns. The name `cg_asc` has no double
// underscore, so no round-98 `non_snake_case` hazard.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-114 -- the
// dispatcher takes NO `id` parameter. Unlike round 114, the guard
// inspects ONLY `id` (`is_builtin(id, "asc")`), so `handles` is the
// plain one-parameter form: `handles(id: &str) -> bool`.
// (b) the body uses `args` 3, `env` 2, `sigs` 2, `strs` 1, `out` 4 and
// `target` 1 times -- every parameter is used, so NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) body indent histogram {12: 6, 16: 1}: the 7 body lines start
// with 12 spaces except the `push_str` inside `if temp {` (16), so
// the dedent strips the usual 8 spaces per line (12 -> 4, 16 -> 8,
// the function-body level -- NOT the 4-space dedent of rounds
// 84/89, where the body sat inside an extra `if`). The inverse check
// below proves 0 lines different.
// (e) `cg_value`, `expr_ty` and `is_builtin` are imported by name via
// `use super::{...}` (precedent: `cg_asc_dyn` imports `cg_data_value`
// and `expr_ty`, `cg_fclose` imports `cg_expr` and `expr_ty`, all the
// same way); `CgLocal`, `Expr`, `Sig`, `Target` and `Ty` likewise.
// `is_builtin` is used only by `handles` (the guard); `expr_ty` and
// `Ty` are used by the body (`let temp`); `format!` is a std macro
// (unused here -- this arm has no `format!`).
// Reachability note (verified against the `type_expr` guard before
// writing this, round-102 lesson): `type_expr` at hbc.rs L8117-8128
// admits `asc` with exactly one argument; if the argument types Dyn
// AND `DECIMAL_LOCAL_PROFILE` is on AND the program is not in macro
// context, it returns `Ok(Ty::I64)` -- the DYNSTR-1 admission, taken
// by the Dyn arm first -- and otherwise a Dyn argument is a compile
// error (`asc` expects a string). So this arm is reached exactly when
// the argument types `Ty::Str` or `Ty::StrOwn`; `expr_ty` at L16855
// returns `Ty::I64` for `asc`. There is no target gate on this path.
// Both runtime branch dimensions are covered on the before binary
// BEFORE the move (~/workspace/hr-gate115/cov-before/,
// covcheck115.py, all rc 0 in both modes, one probe per dimension):
// temp (arg types StrOwn, not a Var -- `Asc(Chr(65)+"Z")` -> 65, the
// `call hbc_freestr` after `call hbc_asc` frees the temporary),
// non-temp literal (`Asc("A")` -> 65, no freestr) and non-temp Var
// (`LOCAL s := "AZ"`, `Asc(s)` -> 65 -- the Var exclusion in `let
// temp`). The t859 strict control shows BOTH branches in both modes
// (temp=13, nontemp=4, dyn=0); t860 (8 temp / 2 nontemp), t861 (1
// nontemp), chr_float (13 temp), chr_float_lit (11 temp), dynarg (1
// temp), t1028 (2 nontemp) and t1548 (3 nontemp) all select this arm
// in both modes -- verified against the emitted .s, not assumed
// (round-108/110/114 lesson).
// The next inline arm after the splice is L15962-15966 (verified in the spliced lines by move115.py -- not a pre-splice estimate): `Expr::Call(id,args) if id==INTERNAL_MEMVAR_READ=>{` -- the NEXT candidate (round 116); audit its separability (return/break/continue, closures, id uses, branch coverage) before moving it.
use super::{cg_value, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `asc` builtin -- exactly the original guard,
/// verbatim: `is_builtin(id, "asc")`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_asc_dyn` dispatcher, before the
/// `cg_strtran_space_builtins` dispatcher).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "asc")
}

/// Codegen for `Asc` over a statically typed string: the moved arm,
/// verbatim. The argument is evaluated with `cg_value`; `hbc_asc`
/// takes the first byte (0 for empty). When the argument is an owned
/// string temporary (`temp`: types `StrOwn` and is not a `Var`), the
/// temporary is freed with `hbc_freestr` after saving the result.
pub(crate) fn cg_asc_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let temp = expr_ty::expr_ty(&args[0], env, sigs) == Ty::StrOwn && !matches!(&args[0], Expr::Var(_));
    cg_value::cg_value(&args[0], env, sigs, strs, out, target);
    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_asc\n");
    if temp {
        out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n");
    }
    out.push_str("    add $16, %rsp\n");
}
