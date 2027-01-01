// cg_cstr_dyn, extracted from hbc.rs in round 160
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-159: the code moved verbatim. This is the whole top-level
// function L15505-L15528 (24 lines) pre-move, confirmed by
// ~/workspace/hr-gate160/audit160.py (AUDIT160 OK), plus its
// header comment L15501-L15504, which describes only this
// function and moves with it (round-159 precedent).
// Separability audit (before touching anything): the function
// takes the Dyn operand and the usual codegen context, appends
// asm to `out`, and contains no return / break / continue on
// code lines (word-boundary regex, comments stripped first,
// round-119/149 lesson); the only closure is the `|v|` in the
// thread-local flag set, which captures nothing (round-120
// lesson), so it moves verbatim; parameter use a 4, env 2,
// sigs 2, strs 2, out 16, target 2 on code lines; free names
// exactly the 10 imports below (dyn_expr_owned, fresh_lbl,
// cg_expr, cg_dyn_stack_release, lit_origin, the thread-local
// flag, CgLocal, Expr, Sig, Target), so the module needs
// exactly one import statement. ONE call site in the whole
// src/ tree: src/cg_hb_cstr.rs:95, the arm dispatcher moved in
// round 83, now qualified with the module path and its import
// re-pointed to the module-path form (round-157 precedent).
// The string branch has a multiline `if owned{...}` block
// (L15522-L15526 pre-move), moved verbatim. The four branch
// labels are the asm marker (round-83 probes): they are emitted
// for every Dyn site whatever the runtime tag is, so label
// counts pin the ARM while the runtime stdout/rc pin the BRANCH
// taken (int vs float vs string vs bad tag). The header of this
// module does not name the labels literally (round-149 lesson:
// a literal mention in a comment would inflate the
// label-occurrence counts).
// Coverage note: probes in ~/workspace/hr-gate160/probes/
// (9 new probes), verified mode-stable on the before binary
// (probe160.py, 0 failures): Dyn int -> "        42", Dyn float
// -> "         1.5", Dyn string -> "hi", Dyn bad tag (NIL) ->
// catchable type error rc 1, Dyn via a function result (int +
// float), plus the negative controls (typed int / F64 / Str:
// zero branch labels) and the two compile rejections.
use super::{cg_dyn_stack_release, cg_expr, dyn_expr_owned, fresh_lbl, lit_origin, STR_ORIGIN_USED, CgLocal, Expr, Sig, Target};

// hb_CStr(Dyn) (clean-room Round increment): string payloads pass through as
// an owned copy of themselves; integer kinds render the Str() default field;
// a float payload renders the Str() default image. Other kinds: the
// catchable type error.
pub(crate) fn cg_cstr_dyn(a:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target){
    let owned=dyn_expr_owned::dyn_expr_owned(a);let k=fresh_lbl();
    cg_expr(a,env,sigs,strs,out,target);
    out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov (%rsp), %rax\n    and $255, %eax\n    je .Lcsi{k}\n    cmp $9, %eax\n    je .Lcsi{k}\n    cmp $5, %eax\n    je .Lcsf{k}\n    cmp $11, %eax\n    je .Lcsdate{k}\n    cmp $2, %eax\n    je .Lcss{k}\n    cmp $4, %eax\n    je .Lcss{k}\n"));
    if owned{cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
    out.push_str(&format!("    add $64, %rsp\n    jmp hbc_type_error\n"));
    STR_ORIGIN_USED.with(|v| v.set(true));
    let chk = if lit_origin::lit_origin(a) { "" } else { "    lea 999999999(%rdi), %r9\n    cmp $1999999998, %r9\n    ja hbc_str_origin_limit\n" };
    out.push_str(&format!(".Lcsi{k}:\n    mov 8(%rsp), %rdi\n{chk}    xor %esi, %esi\n"));
    if owned{cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
    out.push_str(&format!("    call hbc_str_int_field\n    jmp .Lcsd{k}\n"));
    // Float branch: unpack reads the heap payload FIRST; the owned snapshot
    // is released after, with the unpack outputs stashed across it.
    out.push_str(&format!(".Lcsf{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    call hbc_float_unpack\n    movsd %xmm0, 32(%rsp)\n    mov %rdi, 40(%rsp)\n"));
    if owned{cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
    out.push_str(&format!("    movsd 32(%rsp), %xmm0\n    mov 40(%rsp), %rdi\n    xor %esi, %esi\n    xor %edx, %edx\n    xor %ecx, %ecx\n    call hbc_str_f64\n    jmp .Lcsd{k}\n"));
    // Harbour date cells hold YYYYMMDD directly, not an owned pointer.
    out.push_str(&format!(".Lcsdate{k}:\n    mov 8(%rsp), %rdi\n    call hbc_dtoc\n    jmp .Lcsd{k}\n"));
    out.push_str(&format!(".Lcss{k}:\n    mov 8(%rsp), %rdi\n    mov -8(%rdi), %rsi\n    call hbc_strcpy\n"));
    if owned{
        out.push_str(&format!("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n"));
        cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
        out.push_str(&format!("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n"));
    }
    out.push_str(&format!(".Lcsd{k}:\n    add $64, %rsp\n"));
}
