// fd2_scan_float_assigns_dispatch,
// extracted from hbc.rs in round
// 313 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-312: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// fd2_scan_float_assigns, one
// level shallower here). The
// inverse check in move313.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body; the one
// backslash line is the b'\t'
// char literal, untouched by the
// dedent.
// Re-measured on the tree after
// round 312 (cg_sarr_index split,
// uncommitted on f1f1a1be with
// rounds 307-312; remote main
// 906d01f7): below the pending
// giants emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its column-0
// close), the largest whole
// bodies tie at 33:
// mark_stod_argv,
// fd2_scan_float_assigns and
// eval_hints_fn, then
// proc_metadata_needed,
// cg_data_value and
// bare_block_locals tied at 32.
// Chosen: fd2_scan_float_assigns,
// the pure leaf of the tie
// (precedent 308: defer the
// larger blast radius).
// mark_stod_argv rewrites the
// whole Prog (three early
// returns, closures over the
// funcs/methods, visit_stmts_ref
// and visit_stmts_mut,
// retain_readonly_argv,
// expr_shape and builtin_names)
// and eval_hints_fn writes the
// EVAL_HINT thread-local through
// two visit_stmts_ref closures
// plus is_builtin; both stay for
// a later round.
// What it does: the FD2d-5
// textual scan that feeds
// FD2_FLOAT_VARS. Over one
// lowercased logical line it
// finds every assignment
// operator (:=, +=, -=, *=, %=,
// ^= and /=), takes the
// identifier right before it as
// the lhs, scans the rhs to the
// next semicolon, depth-0 comma
// or assignment operator, and
// inserts the lhs when the rhs
// visibly holds a float: a
// division anywhere, a decimal
// literal (digit after a dot not
// preceded by a letter or
// underscore), or /= itself.
// String literals are scanned as
// text; comments never reach it
// (the preprocessor strips them).
// AUDIT: no return; the one
// continue and the two breaks
// belong to the moved while
// loops themselves. No closures,
// no nested fns, no recursion,
// no thread-local or static
// access: the only inputs are
// the line text and the output
// set, and there are no free
// names at all beyond std (the
// HashSet type is fully
// qualified in the signature).
// The FD2_FLOAT_VARS declaration
// and its clearing stay in
// hbc.rs / parse_units_dispatch;
// the two call sites there reach
// this body through the hbc.rs
// wrapper, unchanged.
// DESIGN (whole body as one
// helper): the operator scan,
// the lhs walk-back and the rhs
// extent share the byte cursor
// and the depth counter;
// splitting them would publish
// that cursor for no gain. The
// whole-body input is already
// exactly the caller's: the
// logical line in, the float-var
// set out.
// EQUIVALENCE: the same
// operators are recognised in
// the same order, the same lhs
// and rhs extents are taken, the
// same float test decides each
// insertion, and the cursor
// advances by the same max; the
// caller still lowercases,
// joins semicolon continuations
// and clears the set exactly as
// before.

pub(crate) fn fd2_scan_float_assigns_dispatch(t: &str, out: &mut std::collections::HashSet<String>) {
let b = t.as_bytes();
let mut i = 0;
while i + 1 < b.len() {
    let (oplen, divassign) = if b[i] == b':' && b[i + 1] == b'=' { (2, false) }
        else if matches!(b[i], b'+' | b'-' | b'*' | b'%' | b'^') && b[i + 1] == b'=' { (2, false) }
        else if b[i] == b'/' && b[i + 1] == b'=' { (2, true) }
        else { i += 1; continue; };
    // lhs identifier
    let mut e = i;
    while e > 0 && (b[e - 1] == b' ' || b[e - 1] == b'\t') { e -= 1; }
    let mut st = e;
    while st > 0 && (b[st - 1].is_ascii_alphanumeric() || b[st - 1] == b'_') { st -= 1; }
    let lhs = &t[st..e];
    // rhs
    let mut r = i + oplen;
    let rs = r;
    let mut depth = 0i32;
    while r < b.len() {
        if b[r] == b'(' || b[r] == b'{' || b[r] == b'[' { depth += 1; }
        if (b[r] == b')' || b[r] == b'}' || b[r] == b']') && depth > 0 { depth -= 1; }
        if b[r] == b';' || (b[r] == b',' && depth == 0) { break; }
        if r + 1 < b.len() && b[r + 1] == b'=' && matches!(b[r], b':' | b'+' | b'-' | b'*' | b'/' | b'%' | b'^') { break; }
        r += 1;
    }
    let rhs = &t[rs..r];
    let rb = rhs.as_bytes();
    let mut fl = divassign || rhs.contains('/');
    for k in 0..rb.len().saturating_sub(1) { if rb[k] == b'.' && rb[k + 1].is_ascii_digit() && (k == 0 || !(rb[k - 1].is_ascii_alphabetic() || rb[k - 1] == b'_')) { fl = true; } }
    if fl && !lhs.is_empty() && !lhs.as_bytes()[0].is_ascii_digit() { out.insert(lhs.to_string()); }
    i = r.max(i + oplen);
}
}
