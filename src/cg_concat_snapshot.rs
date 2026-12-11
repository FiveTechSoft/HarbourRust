// cg_concat_snapshot, extracted from hbc.rs in round 181
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-180: the code moved verbatim. This is the whole top-level
// function L15738-L15740 (3 lines by brace count) pre-move,
// with its 3-line own comment L15735-L15737, confirmed by
// ~/workspace/hr-gate181/audit181.py (AUDIT181 OK, 37 checks).
// The blank L15734 above the comment is KEPT and there is NO
// trailing blank (the next line was `fn cg_concat_snapshot_ex` until round 187),
// so exactly one blank remains between `fn hash_cell_borrow`
// (src/hash_cell_borrow.rs; round 188) and `fn cg_concat_snapshot_ex` (src/cg_concat_snapshot_ex.rs; round-174
// splice shape). The splice removes exactly comment + fn
// L15735-L15740 (6 lines). One `mod` line is added after
// `mod cg_dyn_clone_if_str;` (hbc.rs L161):
// `mod cg_concat_snapshot;`.
// NAME SHARING: the module is named the same as the fn, so
// the call sites qualify to the module path (round-160 lesson
// (2)): `cg_concat_snapshot::cg_concat_snapshot(...)`, and
// hbc.rs imports nothing new -- the name now denotes the
// MODULE. The fn keeps its name inside
// src/cg_concat_snapshot.rs (no `_helper` suffix, rounds
// 159/161/166 precedent).
// Separability audit (before touching anything): a one-line
// dispatcher -- the body is exactly the call to
// `cg_concat_snapshot_ex` with keep_int=false, no guard, no
// extra statement. ZERO `return` / ZERO `break` / ZERO
// `continue`, so no return-equivalence argument is needed at
// all (round-164/167 shape). ZERO closures (no `|` bars at
// all in the code-stripped span), ZERO nested fn items. Free
// names exactly {cg_concat_snapshot_ex, CgLocal, Expr, Sig,
// Target}, so the module needs exactly one `use super`
// statement (see below). cg_concat_snapshot_ex is the
// sibling fn in hbc.rs (it stays there); CgLocal/Expr/Sig/
// Target are the codegen types. Labels: ZERO (the dispatcher
// emits nothing itself; the label definitions live in
// cg_concat_snapshot_ex). The fn gains pub(crate): it is
// called from 2 sites, both in cg_string_dyn_concat
// (src/cg_string_dyn_concat.rs).
// Call sites, qualified with the module path: both live in
// hbc.rs itself, so no import line exists anywhere to change
// (round-157 lesson (1) checked: no other file in src/
// calls it).
// LIVE POINTERS (round-165 lesson (2)): src/cg_dyn_clone_if_str.rs:10
// pointed at the moved comment with stale line numbers
// (L15740-L15742 vs the true L15735-L15737); it is rewritten
// here to name src/cg_concat_snapshot.rs with no line number.
// The historical prose mentions in
// docs/HBC-SPLIT-CG-DYN-CLONE-IF-STR-2026-12-10.md (lines 16
// and 131) are a dated round-180 note and stay untouched.
// `mod cg_concat_snapshot;` sits at hbc.rs L162, right after
// `mod cg_dyn_clone_if_str;`.
// Coverage note: probes in ~/workspace/hr-gate181/probes/,
// verified on the before binary (probe181.py, PROBE181 OK,
// 114 probes x 2 modes): p181-dynstr-left -- Dyn borrowed
// local string + Str literal (snapshot label-def pair 1/1,
// two jumps to the copy label, strcpy 4, strcat 1; stdout
// 'abcd'); p181-dynstr-right -- Str literal + Dyn borrowed
// (same markers; stdout 'abcd'); p181-dyn-owned -- PRIVATE
// memvar Dyn (owned) + Str (one jump to the copy label,
// float_clone 0, strcpy 5, float_new 2, cvtsi2sd 34 -- memvar
// background; stdout 'abcd'); p181-strown-dyn -- StrOwn +
// Dyn borrowed (strcat 2, one from the StrOwn construction
// itself; stdout 'abcd'); p181-dynint / p181-dyn-nil -- Dyn
// int / Dyn NIL + Str (the snapshot turns the nonstring into
// NIL and the concat dispatch rejects it after both operands
// evaluated; run rc 1, 'Error BASE/1081  Argument error: +').
// Plus the 108 round-180/179/178/177/176/175/174/173/172/
// 171/170/169 probes as controls. No admissible probe for
// Dyn+Dyn through the dispatcher (Dyn+Dyn takes
// cg_dyn_dyn_plus, which calls cg_concat_snapshot_ex
// directly) -- covered by gate + the p170-concat-seq control.
use super::{cg_concat_snapshot_ex, CgLocal, Expr, Sig, Target};

// Each admitted operand is normalized to an exclusively owned snapshot.
// Borrowed nonstrings become NIL: dispatch will reject them after BOTH
// operands have evaluated, and no borrowed payload reaches the release path.
pub(crate) fn cg_concat_snapshot(e:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
    cg_concat_snapshot_ex::cg_concat_snapshot_ex(e,env,sigs,strs,out,target,false);
}
