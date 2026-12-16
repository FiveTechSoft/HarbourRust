// alias_hazard_dispatch, extracted
// from hbc.rs in round 338
// (2026-12-16). Split of src/hbc.rs,
// same method as rounds 14-337: the
// code moved verbatim, modulo a
// uniform four-space dedent (the
// span was the whole body of
// alias_hazard, one level shallower
// here). The inverse check in
// move338.py re-indents and compares
// 0 lines different, before writing
// hbc.rs. No blank or exempt lines
// in the body.
// SECOND round of batch 337-346,
// accumulated uncommitted on
// e2cfbbc9 plus the round-337 patch
// (push-prep11; rounds 327-336
// confirmed pushed as remote main
// cb68eac, tree identical to
// e2cfbbc9). Push preparation comes
// at batch close, after round 346.
// Re-measured on that tree (hbc.rs
// 10,032 lines; census338.log in
// ~/workspace/hr-gate338/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, expr_mentions
// at 26, data_store_check and
// alias_prepare tie at 25, and four
// whole bodies tie at 24:
// finalize_threads,
// finalize_threads_windows,
// cg_strformat and alias_hazard.
// alias_hazard goes next as the
// smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe;
// expr_mentions is called from all
// over the checker and codegen;
// data_store_check writes the
// DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO;
// the finalize_threads pair rewrites
// the whole emitted assembly for
// threaded programs; cg_strformat
// emits assembly. This check only
// reads ALIAS_INFO once and has
// exactly two call sites, both in
// check_stmts (a LOCAL initializer
// from a fixed-size array variable,
// and a whole-array assignment).
// What it does: decide whether the
// whole-array copy `dst := src` at
// the given line is a hazard for
// this increment, which copies the
// array where Harbour shares it. It
// reads the per-function AliasInfo
// alias_prepare (which stays in
// hbc.rs) recorded: bare-variable
// copies, element writes with their
// lines (expression-level compound
// writes at line MAX, counting for
// the whole function), and loop
// spans. The name set starts as
// dst and src, lowercased, and
// grows transitively over the
// recorded copies in both
// directions until it stops
// growing. It answers Some(message)
// naming the first recorded element
// write to any of those names that
// sits after the copy line or
// inside a loop span that also
// contains the copy line, and None
// otherwise -- including when no
// AliasInfo is prepared. Read-only
// use of the copy compiles.
// Measured quirks, kept as they
// are: the check is purely
// syntactic per function, so a
// write in a dead branch, a later
// whole-array reassignment of dst,
// or a compound write before the
// copy (line MAX) still hazards;
// and the call sites only ask when
// the copy is fixed-size-array
// typed, so nested-array and
// dynamic-array copies are never
// asked about here.
// AUDIT: the return type is
// Option<String>; the single tail
// expression (one ALIAS_INFO.with
// call) moves whole with the body,
// so the wrapper tail call returns
// exactly what the original
// returned on every path. The `?`
// on the prepared info and the
// `return Some(...)` sit inside
// the closure handed to `with`, so
// they return from that closure,
// not from the function, exactly
// as before; the loop, break and
// continue are likewise inside the
// closure. The closure captures
// line, dst and src and nothing
// else. The ALIAS_INFO declaration
// stays in hbc.rs; the body reads
// it via super:: exactly once, in
// the same order, borrowing it for
// the same span. No other
// thread-local or static is read
// or written and no declaration
// moves. Free names via super:::
// ALIAS_INFO only. The two call
// sites keep calling the hbc.rs
// wrapper with name and signature
// exact, so the callers are
// unchanged.
// DESIGN (whole body as one
// helper): the transitive name
// closure and the write scan are
// one decision over one copy;
// splitting them would publish a
// partial hazard check for no
// gain. The whole-body input is
// already exactly the callers':
// line, dst and src in, the
// hazard message or None out.
// EQUIVALENCE: the same prepared
// info is read, the same names are
// closed over the same copies, the
// same writes are examined in the
// same order against the same loop
// spans, and the same
// Option<String> is returned for
// the callers' rejection, exactly
// as before.

use super::ALIAS_INFO;

pub(crate) fn alias_hazard_dispatch(line: usize, dst: &str, src: &str) -> Option<String> {
ALIAS_INFO.with(|a| {
    let a = a.borrow();
    let info = a.as_ref()?;
    let mut names: Vec<String> = vec![dst.to_ascii_lowercase(), src.to_ascii_lowercase()];
    loop {
        let before = names.len();
        for (d, r) in &info.copies {
            if names.contains(d) && !names.contains(r) { names.push(r.clone()); }
            if names.contains(r) && !names.contains(d) { names.push(d.clone()); }
        }
        if names.len() == before { break; }
    }
    let spans: Vec<&(usize, usize)> = info.loops.iter().filter(|(lo, hi)| *lo <= line && line <= *hi).collect();
    for (wl, wn) in &info.writes {
        if !names.contains(wn) { continue; }
        let after = *wl > line || spans.iter().any(|(lo, hi)| *lo <= *wl && *wl <= *hi);
        if after {
            return Some(format!("line {}: `{} := {}` copies a fixed-size array, but Harbour shares the array and a later element write to `{}` is visible through the other name; this increment copies, so the result would differ (arrays that are copied and then written are not in this increment; read-only use of the copy compiles)", line, dst, src, wn));
        }
    }
    None
})
}
