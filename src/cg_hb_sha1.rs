// The `hb_sha1`/`hb_hmac_sha1` `Expr::Call` arm of `cg_expr_inner`,
// extracted from hbc.rs in round 92 (2026-12-09). Split of src/hbc.rs,
// same method as rounds 14-91: the code moved verbatim, comments
// included. This is the single arm L15891-15910 (20 lines), confirmed by
// ~/workspace/hr-gate92/audit92.py, exactly as the round-91 note said --
// unlike hb_cstr, which was 34 lines not 61, and padr, 24 not 73:
// `HB_SHA1` (1 string arg) and `HB_HMAC_SHA1` (2 string args) share one
// arm that emits the digest scaffolding (128-byte frame, seq-guard with
// catch label, per-arg `hbc_strcpy` with owned-temp release, an optional
// third arg selecting raw (20-byte) vs hex (40-char) output via
// `hbc_sha1_digest` / `hbc_hmac_sha1_digest` + `hbc_sha1_hex`, and the
// unwind catch that frees partial args). The third argument is evaluated
// with `cg_expr`, not `cg_value`, because it is a boolean selector.
// Separability audit (before touching anything;
// ~/workspace/hr-gate92/audit92.py): the arm appears exactly once as a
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
// `cg_hb_jsondecode` dispatcher, the round-89 `cg_ctod` dispatcher,
// the round-90 `cg_hb_flink` dispatcher and the round-91 `cg_transform`
// dispatcher -- all disjoint from `hb_sha1`/`hb_hmac_sha1`, and no other
// dispatcher `handles` mentions either name (the other `hb_sha1`
// mentions are the `type_expr` guard at L7960, the `apply_moves`
// guard at L13822 and the `expr_ty` guard at L17068 -- different functions,
// not this match; filtered by the exact guard text, round-91 lesson).
// 0 `return` / 0 `break`/`continue`; brace balance 11/11; no nested
// fns; the only closures are `|v|` (the `THREADS` check) and the `||`
// of the guard itself, neither shadows `e`. No line the scanner blanks,
// so no round-79 dedent hazard: every body line starts with 12 spaces.
// Free identifiers all resolve via `super::`: fns `cg_expr`,
// `expr_ty`, `fresh_lbl` (private fns of hbc.rs, visible to
// its child modules); `cg_value` (module src/cg_value.rs);
// re-export `is_builtin` (hbc.rs L99 `pub(crate) use
// builtin_names::{...}`); thread-local `THREADS` (hbc.rs
// `thread_local!`, same `super::THREADS` precedent as cg_valtype.rs);
// types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty` (enum variants
// `Ty::StrOwn` and `Expr::Var` resolve through them); `format!`/
// `matches!`/`eprintln!` are std macros.
// Forced deviations from the usual dispatcher shape:
// (a) the body uses `id` ONCE (L15893, `is_builtin(id,"hb_sha1")`, a
// read -- never cloned into a `String`), so -- like round 90, unlike
// rounds 82-89, where the body used `id` zero times -- the dispatcher
// DOES take `id: &str`: `&str` suffices (round-81 lesson; no E0308).
// `args` keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
// (b) the body uses bare `e` ZERO times, so the dispatcher needs NO
// extra `e` parameter (round-77/79/80/84 lesson). The only closures
// are `|v|` and the guard `||`; neither shadows `e`.
// (c) the body calls `process::exit(1)` under `THREADS` (L15892) --
// moved verbatim with identical effect, and this module has its own
// `use std::process;` (round-75 precedent: hbc.rs imports it privately
// at L132, so a child module cannot rely on `super::process`;
// cg_hb_flink.rs does exactly this, round 90).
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
// sits exactly where the arm stood (after the `cg_transform`
// dispatcher, before `hrbase_wait`), so guard order is unchanged.
// The `cg_expr_inner` match DOES close as the last statement of the
// function (match closes L16238, fn L16239, per audit92.py) -- the
// round-88 correction to the round-87 note, re-confirmed here; a
// `return` in a moved body would have been equivalent after all; this
// body has 0 returns either way.
//
use std::process;

use super::{cg_expr, cg_value, expr_ty, fresh_lbl, is_builtin, THREADS, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` names `hb_sha1` or `hb_hmac_sha1`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `cg_transform` dispatcher, before `hrbase_wait`).
pub(crate) fn handles(id: &str) -> bool {
    is_builtin(id, "hb_sha1") || is_builtin(id, "hb_hmac_sha1")
}

/// Codegen for `HB_SHA1` / `HB_HMAC_SHA1`: the moved arm, verbatim.
pub(crate) fn cg_hb_sha1_builtin(id: &str, args: &Vec<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if THREADS.with(|v|v.get()){eprintln!("error: SHA1/HMAC does not support threads in this increment");process::exit(1);}
    let nstr=if is_builtin(id,"hb_sha1"){1}else{2};let guard=fresh_lbl();
    out.push_str(&format!("    sub $128, %rsp\n    movq $0, (%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 32(%rsp)\n    movq $0, 40(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lsha_eval{guard}\n    lea .Lsha_catch{guard}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 40(%rsp)\n.Lsha_eval{guard}:\n"));
    for (i,a) in args[..nstr].iter().enumerate(){
        cg_value::cg_value(a,env,sigs,strs,out,target);
        out.push_str("    mov %rax, 48(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
        out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
        if expr_ty::expr_ty(a,env,sigs)==Ty::StrOwn && !matches!(a,Expr::Var(_)){out.push_str("    mov 48(%rsp), %rdi\n    call hbc_freestr\n");}
    }
    if args.len()>nstr {cg_expr(&args[nstr],env,sigs,strs,out,target);out.push_str("    mov %rax, 32(%rsp)\n");}
    out.push_str(&format!("    cmpq $0, 40(%rsp)\n    je .Lsha_invoke{guard}\n    call hbc_seq_pop\n.Lsha_invoke{guard}:\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n"));
    if nstr==1{out.push_str("    lea 64(%rsp), %rdx\n    call hbc_sha1_digest\n");}
    else{out.push_str("    mov 16(%rsp), %rdx\n    mov 24(%rsp), %rcx\n    lea 64(%rsp), %r8\n    call hbc_hmac_sha1_digest\n");}
    out.push_str(&format!("    cmpq $0, 32(%rsp)\n    je .Lsha_hex{guard}\n    lea 64(%rsp), %rdi\n    mov $20, %esi\n    call hbc_strcpy\n    mov %rax, 96(%rsp)\n    mov %rdx, 104(%rsp)\n    jmp .Lsha_release{guard}\n.Lsha_hex{guard}:\n    mov $40, %esi\n    call hbc_stralloc\n    mov %rax, 96(%rsp)\n    mov %rdx, 104(%rsp)\n    mov %rax, %rsi\n    lea 64(%rsp), %rdi\n    call hbc_sha1_hex\n.Lsha_release{guard}:\n"));
    for i in 0..nstr{out.push_str(&format!("    mov {}(%rsp), %rdi\n    call hbc_freestr\n",i*16));}
    out.push_str(&format!("    mov 96(%rsp), %rax\n    mov 104(%rsp), %rdx\n    add $128, %rsp\n    jmp .Lsha_done{guard}\n.Lsha_catch{guard}:\n"));
    for i in 0..nstr{out.push_str(&format!("    mov {}(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lsha_skip{guard}_{i}\n    call hbc_freestr\n.Lsha_skip{guard}_{i}:\n",i*16));}
    out.push_str(&format!("    add $128, %rsp\n    jmp hbc_seq_unwind\n.Lsha_done{guard}:\n"));
}
