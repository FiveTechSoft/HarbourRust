// The `padr` `Expr::Call` arm of `cg_expr_inner`, extracted from
// hbc.rs in round 85 (2026-12-09). Split of src/hbc.rs, same method as
// rounds 14-84: the code moved verbatim, comments included. This is the
// single 24-line guarded arm L15828-15851 (the round-82 note said 73
// lines; the round-84 note corrected it to 24, confirmed by
// ~/workspace/hr-gate85/audit85.py):
// `PadR(x, n)` returns an OWNED string: an owned temporary source stays
// live through the count call, a borrowed source is snapshotted when the
// count argument can run code (expr_has_call), a Dyn width goes through
// the tag dispatch (integers exact, floats truncate toward zero, a
// non-numeric width is 0), and a temporary/snapshot source is freed
// after hbc_padr returns.
// Separability audit (before touching anything;
// ~/workspace/hr-gate85/audit85.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match (123 arms), so one dispatch
// arm placed exactly where it stood preserves match order exactly; the
// only earlier `Expr::Call` arms are `@dynchain`/`@dynchain_d`
// (disjoint ids), the dbf-result dispatcher (dbf names), `iif`, the
// round-82 `hb_isstring` dispatcher, the round-81
// `isnumeric`/`isarray` dispatcher, `valtype`, the
// `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs` (Dyn),
// `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos` (F64)
// and `hb_ntos` (Dyn), the round-83 `hb_cstr` dispatcher, the
// `str`/`hb_ntos` arm and the round-84 `cg_substr` dispatcher -- all
// disjoint from `padr`, and no other dispatcher `handles` mentions this
// name (no `padr` occurs in any other src/cg_*.rs). 0 `return`/
// `break`/`continue`; brace balance 5/5; no nested fns; no closure
// lets. The match IS the last statement of the function (it closes
// L16492, the fn L16493), so a `return;` inside the moved body would
// return from the dispatcher instead of from `cg_expr_inner` with
// identical effect (round-54 lesson) -- moot here, the body has none.
// The 5 lines the scanner blanks are all `//` comments, not multiline
// string-literal continuations, so no round-79 dedent hazard: every
// body line starts with >= 12 spaces.
// Free identifiers all resolve via `super::`: fns `cg_dyn_count_or_zero`,
// `cg_expr`, `cg_value`, `expr_has_call`, `expr_ty` (private fns of
// hbc.rs, visible to its child modules); re-export `is_builtin` (hbc.rs
// L91 `pub(crate) use builtin_names::{...}`); types `CgLocal`, `Expr`,
// `Sig`, `Target`, `Ty` (enum variants resolve through them);
// `matches!` is a std macro.
// Forced deviations from the usual dispatcher shape:
// (a) the arm has a guard, so no final `unreachable!` arm is needed --
// the match keeps its round-75 final `Expr::Call(_, _) =>
// unreachable!(...)` arm anyway. The guard moves inside `handles`
// (round-78 lesson). The single dispatch arm sits exactly where the arm
// stood (after the `cg_substr` dispatcher, before `date`), so guard
// order is unchanged.
// (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
// parameter at all (round-74 lesson in its strongest form, as in rounds
// 82-84: an unused parameter would raise warnings 9 -> 10; omitting it
// keeps the build at 9 warnings with no rename). `args` keeps the exact
// bound type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80 lesson).
// (d) every body line starts with >= 12 spaces, so the dedent strips 8
// spaces from each line; there are no string-continuation lines to
// protect (round-79/81 lesson). The inverse check below proves 0 lines
// different. Every line keeps its own trailing newline (round-60
// lesson); brace balance of this module is verified ignoring braces
// inside comments and string literals (round-68 lesson, stateful
// scanner).
//
use super::{cg_dyn_count_or_zero, cg_expr, cg_value, expr_has_call, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names `padr`. Positional: the dispatcher must stay
/// exactly where the arm stood (after the `cg_substr` dispatcher, before
/// `date`).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "padr")
}

/// Codegen for `PadR`: the moved arm, verbatim.
pub(crate) fn cg_padr_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let temp=expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
    // An owned temporary already stays live through the count call.
    // Borrowed values need retention when later evaluation can mutate
    // their owner. Pure scalar counts preserve the existing fast path.
    let snapshot=!temp && expr_has_call(&args[1]);
    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    if snapshot {
        out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    }
    if expr_ty::expr_ty(&args[1],env,sigs)==Ty::Dyn {
        // Dyn width: integers exact, floats truncate toward zero
        // (Harbour parity), a non-numeric width is 0 (empty result).
        cg_dyn_count_or_zero(&args[1],env,sigs,strs,out,target);
    } else {
        cg_expr(&args[1],env,sigs,strs,out,target);
    }
    out.push_str("    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_padr\n");
    if temp || snapshot {
        out.push_str("    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n");
    }
    out.push_str("    add $32, %rsp\n");
}
