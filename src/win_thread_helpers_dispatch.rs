// win_thread_helpers_dispatch,
// extracted from hbc.rs in round
// 331 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-330: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// win_thread_helpers, one level
// shallower here). The inverse
// check in move331.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// Fifth round of batch 327-336,
// accumulated uncommitted on
// b6d86578 plus rounds 327-330
// (push-prep10; rounds 317-326
// plus the Blood roadmap section
// confirmed pushed as remote
// main 07d8b75, tree identical
// to b6d86578).
// Re-measured on that tree plus
// rounds 327-330 (hbc.rs 9,982
// lines; census331.log in
// ~/workspace/hr-gate331/): below
// the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, three whole bodies tie at
// 27 lines: win_thread_helpers,
// operr_rewrite and
// compute_int_only.
// win_thread_helpers goes first
// as the smallest blast radius
// of the three: a pure text
// rewrite with no shared state,
// no free names at all and two
// call sites, where operr_rewrite
// mutates the emitted output and
// mints labels and
// compute_int_only touches
// thread-locals and unsafe.
// What it does: it renders the
// Windows text of the Linux
// thread/mutex runtime. Each
// `syscall` line becomes a call
// to the kernel32 shim named
// after the syscall number loaded
// into eax just before it in the
// same helper (only 1, 9, 11, 56,
// 60, 158, 186 and 202 are
// admitted, asserted), each
// `call hbc_alloc` becomes
// `call hbc_wthr_zalloc` (the
// zero-filled Windows allocation),
// `.section .rodata` becomes
// `.section .rdata,"r"`, and
// `call hbc_pflush` is inserted
// after the worker-boot sequence
// when present (asserted at most
// once), so the worker writes its
// held console spaces before it
// reports done. The two callers,
// in emit_asm_inner, pass
// THREAD_HELPERS_LINUX when
// threads are used and
// MUTEX_HELPERS_LINUX when
// mutexes are used, both only on
// the Windows target; the Linux
// target emits the texts as-is.
// AUDIT: the return type is
// String and the body ends with
// the tail expression `out`, so
// the wrapper tail call returns
// exactly what the original
// returned on every path. No
// return or break anywhere; the
// three `continue`s stay inside
// the for loop they belonged to,
// moved whole with it. The one
// expect() and the two asserts
// move identically, messages
// included. No thread-local or
// static is read or written and
// no declaration moves. There
// are no free names at all: only
// String, Option, u32 and
// format!, so the module needs
// no super:: import. Both call
// sites keep calling the hbc.rs
// wrapper with name and
// signature exact, so the
// callers are unchanged.
// DESIGN (whole body as one
// helper): the line rewrite and
// the boot-sequence fixup are
// one rendering of one input
// text; splitting the per-line
// pass from the boot insertion
// would publish half a rendering
// for no gain. The whole-body
// input is already exactly the
// callers': the Linux helper
// text in, the Windows text out.
// EQUIVALENCE: the same Linux
// helper text renders to the
// same Windows text, or panics
// on the same assertion, exactly
// as before.

pub(crate) fn win_thread_helpers_dispatch(linux: &str) -> String {
let mut out = String::new();
let mut nr: Option<u32> = None;
for line in linux.lines() {
    let t = line.trim();
    if t.ends_with(':') && !t.starts_with('.') { nr = None; }
    if let Some(v) = t.strip_prefix("mov $").and_then(|r| r.strip_suffix(", %eax")) {
        nr = v.parse().ok();
    }
    if t == "syscall" {
        let n = nr.expect("win threads: syscall without a number");
        assert!([1, 9, 11, 56, 60, 158, 186, 202].contains(&n), "win threads: syscall {}", n);
        out.push_str(&format!("    call hbc_wsys_{}\n", n));
        continue;
    }
    if t == "call hbc_alloc" { out.push_str("    call hbc_wthr_zalloc\n"); continue; }
    if t == ".section .rodata" { out.push_str("    .section .rdata,\"r\"\n"); continue; }
    out.push_str(line);
    out.push('\n');
}
let boot = "    call *32(%rbx)\n    mov %rax, 8(%rbx)\n    mov %rdx, 16(%rbx)\n";
if out.contains(boot) {
    assert_eq!(out.matches(boot).count(), 1);
    out = out.replace(boot, &format!("{}    call hbc_pflush\n", boot));
}
out
}
