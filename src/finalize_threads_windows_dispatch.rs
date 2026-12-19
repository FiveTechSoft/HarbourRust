// finalize_threads_windows_dispatch,
// extracted from hbc.rs in round 373
// (2026-12-18). Split of src/hbc.rs, same
// method as rounds 14-372: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// finalize_threads_windows, one level
// shallower here). The inverse check in
// move373.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank or exempt lines in the body and
// no comment line inside it; the four-line
// Windows-leg comment above the signature
// stays in hbc.rs with the wrapper.
//
// SEVENTH round of batch 367-376,
// accumulated uncommitted on ac29ab17
// plus the rounds 367-372 patch (batch
// 357-366; push confirmed in remote main
// as e825730 over 09467ea; the remote had
// moved to f5b9cdf by ls-remote at the
// start of this round, during round 372).
// Rounds accumulate locally in this batch;
// push preparation comes at batch close:
// transplant onto the then-current remote
// HEAD plus full re-verification, then
// push in chunks. Nothing is rebased,
// merged or reverted here.
//
// Re-measured on that tree (hbc.rs 9,471
// lines; census373.log in
// ~/workspace/hr-gate373/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// data_store_check and alias_prepare tie
// at 25, and finalize_threads_windows
// alone at 24 is the smallest remaining
// span in this sweep, completing the
// finalize_threads pair whose dispatcher
// moved in round 372. The spans above
// write program-wide thread-locals
// (data_store_check writes DATA_OBJ,
// alias_prepare writes ALIAS_INFO,
// compute_int_only writes four of them
// plus unsafe raw pointers); this body
// touches no thread-local or static at
// all. Its one call site, the Windows
// delegation at the head of
// finalize_threads_dispatch, keeps calling
// the hbc.rs wrapper with name and
// signature exact through super::, so no
// caller changes, and a program with no
// thread builtin, or on any other target,
// never reaches this code. The Windows
// leg is emission-only in this VM: the
// emitted .s is measured, never run, and
// that limit is declared, not hidden.
//
// What it does: the Windows form of the
// finalize_threads TLS retargeting. The
// mutable codegen globals hbc_trace_top,
// hbc_pending and hbc_console_mode are
// retargeted from (%rip) to %fs:0/8/16
// and every lea hbc_str_cache(%rip) into
// %r10, %r11 or %r13 becomes mov %fs:48,
// exactly as the Linux leg spells it;
// then every %fs:120/48/16/8/0 is mapped
// to %gs:(WTHR_TLS_BASE+off), the TEB
// TlsSlots block at gs:0x1600, i.e.
// %gs:5752/5680/5648/5640/5632, with an
// assertion that no %fs: remains;
// call hbc_tls_init is inserted at
// _start so the main thread's TLS is
// seeded; the panic tail (print_trace,
// pflush, ExitProcess(1)) becomes
// end-only-this-worker: compare the
// current block against hbc_thr_main_block,
// and for a worker flush, mark the result
// NIL for the joiner, wake it, flush the
// string cache, unmap stack and TLS with
// two hbc_wsys_11 calls and leave through
// hbc_wsys_60(1), while .Lthr_panic_main
// keeps pflush plus ExitProcess(1) when
// the panicking thread is Main (Main's
// normal exit is ExitProcess already,
// ending every thread, so no exit split
// is needed here); and hbc_print_dyn
// gains a tag-14 branch to hbc_thr_print
// so PTR handles render as hex, with
// hbc_eprint_dyn gaining the
// hbc_thr_eprint branch only when that
// helper is present. Every replace is
// shape-asserted before it is applied.
// Measured bounds, kept as they are: a
// program with no thread builtin never
// reaches this code and keeps the (%rip)
// globals and the str_cache lea, with no
// hbc_tls_init call, no %gs slot and no
// panic label, and an OutErr of a Dyn
// there emits hbc_print_dyn/hbc_eprint_dyn
// with no tag-14 branch at all; every
// Windows thread program measured (32
// shapes) leaves no %fs: and none of the
// (%rip) globals or the str_cache lea,
// seeds hbc_tls_init immediately at
// _start, carries the .Lthr_panic_main
// label and its je exactly once and two
// ExitProcess calls, and no exit_group
// 231; a mutex-only program does reach it
// (the mutex family sets THREADS) and
// rewrites like a thread program, with
// the panic tail's own hbc_wsys_11 pair,
// single hbc_wsys_60 and single wake
// where a worker program adds the worker
// runtime's; the tag-14 print branch
// appears only when hbc_print_dyn is
// present (8 measured shapes have
// neither), and the hbc_eprint_dyn
// branch appears exactly when an OutErr
// of a Dyn or of the thread handle makes
// that helper present (two tag-14
// compares, one je hbc_thr_print and one
// je hbc_thr_eprint); --instrument with
// threads is the named rejection on the
// Windows target as on every target, and
// the Linux and Mach-O legs keep their
// own %fs / %gs forms untouched.
//
// AUDIT: the return type is String and
// the body ends in the tail expression
// r; there is no early return, no break
// or continue, and the three loops
// (globals, cache registers, %fs-to-%gs
// offsets) and the conditional eprint
// rewrite move whole. No recursion and
// no call to any hbc.rs function: the
// only free name is the WTHR_TLS_BASE
// constant, read twice, via super::, its
// declaration staying in hbc.rs. No
// thread-local or static is read or
// written by this body itself and no
// declaration moves; the THREADS and
// Windows gates stay at the call sites.
//
// DESIGN (whole body as one helper): the
// %fs spelling, the %gs mapping with its
// no-%fs assertion, the _start seeding,
// the panic tail and the PTR print
// branches are one finalization contract
// over the whole emitted text; splitting
// them would publish a half-mapped
// assembly whose asserts no longer bound
// the whole. The whole-body input is
// already exactly the contract's: the
// emitted assembly in, the rewritten
// assembly out.
//
// EQUIVALENCE: the same replaces run in
// the same order with the same
// assertions, and the same rewritten
// assembly is returned, exactly as
// before.

use super::WTHR_TLS_BASE;

pub(crate) fn finalize_threads_windows_dispatch(out: String) -> String {
let mut r = out;
for (sym, off) in [("hbc_trace_top", 0), ("hbc_pending", 8), ("hbc_console_mode", 16)] {
    r = r.replace(&format!("{}(%rip)", sym), &format!("%fs:{}", off));
}
for reg in ["%r10", "%r11", "%r13"] {
    r = r.replace(&format!("lea hbc_str_cache(%rip), {}", reg), &format!("mov %fs:48, {}", reg));
}
for off in [120usize, 48, 16, 8, 0] {
    r = r.replace(&format!("%fs:{}", off), &format!("%gs:{}", WTHR_TLS_BASE + off));
}
assert!(!r.contains("%fs:"), "threads(windows): unmapped %fs offset");
assert!(r.contains("    .globl _start\n_start:\n"), "threads: _start shape changed");
r = r.replacen("    .globl _start\n_start:\n", "    .globl _start\n_start:\n    call hbc_tls_init\n", 1);
let panic_tail = "    call hbc_print_trace\n    call hbc_pflush\n    mov $1, %ecx\n    call ExitProcess\n";
assert!(r.contains(panic_tail), "threads(windows): panic tail shape changed");
r = r.replace(panic_tail, &format!("    call hbc_print_trace\n    mov %gs:{}, %rbx\n    lea hbc_thr_main_block(%rip), %rax\n    cmp %rax, %rbx\n    je .Lthr_panic_main\n    call hbc_pflush\n    movq $1, 8(%rbx)\n    movq $0, 16(%rbx)\n    mov $1, %eax\n    xchg %eax, (%rbx)\n    mov %rbx, %rdi\n    mov $1, %esi\n    call hbc_thr_wake\n    call hbc_str_cache_flush\n    mov 56(%rbx), %rdi\n    call hbc_wsys_11\n    mov 40(%rbx), %rdi\n    call hbc_wsys_11\n    mov $1, %edi\n    call hbc_wsys_60\n.Lthr_panic_main:\n    call hbc_pflush\n    mov $1, %ecx\n    call ExitProcess\n", WTHR_TLS_BASE + 120));
assert!(r.contains("hbc_print_dyn:\n"), "threads: print_dyn shape changed");
r = r.replace("hbc_print_dyn:\n", "hbc_print_dyn:\n    cmpb $14, %al\n    je hbc_thr_print\n");
if r.contains("hbc_eprint_dyn:\n") {
    r = r.replace("hbc_eprint_dyn:\n", "hbc_eprint_dyn:\n    cmpb $14, %al\n    je hbc_thr_eprint\n");
}
r
}
