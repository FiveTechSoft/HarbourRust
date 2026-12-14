// cg_hb_at_dispatch, extracted from
// hbc.rs in round 305 (2026-12-13).
// Split of src/hbc.rs, same method
// as rounds 14-304: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of cg_hb_at, one
// level shallower here). One exempt
// line: the blank line closing the
// body, which dedents to itself. No
// column-0 lines, no line ending
// with a backslash (so no backslash
// continuation can be touched), no
// odd-quote lines and no raw or
// multiline string literals. The
// inverse check in move305.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured on the push-prep6 tree
// (1ae914e plus the uncommitted
// rounds 297-304 patch; rounds
// 292-296 already in remote as
// 184447a, tree identical to
// 1ae914e): the largest whole
// bodies below the pending giants
// real_main 407, check_stmts 970
// and emit_asm_inner 3,379 are
// cg_round_discard_arg and cg_hb_at
// at 39 lines each, then
// fd1_floaty 38. Chosen cg_hb_at
// over the tied cg_round_discard_arg
// because it is the cleaner
// separable body: no return, break
// or continue (the one "break" in
// the span is the break-only-pad
// comment), no nested fn, no
// closures, no recursion and no
// thread-locals or statics read or
// written directly (fresh_lbl keeps
// its atomic counter in hbc.rs,
// called once for the guard label
// and once per dyn-string check or
// scan, in the same order), while
// cg_round_discard_arg carries
// three early returns and two
// CLASSES thread-local reads. The
// whole-body pattern makes it
// mechanical: hbc.rs keeps a 3-line
// wrapper with the signature
// intact, so the 2 external call
// sites (the hb_rat and hb_at arms
// in cg_num_at_builtins) keep
// calling the wrapper unchanged.
// The effect is directly probeable:
// HB_AT/HB_RAT bounded byte search
// with left-to-right evaluation,
// both strings retained as owned
// copies before the bounds can call
// user code, a sequence catch pad
// freeing the copies on unwind
// (forward chooses the break-only
// pad when no error pad is active,
// reverse always pushes the error
// pad), forward start/end clipping
// (.Lhbat_start/end/miss/done) vs
// reverse start clamping and
// last-start capping
// (.Lhbrat_start/miss/done), NIL
// bounds defaulting to 1 / haystack
// length, the dyn readonly-iterator
// string check (.Lhbat_string) and
// owned-temp release after copying.
// DESIGN (whole body as one
// helper): the guard pad, the
// retained copies, the bound
// defaults and the two scans share
// one stack frame layout and one
// catch label; splitting forward
// from reverse would duplicate the
// frame contract. EQUIVALENCE:
// every expression is evaluated in
// the original order with the same
// short-circuiting; nothing is
// evaluated in the caller beyond
// passing the same arguments. Free
// names via super::: types Expr,
// CgLocal, Sig, Target and Ty, fn
// fresh_lbl, and modules cg_value
// and expr_ty.

use super::{cg_value, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};

pub(crate) fn cg_hb_at_dispatch(args:&[Expr],env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target,reverse:bool) {
let guard=fresh_lbl();
if reverse {
    out.push_str(&format!("    sub $80, %rsp\n    movq $0, (%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 56(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lhbat_eval{guard}\n    lea .Lhbat_catch{guard}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 56(%rsp)\n.Lhbat_eval{guard}:\n"));
} else {
    // A bare SEQUENCE catches explicit BREAK but must not see RTL faults.
    // Use its existing break-only pad when no error-catching pad is active.
    out.push_str(&format!("    sub $80, %rsp\n    movq $0, (%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 56(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    jne .Lhbat_errorpad{guard}\n    cmpq $0, hbc_seq_depth(%rip)\n    je .Lhbat_eval{guard}\n    lea .Lhbat_catch{guard}(%rip), %rdi\n    call hbc_seq_push_bo\n    jmp .Lhbat_padready{guard}\n.Lhbat_errorpad{guard}:\n    lea .Lhbat_catch{guard}(%rip), %rdi\n    call hbc_seq_push\n.Lhbat_padready{guard}:\n    movq $1, 56(%rsp)\n.Lhbat_eval{guard}:\n"));
}
for i in 0..2 {
    cg_value::cg_value(&args[i],env,sigs,strs,out,target);
    if expr_ty::expr_ty(&args[i],env,sigs)==Ty::Dyn {
        let k=fresh_lbl();
        out.push_str(&format!("    @HBC_TAG_KIND@cmp $2, %rax@HBC_TAG_END@\n    je .Lhbat_string{k}\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne hbc_type_error\n.Lhbat_string{k}:\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n"));
    }
    out.push_str("    mov %rax, 64(%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
    out.push_str(&format!("    mov %rax, {}(%rsp)\n    mov %rdx, {}(%rsp)\n",i*16,i*16+8));
    if expr_ty::expr_ty(&args[i],env,sigs)==Ty::StrOwn && !matches!(&args[i],Expr::Var(_)) {out.push_str("    mov 64(%rsp), %rdi\n    call hbc_freestr\n");}
}
if args.len()>2 && !matches!(&args[2],Expr::Nil) {cg_value::cg_value(&args[2],env,sigs,strs,out,target);}
else {out.push_str("    mov $1, %eax\n");}
out.push_str("    mov %rax, 32(%rsp)\n");
if args.len()>3 && !matches!(&args[3],Expr::Nil) {cg_value::cg_value(&args[3],env,sigs,strs,out,target);}
else {out.push_str("    mov 24(%rsp), %rax\n");}
out.push_str(&format!("    mov %rax, 40(%rsp)\n    cmpq $0, 56(%rsp)\n    je .Lhbat_invoke{guard}\n    call hbc_seq_pop\n.Lhbat_invoke{guard}:\n"));
let k=fresh_lbl();
if reverse {
    // The oracle clamps starts below 1. It subtracts needle length
    // from end at signed 64-bit width, then caps that last start by
    // the last physically readable byte offset before moving pointers.
    out.push_str(&format!("    mov 32(%rsp), %r8\n    cmp $1, %r8\n    jge .Lhbrat_start{k}\n    mov $1, %r8d\n.Lhbrat_start{k}:\n    dec %r8\n    mov %r8, 32(%rsp)\n    mov 8(%rsp), %rsi\n    test %rsi, %rsi\n    jz .Lhbrat_miss{k}\n    mov 24(%rsp), %rax\n    sub %rsi, %rax\n    js .Lhbrat_miss{k}\n    mov 40(%rsp), %rcx\n    sub %rsi, %rcx\n    cmp %rax, %rcx\n    cmovg %rax, %rcx\n    cmp %r8, %rcx\n    jl .Lhbrat_miss{k}\n    sub %r8, %rcx\n    add %rsi, %rcx\n    mov 16(%rsp), %rdx\n    add %r8, %rdx\n    mov (%rsp), %rdi\n    call hbc_rat\n    test %rax, %rax\n    jz .Lhbrat_done{k}\n    add 32(%rsp), %rax\n    jmp .Lhbrat_done{k}\n.Lhbrat_miss{k}:\n    xor %eax, %eax\n.Lhbrat_done{k}:\n"));
} else {
    out.push_str(&format!("    mov 32(%rsp), %r8\n    test %r8, %r8\n    js .Lhbat_miss{}\n    jnz .Lhbat_start{}\n    mov $1, %r8d\n.Lhbat_start{}:\n    dec %r8\n    mov %r8, 32(%rsp)\n    cmp 24(%rsp), %r8\n    jae .Lhbat_miss{}\n    mov 40(%rsp), %rcx\n    cmp 24(%rsp), %rcx\n    jbe .Lhbat_end{}\n    mov 24(%rsp), %rcx\n.Lhbat_end{}:\n    cmp %r8, %rcx\n    jbe .Lhbat_miss{}\n    sub %r8, %rcx\n    mov 16(%rsp), %rdx\n    add %r8, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_at\n    test %rax, %rax\n    jz .Lhbat_done{}\n    add 32(%rsp), %rax\n    jmp .Lhbat_done{}\n.Lhbat_miss{}:\n    xor %eax, %eax\n.Lhbat_done{}:\n",k,k,k,k,k,k,k,k,k,k,k));
}
out.push_str("    mov %rax, 48(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 16(%rsp), %rdi\n    call hbc_freestr\n    mov 48(%rsp), %rax\n    xor %edx, %edx\n    add $80, %rsp\n");    out.push_str(&format!("    jmp .Lhbat_exit{guard}\n.Lhbat_catch{guard}:\n"));
for i in 0..2 {out.push_str(&format!("    mov {}(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lhbat_skip{guard}_{i}\n    call hbc_freestr\n.Lhbat_skip{guard}_{i}:\n",i*16));}
out.push_str(&format!("    add $80, %rsp\n    jmp hbc_seq_unwind\n.Lhbat_exit{guard}:\n"));

}
