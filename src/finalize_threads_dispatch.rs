// finalize_threads_dispatch, extracted
// from hbc.rs in round 372 (2026-12-18).
// Split of src/hbc.rs, same method as
// rounds 14-371: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// finalize_threads, one level shallower
// here). The inverse check in move372.py
// re-indents and compares 0 lines
// different, before writing hbc.rs. No
// blank or exempt lines in the body; its
// one comment line (the FIRST exit(60)
// is Main's) moves with it, and the
// seven-line Threads F1 comment above
// the signature stays in hbc.rs with the
// wrapper.
//
// SIXTH round of batch 367-376,
// accumulated uncommitted on ac29ab17
// plus the rounds 367-371 patch (batch
// 357-366; push confirmed in remote main
// as e825730 over 09467ea). Rounds
// accumulate locally in this batch; push
// preparation comes at batch close:
// transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks.
//
// Re-measured on that tree (hbc.rs 9,491
// lines; census372.log in
// ~/workspace/hr-gate372/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// data_store_check and alias_prepare tie
// at 25, and finalize_threads and
// finalize_threads_windows tie at 24,
// the smallest remaining span in this
// sweep.
//
// finalize_threads goes now as that
// smallest span, ahead of its Windows
// sibling at the same span: the Linux
// leg is exercisable end to end in this
// VM (workers really run, join, print
// and panic), while
// finalize_threads_windows is only
// reached on the Windows target, where
// its emission can be measured but not
// run; moving the dispatcher first also
// leaves the Windows leg callable
// exactly as before through super::. The
// spans above write program-wide thread-
// locals (data_store_check writes
// DATA_OBJ, alias_prepare writes
// ALIAS_INFO, compute_int_only writes
// four of them plus unsafe raw
// pointers). Every call site keeps
// calling the hbc.rs wrapper with name
// and signature exact, so no caller
// changes: the two emit_asm_inner tails,
// the Windows early return and the Linux
// tail, both gated on THREADS, so a
// program with no thread builtin never
// reaches this code.
//
// What it does: on the Windows target it
// delegates whole to
// finalize_threads_windows, which stays
// in hbc.rs this round. On Linux it
// rewrites the emitted assembly for the
// clone(2)+futex thread runtime: the
// mutable codegen globals hbc_trace_top,
// hbc_pending and hbc_console_mode are
// retargeted from (%rip) to the %fs TLS
// block at offsets 0, 8 and 16, and
// every lea hbc_str_cache(%rip) into
// %r10, %r11 or %r13 becomes mov %fs:48;
// call hbc_tls_init is inserted at
// _start so the main thread's TLS is
// seeded; the first exit(60) site,
// Main's, becomes exit_group(231) while
// the worker boot's exit stays 60, with
// an assertion that exactly two such
// sites exist; the panic tail becomes
// end-only-this-worker (result NIL for
// the joiner, wake it, flush the string
// cache, munmap the worker stack and
// TLS, exit(1)) with .Lthr_panic_main
// taking exit_group(1) when the
// panicking thread is Main; and
// hbc_print_dyn gains a tag-14 branch to
// hbc_thr_print so PTR handles render as
// hex, with hbc_eprint_dyn gaining the
// hbc_thr_eprint branch only when that
// helper is present. Every replace is
// shape-asserted before it is applied,
// exactly as before. Measured bounds,
// kept as they are: a program with no
// thread builtin never reaches this code
// and keeps the (%rip) globals, no
// hbc_tls_init call and no exit_group; a
// mutex-only program does reach it (the
// mutex family sets THREADS) and
// rewrites like a thread program, with
// one exit(60) site left instead of two;
// the tag-14 print branch appears only
// when hbc_print_dyn is present (a join
// with no dynamic print has neither
// branch), and the hbc_eprint_dyn branch
// appears in none of the measured
// programs, that helper being absent
// from all of them; a worker that dies
// on the panic route (unlocking a mutex
// it does not own) ends only itself, the
// join returns .T. with the result NIL,
// Main stays alive and a later worker
// still runs, and a try/catch inside the
// worker does not catch that panic; a
// second join on a consumed handle
// returns .F. and leaves the result NIL;
// on the Windows target the delegation
// leaves no %fs at all, the TLS living
// in %gs slots, and --instrument with
// threads is the named rejection on
// every target; the Mach-O emission
// carries the %gs form with hbc_tls_init
// present but not immediately after
// _start.
//
// AUDIT: the return type is String; the
// one early return (the Windows
// delegation) returns from this dispatch
// exactly as it returned from
// finalize_threads, since the wrapper is
// a single tail call. There is no break
// or continue; the three loops (globals,
// cache registers, and the conditional
// eprint rewrite) move whole. No
// recursion: finalize_threads_windows is
// called once, in the same position, and
// only on the Windows target. No thread-
// local or static is read or written by
// this body itself and no declaration
// moves; the THREADS gate stays at the
// call sites. Free names via super::
// Target and finalize_threads_windows.
//
// DESIGN (whole body as one helper): the
// TLS retargeting, the _start seeding,
// the exit split, the panic tail and the
// PTR print branches are one
// finalization contract over the whole
// emitted text; splitting them would
// publish a half-retargeted assembly
// whose asserts no longer bound the
// whole. The whole-body input is already
// exactly the contract's: the emitted
// assembly and the target in, the
// rewritten assembly out.
//
// EQUIVALENCE: the same replaces run in
// the same order with the same
// assertions, the same Windows
// delegation leaves at the same first
// line, and the same rewritten assembly
// is returned, exactly as before.

use super::{finalize_threads_windows, Target};

pub(crate) fn finalize_threads_dispatch(out: String, target: Target) -> String {
if target == Target::Windows { return finalize_threads_windows(out); }
let mut r = out;
for (sym, off) in [("hbc_trace_top", 0), ("hbc_pending", 8), ("hbc_console_mode", 16)] {
    r = r.replace(&format!("{}(%rip)", sym), &format!("%fs:{}", off));
}
for reg in ["%r10", "%r11", "%r13"] {
    r = r.replace(&format!("lea hbc_str_cache(%rip), {}", reg), &format!("mov %fs:48, {}", reg));
}
assert!(r.contains("    .globl _start\n_start:\n"), "threads: _start shape changed");
r = r.replacen("    .globl _start\n_start:\n", "    .globl _start\n_start:\n    call hbc_tls_init\n", 1);
// The FIRST exit(60) is Main's; the worker boot's exit stays 60.
assert_eq!(r.matches("    mov $60, %eax\n    xor %edi, %edi\n    syscall").count(), 2, "threads: exit sites changed");
r = r.replacen("    mov $60, %eax\n    xor %edi, %edi\n    syscall", "    mov $231, %eax\n    xor %edi, %edi\n    syscall", 1);
let panic_tail = "    call hbc_print_trace\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n";
assert!(r.contains(panic_tail), "threads: panic tail shape changed");
r = r.replace(panic_tail, "    call hbc_print_trace\n    mov %fs:120, %rbx\n    lea hbc_thr_main_block(%rip), %rax\n    cmp %rax, %rbx\n    je .Lthr_panic_main\n    movq $1, 8(%rbx)\n    movq $0, 16(%rbx)\n    mov $1, %eax\n    xchg %eax, (%rbx)\n    mov %rbx, %rdi\n    mov $1, %esi\n    call hbc_thr_wake\n    call hbc_str_cache_flush\n    mov 56(%rbx), %rdi\n    mov $256, %esi\n    mov $11, %eax\n    syscall\n    mov 40(%rbx), %rdi\n    mov $1048576, %esi\n    mov $11, %eax\n    syscall\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n.Lthr_panic_main:\n    mov $231, %eax\n    mov $1, %edi\n    syscall\n");
assert!(r.contains("hbc_print_dyn:\n"), "threads: print_dyn shape changed");
r = r.replace("hbc_print_dyn:\n", "hbc_print_dyn:\n    cmpb $14, %al\n    je hbc_thr_print\n");
if r.contains("hbc_eprint_dyn:\n") {
    r = r.replace("hbc_eprint_dyn:\n", "hbc_eprint_dyn:\n    cmpb $14, %al\n    je hbc_thr_eprint\n");
}
r
}
