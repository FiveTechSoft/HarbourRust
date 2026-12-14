// str_dyn_fail_helper_dispatch,
// extracted from hbc.rs in round
// 310 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-309: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// str_dyn_fail_helper, one level
// shallower here), EXCEPT the
// exempt lines below. The inverse
// check in move310.py re-indents
// the non-exempt lines and
// compares 0 lines different,
// before writing hbc.rs.
// Re-measured on the tree after
// round 309 (cg_stmts split,
// uncommitted on f1f1a1be with
// rounds 307-309; remote main
// 906d01f7): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its column-0
// close), validate_persistent and
// str_dyn_fail_helper are tied at
// 36 lines, then cg_sarr_index at
// 35. Tie choice (round-308
// precedent: defer the larger
// blast radius): validate_
// persistent is the persistent-
// root escape validator run over
// every function, with two nested
// recursive fns and eleven free
// names; this fn is a pure leaf
// (one Copy parameter, a String
// out, no side effects, no
// thread-locals, no closures, no
// return/break/continue, no
// recursion, three free names),
// called from exactly one site
// (finalize_trace_dispatch, when
// the emitted text contains a call
// to the fail writer), so it is
// taken and validate_persistent
// is deferred.
// What it does: builds the
// Str(Dyn) argument-error writer
// (Harbour BASE/1099 text, then
// the language frames) as a
// relabelled copy of the macro
// fail writer for the target,
// with its exit emptying the
// trace and ending through the
// ordinary panic tail. The
// Windows/Linux choice is the
// match on target at the top and
// the rodata section line; both
// move verbatim, and the two
// macro-fail constants are read
// exactly once each, as before.
// EXEMPT LINES: the body ends in
// a multi-line format string.
// Its opening line is code and
// dedents; the 23 lines after it
// (the assembly text, the two
// interpolated slots and the
// closing line) are string
// content and stay byte-identical
// at their original columns --
// dedenting them would change
// the emitted assembly. Four of
// them sit at column 0 and two
// carry an odd quote count for
// the same reason. No blank,
// backslash-ending or raw-string
// lines anywhere in the body.
// hbc.rs keeps a 3-line wrapper
// with the signature intact, so
// the one call site and its
// import are untouched; the
// descriptive comment above the
// wrapper stays in hbc.rs.
// DESIGN (whole body as one
// helper): the relabelling steps
// and the final format share the
// sliced body and tail; splitting
// them would publish those
// intermediates for no gain. The
// whole-body input is already
// exactly the caller's: the
// target in, the writer text out.
// EQUIVALENCE: the same target
// selects the same macro-fail
// text and tail, the same slices
// and replacements run in the
// same order, and the same format
// string (byte-identical exempt
// lines) renders the same writer;
// nothing is evaluated in the
// caller beyond passing the same
// Copy target.
// Free names via super::: the
// type Target and the constants
// MACRO_FAIL_WINDOWS and
// MACRO_FAIL_LINUX (their
// declarations / re-export stay
// in hbc.rs).

use super::{Target, MACRO_FAIL_LINUX, MACRO_FAIL_WINDOWS};

pub(crate) fn str_dyn_fail_helper_dispatch(target: Target) -> String {
let (fail,tail)=match target {
    Target::Windows => (MACRO_FAIL_WINDOWS,"    call hbc_print_trace\n    call hbc_pflush\n    mov $1, %ecx\n    call ExitProcess\n"),
    _ => (MACRO_FAIL_LINUX,"    call hbc_print_trace\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n"),
};
let a=fail.find("hrm_contract_exit:\n").expect("hrm_contract_exit");
let b=fail[a..].find("\n\n").expect("exit end")+a+1;
let body=format!("{}hrm_contract_exit:\n    movq $0, hbc_trace_top(%rip)\n{}{}",&fail[..a],tail,&fail[b..]);
let body=body.replace("    .globl hrm_fail\n","").replace("hrm_fail","hbc_sdf_fail")
    .replace(".Lhrmf_",".Lsdf_").replace("hrm_contract_","hbc_sdf_");
let rodata = if target == Target::Windows { ".section .rdata,\"r\"" } else { ".section .rodata" };
format!("
    .text
hbc_str_dyn_fail:
    and $-16, %rsp
    sub $64, %rsp
    mov hbc_trace_top(%rip), %r11
    mov %r11, (%rsp)
    movq $0, 8(%rsp)
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    lea .Lsdf_msg(%rip), %r11
    add $33, %r11
    mov %r11, 32(%rsp)
    movq $3, 40(%rsp)
    mov %rsp, %r11
    mov %r11, hbc_trace_top(%rip)
    lea .Lsdf_msg(%rip), %rdi
    mov $36, %esi
    jmp hbc_sdf_fail
{rodata}
.Lsdf_msg:
    .ascii \"Error BASE/1099  Argument error: STR\"
    .text
{body}")
}
