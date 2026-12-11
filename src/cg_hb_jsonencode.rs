// The `hb_jsonencode` `Expr::Call` arm of `cg_expr_inner`, extracted
// from hbc.rs in round 87 (2026-12-09). Split of src/hbc.rs, same method
// as rounds 14-86: the code moved verbatim, comments included. This is
// the single 52-line guarded arm L15881-15932 (confirmed by
// ~/workspace/hr-gate87/audit87.py, exactly as the round-86 note said --
// unlike hb_cstr, which was 34 lines not 61, and padr, 24 not 73):
// The request struct rides on the stack (hrjson.c layout): 0 kind,
// 8 int/bool/date value or container pointer or dyncell tag, 16 str
// len / dyncell payload / container count, 24 the float meta for kind
// 2. The double value travels in xmm0. Kinds: 1 int, 2 float, 3 bool,
// 4 string, 5 date, 6 hash, 7/8/10 arrays, 9 Dyn, 0 other. An owned
// string temporary releases after the call (hbc_freestr, result saved
// across it on the stack).
// Separability audit (before touching anything;
// ~/workspace/hr-gate87/audit87.py): the arm appears exactly once as a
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
// round-85 `cg_padr` dispatcher and the round-86 `cg_hb_atokens`
// dispatcher -- all disjoint from `hb_jsonencode`, and no other
// dispatcher `handles` mentions this name (no `hb_jsonencode` occurs
// in any other src/cg_*.rs). 0 `return` / 0 `break`/`continue`;
// brace balance 11/11; no nested fns; no closures at all, so no `e`
// shadowing question arises. The 8 lines the scanner blanks are all
// `//` comments, not multiline string-literal continuations, so no
// round-79 dedent hazard: every body line starts with >= 12 spaces.
// Free identifiers all resolve via `super::`: fns `cg_expr`,
// `cg_f64_load`, `expr_ty` (private fns of hbc.rs, visible
// to its child modules); `cg_value` (module src/cg_value.rs);
// re-export `is_builtin` (hbc.rs L91
// `pub(crate) use builtin_names::{...}`); types `CgLocal`, `Expr`,
// `Sig`, `Target`, `Ty` (enum variants resolve through them);
// `format!`/`matches!` are std macros.
// Forced deviations from the usual dispatcher shape:
// (a) the arm has a guard, so no final `unreachable!` arm is needed --
// the match keeps its round-75 final `Expr::Call(_, _) =>
// unreachable!(...)` arm anyway. The guard moves inside `handles`
// (round-78 lesson). The single dispatch arm sits exactly where the arm
// stood (after the `cg_hb_atokens` dispatcher, before `hb_jsondecode`),
// so guard order is unchanged.
// (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
// parameter at all (round-74 lesson in its strongest form, as in rounds
// 82-86: an unused parameter would raise warnings 9 -> 10; omitting it
// keeps the build at 9 warnings with no rename). `args` keeps the exact
// bound type `&Vec<Expr>` (round-76 lesson).
// (c) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson). There are no closures
// in the body at all.
// (d) every body line starts with >= 12 spaces, so the dedent strips 8
// spaces from each line; there are no string-continuation lines to
// protect (round-79/81 lesson). The inverse check below proves 0 lines
// different. Every line keeps its own trailing newline (round-60
// lesson); brace balance of this module is verified ignoring braces
// inside comments and string literals (round-68 lesson, stateful
// scanner).
//
use super::{cg_expr, cg_f64_load, cg_value, expr_ty, is_builtin, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names `hb_jsonencode`. Positional: the dispatcher must
/// stay exactly where the arm stood (after the `cg_hb_atokens`
/// dispatcher, before `hb_jsondecode`).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_jsonencode")
}

/// Codegen for `hb_JsonEncode`: the moved arm, verbatim.
pub(crate) fn cg_hb_jsonencode_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // The request struct rides on the stack (hrjson.c layout):
    // 0 kind, 8 int/bool/date value or container pointer or
    // dyncell tag, 16 str len / dyncell payload / container
    // count, 24 the float meta for kind 2. The double value
    // travels in xmm0.
    let t = expr_ty::expr_ty(&args[0],env,sigs);
    let kind = match t {
        Ty::I64 => 1u64, Ty::F64 => 2, Ty::Str | Ty::StrOwn => 4,
        Ty::Bool => 3, Ty::Date => 5, Ty::Hash => 6,
        Ty::DArr | Ty::DArrU | Ty::DArrDyn => 7, Ty::DArrS => 8,
        Ty::DArr2 => 10,
        Ty::Dyn => 9, _ => 0,
    };
    // An owned string temporary releases after the call.
    let own_s = matches!(t, Ty::StrOwn) && !matches!(&args[0],Expr::Var(_));
    out.push_str("    sub $64, %rsp\n    movq $0, 24(%rsp)\n");
    match t {
        Ty::Str | Ty::StrOwn => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    movq $4, (%rsp)\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov %rax, 40(%rsp)\n");
        }
        Ty::F64 => {
            cg_f64_load(&args[0],env,sigs,strs,out,target);
            out.push_str("    movq $2, (%rsp)\n    movsd %xmm0, 32(%rsp)\n    mov %rdi, 24(%rsp)\n");
        }
        Ty::Bool => {
            cg_expr(&args[0],env,sigs,strs,out,target);
            out.push_str("    movq $3, (%rsp)\n    mov %rax, 8(%rsp)\n");
        }
        Ty::Dyn => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    movq $9, (%rsp)\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n");
        }
        _ => {
            // date, hash slot or an array slot {cells, count}:
            // both words of the slot travel.
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str(&format!("    movq ${}, (%rsp)\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n", kind));
        }
    }
    if kind == 2 {
        out.push_str("    movsd 32(%rsp), %xmm0\n    mov 24(%rsp), %rsi\n");
    } else {
        out.push_str("    xorpd %xmm0, %xmm0\n    xor %esi, %esi\n");
    }
    out.push_str("    lea (%rsp), %rdi\n    call hbc_json_encode\n");
    if own_s {
        out.push_str("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov 40(%rsp), %rdi\n    call hbc_freestr\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n");
    }
    out.push_str("    add $64, %rsp\n");
}
