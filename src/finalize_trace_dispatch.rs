// finalize_trace_dispatch, extracted from hbc.rs
// in round 264 (2026-12-12). Split of src/hbc.rs,
// same method as rounds 14-263: the code moved
// verbatim, modulo a uniform four-space dedent
// (the span was the whole body of finalize_trace,
// one level shallower here). Ninety-one lines are
// exempt from the dedent and move byte-exact as
// they are: one blank line, and the ninety lines
// from the interior of the one raw string literal
// in the span (the trace/pending/procname/procline
// /print_trace/panic_exit assembly block) through
// its closing delimiter line, whose leading
// spaces and column-0 labels are string content,
// not indentation. No line ends with a backslash,
// so no backslash continuation can be touched; the
// two odd-quote lines are exactly the open/close
// lines of that raw literal. The inverse check in
// move264.py re-indents (exempt lines unchanged)
// and compares 0 lines different, before writing
// hbc.rs.
// Re-measured after round 263: finalize_trace is
// 291 lines with two call sites (the Windows and
// the native emit paths): frame-unwind sequence
// patching, SET FIXED/DECIMALS print patching,
// operator-error and Dyn-string failure helpers,
// macro-context sequence marks, timestamp/date/
// time/seconds/milliseconds/descend/atokens/asort
// /JSON/Transform/date-blob dependency closure,
// stderr print-helper cloning, the panic-exit
// routing and the trace assembly block. Alterna-
// tives studied and left: parse_stmts (269),
// parse_units (245) and layout_locals (240) are
// whole-body candidates of the same kind but
// smaller; real_main (393) still needs a non-self-
// referential span, and check_stmts (935) still
// needs the enum-observe design for its post-match
// observe. finalize_trace goes now because its
// whole body is one self-contained finalization
// unit, like type_expr (round 261), apply_moves
// (round 262) and cg_func (round 263), and it is
// the largest of the clean whole-body candidates.
// DESIGN (whole body as one helper): splitting
// the dependency-closure appends from the trace
// block would scatter one ordering contract (new
// helpers present before later closure checks,
// panic-exit routing after the stderr clones)
// across two files; the whole body is 289 lines
// and its input and output are already exactly
// the caller's: out and target in, String out.
// The caller keeps the fn name and type both call
// sites use and one line; the wrapper drops the
// parameter `mut` (not part of the type, and the
// binding is not mutated in the wrapper, so no
// unused-mut warning), while the helper keeps
// `mut out` exactly as the original:
//   finalize_trace_dispatch::
//       finalize_trace_dispatch(out, target)
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond moving the same
// String and the Copy target. The span has no
// finalize_trace recursion and no return/break/
// continue of its own. Side effects are thread-
// local reads only (FRAME_UNWIND,
// CURDIR_LINUX_NATIVE, MACRO_CONTEXT, DBF_USED,
// MACHO_MODE), each read exactly as before inside
// the helper; the lf_str! include paths resolve
// identically because this module also lives in
// src/ and the macro is defined before the mod
// declarations. Closures in the span capture only
// locals of the span itself, as before.
// FREE NAMES: type Target; fns f64_fmt_helper,
// macro_helpers, operr_enabled, operr_helper,
// str_dyn_fail_helper; modules dyn_float,
// timestamp; consts ATOKENS_HELPER,
// ASORT_BLOCK_HELPER, DATE_PORT_HELPERS,
// DATE_TODAY_DARWIN, DATE_TODAY_LINUX,
// DATE_TODAY_WINDOWS, DESCEND_HELPER,
// MILLISECONDS_LINUX, SECONDS_DARWIN,
// SECONDS_LINUX, SECONDS_WINDOWS, SEQ_MACRO_MARK,
// SEQ_MACRO_UNWIND, TIME_DARWIN, TIME_LINUX,
// TIME_WINDOWS, TZ_LINUX; thread-locals
// CURDIR_LINUX_NATIVE, DBF_USED, FRAME_UNWIND,
// MACHO_MODE, MACRO_CONTEXT. All resolve via
// super::. NAME SHARING: module and fn share the
// name, so the caller qualifies to the module
// path (round-200 precedent).

use super::{
    dyn_float, f64_fmt_helper, macro_helpers,
    operr_enabled, operr_helper, str_dyn_fail_helper,
    timestamp, Target, ATOKENS_HELPER,
    ASORT_BLOCK_HELPER, CURDIR_LINUX_NATIVE,
    DATE_PORT_HELPERS, DATE_TODAY_DARWIN,
    DATE_TODAY_LINUX, DATE_TODAY_WINDOWS, DBF_USED,
    DESCEND_HELPER, FRAME_UNWIND, MACHO_MODE,
    MACRO_CONTEXT, MILLISECONDS_LINUX,
    SECONDS_DARWIN, SECONDS_LINUX, SECONDS_WINDOWS,
    SEQ_MACRO_MARK, SEQ_MACRO_UNWIND, TIME_DARWIN,
    TIME_LINUX, TIME_WINDOWS, TZ_LINUX,
};

// The raw writer, not the console wrapper, owns stderr's byte route.
pub(crate) fn append_stderr_helpers(out: &mut String, original: &str, target: Target, names: &[&str]) {
    out.push_str("\n    .text\n");
    for &name in names {
        let label = if name == "str" { "\nhbc_write_bytes:".to_string() }
            else { format!("\nhbc_print_{}:", name) };
        let start = original.find(&label).expect("print helper exists") + 1;
        let rest = &original[start..];
        let end = rest.find("\nhbc_").unwrap_or(rest.len());
        let end = rest[..end].find("\n    .section").unwrap_or(end);
        let mut helper = rest[..end].replace("hbc_write_bytes", "hbc_eprint_str")
            .replace("hbc_print_", "hbc_eprint_")
            .replace(".Lfixed_", ".Lefixed_").replace(".Lf64_", ".Lef64_").replace(".Lnum_", ".Lenum_").replace(".Ldynfloat_", ".Ledynfloat_");
        helper = match target {
            Target::Linux => helper.replace("mov $1, %edi", "mov $2, %edi"),
            Target::Windows => helper.replace("mov $-11, %ecx", "mov $-12, %ecx"),
        };
        out.push_str(&helper);
        out.push('\n');
    }
}

pub(crate) fn finalize_trace_dispatch(mut out: String, target: Target) -> String {
if FRAME_UNWIND.with(|v|v.get()) {
    out=out.replace("    imul $80, %rax\n    lea hbc_seq_pads", "    imul $96, %rax\n    lea hbc_seq_pads")
        .replace("hbc_seq_pads: .skip 20480", "hbc_seq_pads: .skip 24576");
    out=out.replace("    incq hbc_seq_depth(%rip)\n    ret", "    mov hbc_frame_top(%rip), %rax\n    mov %rax, 80(%r11)\n    incq hbc_seq_depth(%rip)\n    ret");
    out=out.replace("    dec %eax\n    mov %eax, hbc_seq_depth(%rip)\n    mov hbc_seq_depth(%rip), %ecx\n    lea hbc_seq_bo(%rip), %rdx\n    cmpb $0, (%rdx,%rcx)\n    jne .Lsu_bo\n    decq hbc_seq_edepth(%rip)\n.Lsu_bo:\n    imul $96, %rax\n    lea hbc_seq_pads(%rip), %r11\n    add %rax, %r11\n    push %r11\n    push %r11\n    call hbc_aux_drain\n    pop %r11\n    pop %r11\n    mov 0(%r11), %rbx", "    dec %eax\n    imul $96, %rax\n    lea hbc_seq_pads(%rip), %r11\n    add %rax, %r11\n    mov hbc_frame_top(%rip), %rax\n    cmp 80(%r11), %rax\n    jne .Lfupropagate\n    decq hbc_seq_depth(%rip)\n    mov hbc_seq_depth(%rip), %ecx\n    lea hbc_seq_bo(%rip), %rdx\n    cmpb $0, (%rdx,%rcx)\n    jne .Lsu_bo\n    decq hbc_seq_edepth(%rip)\n.Lsu_bo:\n    push %r11\n    push %r11\n    call hbc_aux_drain\n    pop %r11\n    pop %r11\n    mov 0(%r11), %rbx");
    out.push_str("\n.text\n.Lfupropagate:\n    mov 0(%rax), %r11\n    mov %r11, hbc_frame_top(%rip)\n    mov 8(%rax), %rbp\n    mov 16(%rax), %rsp\n    jmp *24(%rax)\n.bss\n.align 8\nhbc_frame_top: .quad 0\n.text\n");
}
// Numeric output fields overflow to stars. Keep the owned Str() image
// generator unchanged: it already enforces its caller-selected width.
if CURDIR_LINUX_NATIVE.with(|v|v.get()) {out=out.replace(".Lf64_8b:\n    sub %r14, %r15", ".Lf64_8b:\n    cmp %r15, %r14\n    ja .Lf64_st\n    sub %r14, %r15");}
out.push_str(dyn_float::HELPERS);
if out.contains(".Lset_fixed(%rip)") {
    // Print-only entries. The owned formatter for Str() is generated
    // separately from the unchanged F64_HELPER, so item metadata survives.
    for name in ["hbc_print_f64","hbc_print_num_f64"] {
        out=out.replace(&format!("\n{name}:\n"),&format!("\n{name}:\n    cmpq $0, .Lset_fixed(%rip)\n    je .Lfixed_{name}\n    mov .Lset_decimals(%rip), %rcx\n    cmp $435, %rcx\n    ja hbc_f64range_error\n    shr $16, %rdi\n    shl $16, %rdi\n    or %rcx, %rdi\n    jmp .Lfixed_hbc_print_f64\n.Lfixed_{name}:\n"));
    }
    for name in ["hbc_print_i64","hbc_print_i64c","hbc_print_i64w"] {
        out=out.replace(&format!("\n{name}:\n"),&format!("\n{name}:\n    cmpq $0, .Lset_fixed(%rip)\n    je .Lfixed_{name}\n    push %rbp\n    mov %rsp, %rbp\n    call .Lfixed_{name}\n    mov .Lset_decimals(%rip), %rdx\n    test %rdx, %rdx\n    jz 991f\n    cmp $435, %rdx\n    ja hbc_f64range_error\n    inc %rdx\n    lea .Lnum_decimal_zeros(%rip), %rax\n    call hbc_print_str\n991:\n    leave\n    ret\n.Lfixed_{name}:\n"));
    }
    out.push_str(".data\n.align 8\n.Lset_fixed: .quad 0\n.text\n");
}
if out.contains(".Lset_decimals(%rip)") {
    // Runtime SET DECIMALS state (Harbour default 2): division
    // result dec reads it, SET DECIMALS TO <n> writes it.
    out.push_str(".data\n.align 8\n.Lset_decimals: .quad 2\n.text\n");
}
if operr_enabled(target) {
    // Ordering errors raised inside the Dyn comparison helpers: the
    // selector in r9d (1 <, 2 >, 3 <=, 4 >=) names the operator.
    for name in ["hbc_dynxcmp_n:\n", "hbc_dynxcmp:\n"] {
        if let Some(a) = out.find(&format!("\n{}", name)) {
            let rest = &out[a + 1..];
            let e = ["\n\nhbc_", "\n\n# ", "\n\n    ."].iter().filter_map(|m| rest.find(m)).min().unwrap_or(rest.len());
            let body = rest[..e].replace("jne hbc_type_error\n", "jne hbc_cmp_error\n").replace("je hbc_type_error\n", "je hbc_cmp_error\n").replace("jmp hbc_type_error\n", "jmp hbc_cmp_error\n");
            out.replace_range(a + 1..a + 1 + e, &body);
        }
    }
    if out.contains(" hbc_cmp_error\n") {
        out.push_str("\n    .text\nhbc_cmp_error:\n    xor %eax, %eax\n    cmp $1, %r9d\n    jne 1f\n    mov $1073, %eax\n1:  cmp $2, %r9d\n    jne 2f\n    mov $1075, %eax\n2:  cmp $3, %r9d\n    jne 3f\n    mov $1074, %eax\n3:  cmp $4, %r9d\n    jne 4f\n    mov $1076, %eax\n4:  mov %rax, hbc_err_op(%rip)\n    jmp hbc_type_error\n");
    }
}
if (out.contains("hbc_err_op(%rip)") || out.contains("# @OPERR_GO3@")) && operr_enabled(target) {
    out = out.replace("    # @OPERR_CLR@\n","    mov hbc_err_op(%rip), %r11\n    movq $0, hbc_err_op(%rip)\n")
        .replace("    # @OPERR_GO@\n","    test %r11, %r11\n    jnz hbc_opf_dispatch\n    jmp hbc_type_error_plain\nhbc_type_error_plain:\n")
        .replace("    # @OPERR_GO2@\n","    test %r11, %r11\n    jnz hbc_opf_dispatch\n")
        .replace("    # @OPERR_GO3@\n","    mov hbc_err_op(%rip), %r11\n    movq $0, hbc_err_op(%rip)\n    mov $1066, %eax\n    test %r11, %r11\n    cmovz %rax, %r11\n    jmp hbc_opf_dispatch\n");
    out.push_str(&operr_helper(target));
    out.push_str("\n    .bss\n    .align 8\nhbc_err_op: .skip 8\n    .text\n");
} else {
    out = out.replace("    # @OPERR_CLR@\n","").replace("    # @OPERR_GO@\n","").replace("    # @OPERR_GO2@\n","").replace("    # @OPERR_GO3@\n","");
}
if out.contains("call hbc_str_dyn_fail") {
    out.push_str(&str_dyn_fail_helper(target));
}
if out.contains("call hbc_str_f64") {
    out.push_str(&f64_fmt_helper());
}
// The trace record carries a macro-context pointer only in macro mode.
// Keep non-macro/MT sequence pads byte-for-byte free of macro accesses.
let macro_mode = MACRO_CONTEXT.with(|c|c.get());
out = out.replace("    # @SEQ_MACRO_MARK@\n", if macro_mode { SEQ_MACRO_MARK } else { "" })
    .replace("    # @SEQ_MACRO_UNWIND@\n", if macro_mode { SEQ_MACRO_UNWIND } else { "" });
if macro_mode {
    out.push_str(&macro_helpers(target, DBF_USED.with(|v| v.get())));
}
// New helpers must be present before timestamp/date dependency closure.
if timestamp::active()&&out.contains("hbc_asort_flat_shared:") {
    out=out.replace("    jmp hbc_asort_shared_cells\n","    lea hbc_asort_temporal_before(%rip), %r8\n    xor %r10d, %r10d\n    jmp hbc_asort_callback_shared\n");
    out=out.replace("    cmp $16, %r9\n    jne hbc_type_error\n.Lasfstagok:","    cmp $17, %r9\n    je .Lasfstagok\n    cmp $16, %r9\n    jne hbc_type_error\n.Lasfstagok:");
    out.push_str(lf_str!("asort_temporal.s"));
}
if out.contains("call hbc_ts_now") {out.push_str(timestamp::NOW_HELPER);}
if out.contains("call hbc_ts_") {
    let ro=if target==Target::Windows{".section .rdata,\"r\""}else{".section .rodata"};
    out.push_str(&lf_str!("../generated/hrtimestamp.s").replace("@HRTIMESTAMP_RODATA@",ro));
    out.push_str(timestamp::PRINT_HELPER);
    timestamp::comparison_helpers(&mut out);

} else if DBF_USED.with(|v| v.get()) {
    // TYPES-6: a DBF program can hold tag-17 cells from field reads
    // without any timestamp-family call; the comparison hooks still apply.
    timestamp::comparison_helpers(&mut out);
}
// Generated timestamp assembly uses tabs after call; emitted helpers
// use spaces. Dependency closure must recognize either spelling.
if ["ts_parse", "ts_to_date", "date_core_c", "ctod", "date_today", "date_render", "stod", "dtos", "year", "day", "month", "dow", "cdow", "cmonth", "dtoc", "date_add", "date_diff", "date_days", "date_from_days", "descend_date", "ft_workdays"].iter().any(|name| out.contains(&format!("call hbc_{}",name)) || out.contains(&format!("call\thbc_{}",name))) {
    out.push_str(DATE_PORT_HELPERS);
}
if out.contains("call hbc_ft_workdays") { out.push_str(super::asm_helpers::WORKDAYS_HELPER); }
if matches!(target, Target::Linux) && !MACHO_MODE.with(|v| v.get()) && (out.contains("call hbc_date_today") || out.contains("call hbc_seconds") || out.contains("call hbc_time_str") || out.contains("call hbc_ts_now")) {
    out.push_str(TZ_LINUX);
}
if out.contains("call hbc_date_today") {
    out.push_str(if MACHO_MODE.with(|v| v.get()) {
        DATE_TODAY_DARWIN
    } else {
        match target {Target::Linux=>DATE_TODAY_LINUX,Target::Windows=>DATE_TODAY_WINDOWS}
    });
}
if out.contains("call hbc_dirbase_linux") {
    out=out.replacen("_start:\n","_start:\n    mov 8(%rsp), %rdi\n    mov (%rsp), %rax\n    lea 16(%rsp,%rax,8), %rsi\n    call hbc_dirbase_init\n",1);
    out.push_str(lf_str!("dirbase_linux.s"));
}
if out.contains("call hbc_diskspace_linux") {out.push_str(lf_str!("diskspace_linux.s"));}
if out.contains("call hbc_tone_linux") {out.push_str(lf_str!("tone_linux.s"));}
if out.contains("call hbc_milliseconds") {out.push_str(MILLISECONDS_LINUX);}
if out.contains("call hbc_seconds") {
    out.push_str(if MACHO_MODE.with(|v| v.get()) { SECONDS_DARWIN } else { match target {Target::Windows=>SECONDS_WINDOWS,_=>SECONDS_LINUX} });
}
if out.contains("call hbc_time_str") {
    out.push_str(if MACHO_MODE.with(|v| v.get()) { TIME_DARWIN } else { match target {Target::Windows=>TIME_WINDOWS,_=>TIME_LINUX} });
}
if out.contains("call hbc_descend_str") || out.contains("call hbc_descend_date") || out.contains("call hbc_descend_num") {
    out.push_str(DESCEND_HELPER);
}
if out.contains("call hbc_atokens") {
    out.push_str(ATOKENS_HELPER);
}
if out.contains("call hbc_asort_callback_shared")||out.contains("jmp hbc_asort_callback_shared") {out.push_str(lf_str!("asort_callback.s"));}
if out.contains("call hbc_asort_b") {
    out.push_str(ASORT_BLOCK_HELPER);
}
// The clean-room JSON encode blob (target-agnostic SysV, externals
// whitelist in tests/generate_json_asm.py). The blob calls
// hbc_str_f64; the generated code may never have pulled its helper.
if out.contains("call hbc_json_encode") || out.contains("call hbc_json_decode") {
    if !out.contains("hbc_str_f64:") {
        out.push_str(&f64_fmt_helper());
    }
    // The date arm renders through hbc_dtos: when the generated code
    // itself calls a date builtin, DATE_PORT_HELPERS is already in.
    if !out.contains("hbc_dtos:") {
        out.push_str(DATE_PORT_HELPERS);
    }
    // Expand only this blob's private section marker for the target.
    let json_rodata = if target == Target::Windows { ".section .rdata,\"r\"" } else { ".section .rodata" };
    out.push_str(&lf_str!("../generated/hrjson.s").replace("@HRJSON_RODATA@", json_rodata));
}
// The clean-room Transform layout blob: the ordinary-Linux finalize
// path appends it earlier (inside the gtstd block), so this only
// fires on Windows native, where it was missing.
if (out.contains("call hbc_tr_dims") || out.contains("call hbc_tr_apply")) && !out.contains("hbc_tr_dims:") {
    out.push_str(lf_str!("../generated/hrtransform.s"));
}
// The clean-room date-render blob (the SET DATE / SET CENTURY state
// and the layout core): hbc_dtoc / hbc_date_render reference it.
if out.contains("hbc_date_core_c") || out.contains("call hbc_date_days")
    || out.contains("call hbc_date_set_fmt")
    || out.contains("call hbc_date_set_century") || out.contains("call hbc_date_get_century") || out.contains("call hbc_date_get_mask") || out.contains("call hbc_date_set_mask") || out.contains("call hbc_date_check_mask") || out.contains("call hbc_date_mask_has_year") {
    let date_rodata = if target == Target::Windows { ".section .rdata,\"r\"" } else { ".section .rodata" };
    out.push_str(&lf_str!("../generated/hrdate.s").replace("@HRDATE_RODATA@", date_rodata));
}
// Add private stderr variants only when used. No mutable routing state:
// nested OutStd/QOut and controlled diagnostics retain their destination.
if out.contains("call hbc_eprint_") {
    let original = out.clone();
    append_stderr_helpers(&mut out, &original, target, &["str", "sep", "i64", "i64c", "i64w", "dyn", "dyncell", "num_f64", "f64"]);
}
let (old, new) = match target {
    Target::Linux => ("    mov $60, %eax\n    mov $1, %edi\n    syscall", "    jmp hbc_panic_exit"),
    Target::Windows => ("    mov $1, %ecx\n    call ExitProcess", "    jmp hbc_panic_exit"),
};
out = out.replace(old, new);
out.push_str(r#"
    .data
    .align 8
hbc_trace_top: .quad 0
# Held trailing spaces of the open QOut line (q1-q17: Harbour trims at
# a line flush - newline, OutStd write, exit - not at statement end).
hbc_pending: .quad 0
    .text
# Language metadata helpers: RAX signed level; no calls, heap or helper frame.
hbc_procname:
    shl $32, %rax
    sar $32, %rax
    test %rax, %rax
    js .Lprocname_negative
    mov hbc_trace_top(%rip), %r11
.Lprocname_walk:
    test %r11, %r11
    jz .Lprocname_empty
    test %rax, %rax
    jz .Lprocname_found
    mov (%r11), %r11
    dec %rax
    jmp .Lprocname_walk
.Lprocname_found:
    mov 40(%r11), %rdx
    mov 32(%r11), %rax
    ret
.Lprocname_negative:
    lea .Lprocname_builtin(%rip), %rax
    mov $8, %edx
    ret
.Lprocname_empty:
    lea .Lprocname_builtin(%rip), %rax
    xor %edx, %edx
    ret
hbc_procline:
    shl $32, %rax
    sar $32, %rax
    test %rax, %rax
    js .Lprocline_empty
    mov hbc_trace_top(%rip), %r11
.Lprocline_walk:
    test %r11, %r11
    jz .Lprocline_empty
    test %rax, %rax
    jz .Lprocline_found
    mov (%r11), %r11
    dec %rax
    jmp .Lprocline_walk
.Lprocline_found:
    mov 24(%r11), %rax
    ret
.Lprocline_empty:
    xor %eax, %eax
    ret
.Lprocname_builtin:
    .ascii "PROCNAME"
# hbc_print_trace: native diagnostic chain, youngest frame first.
# No heap, no fixed depth array. Preserve all nonvolatile GPRs.
hbc_print_trace:
    push %rbp
    mov %rsp, %rbp
    push %r12
    sub $40, %rsp
    mov hbc_trace_top(%rip), %r12
    test %r12, %r12
    jz .Ltrace_done
    lea .Ltrace_header(%rip), %rax
    mov $11, %edx
    call hbc_print_str
.Ltrace_next:
    mov 8(%r12), %rax
    mov 16(%r12), %rdx
    test %rdx, %rdx
    jz .Ltrace_skip
    call hbc_print_str
.Ltrace_skip:
    mov (%r12), %r12
    test %r12, %r12
    jnz .Ltrace_next
.Ltrace_done:
    add $40, %rsp
    pop %r12
    pop %rbp
    ret
# Error labels may jump here with arbitrary helper frames and alignment.
hbc_panic_exit:
    and $-16, %rsp
    sub $32, %rsp
    call hbc_print_trace
"#);
match target {
    Target::Linux => out.push_str("    mov $60, %eax\n    mov $1, %edi\n    syscall\n    .section .rodata\n"),
    Target::Windows => out.push_str("    call hbc_pflush\n    mov $1, %ecx\n    call ExitProcess\n    .section .rdata,\"r\"\n"),
}
out.push_str(".Ltrace_header:\n    .byte 67,97,108,108,115,116,97,99,107,58,10\n");
if target == Target::Windows {
    // PE/COFF gas has no ELF .pushsection/.popsection. These private
    // numeric constant blocks are embedded in .text helpers. Convert
    // after cloning stderr helpers so their constant blocks stay intact.
    out = out.replace("\n.pushsection .rodata\n", "\n.section .rdata,\"r\"\n")
        .replace("\n.popsection\n", "\n.text\n");
}
if (out.contains(".Ldate_pfmt(%rip)") || out.contains(".Ldate_epoch(%rip)")) && !out.contains(".Ldate_pfmt:") {
    out.push_str("\n.data\n.align 8\n.Ldate_pfmt: .quad 0\n.Ldate_epoch: .quad 1900\n.text\n");
}
out
}
