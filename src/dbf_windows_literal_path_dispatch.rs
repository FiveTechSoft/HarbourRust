// dbf_windows_literal_path_dispatch,
// extracted from hbc.rs in round 380
// (2026-12-20). Split of src/hbc.rs, same
// method as rounds 14-379: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// dbf_windows_literal_path, one level
// shallower here). The inverse check in
// move380.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank lines and no comment lines in
// the body, and no multi-line string
// literals, so no line is exempt from
// the dedent.
//
// FOURTH round of batch 377-386,
// accumulated uncommitted on c3b9df8e
// (batch 367-376; push confirmed in
// remote main as 6a4e48f over f5b9cdf,
// by ls-remote at the start of this
// round). Rounds accumulate locally in
// this batch; push preparation comes at
// batch close, after round 386:
// transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs
// 9,365 lines; census380.log in
// ~/workspace/hr-gate380/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// above four bodies at 14
// (operr_code_for_expr,
// dbf_windows_literal_path, dbf_result,
// cg_dyn_string_unary).
// dbf_windows_literal_path goes next as
// the smallest blast radius of the 14
// tie: a pure predicate over its &str
// argument, no thread-local or static,
// no call into hbc.rs, one call site in
// one module. compute_int_only writes
// four thread-locals the checker reads
// program-wide (FD1_OPEN, FD1_PENDING,
// FD2_DEPS, INT_ONLY_DATA) and
// dereferences raw store pointers under
// unsafe; operr_code_for_expr reads two
// thread-locals (CUR_STMT_LINE,
// INCDEC_LINES) and calls
// operr_code_for_bin; dbf_result reads
// EXTERNS, calls is_builtin and hb_rdd
// and is called from many modules;
// cg_dyn_string_unary emits asm with
// fresh labels and calls cg_data_value,
// is_builtin and operr_enabled. The one
// call site keeps the hbc.rs wrapper
// with name and signature exact, so no
// caller changes.
//
// What it does: the lexical gate for a
// literal DBF path on the windows
// target, reached from
// type_expr_call_dbfresult for the
// dbUseArea filename / OrdListAdd bag
// literal when DBF_WINDOWS holds. It
// rejects empty or over-259-byte paths,
// non-ASCII, control or *?"<>| bytes, a
// leading backslash after / becomes \
// (root, UNC and namespace forms), a
// colon anywhere but drive position 1
// followed by / or \, a part ending in
// dot or space, and device bases
// CON/PRN/AUX/NUL/CONIN$/CONOUT$/
// CLOCK$ or COMn/LPTn (base before the
// first dot, trailing spaces trimmed,
// uppercased); "." ".." and empty parts
// are skipped. Measured bounds, kept as
// they are: simple, slash, backslash
// and mixed relative paths, drive-
// absolute with either separator and
// the drive root, dotfiles, COM123 /
// COM12, inner spaces, a 259-byte path,
// empty parts, ".." alone and index
// bags by slash/backslash/mixed all
// compile for windows; empty, 260-byte,
// unicode, UNC, namespace, root,
// drive-relative, bad-drive, device,
// trailing dot/space, wildcard and
// stray-colon literals are the named
// checker rejection, for the index bag
// too; a non-literal path bypasses the
// gate and compiles, leaving the check
// to runtime.
//
// AUDIT: five early `return false` and
// one `continue` move whole with the
// body (same function, same loops); no
// break, recursion or unsafe; the two
// closures, the byte-class `any` and
// the `map_or` separator test, capture
// nothing beyond their parameters. No
// thread-local, static or hbc.rs name
// is read, so nothing is reached via
// super:: and no declaration moves.
//
// DESIGN (whole body as one helper):
// the byte class, the drive colon and
// the per-part device test are one
// lexical verdict over one path;
// splitting any arm out would publish a
// partial path check whose caller could
// no longer tell a bounded ordinary
// path from a device or namespace
// form. The whole-body input is already
// exactly the caller's: the literal in,
// the bool out.
//
// EQUIVALENCE: the same literal is
// accepted or rejected by the same
// tests in the same order, so the same
// programs compile for windows and the
// same named rejection fires, exactly
// as before.

pub(crate) fn dbf_windows_literal_path_dispatch(s: &str) -> bool {
let b=s.as_bytes();
if b.is_empty() || b.len()>259 || b.iter().any(|c| !c.is_ascii() || *c<32 || b"*?\"<>|".contains(c)) {return false;}
let p=s.replace('/',"\\");
if p.starts_with('\\') {return false;}
for (i,c) in b.iter().enumerate() {if *c==b':' && (i!=1 || !b[0].is_ascii_alphabetic() || b.get(2).map_or(true,|x| !b"/\\".contains(x))) {return false;}}
for part in p.split('\\') {
    if part=="." || part==".." || part.is_empty() {continue;}
    if part.ends_with('.') || part.ends_with(' ') {return false;}
    let base=part.split('.').next().unwrap().trim_end_matches(' ').to_ascii_uppercase();
    if ["CON","PRN","AUX","NUL","CONIN$","CONOUT$","CLOCK$"].contains(&base.as_str()) || (base.len()==4 && (base.starts_with("COM")||base.starts_with("LPT")) && base.as_bytes()[3].is_ascii_digit()) {return false;}
}
true
}
