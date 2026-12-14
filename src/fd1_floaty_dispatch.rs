// fd1_floaty_dispatch,
// extracted from hbc.rs in round 307
// (2026-12-14). Split of src/hbc.rs,
// same method as rounds 14-306: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of fd1_floaty,
// one level shallower here). No
// exempt lines: no blank, column-0,
// backslash-ending, odd-quote or
// raw-string lines. The inverse
// check in move307.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. Re-measured on the
// push-prep8 tree (f1f1a1be, tree
// identical to remote main 906d01f7,
// rounds 297-306 confirmed pushed):
// the largest whole body below the
// pending giants real_main (447-line
// span to its column-0 close,
// re-measured), check_stmts 970 and
// emit_asm_inner 3,379 is
// fd1_floaty at 38 lines, then
// rewrite_field_expr and cg_stmts
// tied at 37. It is separable: a
// pure text scan returning bool, so
// its five early returns (slash /
// caret / double-star, macro ampersand
// or alias arrow, decimal literal,
// leading-dot literal, unknown call)
// return from the dispatch fn
// equivalently; the four continues
// stay inside their own for loop; no
// break, no closure, no nested fn, no
// recursion, no thread-local or
// static access. The only free name
// is the FD1_NONFLOAT_CALLS constant,
// whose declaration stays in hbc.rs
// and is read via super::, once, in
// the same position. The whole-body
// pattern makes it mechanical:
// hbc.rs keeps a 3-line wrapper with
// the signature intact, so the single
// external call site (parse_units_
// dispatch, setting FD1_FLOATY from
// the source text) keeps calling the
// wrapper unchanged. The effect is
// directly probeable: the scan
// decides whether the program has a
// float source, which downstream
// gates (for example a Dyn value as
// an array index, FD2c) accept or
// reject; each trigger branch and
// each guard (defined function /
// procedure / class names, the
// non-float call list, colon sends,
// METHOD declarations) flips that
// verdict on its own.
// DESIGN (whole body as one helper):
// the operator, literal and call-name
// scans share one lowercased copy of
// the source and one boolean verdict;
// splitting by trigger would rescan
// or re-lowercase the text.
// EQUIVALENCE: every expression is
// evaluated in the original order
// with the same short-circuiting;
// nothing is evaluated in the caller
// beyond passing the same argument.
// Free names via super::: the
// FD1_NONFLOAT_CALLS constant only.

use super::FD1_NONFLOAT_CALLS;

pub(crate) fn fd1_floaty_dispatch(src: &str) -> bool {
let l = src.to_lowercase();
if l.contains('/') || l.contains('^') || l.contains("**") { return true; }
// FD2d: a float can enter through a macro (`&("2"+"."+"5")`, measured silent) or a field/alias read (`->`, DBF): no float token is visible.
if l.contains('&') || l.contains("->") { return true; }
let b = l.as_bytes();
for i in 1..b.len().saturating_sub(1) { if b[i] == b'.' && b[i - 1].is_ascii_digit() && b[i + 1].is_ascii_digit() { return true; } }
// FD2d-3: `.5` (no digit before the dot) is a float literal too (measured: d := .5 gave a typed-integer path and a run-time Type error).
for i in 0..b.len().saturating_sub(1) { if b[i] == b'.' && b[i + 1].is_ascii_digit() && (i == 0 || !(b[i - 1].is_ascii_alphanumeric() || b[i - 1] == b'_')) { return true; } }
// identifier tokens
let mut toks: Vec<(usize, usize)> = Vec::new();
let mut i = 0;
while i < b.len() {
    if b[i].is_ascii_alphabetic() || b[i] == b'_' {
        let st = i;
        while i < b.len() && (b[i].is_ascii_alphanumeric() || b[i] == b'_') { i += 1; }
        toks.push((st, i));
    } else { i += 1; }
}
let mut defined: std::collections::HashSet<&str> = std::collections::HashSet::new();
for w in 1..toks.len() {
    let prev = &l[toks[w - 1].0..toks[w - 1].1];
    if matches!(prev, "function" | "procedure" | "class") { defined.insert(&l[toks[w].0..toks[w].1]); }
}
for &(st, en) in &toks {
    let mut k = en;
    while k < b.len() && (b[k] == b' ' || b[k] == b'\t') { k += 1; }
    if k >= b.len() || b[k] != b'(' { continue; }
    if st > 0 && b[st - 1] == b':' { continue; }
    let w = &l[st..en];
    // FD1e: `METHOD name(` is a declaration, not a call, and it does not define a function that shadows a builtin.
    { let pre = l[..st].trim_end(); let pb = pre.as_bytes();
      if pre.ends_with("method") && (pb.len() == 6 || !(pb[pb.len() - 7].is_ascii_alphanumeric() || pb[pb.len() - 7] == b'_')) { continue; } }
    if defined.contains(w) || FD1_NONFLOAT_CALLS.contains(&w) { continue; }
    return true;
}
false
}
