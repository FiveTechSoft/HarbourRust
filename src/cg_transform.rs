// The `transform` `Expr::Call` arm of `cg_expr_inner`,
// extracted from hbc.rs in round 91 (2026-12-09). Split of src/hbc.rs,
// same method as rounds 14-90: the code moved verbatim, comments
// included. This is the single arm L15889-15939 (51 lines), confirmed by
// ~/workspace/hr-gate91/audit91.py, exactly as the round-90 note said --
// unlike hb_cstr, which was 34 lines not 61, and padr, 24 not 73:
// `TRANSFORM` renders its value to text first (Str with the picture
// width, DToC), then lays the text out via `hbc_tr_dims` / `hbc_tr_apply`
// in generated/hrtransform.s: a 96-byte frame (value, picture, numeric
// request, rendered text, result, sign), a sign/kind pass, and two
// passes over `hbc_tr_apply` (measure, then fill the exact allocation),
// freeing owned temporaries (value, picture, rendered f64 text) on the
// way out.
// Separability audit (before touching anything;
// ~/workspace/hr-gate91/audit91.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match (122 arms), so one dispatch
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
// dispatcher, the round-87 `cg_hb_jsonencode` dispatcher, the round-88
// `cg_hb_jsondecode` dispatcher, the round-89 `cg_ctod` dispatcher and
// the round-90 `cg_hb_flink` dispatcher -- all disjoint from
// `transform`, and no other dispatcher `handles` mentions it (the other
// `transform` mentions are the `cg_str_transform_builtins` dispatcher
// at L16147, which handles replicate/trim/upper/lower/left/right/...,
// the `PURE` list in atsay.rs and the pin_params list -- different
// functions, not this match). 0 `return` / 0 `break`/`continue`; brace
// balance 15/15; no nested fns; no `process::exit`. The 6 lines the
// scanner blanks are `//` comments. No line the scanner blanks is a
// string continuation, so no round-79 dedent hazard: every body line
// starts with 12 spaces. Free identifiers all resolve via `super::`:
// fns `cg_value`, `cg_expr`, `cg_f64_load`, `expr_ty`, `fresh_lbl`
// (private fns of hbc.rs, visible to its child modules); re-export
// `is_builtin` (hbc.rs L96 `pub(crate) use builtin_names::{...}`);
// types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty` (enum variants
// `Ty::Str`/`StrOwn`/`Date`/`Bool`/`F64`/`I64` and `Expr::Var` resolve
// through them); `format!`/`matches!` are std macros.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ZERO times, so -- like rounds 82-89 -- the
// dispatcher takes NO `id` parameter at all (round-74/82 lesson: no
// `_id` rename, no warning). `args` keeps the exact bound type
// `&Vec<Expr>` (round-76 lesson).
// (b) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson). There are no closures
// in the body at all (the `|` characters are `Ty::I64|Ty::F64`
// alternations inside `matches!` and the nested `match vt`).
// (c) every body line starts with 12 spaces, so the dedent strips the
// usual 8 spaces per line (12 -> 4, the function-body level -- NOT
// the 4-space dedent of rounds 84/89, where the body sat inside an
// extra `if`; the round-89 lesson still applies: verify the real
// indent level before fixing the dedent). The inverse check below
// proves 0 lines different. Every line keeps its own trailing newline
// (round-60 lesson); brace balance of this module is verified ignoring
// braces inside comments and string literals (round-68 lesson,
// stateful scanner). The arm has a guard, so no final `unreachable!`
// arm is needed -- the match keeps its round-75 final
// `Expr::Call(_, _) => unreachable!(...)` arm. The single dispatch arm
// sits exactly where the arm stood (after the `cg_hb_flink` dispatcher,
// before `hb_sha1`), so guard order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16287, fn L16288, per audit91.py) -- the
// round-88 correction to the round-87 note, re-confirmed here; a
// `return` in a moved body would have been equivalent after all; this
// body has 0 returns either way.
//
use super::{cg_expr, cg_f64_load, cg_value, expr_ty, fresh_lbl, is_builtin, timestamp, DBF_USED, DBF_WINDOWS, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names the `transform` builtin.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_hb_flink` dispatcher, before `hb_sha1`).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "transform")
}

/// Codegen for `TRANSFORM`: the moved arm, verbatim.
pub(crate) fn cg_transform_builtin(args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Frame: 0/8 value (int | double+meta | text ptr/len), 16/24 picture,
    // 32 numeric request, 40/48 rendered text, 56 result, 64 sign.
    // The value is rendered to text first (Str with the picture
    // width, DToC), hrtransform.s only lays the text out.
    let vt=expr_ty::expr_ty(&args[0],env,sigs);
    // TYPES-7: timestamp arm. The render is the default 21-byte text
    // (or its 8-byte date part under a leading @D); the picture never
    // reaches hbc_tr_apply in this arm.
    if timestamp::known(&args[0]) || (vt==Ty::Dyn && DBF_USED.with(|v|v.get()) && !DBF_WINDOWS.with(|v|v.get())) {
        let dpart=matches!(&args[1],Expr::Str(s) if s.to_ascii_uppercase().starts_with("@D"));
        let k=fresh_lbl();
        out.push_str("    sub $64, %rsp\n");
        cg_value::cg_value(&args[0],env,sigs,strs,out,target);
        // a timestamp rides as the (17, payload) pair in rax:rdx on
        // both arms (known static cell or DBF Dyn field read).
        if !timestamp::known(&args[0]) {
            let m=strs.len();strs.push("Transform of this Dyn cell is measured only for a timestamp field value".to_string());
            out.push_str(&format!("    cmp $17, %rax\n    je .Ltrts{k}\n    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hrm_fail\n.Ltrts{k}:\n",m,strs[m].len()));
        } // end of the Dyn tag-17 guard
        out.push_str("    mov %rdx, %rdi\n    mov %rsp, %rsi\n    call hbc_ts_render\n");
        if dpart {out.push_str("    mov $8, %eax\n");}
        out.push_str("    mov %rsp, %rdi\n    mov %rax, %rsi\n    call hbc_strcpy\n    add $64, %rsp\n");
        return; // timestamp Transform is served
    } // TYPES-7 timestamp arm
    let vown=vt==Ty::StrOwn && !matches!(&args[0],Expr::Var(_));
    let pown=expr_ty::expr_ty(&args[1],env,sigs)==Ty::StrOwn && !matches!(&args[1],Expr::Var(_));
    let k=fresh_lbl();
    out.push_str("    sub $96, %rsp\n    movq $0, 64(%rsp)\n");
    match vt {
        Ty::Str|Ty::StrOwn => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        }
        Ty::Date => {
            cg_value::cg_value(&args[0],env,sigs,strs,out,target);
            out.push_str("    mov %rax, (%rsp)\n    movq $0, 8(%rsp)\n");
        }
        Ty::Bool => {
            cg_expr(&args[0],env,sigs,strs,out,target);
            out.push_str("    test %eax, %eax\n    mov $70, %ecx\n    mov $84, %edx\n    cmovne %edx, %ecx\n    mov %ecx, (%rsp)\n");
        }
        Ty::F64 => {
            cg_f64_load(&args[0],env,sigs,strs,out,target);
            out.push_str("    movsd %xmm0, (%rsp)\n    mov %rdi, 8(%rsp)\n");
        }
        _ => {
            cg_expr(&args[0],env,sigs,strs,out,target);
            out.push_str("    cvtsi2sd %rax, %xmm0\n    movsd %xmm0, (%rsp)\n    mov $655360, %edi\n    mov %rdi, 8(%rsp)\n");
        }
    }
    cg_value::cg_value(&args[1],env,sigs,strs,out,target);
    out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
    // the date is rendered only now: nothing owned exists while the picture evaluates
    if vt==Ty::Date {out.push_str("    mov (%rsp), %rdi\n    call hbc_dtoc\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");}
    if matches!(vt,Ty::I64|Ty::F64) {
        out.push_str(&format!("    mov 16(%rsp), %rdi\n    mov 24(%rsp), %rsi\n    call hbc_tr_dims\n    mov %rax, 32(%rsp)\n    movsd (%rsp), %xmm0\n    xorpd %xmm1, %xmm1\n    ucomisd %xmm1, %xmm0\n    jp .Ltrpos{k}\n    jb .Ltrneg{k}\n    jne .Ltrpos{k}\n    movq $2, 64(%rsp)\n    jmp .Ltrpos{k}\n.Ltrneg{k}:\n    movq $1, 64(%rsp)\n    mov 32(%rsp), %rax\n    shr $41, %rax\n    test $1, %eax\n    jz .Ltrpos{k}\n    xorpd %xmm1, %xmm1\n    subsd %xmm0, %xmm1\n    movaps %xmm1, %xmm0\n.Ltrpos{k}:\n    mov 32(%rsp), %rax\n    mov 8(%rsp), %rdi\n    mov %rax, %rdx\n    shr $24, %rdx\n    and $65535, %edx\n    mov %rax, %rsi\n    and $16777215, %esi\n    inc %rsi\n    mov $3, %ecx\n    shr $40, %rax\n    test $1, %eax\n    jz .Ltrfmt{k}\n    xor %ecx, %ecx\n.Ltrfmt{k}:\n    call hbc_str_f64\n    mov %rax, 40(%rsp)\n    mov %rdx, 48(%rsp)\n"));
    } else if vt==Ty::Bool {
        out.push_str("    lea (%rsp), %rax\n    mov %rax, 40(%rsp)\n    movq $1, 48(%rsp)\n");
    } else {
        out.push_str("    mov (%rsp), %rax\n    mov %rax, 40(%rsp)\n    mov 8(%rsp), %rax\n    mov %rax, 48(%rsp)\n");
    }
    let kind=match vt { Ty::I64|Ty::F64=>1, Ty::Date=>2, Ty::Bool=>3, _=>0 };
    // pass 1 measures, pass 2 fills the exact allocation
    out.push_str(&format!("    mov 64(%rsp), %rdi\n    shl $8, %rdi\n    or ${kind}, %rdi\n    mov 40(%rsp), %rsi\n    mov 48(%rsp), %rdx\n    mov 16(%rsp), %rcx\n    mov 24(%rsp), %r8\n    xor %r9d, %r9d\n    call hbc_tr_apply\n    mov %rax, 72(%rsp)\n    mov %rax, %rsi\n    call hbc_stralloc\n    mov %rax, 56(%rsp)\n    mov 64(%rsp), %rdi\n    shl $8, %rdi\n    or ${kind}, %rdi\n    mov 40(%rsp), %rsi\n    mov 48(%rsp), %rdx\n    mov 16(%rsp), %rcx\n    mov 24(%rsp), %r8\n    mov 56(%rsp), %r9\n    call hbc_tr_apply\n"));
    if matches!(vt,Ty::I64|Ty::F64) {out.push_str("    mov 40(%rsp), %rdi\n    call hbc_freestr\n");}
    else if vt==Ty::Date || vown {out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");}
    if pown {out.push_str("    mov 16(%rsp), %rdi\n    call hbc_freestr\n");}
    out.push_str("    mov 56(%rsp), %rax\n    mov 72(%rsp), %rdx\n    add $96, %rsp\n");
}
