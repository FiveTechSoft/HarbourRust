// ovf_stmt_end, extracted from hbc.rs in round 207
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-206: the code moved verbatim. This is the whole
// top-level function (10 lines) plus its two-line header
// comment, which moves with it. It closes the innermost
// statement entry: it pops the OVF_SITES stack, and if the
// popped entry is Some with a label already created (an
// UNTRACED statement whose checked-I64 op used the stub via
// ovf_jump) it emits the stub `.Lovs{n}:` + location
// (trace_location, which also saves/restores TRACE_LINE)
// + `jmp hbc_static_overflow` into OVF_STUBS (flushed after
// the function). If the entry is None (a traced statement)
// or its label was never created (no checked op), nothing is
// emitted. The stub's location is the statement's own line,
// so a runtime overflow reports the statement, not the
// stub.
// FREE NAMES: OVF_SITES, OVF_STUBS and TRACE_LINE
// (thread-locals, still in hbc.rs) and trace_location (a fn
// still in hbc.rs); all resolve via `super::` (a child
// module may use a private item of its parent). Four
// closures (|v| x3, |o| x1) capture only body locals and the
// thread-locals; they move verbatim inside the fn. No
// return/break/continue. The "{}:\n" format string is the
// stub-label line, not a collision template.
// NAME SHARING: the module is named the same as the fn, so
// the two call sites qualify to the module path (round-200
// precedent): ovf_stmt_end::ovf_stmt_end(strs) in cg_stmts
// in hbc.rs (in the loop, and after it).

use super::{OVF_SITES, OVF_STUBS, TRACE_LINE, trace_location};

// Close the innermost statement entry; if one of its operations used the
// stub, emit it: write the statement's location, then stop.
pub(crate) fn ovf_stmt_end(strs: &mut Vec<String>) {
    if let Some(Some((name, line, Some(lbl)))) = OVF_SITES.with(|v| v.borrow_mut().pop()) {
        let saved = TRACE_LINE.with(|v| v.get());
        let mut stub = format!("{}:\n", lbl);
        trace_location(&name, line, strs, &mut stub);
        TRACE_LINE.with(|v| v.set(saved));
        stub.push_str("    jmp hbc_static_overflow\n");
        OVF_STUBS.with(|o| o.borrow_mut().push_str(&stub));
    }
}
