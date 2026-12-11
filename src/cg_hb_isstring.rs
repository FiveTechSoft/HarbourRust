// The `hb_isstring` `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 82 (2026-12-08). Split of src/hbc.rs, same method
// as rounds 14-81: the code moved verbatim, comments included. This is
// the single 11-line guarded arm, old hbc.rs lines 15770-15780:
// `HB_ISSTRING(x)` is .F. for literal Log/Float values and for a Var of
// a statically non-string, non-Dyn type; .T. for a Var of a string type
// (`Str`/`StrOwn`/`RefStrOwn`); otherwise it lowers to a `valtype` call
// and tests the first byte for 'C' (67).
//
// Separability audit (before touching anything;
// ~/workspace/hr-gate82/audit82.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match (124 arms), so one dispatch
// arm placed exactly where it stood preserves match order exactly; the
// only earlier `Expr::Call` arms are `@dynchain`/`@dynchain_d`
// (disjoint ids), the dbf-result dispatcher (dbf names) and `iif` -- all
// disjoint from `hb_isstring`, and no other dispatcher `handles`
// mentions this name (the type checker at old L6581 and the move
// analysis at old L13701 use `hb_isstring` in other functions, not in
// this match). 0 `return`/`break`/`continue`; brace balance 6/6; no
// nested fns; no closures; no multiline string literals (no round-79
// dedent hazard). Free identifiers all resolve via `super::`: fns
// `cg_expr`, `expr_ty` (private fns of hbc.rs, visible to its child
// modules); re-exports `is_builtin` and const `INTERNAL_VALTYPE`
// (hbc.rs L89 `pub(crate) use builtin_names::{...}`); types `CgLocal`,
// `Expr`, `Sig`, `Target`, `Ty` (enum variants resolve through them).
// Forced deviations from the usual dispatcher shape:
// (a) the arm is guarded, so the guard moves into `handles(id: &str)`
// (round-78 lesson): `is_builtin(id, "hb_isstring")`, unparenthesised
// (round-54 lesson). No final `unreachable!` arm is needed -- the match
// keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm.
// The dispatch arm sits exactly where the arm stood (after `iif`,
// before the round-81 `isnumeric`/`isarray` dispatcher), so guard order
// is unchanged.
// (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
// parameter at all (round-74 lesson in its strongest form: an unused
// parameter would raise warnings 9 -> 10; omitting it keeps the build
// at 9 warnings with no rename). `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` zero times, so the dispatcher needs NO
// extra `e` parameter (round-77 lesson checked and not applicable).
// (d) every body line starts with 12 spaces (indents 12/16 only), so
// the dedent strips 8 spaces from each line; there are no
// string-continuation lines to protect (round-79/81 lesson). The
// inverse check below proves 0 lines different.
// Every line keeps its own trailing newline (round-60 lesson); brace
// balance of this module is verified ignoring braces inside comments
// and string literals (round-68 lesson, stateful scanner).
//
use super::{cg_expr, expr_ty, is_builtin, INTERNAL_VALTYPE, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names `hb_isstring`. Positional: the dispatcher must
/// stay exactly where the arm stood (after `iif`, before the
/// `isnumeric`/`isarray` dispatcher).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_isstring")
}

/// Codegen for `HB_ISSTRING`: the moved arm, verbatim.
pub(crate) fn cg_hb_isstring_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if args.is_empty() || matches!(&args[0], Expr::Log(_) | Expr::Float(..) | Expr::FloatV(..)) {
        out.push_str("    xor %eax, %eax\n");
    } else if matches!(&args[0], Expr::Var(_) if !matches!(expr_ty::expr_ty(&args[0], env, sigs), Ty::Dyn | Ty::RefDyn)) {
        out.push_str(if matches!(expr_ty::expr_ty(&args[0], env, sigs), Ty::Str | Ty::StrOwn | Ty::RefStrOwn) { "    mov $1, %eax\n" } else { "    xor %eax, %eax\n" });
    } else {
        let vt = Expr::Call(INTERNAL_VALTYPE.to_string(), args.clone());
        cg_expr(&vt, env, sigs, strs, out, target);
        out.push_str("    cmpb $67, (%rax)\n    sete %al\n    movzbq %al, %rax\n");
    }
}
