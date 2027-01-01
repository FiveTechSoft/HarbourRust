// cg_dyn_substr_dispatch, extracted from
// hbc.rs in round 391 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-390: the whole body moved
// verbatim, modulo a uniform four-space
// dedent. Every body line starts with at
// least four spaces and no line is a
// string-literal continuation (the asm
// text lives inside format! strings on
// single lines), so no line is exempt
// from the dedent; the inverse check in
// move391.py re-adds the four spaces and
// compares 0 lines different, before
// writing hbc.rs (round-379 lesson). The
// names the body needs from hbc.rs
// arrive by use super:: (fresh_lbl,
// cg_data_value, cg_expr, operr_enabled,
// the sibling module cg_dyn_stack_release
// and the types CgLocal, Expr, Sig,
// Target), in the same order and number
// of uses (cg_expr twice,
// cg_dyn_stack_release three times, the
// rest once); the one production call
// site (in cg_substr, when the first
// argument types Dyn) keeps the wrapper
// with name and signature exact, so no
// caller changes. The two-line comment
// above the function stays in hbc.rs
// over the wrapper, as in recent rounds.
//
// FIFTH round of batch 387-396,
// accumulated uncommitted on ff8a6203
// (batch 377-386; push confirmed in
// remote main as dc08a72 over 6a4e48f,
// by ls-remote at the start of this
// round) plus the uncommitted rounds
// 387-390 splits. The batch accumulates
// locally until round 396; push
// preparation (transplant onto the
// then-current remote HEAD plus full
// re-verification, then push in chunks)
// comes at batch close. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs 9,263
// lines; census391.log in
// ~/workspace/hr-gate391/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14, above
// two bodies at 13. cg_dyn_substr goes
// next as the smaller blast radius of
// the 13 tie: it emits asm with one
// fresh label, but reads and writes no
// thread-local or static of its own and
// has one production caller.
// trace_location, the other 13, writes
// TRACE_LINE, reads four more
// thread-locals and has seven production
// callers; cg_dyn_string_unary (14) is
// the same asm shape one line larger;
// compute_int_only (27) writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// store pointers under unsafe.
//
// What it does: codegen for SubStr when
// the source types Dyn (the checker
// admits this only on ordinary Linux
// without threads or macros; windows
// and macho reject, measured). It
// snapshots the Dyn source via
// cg_data_value before the bounds run,
// evaluates start and count once in
// source order (count defaults to i64
// max when omitted) under a sequence
// landing pad that releases the snapshot
// when a bound throws inside BEGIN
// SEQUENCE, then checks the tag: a
// string (tag 4) goes to hbc_substr on
// the snapshot and returns the owned
// piece; anything else releases the
// snapshot and takes the limit path
// (operr code 1110 type error on Linux,
// sequence throw when caught, plain
// Limit message and panic exit
// otherwise). Measured bounds, kept as
// they are: two and three arguments;
// start 1, last, beyond, zero, negative
// and negative-over; count zero,
// negative, over and huge; empty and
// one-character sources; bare Dyn local
// and STATIC sources enter this path,
// while array-element, parameter and
// nested-SubStr sources type string and
// take the typed path (no .Ldss labels),
// and hash-element, helper-return and
// memvar sources reject; variable,
// expression and helper bounds run once
// in source order, and a bound helper
// reassigning the STATIC owner does not
// change the snapshotted source; start
// or count throwing inside a sequence
// is caught and the snapshot released;
// NIL, integer, float, logical and
// array sources are caught inside a
// sequence and exit with the BASE/1110
// argument error outside one; one or
// four arguments, Dyn, float and string
// bounds reject in the checker.
//
// AUDIT: no closures, no return, no
// break, no continue, no unsafe and no
// recursion; nothing is read from or
// written to any thread-local or static
// by the body itself (operr_enabled
// reads its own). No blank lines and no
// comment lines in the body.
//
// DESIGN (whole body as one helper): the
// snapshot, the bound evaluation under
// the landing pad and the tag check are
// one ownership protocol over the same
// stack slots; splitting them would
// publish a half protocol whose caller
// could release or check in the wrong
// order. The whole-body input is
// already exactly the caller's: the
// arguments in, asm out.
//
// EQUIVALENCE: the same snapshot is
// taken, the same bounds run in the
// same order, the same tag check and
// limit path are emitted, exactly as
// before.

use super::{cg_data_value, cg_dyn_stack_release, cg_expr, fresh_lbl, operr_enabled, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_dyn_substr_dispatch(args:&[Expr],env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
let k=fresh_lbl();
cg_data_value(&args[0],env,sigs,strs,out,target);
out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldss_eval{k}\n    lea .Ldss_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Ldss_eval{k}:\n"));
cg_expr(&args[1],env,sigs,strs,out,target);out.push_str("    mov %rax, 32(%rsp)\n");
if args.len()==3 {cg_expr(&args[2],env,sigs,strs,out,target);} else {out.push_str("    movabs $9223372036854775807, %rax\n");}
out.push_str(&format!("    mov %rax, 40(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Ldss_check{k}\n    call hbc_seq_pop\n.Ldss_check{k}:\n    cmpb $4, (%rsp)\n    jne .Ldss_limit{k}\n    mov 8(%rsp), %rdi\n    mov -8(%rdi), %rsi\n    mov 32(%rsp), %rdx\n    mov 40(%rsp), %rcx\n    call hbc_substr\n    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);out.push_str(&format!("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $64, %rsp\n    jmp .Ldss_end{k}\n.Ldss_catch{k}:\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Ldss_limit{k}:\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
// Windows already has a sequence-aware string argument error entry.
if target==Target::Windows {
    out.push_str(&format!("    add $64, %rsp\n    jmp hbc_strarg_error\n.Ldss_end{k}:\n"));
    return;
}
let msg="Limit: Dyn SubStr requires a string source in this increment\n";let si=strs.len();strs.push(msg.to_string());
if operr_enabled(target) {out.push_str(&format!("    cmpq $0, hbc_seq_edepth(%rip)\n    jne .Ldss_orig{k}\n    add $64, %rsp\n    movq $1110, hbc_err_op(%rip)\n    jmp hbc_type_error\n.Ldss_orig{k}:\n"));}
out.push_str(&format!("    add $64, %rsp\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldss_pr{k}\n    lea .LseqD_roundarg(%rip), %rsi\n    jmp hbc_seq_throw_error\n.Ldss_pr{k}:\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Ldss_end{k}:\n",msg.len()));
}
