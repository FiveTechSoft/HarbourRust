// The `asc` (Dyn) `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 114 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-113: the code moved verbatim.
// This is the single arm L15957-15967 (11 lines, DYNSTR-1), confirmed
// by ~/workspace/hr-gate114/audit114.py -- the figure inherited from
// the round-113 note was exact.
// Separability audit (before touching anything; audit114.py): the arm
// appears exactly once as a top-level arm of the `cg_expr_inner` match
// (122 arms), filtered by the exact guard text
// `Expr::Call(id, args) if is_builtin(id, "asc") && expr_ty(&args[0],
// env, sigs) == Ty::Dyn => {` (round-91 lesson). `is_builtin` is exact
// case-insensitive equality, so the guard cannot match any other
// builtin. The other `is_builtin(id, "asc")` mentions in hbc.rs
// (L8116 type_expr, L10671 apply_moves, L13887 apply_moves, L16864
// expr_ty) are in other functions, not this match, and the
// `expr_ty(&args[0], env, sigs) == Ty::Dyn` mention at L15725 is the
// `iif` arm's inner `if`, not a guard. No other dispatcher's `handles`
// mentions `"asc"` (audit114.py searched every src/*.rs for `"asc"` +
// `handles`). One dispatch arm placed exactly where it stood preserves
// match order exactly; the sibling non-Dyn `asc` arm (L15968-15976,
// guard `is_builtin(id, "asc")` with no Dyn condition) stays AFTER the
// dispatcher, so a Dyn argument still takes the Dyn arm first and a
// statically typed string still falls through to the sibling. 0
// `return` / 0 `break` / 0 `continue`; brace balance 1/1; no nested
// fns; no `process::exit`; ZERO closures in the body (the guard has
// `&&`, not `||`, round-105 lesson). The two lines the audit flags as
// string-continuation lines are the `// DYNSTR-1` comment lines, which
// the blanker blanks like strings -- not string continuations: the
// three `format!` string lines are each a single line with their own
// trailing newline (round-60 lesson). The `.Ldasc_bad{{k}}:` line is
// moved verbatim: `format!` turns `{{k}}` into a literal `{k}`, then
// `.replace("{k}", ...)` substitutes the label number -- the body
// lines are copied from the file, never retyped. Every line keeps its
// own trailing newline; brace balance of this module is verified
// ignoring braces inside comments and string literals (round-68
// lesson, stateful scanner). The arm has a guard, so no final
// `unreachable!` arm is needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the `cg_is_output_call`
// dispatcher, before the sibling non-Dyn `asc` arm), so guard order is
// unchanged. The `cg_expr_inner` match DOES close as the last
// statement of the function (match closes L16091, fn L16092, per
// audit114.py) -- moot here anyway, since the body has 0 returns. The
// name `cg_asc_dyn` has no double underscore, so no round-98
// `non_snake_case` hazard.
// (Audit-script caveat, noted not hidden: the blanked-text branch
// marker check in audit114.py reports `Ldasc_s`, `Ldasc_bad`,
// `Ldasc_z`, `Ldasc_e`, `hbc_type_error` and `movzbl` MISSING because
// they live inside string literals that the stateful scanner blanks;
// the raw span lines L15958-15966 confirm all of them are present.)
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times (only the guard does), so -- like
// rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-112 -- the
// dispatcher takes NO `id` parameter. But unlike all previous
// dispatchers, the guard ALSO inspects `args[0]` through `expr_ty`
// (which itself needs `env` and `sigs`), so `handles` is the FIRST
// four-parameter `handles`: `handles(id: &str, args: &[Expr], env:
// &[CgLocal], sigs: &[Sig]) -> bool`, preserving the exact guard
// semantics (rounds 99-100 precedent for args-inspecting guards,
// extended to `env`/`sigs` because `expr_ty` takes them; the `&&`
// needs no parentheses in `if` position, round-55 lesson). The
// dispatch arm passes `id,args,env,sigs` to `handles`.
// (b) the body uses `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 6 and
// `target` 1 times -- every parameter is used, so NONE carries the `_`
// prefix. `args` keeps the exact bound type `&Vec<Expr>` (round-76
// lesson); `handles` takes `&[Expr]` (round-99 precedent,
// `set_date_mask_call` takes `&[Expr]` the same way).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson).
// (d) all 9 body lines start with exactly 12 spaces (indent histogram
// {12: 9}), so the dedent strips the usual 8 spaces per line (12 ->
// 4, the function-body level -- NOT the 4-space dedent of rounds
// 84/89, where the body sat inside an extra `if`). The inverse check
// below proves 0 lines different.
// (e) `cg_data_value`, `cg_dyn_stack_release`, `expr_ty`, `fresh_lbl`
// and `is_builtin` are imported by name via `use super::{...}`
// (precedent: `cg_fclose` imports `cg_expr` and `expr_ty`,
// `cg_len_builtins` imports `cg_data_value` and
// `cg_dyn_stack_release`, `cg_set_date_mask` imports `fresh_lbl` and
// notes `is_builtin` re-exported from `builtin_names.rs`, all the
// same way); `CgLocal`, `Expr`, `Sig`, `Target` and `Ty` likewise.
// `is_builtin` and `expr_ty`/`Ty` are used only by `handles` (the
// guard); `format!` is a std macro.
// Reachability note (verified against the `type_expr` guard before
// writing this, round-102 lesson): `type_expr` at hbc.rs L8116-8123
// admits `asc` with exactly one argument; if the argument types Dyn
// AND `DECIMAL_LOCAL_PROFILE` is on AND the program is not in macro
// context, it returns `Ok(Ty::I64)` -- the DYNSTR-1 admission -- and
// otherwise a Dyn argument is a compile error (`asc` expects a
// string). `expr_ty` at L16864 returns `Ty::I64` for `asc`. So the arm
// is exercised in BOTH gate modes whenever the profile flag is on for
// the program; there is no target gate on this path. All three runtime
// branch dimensions are covered on the before binary BEFORE the move
// (~/workspace/hr-gate114/cov-before/, covcheck114.py, all rc 0 in
// both modes, one probe per dimension with a single Dyn item -- `LOCAL
// v` with no initializer is Dyn and assignments do NOT narrow the
// type, rounds 110-112): Dyn string `"AB"` -> 65 (first byte, tags
// 2/4 -> `.Ldasc_s`), Dyn `""` -> 0 (empty, `.Ldasc_z`), Dyn `65` ->
// runtime type error exit 1, `Type error: NIL used as a number`
// (other tag -> `.Ldasc_bad` -> `jmp hbc_type_error`). The t859
// negative control selects the non-Dyn arm (`call hbc_asc`, no
// `.Ldasc_s`) in both modes. The two pre-existing fixtures one might
// have guessed exercise the Dyn arm do NOT: `t1028` (untyped function
// parameter) and `t1548` (FOR EACH iteration variable) both select the
// non-Dyn arm -- verified against the emitted .s, not assumed
// (round-108/110 lesson).
// The next inline arm after the splice is L15959-15967 (verified in the spliced lines by move114.py -- not a pre-splice estimate): `Expr::Call(id, args) if is_builtin(id, "asc") => {` -- the NEXT candidate (round 115); audit its separability (return/break/continue, closures, id uses, branch coverage) before moving it.
use super::{cg_data_value, cg_dyn_stack_release, expr_ty, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target, Ty};
/// True when `id` is the `asc` builtin and its first argument types as
/// `Dyn` -- exactly the original guard, verbatim: `is_builtin(id,
/// "asc") && expr_ty(&args[0], env, sigs) == Ty::Dyn`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_is_output_call` dispatcher, before the sibling
/// non-Dyn `asc` arm).
pub(crate) fn handles(id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig]) -> bool {
    is_builtin(id, "asc") && expr_ty::expr_ty(&args[0], env, sigs) == Ty::Dyn
}

/// Codegen for `Asc` over a Dyn value (DYNSTR-1): the moved arm,
/// verbatim. Tags 2/4 are strings -- the first byte is the result;
/// an empty string yields 0; any other tag is a clean type error
/// (registered failure mode, `jmp hbc_type_error`).
pub(crate) fn cg_asc_dyn_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // DYNSTR-1: Asc over a Dyn value; tags 2/4 are strings, any
    // other tag is a clean type error (registered failure mode).
    let k = fresh_lbl();
    cg_data_value(&args[0], env, sigs, strs, out, target);
    out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    cmp $4, %al\n    je .Ldasc_s{k}\n    cmp $2, %al\n    jne .Ldasc_bad{k}\n.Ldasc_s{k}:\n    xor %eax, %eax\n    test %rdx, %rdx\n    jz .Ldasc_z{k}\n    cmpq $0, -8(%rdx)\n    je .Ldasc_z{k}\n    movzbl (%rdx), %eax\n.Ldasc_z{k}:\n    mov %rax, 16(%rsp)\n"));
    cg_dyn_stack_release::cg_dyn_stack_release(out, 0, false);
    out.push_str(&format!("    mov 16(%rsp), %rax\n    add $32, %rsp\n    jmp .Ldasc_e{k}\n.Ldasc_bad{{k}}:\n").replace("{k}", &k.to_string()));
    cg_dyn_stack_release::cg_dyn_stack_release(out, 0, false);
    out.push_str(&format!("    add $32, %rsp\n    jmp hbc_type_error\n.Ldasc_e{k}:\n"));
}
