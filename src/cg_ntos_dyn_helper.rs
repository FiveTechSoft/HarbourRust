// cg_ntos_dyn, extracted from hbc.rs in round 159
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-158: the code moved verbatim. This is the whole top-level
// function L15504-L15521 (18 lines) pre-move, confirmed by
// ~/workspace/hr-gate159/audit159.py (AUDIT159 OK), plus its
// header comment L15500-L15503, which describes only this
// function and moves with it (unlike round 158's batch comment,
// which stayed in hbc.rs because it describes the whole batch).
// Separability audit (before touching anything): the function
// takes the Dyn operand and the usual codegen context, appends
// asm to `out`, and contains no return / break / continue on
// code lines (word-boundary regex, comments stripped first,
// round-119/149 lesson); no closures -- 0 `|` bars in the span;
// parameter use a 3, env 2, sigs 2, strs 2, out 13, target 2 on
// code lines; free names exactly the 8 imports below
// (dyn_expr_owned, fresh_lbl, cg_expr, cg_dyn_stack_release,
// CgLocal, Expr, Sig, Target), so the module needs exactly one
// import statement. ONE call site in the whole src/ tree:
// src/cg_ntos_dyn.rs:130, the arm dispatcher moved in round
// 127, now qualified with the module path and its import
// re-pointed from the helper name to this module name. The
// hbc.rs dispatch L15354 calls the ARM
// (cg_ntos_dyn::cg_ntos_dyn_builtin), not the helper, and is
// untouched. The three branch labels are the asm marker
// (round-127 probes): they are emitted for every Dyn site
// whatever the runtime tag is, so label counts pin the ARM
// while the runtime stdout/rc pin the BRANCH taken (int vs
// float vs bad tag). The header of this module does not name
// the labels literally (round-149 lesson: a literal mention
// in a comment would inflate the label-occurrence counts).
// Coverage note: probes in ~/workspace/hr-gate159/probes/
// (the round-127 set, copied), verified mode-stable on the
// before binary (probe159.py, 0 failures): Dyn int -> "42",
// Dyn float -> "1.5", Dyn bad tag -> catchable type error
// rc 1, Dyn via function return (int + float), plus the
// negative controls (typed int / F64: zero branch labels)
// and the two compile rejections.
use super::{cg_dyn_stack_release, cg_expr, dyn_expr_owned, fresh_lbl, CgLocal, Expr, Sig, Target};

// hb_ntos(Dyn) (clean-room Round increment): dispatch on the payload kind.
// Integer kinds render the plain integer image; a float payload renders the
// Str() default image with spaces trimmed (oracle Show() column 1 keeps the
// value's own decimals). Any other kind is the catchable type error.
pub(crate) fn cg_ntos_dyn(a:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target){
    let owned=dyn_expr_owned::dyn_expr_owned(a);let k=fresh_lbl();
    cg_expr(a,env,sigs,strs,out,target);
    out.push_str(&format!("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n"));
    out.push_str(&format!("    mov (%rsp), %rax\n    and $255, %eax\n    je .Lnti{k}\n    cmp $9, %eax\n    je .Lnti{k}\n    cmp $5, %eax\n    je .Lntf{k}\n"));
    if owned{cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
    out.push_str(&format!("    add $48, %rsp\n    jmp hbc_type_error\n"));
    out.push_str(&format!(".Lnti{k}:\n    mov 8(%rsp), %rdi\n"));
    if owned{cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
    out.push_str(&format!("    call hbc_str_int_plain\n    jmp .Lntd{k}\n"));
    // Float branch: unpack reads the heap payload, so the owned snapshot is
    // released only AFTER hbc_float_unpack has loaded it (the unpack outputs
    // are stashed across the release, which clobbers caller-saved regs).
    out.push_str(&format!(".Lntf{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    call hbc_float_unpack\n    movsd %xmm0, 16(%rsp)\n    mov %rdi, 24(%rsp)\n"));
    if owned{cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);}
    out.push_str(&format!("    movsd 16(%rsp), %xmm0\n    mov 24(%rsp), %rdi\n    xor %esi, %esi\n    xor %edx, %edx\n    xor %ecx, %ecx\n    call hbc_str_f64\n    mov %rax, 16(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $3, %edx\n    call hbc_trim\n    mov %rax, 24(%rsp)\n    mov %rdx, 32(%rsp)\n    mov 16(%rsp), %rdi\n    call hbc_freestr\n    mov 24(%rsp), %rax\n    mov 32(%rsp), %rdx\n"));
    out.push_str(&format!(".Lntd{k}:\n    add $48, %rsp\n"));
}
