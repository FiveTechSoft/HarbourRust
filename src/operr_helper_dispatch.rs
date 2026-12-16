// operr_helper_dispatch,
// extracted from hbc.rs in round
// 328 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-327: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// operr_helper, one level
// shallower here). The inverse
// check in move328.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// Second round of batch
// 327-336, accumulated
// uncommitted on b6d86578 plus
// round 327 (push-prep10; rounds
// 317-326 plus the Blood roadmap
// section confirmed pushed as
// remote main 07d8b75, tree
// identical to b6d86578).
// Re-measured on that tree plus
// round 327 (hbc.rs 10,052
// lines; census328.log in
// ~/workspace/hr-gate328/):
// below the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, operr_helper alone at 28
// lines is the largest remaining
// whole body, then
// win_thread_helpers,
// val_quiet_arg, operr_rewrite,
// fold_case_chr and
// compute_int_only at 27.
// operr_helper was deferred in
// round 327 behind
// mark_settime_argv as the
// larger blast radius; now it is
// the sole largest body and its
// turn: it reads the SYNTH_MAIN
// thread-local and the
// macro-fail statics and its
// text is embedded in emitted
// programs generally.
// What it does: it builds the
// BASE argument-error dispatch
// text embedded in emitted
// programs. It relabels the
// macro-fail writer
// (MACRO_FAIL_LINUX or
// MACRO_FAIL_WINDOWS by target):
// the contract exit is cut out
// and replaced by a tail that
// empties the trace and ends
// through the panic path
// (print trace, exit 1; on
// Windows also flush and
// ExitProcess), the .globl
// hrm_fail line is dropped,
// hrm_fail becomes hbc_opf_fail,
// .Lhrmf_ becomes .Lopf_ and
// hrm_contract_ becomes
// hbc_opf_, the line-parse
// splice OPERR_LINE_PARSE
// replaces the frame load, and
// the outermost frame is
// suppressed when the program
// has a synthesized Main. Ahead
// of the writer it emits
// hbc_opf_dispatch, a compare
// chain over the 23 OPERR_TABLE
// entries: each code loads its
// "Error BASE/<code>  Argument
// error: <name>" message
// (.Lopfm<i>) and jumps to
// hbc_opf_fail, uppercase names
// first pushing a trace frame
// naming the builtin (.Lopfn<i>);
// an unmatched code falls
// through to
// hbc_type_error_plain. Between
// dispatch and writer sit the
// message data in .rodata (or
// .rdata on Windows) and the
// hbc_synth_main quad, 1 when
// SYNTH_MAIN is set, else 0.
// AUDIT: the return type is
// String, produced by the tail
// format! expression; no
// return, break or continue
// anywhere in the body, so the
// wrapper tail call returns
// exactly what the original
// returned on every path. The
// two expect() calls on the
// macro-fail text move with the
// body and panic identically.
// No thread-local or static
// declaration moves: SYNTH_MAIN
// stays declared in hbc.rs and
// is read exactly once, at the
// same point as before (after
// the dispatch and data are
// built), through super::. The
// constants MACRO_FAIL_WINDOWS,
// MACRO_FAIL_LINUX,
// OPERR_LINE_PARSE and
// OPERR_TABLE are read through
// super:: exactly as before
// (pub(crate) re-exports in
// hbc.rs), in the same order and
// number of times; nothing is
// written to shared state.
// Free names via super::: the
// type Target, the thread-local
// SYNTH_MAIN and the four
// constants above. The one call
// site in finalize_trace_dispatch
// (gated by operr_enabled and
// the presence of hbc_err_op
// markers) keeps calling the
// hbc.rs wrapper with name and
// signature exact, so the caller
// is unchanged; the Windows arm
// of the body is preserved
// verbatim even though that
// gate admits only Linux today.
// DESIGN (whole body as one
// helper): the dispatch chain,
// the message data, the synth
// quad and the relabelled
// writer are one embedded text
// unit whose labels must agree;
// splitting the table walk from
// the writer relabel would
// publish half a dispatch for no
// gain. The whole-body input is
// already exactly the caller's:
// the target in, the text out.
// EQUIVALENCE: the same target
// and SYNTH_MAIN state produce
// the same embedded text, byte
// for byte, as before.

use super::{MACRO_FAIL_LINUX, MACRO_FAIL_WINDOWS, OPERR_LINE_PARSE, OPERR_TABLE, SYNTH_MAIN, Target};

pub(crate) fn operr_helper_dispatch(target: Target) -> String {
let (fail,tail)=match target {
    Target::Windows => (MACRO_FAIL_WINDOWS,"    call hbc_print_trace\n    call hbc_pflush\n    mov $1, %ecx\n    call ExitProcess\n"),
    _ => (MACRO_FAIL_LINUX,"    call hbc_print_trace\n    mov $60, %eax\n    mov $1, %edi\n    syscall\n"),
};
let a=fail.find("hrm_contract_exit:\n").expect("hrm_contract_exit");
let b=fail[a..].find("\n\n").expect("exit end")+a+1;
let body=format!("{}hrm_contract_exit:\n    movq $0, hbc_trace_top(%rip)\n{}{}",&fail[..a],tail,&fail[b..]);
let body=body.replace("    .globl hrm_fail\n","").replace("hrm_fail","hbc_opf_fail")
    .replace(".Lhrmf_",".Lopf_").replace("hrm_contract_","hbc_opf_")
    .replace("    mov 24(%rax), %rax\n",OPERR_LINE_PARSE)
    .replace(".Lopf_frame:\n    mov 80(%rsp), %rax\n    test %rax, %rax\n    jz hbc_opf_exit\n",".Lopf_frame:\n    mov 80(%rsp), %rax\n    test %rax, %rax\n    jz hbc_opf_exit\n    cmpq $0, (%rax)\n    jne .Lopf_notouter\n    cmpq $0, hbc_synth_main(%rip)\n    jne hbc_opf_exit\n.Lopf_notouter:\n");
let rodata = if target == Target::Windows { ".section .rdata,\"r\"" } else { ".section .rodata" };
let mut disp=String::from("\n    .text\nhbc_opf_dispatch:\n");
let mut data=String::new();
for (i,(c,t)) in OPERR_TABLE.iter().enumerate() {
    let msg=format!("Error BASE/{}  Argument error: {}",c,t);
    let frame = if t.chars().all(|ch| ch.is_ascii_uppercase()) && !t.is_empty() {
        format!("    and $-16, %rsp\n    sub $64, %rsp\n    mov hbc_trace_top(%rip), %r10\n    mov %r10, (%rsp)\n    movq $0, 8(%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 24(%rsp)\n    lea .Lopfn{}(%rip), %r10\n    mov %r10, 32(%rsp)\n    movq ${}, 40(%rsp)\n    mov %rsp, %r10\n    mov %r10, hbc_trace_top(%rip)\n", i, t.len())
    } else { String::new() };
    if !frame.is_empty() { data.push_str(&format!(".Lopfn{}:\n    .ascii \"{}\"\n", i, t)); }
    disp.push_str(&format!("    cmp ${}, %r11\n    jne .Lopfd{}\n{}    lea .Lopfm{}(%rip), %rdi\n    mov ${}, %esi\n    jmp hbc_opf_fail\n.Lopfd{}:\n",c,i,frame,i,msg.len(),i));
    data.push_str(&format!(".Lopfm{}:\n    .ascii \"{}\"\n",i,msg));
}
disp.push_str("    jmp hbc_type_error_plain\n");
let synth = if SYNTH_MAIN.with(|c| c.get()) { 1 } else { 0 };
format!("{}{}\n{}\n    .data\n    .align 8\nhbc_synth_main: .quad {}\n    .text\n{}",disp,rodata,data,synth,body)
}
