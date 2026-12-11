// The `hb_jsondecode` `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 88 (2026-12-09). Split of src/hbc.rs, same method
// as rounds 14-87: the code moved verbatim, comments included. This is
// the single 11-line guarded arm L15883-15893 (confirmed by
// ~/workspace/hr-gate88/audit88.py, exactly as the round-87 note said --
// unlike hb_cstr, which was 34 lines not 61, and padr, 24 not 73):
// The text borrows; an owned temporary releases after the call
// (hbc_freestr, result saved across it on the stack). The result is the
// Dyn pair (rax tag, rdx payload).
// Separability audit (before touching anything;
// ~/workspace/hr-gate88/audit88.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match (123 arms), so one dispatch
// arm placed exactly where it stood preserves match order exactly; the
// only earlier `Expr::Call` arms are `@dynchain`/`@dynchain_d`
// (disjoint ids), the dbf-result dispatcher (dbf names), `iif`, the
// round-82 `hb_isstring` dispatcher, the round-81
// `isnumeric`/`isarray` dispatcher, `valtype`, the
// `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs` (Dyn),
// `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos` (F64)
// and `hb_ntos` (Dyn), the round-83 `hb_cstr` dispatcher, the
// `str`/`hb_ntos` arm, the round-84 `cg_substr` dispatcher, the
// round-85 `cg_padr` dispatcher, the round-86 `cg_hb_atokens`
// dispatcher and the round-87 `cg_hb_jsonencode` dispatcher -- all
// disjoint from `hb_jsondecode`, and no other dispatcher `handles`
// mentions this name (only a name-table entry in src/data_tables.rs and
// comments in src/cg_hb_jsonencode.rs). 0 `return` / 0 `break`/`continue`;
// brace balance 2/2; no nested fns; no closures at all, so no `e`
// shadowing question arises. The 2 lines the scanner blanks are both
// `//` comments, not multiline string-literal continuations, so no
// round-79 dedent hazard: every body line starts with >= 12 spaces
// (8 at 12, 1 at 16, inside the `if own_s` block).
// Free identifiers all resolve via `super::`: fns `cg_value`,
// `expr_ty` (private fns of hbc.rs, visible to its child modules);
// re-export `is_builtin` (hbc.rs L91 `pub(crate) use
// builtin_names::{...}`); types `CgLocal`, `Expr`, `Sig`, `Target`,
// `Ty` (enum variants resolve through them); `matches!` is a std macro.
// Forced deviations from the usual dispatcher shape:
// (a) the arm has a guard, so no final `unreachable!` arm is needed --
// the match keeps its round-75 final `Expr::Call(_, _) =>
// unreachable!(...)` arm anyway. The guard moves inside `handles`
// (round-78 lesson). The single dispatch arm sits exactly where the arm
// stood (after the `cg_hb_jsonencode` dispatcher, before `ctod`),
// so guard order is unchanged.
// (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
// parameter at all (round-74 lesson in its strongest form, as in rounds
// 82-87: an unused parameter would raise warnings 9 -> 10; omitting it
// keeps the build at 9 warnings with no rename). `args` keeps the exact
// bound type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson). There are no closures
// in the body at all.
// (d) every body line starts with >= 12 spaces, so the dedent strips 8
// spaces from each line (the 16-space line becomes 8, correct inside
// the `if own_s` block); there are no string-continuation lines to
// protect (round-79/81 lesson). The inverse check below proves 0 lines
// different. Every line keeps its own trailing newline (round-60
// lesson); brace balance of this module is verified ignoring braces
// inside comments and string literals (round-68 lesson, stateful
// scanner).
// Correction to the round-87 note: the `cg_expr_inner` match DOES close
// as the last statement of the function (match closes L16337, fn
// L16338, per audit88.py), not L16387/L16454 -- so a `return` in a
// moved body would have been equivalent after all; this body has 0
// returns either way.
//
use super::{cg_value, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names `hb_jsondecode`. Positional: the dispatcher must
/// stay exactly where the arm stood (after the `cg_hb_jsonencode`
/// dispatcher, before `ctod`).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_jsondecode")
}

/// Codegen for `hb_JsonDecode`: the moved arm, verbatim.
pub(crate) fn cg_hb_jsondecode_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // The text borrows; an owned temporary releases after the
    // call. The result is the Dyn pair (rax tag, rdx payload).
    let own_s = expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_json_decode\n");
    if own_s {
        out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n");
    }
    out.push_str("    add $32, %rsp\n");
}
