// alias_prepare_dispatch, extracted
// from hbc.rs in round 374
// (2026-12-19). Split of src/hbc.rs, same
// method as rounds 14-373: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// alias_prepare, one level shallower
// here). The inverse check in
// move374.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank or exempt lines in the body;
// its one comment line (the IdxCompound
// whole-function note) moves with it, and
// the ALIASCOPY1 comment, the AliasInfo
// struct and the ALIAS_INFO declaration
// above the signature stay in hbc.rs with
// the wrapper.
//
// EIGHTH round of batch 367-376,
// accumulated uncommitted on ac29ab17
// plus the rounds 367-373 patch (batch
// 357-366; push confirmed in remote main
// as e825730 over 09467ea; the remote had
// moved to f5b9cdf by ls-remote during
// round 372 and stood there at the start
// of this round). Rounds accumulate
// locally in this batch; push preparation
// comes at batch close: transplant onto
// the then-current remote HEAD plus full
// re-verification, then push in chunks.
// Nothing is rebased, merged or reverted
// here.
//
// Re-measured on that tree (hbc.rs 9,451
// lines; census374.log in
// ~/workspace/hr-gate374/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27 and
// data_store_check and alias_prepare tie
// at 25, the smallest remaining span in
// this sweep. alias_prepare goes next as
// the smaller blast radius of the tie: it
// writes the ALIAS_INFO thread-local
// exactly once, at the end, and its only
// reader is alias_hazard (moved in round
// 338), while data_store_check touches
// DATA_OBJ twice (a borrow_mut insert and
// a borrow contains_key) where DATA_OBJ
// is read program-wide (nullable_objs,
// the pass-1 convergence snapshot, class
// runtime emission), raises three named
// errors, gates on the method-results /
// object-lifetime profiles and notes the
// store into fd1_note_store; and
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe. The two call
// sites, both in real_main_pass1 (the
// first check of a function and its
// never-returns retry), keep calling the
// hbc.rs wrapper with name and signature
// exact through super::, so no caller
// changes.
//
// What it does: the per-function record
// alias_hazard reads. One visit over the
// statements collects the element writes
// in their fifteen statement forms
// (ArrSet, ArrSet2/3/4, AAdd, AAddSub,
// ASizeSub, AAddSub2, ASizeSub2,
// AAddSub3, ASizeSub3, ASize, AIns, ADel,
// AFill) with their lines and lowercased
// names, the bare-variable copies (Local
// or Assign from a Var, both names
// lowercased) and the loop spans (While,
// For, ForEach, ForEachMulti: the min and
// max statement line of the body, only
// when the body is non-empty); a second
// visit collects the expression-level
// IdxCompound writes, which have no own
// line here and are recorded at line MAX
// so they count for the whole function
// (conservative). The finished AliasInfo
// replaces whatever ALIAS_INFO held.
// Measured bounds, kept as they are:
// every one of the fifteen write forms
// after a fixed-size-array copy hazards
// (the subscript-depth forms on a flat
// array included: the record is syntactic
// and the hazard at the copy fires before
// the write statement itself is checked),
// as do a write to the source name, a
// write before the copy inside a While /
// For / ForEach / ForEachMulti span
// holding the copy (nested loops
// included), a write to a name reached
// through a transitive copy chain, a
// case-variant name, a copy in a dead
// branch, a self-copy with a later write
// and an IdxCompound anywhere in the
// function (before the copy, after it,
// in a print expression, inside a loop,
// on a chain name); and read-only copies,
// a write before the copy outside any
// loop holding it, an unrelated write, a
// helper function's own write, a second
// function's read-only copy, an
// IdxCompound on an unrelated name, an
// index increment after the copy, a
// nested-array ArrSet2 write, a dynamic
// copy written afterwards, a scalar copy
// and an empty copy all compile and run
// with the copy semantics as they are.
//
// AUDIT: the return type is unit and the
// body ends with the ALIAS_INFO store;
// there is no early return, no break or
// continue, and no recursion. The six
// closures (statement collector + empty
// expression closure, loop-span inner
// visit + empty expression closure,
// second visit's empty statement
// closure + IdxCompound collector)
// move whole, captures info, lo/hi, ew,
// nothing else. The ALIAS_INFO
// declaration stays in hbc.rs;
// the body writes it via super:: exactly
// once, at the same point, borrowing it
// mutably for the same span, so the
// overwrite of the previous function's
// record is unchanged. No other
// thread-local or static is read or
// written and no declaration moves. Free
// names via super::: AliasInfo,
// ALIAS_INFO, Expr, Stmt, stmt_line and
// visit_stmts_ref. alias_clear and
// alias_hazard stay as they are: the
// clear still empties the same cell and
// the hazard still reads the record this
// body prepared.
//
// DESIGN (whole body as one helper): the
// writes, copies, loop spans and
// expression writes are one record over
// one function; splitting the two visits
// would publish a partial AliasInfo whose
// hazard answers no longer bound the
// whole function. The whole-body input is
// already exactly the callers': the
// function's statements in, the prepared
// record in ALIAS_INFO out.
//
// EQUIVALENCE: the same visits run in the
// same order, the same writes, copies and
// spans are recorded in the same order,
// and the same AliasInfo replaces the
// cell, exactly as before.

use super::{stmt_line, visit_stmts_ref, AliasInfo, Expr, Stmt, ALIAS_INFO};

pub(crate) fn alias_prepare_dispatch(stmts: &[Stmt]) {
let mut info = AliasInfo::default();
visit_stmts_ref(stmts, &mut |st| {
    let ln = stmt_line(st);
    match st {
        Stmt::ArrSet(_, n, ..) | Stmt::ArrSet2(_, n, ..) | Stmt::ArrSet3(_, n, ..) | Stmt::ArrSet4(_, n, ..)
        | Stmt::AAdd(_, n, ..) | Stmt::AAddSub(_, n, ..) | Stmt::ASizeSub(_, n, ..) | Stmt::AAddSub2(_, n, ..) | Stmt::ASizeSub2(_, n, ..)
        | Stmt::AAddSub3(_, n, ..) | Stmt::ASizeSub3(_, n, ..) | Stmt::ASize(_, n, ..) | Stmt::AIns(_, n, ..) | Stmt::ADel(_, n, ..) | Stmt::AFill(_, n, ..) => {
            info.writes.push((ln, n.to_ascii_lowercase()));
        }
        Stmt::Local(_, d, Expr::Var(r)) | Stmt::Assign(_, d, Expr::Var(r)) => info.copies.push((d.to_ascii_lowercase(), r.to_ascii_lowercase())),
        Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => {
            let (mut lo, mut hi) = (usize::MAX, 0usize);
            visit_stmts_ref(b, &mut |x| { let l = stmt_line(x); lo = lo.min(l); hi = hi.max(l); }, &mut |_| {});
            if lo <= hi { info.loops.push((lo, hi)); }
        }
        _ => {}
    }
}, &mut |_| {});
let mut ew: Vec<(usize, String)> = Vec::new();
visit_stmts_ref(stmts, &mut |_| {}, &mut |e| { if let Expr::IdxCompound(n, ..) = e { ew.push((0, n.to_ascii_lowercase())); } });
// An expression-level write has no own line here: it counts for the whole function (conservative).
for (_, n) in ew { info.writes.push((usize::MAX, n)); }
ALIAS_INFO.with(|a| *a.borrow_mut() = Some(info));
}
