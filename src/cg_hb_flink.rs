// The `hb_flink` family `Expr::Call` arm of `cg_expr_inner`,
// extracted from hbc.rs in round 90 (2026-12-09). Split of src/hbc.rs,
// same method as rounds 14-89: the code moved verbatim, comments
// included. This is the single arm L15887-15915 (29 lines), confirmed by
// ~/workspace/hr-gate90/audit90.py, exactly as the round-89 note said --
// unlike hb_cstr, which was 34 lines not 61, and padr, 24 not 73:
// `HB_FLINK`/`HB_FLINKSYM`/`HB_FLINKREAD`/`HB_MEMOWRIT`/`HB_DIRCREATE`/
// `FERROR` share one arm that emits the link/memo/dir sequence-call
// scaffolding (stack frame, seq-guard, per-arg `hbc_flink_cstr`, the
// `hbc_flink_read`/`hbc_flink_dir`/`hbc_flink_memo`/`hbc_flink_pair`
// dispatch, and the unwind catch that frees partial args). `FERROR`
// with no args just loads `hbc_ferror_value`; empty-arg calls set
// `hbc_ferror_value` to 2 (except `hb_dircreate`) or allocate an empty
// string for `hb_flinkread`.
// Separability audit (before touching anything;
// ~/workspace/hr-gate90/audit90.py): the arm appears exactly once as a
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
// `cg_hb_jsondecode` dispatcher and the round-89 `cg_ctod` dispatcher --
// all disjoint from these six names, and no other dispatcher `handles`
// mentions any of them (the other `hb_flink` mentions are the
// `hbc_flink_*` runtime helpers and the checker-side thread guard in
// hbc.rs -- different functions, not this match). 0 `return` / 0
// `break`/`continue`; brace balance 18/18; no nested fns; the only
// closures are `|b|` (guard, stays in `handles`) and `|v|` (the
// `THREADS` check), neither shadows `e`. No line the scanner blanks,
// so no round-79 dedent hazard: every body line starts with 12 spaces.
// Free identifiers all resolve via `super::`: fns `cg_value`, `expr_ty`,
// `fresh_lbl` (private fns of hbc.rs, visible to its child modules);
// re-export `is_builtin` (hbc.rs L96 `pub(crate) use
// builtin_names::{...}`); thread-local `THREADS` (hbc.rs
// `thread_local!`, same `super::THREADS` precedent as cg_valtype.rs);
// types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty` (enum variants
// `Ty::StrOwn` and `Expr::Var` resolve through them); `format!`/
// `matches!`/`eprintln!` are std macros.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` 7 times (all `is_builtin(id, ...)` guards),
// so -- unlike rounds 82-89, where the body used `id` zero times --
// the dispatcher DOES take `id: &str`: the body never clones `id`
// into a `String`, so `&str` suffices (round-81 lesson; no E0308).
// `args` keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
// (b) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson). The only closures
// are `|b|` and `|v|`; neither shadows `e`.
// (c) the body calls `process::exit(1)` under `THREADS` (L15888) --
// moved verbatim with identical effect, and this module has its own
// `use std::process;` (round-75 precedent: hbc.rs imports it privately
// at L130, so a child module cannot rely on `super::process`;
// cg_generic_call_builtins.rs L45-46, L66 does exactly this).
// (d) every body line starts with 12 spaces, so the dedent strips the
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
// sits exactly where the arm stood (after the `cg_ctod` dispatcher,
// before `transform`), so guard order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16314, fn L16315, per audit90.py) -- the
// round-88 correction to the round-87 note, re-confirmed here; a
// `return` in a moved body would have been equivalent after all; this
// body has 0 returns either way.
//
use std::process;

use super::{cg_value, expr_ty, fresh_lbl, is_builtin, THREADS, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names one of the six link/memo/dir/ferror builtins.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_ctod` dispatcher, before `transform`).
pub(crate) fn handles(id: &str) -> bool {
    ["hb_flink","hb_flinksym","hb_flinkread","hb_memowrit","hb_dircreate","ferror"].iter().any(|b|is_builtin(id,b))
}

/// Codegen for `HB_FLINK` and family: the moved arm, verbatim.
pub(crate) fn cg_hb_flink_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if THREADS.with(|v|v.get()){eprintln!("error: Linux filesystem links/FError do not support threads in this increment");process::exit(1);}
    if is_builtin(id,"ferror") && matches!(target,Target::Windows) {out.push_str("    call hbc_fileio_error\n");return;}
    if is_builtin(id,"hb_memowrit") && matches!(target,Target::Windows) {
        out.push_str("    sub $64, %rsp\n");
        for (i,a) in args.iter().enumerate() {
            cg_value::cg_value(a,env,sigs,strs,out,target);
            out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
        }
        out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    call hbc_fileio_memowrite\n    mov %rax, 48(%rsp)\n");
        for (i,a) in args.iter().enumerate() {if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn&&!matches!(a,Expr::Var(_)){out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16));}}
        out.push_str("    mov 48(%rsp), %rax\n    xor %edx, %edx\n    add $64, %rsp\n");
        return;
    }
    out.push_str("    .globl _start\n");
    if is_builtin(id,"ferror") {out.push_str("    mov hbc_ferror_value(%rip), %rax\n    xor %edx, %edx\n");}
    else if args.is_empty() {
        if !is_builtin(id,"hb_dircreate"){out.push_str("    movq $2, hbc_ferror_value(%rip)\n");}
        if is_builtin(id,"hb_flinkread"){out.push_str("    xor %esi, %esi\n    call hbc_stralloc\n");}
        else {out.push_str("    mov $-1, %rax\n    xor %edx, %edx\n");}
    } else {
        let guard=fresh_lbl();
        out.push_str(&format!("    sub $64, %rsp\n    movq $0, (%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 40(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lflinkevaluate{guard}\n    lea .Lflinkcatch{guard}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 40(%rsp)\n.Lflinkevaluate{guard}:\n"));
        for (i,a) in args.iter().enumerate() {
            cg_value::cg_value(a,env,sigs,strs,out,target);
            out.push_str("    mov %rax, 32(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_flink_cstr\n");
            out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
            if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn&&!matches!(a,Expr::Var(_)){out.push_str("    mov 32(%rsp), %rdi\n    call hbc_freestr\n");}
        }
        out.push_str(&format!("    cmpq $0, 40(%rsp)\n    je .Lflinkinvoke{guard}\n    call hbc_seq_pop\n.Lflinkinvoke{guard}:\n    mov (%rsp), %rdi\n"));
        if is_builtin(id,"hb_flinkread"){out.push_str("    call hbc_flink_read\n");}
        else if is_builtin(id,"hb_dircreate"){out.push_str("    call hbc_flink_dir\n");}
        else if is_builtin(id,"hb_memowrit"){out.push_str("    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    call hbc_flink_memo\n");}
        else {out.push_str(&format!("    mov 16(%rsp), %rsi\n    mov ${}, %edx\n    call hbc_flink_pair\n",if is_builtin(id,"hb_flink"){86}else{88}));}
        out.push_str("    mov %rax, 48(%rsp)\n    mov %rdx, 56(%rsp)\n");
        for i in 0..args.len(){out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16));}
        out.push_str(&format!("    mov 48(%rsp), %rax\n    mov 56(%rsp), %rdx\n    add $64, %rsp\n    jmp .Lflinkdone{guard}\n.Lflinkcatch{guard}:\n"));
        for i in 0..args.len(){out.push_str(&format!("    mov {}(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lflinkskip{guard}_{i}\n    call hbc_freestr\n.Lflinkskip{guard}_{i}:\n",i*16));}
        out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Lflinkdone{guard}:\n"));
    }
}
