// gtstd_terminal_boundaries_dispatch,
// extracted from hbc.rs in round 301
// (2026-12-13). Split of src/hbc.rs, same
// method as rounds 14-300: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// gtstd_terminal_boundaries, one level
// shallower here). No blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation
// can be touched), no odd-quote lines and
// no raw or multiline string literals.
// The inverse check in move301.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured on the push-prep6 tree
// (1ae914e plus the uncommitted rounds
// 297-300 patch; rounds 292-296 already
// in remote as 184447a, tree identical
// to 1ae914e): the largest whole bodies
// below the pending giants real_main
// 407, check_stmts 970 and
// emit_asm_inner 3,379 are
// gtstd_terminal_boundaries,
// discard_main_return_values and cg_expr
// at 41 lines each, then emit_sarr_desc
// 40. Chosen among the three 41-line
// bodies: this one is a pure
// String -> String transform with no
// free names at all (no imports, no
// thread-locals or statics, no
// recursion, no nested fn), while
// discard_main_return_values carries
// three nested recursive fns plus
// is_builtin and the Expr/Stmt/Func
// types, and cg_expr is the 319-call-
// site dispatcher with two recursive
// calls, two early returns and many
// free helpers. One call site:
// real_main_emit, after every runtime
// producer and before pruning, only on
// native Linux without threads; it
// keeps calling the hbc.rs wrapper, so
// the caller is unchanged. The effect
// is directly probeable in the emitted
// asm: the boundary calls this pass
// inserts before fatal writes, fatal
// labels, direct exit syscalls and DBF
// syscalls, and their absence in a
// threaded program (the pass is
// skipped there).
// The span is the terminal-boundary
// pass over the finished asm text: in
// each hbc_ block that reaches the
// panic exit or a direct exit syscall
// it guards the fixed-message write
// with the fatal-line / fatal boundary
// call, then line by line it inserts
// the fatal boundary after the
// hrm_fail / hbc_sdf_fail / hbc_opf_fail
// labels and before every direct
// exit(60), and the DBF-system boundary
// before every syscall owned by an
// hrdbf_ helper, so a pending gtstd
// line is closed in the right order
// before any fatal message or exit.
// DESIGN (whole body as one helper):
// the block pass and the line pass are
// one ordering rule over the same
// text; splitting by phase would
// scatter the owner tracking.
// EQUIVALENCE: every expression is
// evaluated in the original order with
// the same short-circuiting; nothing is
// evaluated in the caller beyond moving
// the same String in and out. There is
// no return or break in the body; the
// single continue sits inside the line
// loop and moves with it. The map
// closure captures nothing (its write
// pattern is a closure local). No
// shared state is read or written.
// Free names via super::: none.

pub(crate) fn gtstd_terminal_boundaries_dispatch(out: String) -> String {
// Include late fixed-message handlers as well as the early runtime.
// A final exit guard alone cannot preserve message-vs-pending-LF order.
let out=out.split("\nhbc_").map(|block| {
    let write="    mov $1, %eax\n    mov $1, %edi\n    syscall";
    if block.contains("jmp hbc_panic_exit") {
        // Fatal helpers that only appear after the early pass: same
        // open-line LF as the exit(1) blocks above.
        block.replace(write,&format!("    call hbc_gtstd_before_fatal_line\n{}",write))
    } else if block.contains("mov $60, %eax") {
        block.replace(write,&format!("    call hbc_gtstd_before_fatal\n{}",write))
    } else {block.to_string()}
}).collect::<Vec<_>>().join("\nhbc_");
let mut result=String::new();
let mut owner=String::new();
for line in out.lines() {
    let t=line.trim();
    if t.ends_with(':') && !t.starts_with('.') && !t.starts_with('#') {
        owner=t.trim_end_matches(':').to_string();
    }
    // These terminal writers may be appended after finalize_trace and
    // write their message on stderr before reaching their exit helper.
    if t=="hrm_fail:" || t=="hbc_sdf_fail:" || t=="hbc_opf_fail:" {
        result.push_str(line);result.push_str("\n    call hbc_gtstd_before_fatal\n");continue;
    }
    // Generated DBF has diagnostic writes in app_open and field get/set
    // as well as app_fail. Guard the syscall values at runtime: ordinary
    // file IO is untouched, only stdout's pending state before stderr.
    if t=="syscall" && owner.starts_with("hrdbf_") {
        result.push_str("    call hbc_gtstd_before_dbf_system\n");
    }
    // A final safety boundary for every direct exit(60), regardless of
    // argument setup order. Earlier diagnostic boundaries own ordering.
    let compact=t.split_whitespace().collect::<String>();
    if compact=="mov$60,%eax" || compact=="movl$60,%eax" {
        result.push_str("    call hbc_gtstd_before_fatal\n");
    }
    result.push_str(line);result.push('\n');
}
result
}
