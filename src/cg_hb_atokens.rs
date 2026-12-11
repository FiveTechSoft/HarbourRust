// The `hb_atokens` `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 86 (2026-12-09). Split of src/hbc.rs, same method
// as rounds 14-85: the code moved verbatim, comments included. This is
// the single 85-line guarded arm L15879-15963 (confirmed by
// ~/workspace/hr-gate86/audit86.py, as the round-85 note said):
// Clean-room hb_ATokens: rdi/rsi = string, rdx/rcx = separator (mode 1),
// r8 = mode (0 default, 1 string separator, 2 whole string), r9 = flags
// (bit0 skip, bit1 double-quote only). The result is a DArrS (cells +
// count, hbc_aclone_s convention). Slots: 0/8 result, 16/24 string,
// 32/40 separator, 48 flags, 56 mode. The checker applies
// val_lowering_gap to every argument; the arm asserts the SAME
// classifier here (panics on an internal checker bug). A borrowed
// Dyn iterator (2 args, first a Dyn Var) takes the .Latborrow path;
// a non-stringable first argument (and no borrowed iterator) evaluates
// all args for effects and calls hbc_atokens_arg_error; separator and
// flags are evaluated for effects even when ignored; owned temporaries
// are freed after the hbc_atokens call.
// Separability audit (before touching anything;
// ~/workspace/hr-gate86/audit86.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match (123 arms), so one dispatch
// arm placed exactly where it stood preserves match order exactly; the
// only earlier `Expr::Call` arms are `@dynchain`/`@dynchain_d`
// (disjoint ids), the dbf-result dispatcher (dbf names), `iif`, the
// round-82 `hb_isstring` dispatcher, the round-81
// `isnumeric`/`isarray` dispatcher, `valtype`, the
// `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs` (Dyn),
// `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64), `hb_ntos` (F64)
// and `hb_ntos` (Dyn), the round-83 `hb_cstr` dispatcher, the
// `str`/`hb_ntos` arm, the round-84 `cg_substr` dispatcher and the
// round-85 `cg_padr` dispatcher -- all disjoint from `hb_atokens`, and
// no other dispatcher `handles` mentions this name (no `hb_atokens`
// occurs in any other src/cg_*.rs). 1 `return` (L15900, the arg-error
// branch) / 0 `break`/`continue`; brace balance 19/19; no nested fns;
// one closure let (`stringable`, param `a: &Expr`) plus the `|nm: &str|`
// closure inside the val_lowering_gap call -- neither shadows `e`.
// The match IS the last statement of the function (it closes L16470,
// the fn L16471), so the `return;` inside the moved body returns from
// the dispatcher instead of from `cg_expr_inner` with identical effect
// (round-54/84 lesson). The 15 lines the scanner blanks are all `//`
// comments, not multiline string-literal continuations, so no round-79
// dedent hazard: every body line starts with >= 12 spaces.
// Free identifiers all resolve via `super::`: fns `cg_expr`,
// `cg_val_discard_arg`, `cg_value`, `expr_ty`, `fresh_lbl`,
// `val_lowering_gap` (private fns of hbc.rs, visible to its child
// modules); re-export `is_builtin` (hbc.rs L91 `pub(crate) use
// builtin_names::{...}`); types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`
// (enum variants resolve through them); `format!`/`matches!`/`panic!`
// are std macros.
// Forced deviations from the usual dispatcher shape:
// (a) the arm has a guard, so no final `unreachable!` arm is needed --
// the match keeps its round-75 final `Expr::Call(_, _) =>
// unreachable!(...)` arm anyway. The guard moves inside `handles`
// (round-78 lesson). The single dispatch arm sits exactly where the arm
// stood (after the `descend` arm, before `hb_jsonencode`), so guard
// order is unchanged.
// (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
// parameter at all (round-74 lesson in its strongest form, as in rounds
// 82-85: an unused parameter would raise warnings 9 -> 10; omitting it
// keeps the build at 9 warnings with no rename). `args` keeps the exact
// bound type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson). The only closures
// take their own parameters (`a`, `nm`), none of them `e`.
// (d) every body line starts with >= 12 spaces, so the dedent strips 8
// spaces from each line; there are no string-continuation lines to
// protect (round-79/81 lesson). The inverse check below proves 0 lines
// different. Every line keeps its own trailing newline (round-60
// lesson); brace balance of this module is verified ignoring braces
// inside comments and string literals (round-68 lesson, stateful
// scanner).
//
use super::{cg_expr, cg_val_discard_arg, cg_value, expr_ty, fresh_lbl, is_builtin, val_lowering_gap, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names `hb_atokens`. Positional: the dispatcher must
/// stay exactly where the arm stood (after the `descend` arm, before
/// `hb_jsonencode`).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_atokens")
}

/// Codegen for `hb_ATokens`: the moved arm, verbatim.
pub(crate) fn cg_hb_atokens_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Clean-room hb_ATokens: rdi/rsi = string, rdx/rcx =
    // separator (mode 1), r8 = mode (0 default, 1 string
    // separator, 2 whole string), r9 = flags (bit0 skip, bit1
    // double-quote only). The result is a DArrS (cells + count,
    // hbc_aclone_s convention). Slots: 0/8 result, 16/24 string,
    // 32/40 separator, 48 flags, 56 mode.
    // Admission invariant: the checker applies val_lowering_gap
    // to every argument; assert the SAME classifier here.
    for a in args.iter() {
        if let Some(gap) = val_lowering_gap(a, &|nm: &str| env.iter().any(|l| l.name == nm && matches!(l.ty, Ty::Arr(_)))) {
            panic!("internal checker bug: `hb_ATokens` argument with {} reached codegen (type_expr applies val_lowering_gap to every hb_ATokens argument)", gap);
        }
    }
    let stringable = |a: &Expr| !matches!(a, Expr::ArrLit(_) | Expr::HashLit(_)) && matches!(expr_ty::expr_ty(a, env, sigs), Ty::Str | Ty::StrOwn);
    let borrowed_iterator=args.len()==2 && matches!(&args[0],Expr::Var(_)) && expr_ty::expr_ty(&args[0],env,sigs)==Ty::Dyn;
    if args.is_empty() || (!stringable(&args[0]) && !borrowed_iterator) {
        for a in args.iter() {
            cg_val_discard_arg(a, env, sigs, strs, out, target);
        }
        out.push_str("    call hbc_atokens_arg_error\n    xor %eax, %eax\n    xor %edx, %edx\n");
        return;
    }
    let temp0 = expr_ty::expr_ty(&args[0],env,sigs)==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
    cg_value::cg_value(&args[0],env,sigs,strs,out,target);
    if borrowed_iterator {
        let k=fresh_lbl();
        out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je .Latborrow{k}\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    je .Latborrow{k}\n    call hbc_atokens_arg_error\n.Latborrow{k}:\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n"));
    }

    out.push_str("    sub $64, %rsp\n    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    movq $0, 32(%rsp)\n    movq $0, 40(%rsp)\n");
    // Separator (arg 1): mode from the static type.
    let mut mode: i32 = 0;
    let mut temp1 = false;
    if args.len() >= 2 {
        let a1 = &args[1];
        if matches!(a1, Expr::Log(true)) {
            mode = 2;
        } else if stringable(a1) {
            mode = 1;
            temp1 = expr_ty::expr_ty(a1,env,sigs)==Ty::StrOwn && !matches!(a1,Expr::Var(_));
            cg_value::cg_value(a1,env,sigs,strs,out,target);
            out.push_str("    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n");
        } else if !matches!(a1, Expr::ArrLit(_) | Expr::HashLit(_)) && expr_ty::expr_ty(a1,env,sigs)==Ty::Bool {
            // runtime logical: .T. -> mode 2, .F. -> mode 0
            mode = -1;
            cg_expr(a1,env,sigs,strs,out,target);
            out.push_str("    and $1, %eax\n    lea (%rax,%rax), %rax\n    mov %rax, 56(%rsp)\n");
        } else {
            // NIL/.F./number/date/array/block: default separator;
            // still evaluated for its effects.
            cg_val_discard_arg(a1, env, sigs, strs, out, target);
        }
    }
    if mode >= 0 {
        out.push_str(&format!("    movq ${}, 56(%rsp)\n", mode));
    }
    // Flags (args 2,3): logical -> runtime bit; anything else is
    // .F. but still evaluated for effects.
    out.push_str("    movq $0, 48(%rsp)\n");
    for (i, bit) in [(2usize, 0u32), (3usize, 1u32)] {
        if args.len() > i {
            let a = &args[i];
            if !matches!(a, Expr::ArrLit(_) | Expr::HashLit(_)) && expr_ty::expr_ty(a,env,sigs)==Ty::Bool {
                cg_expr(a,env,sigs,strs,out,target);
                out.push_str(&format!("    and $1, %eax\n    shl ${}, %eax\n    or %rax, 48(%rsp)\n", bit));
            } else {
                cg_val_discard_arg(a, env, sigs, strs, out, target);
            }
        }
    }
    // Extras beyond the fourth argument: evaluated, ignored.
    for a in args.iter().skip(4) {
        cg_val_discard_arg(a, env, sigs, strs, out, target);
    }
    out.push_str("    mov 16(%rsp), %rdi\n    mov 24(%rsp), %rsi\n    mov 32(%rsp), %rdx\n    mov 40(%rsp), %rcx\n    mov 56(%rsp), %r8\n    mov 48(%rsp), %r9\n    call hbc_atokens\n");
    out.push_str("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    if temp1 {
        out.push_str("    mov 32(%rsp), %rdi\n    call hbc_freestr\n");
    }
    if temp0 {
        out.push_str("    mov 16(%rsp), %rdi\n    call hbc_freestr\n");
    }
    out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $64, %rsp\n");
}
