// hash_cell_borrow, extracted from hbc.rs in round 188
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-187: the code moved verbatim. This is the whole top-level
// function L15738-L15740 (3 lines by brace count) pre-move,
// with NO own comment above it (the 4-line "Layout pass"
// comment stays in hbc.rs; it documents the layout pass),
// confirmed by ~/workspace/hr-gate188/audit188.py (AUDIT188
// OK, 41 checks). The blank above the fn is KEPT and the
// trailing blank is SPLICED with the fn (4 lines total), so
// exactly one blank remains between the Layout comment and
// the comment "// Module STATIC array cells..." (fn
// const_array_init (src/const_array_init.rs; round 189) follows it). One `mod` line is added
// after `mod cg_concat_snapshot_ex;` (hbc.rs L163):
// `mod hash_cell_borrow;`.
// NAME SHARING: the module is named the same as the fn, so
// the single call site qualifies to the module path
// (round-160 lesson (2)):
// `hash_cell_borrow::hash_cell_borrow(...)`, and hbc.rs
// imports nothing new -- the name now denotes the MODULE.
// The fn keeps its name inside src/hash_cell_borrow.rs (no
// `_helper` suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): a single
// boolean expression -- `matches!` on Expr::Index with a
// Hash-typed base (latest env entry wins, `.rev()`). ZERO
// `return` / ZERO `break` / ZERO `continue`, so no
// return-equivalence argument is needed at all (round-164/
// 167 shape). No `match` / no `=>` in the span (`matches!`
// is a macro). ONE closure `|x| ...` capturing only `v`, a
// match-bound identifier (lesson 120/178 shape). ZERO
// nested fn items. Free names exactly {Expr, CgLocal, Ty},
// so the module needs exactly one `use super` statement
// (see below). Labels: ZERO (the fn emits nothing).
// Call sites, qualified with the module path: exactly one,
// hbc.rs:16750, inside the `dyn_cell_borrow` closure in
// cg_print_items (the `?` snapshot path).
// FINDING (pre-existing, not fixed here): the fn is
// currently UNOBSERVABLE in its two consumers. dyn_cell_borrow
// is used at the snapshot guard and at the release guard in
// cg_print_items, but dyn_expr_owned has NO Expr::Index arm
// (it falls through to `_ => false`), and hash_cell_borrow
// is true ONLY for Expr::Index into a Hash -- so both guards
// are already decided by owned=false for every input where
// the fn could return true. The snapshot/clone-free path for
// a hash cell is therefore taken regardless of the fn's
// value; the move is verbatim and safe (a pure 3-line
// predicate), and the gate + manifest verify byte-identity.
// The dead-guard cleanup is a separate change, not this round.
// LIVE POINTERS (round-165 lesson (2)): four module headers
// named this fn's lines and went stale on the move --
// cg_concat_snapshot.rs, cg_concat_snapshot_ex.rs,
// cg_dyn_clone_if_str.rs, cg_dyn_stack_release.rs -- all
// rewritten here to name src/hash_cell_borrow.rs with NO
// line number (lesson 187).
// Coverage note: probes in ~/workspace/hr-gate188/probes/,
// verified on the before binary (probe188.py, PROBE188 OK,
// 151 probes x 2 modes): p188-hashsnap -- `? h["k"],
// Zap(h)` with h["k"] first "old-value", Zap storing
// "bad-value" (float_clone 1, Lprclone def 1, seq_push/pop
// 1; stdout old-value after -- the snapshot clone preserves
// the pre-mutation value); p188-hashint -- same shape with
// 42/99 (float_clone 1, Lprclone def 1; stdout 42/7 in
// 10-column fields); p188-hashsingle -- single-item `?
// h["k"]` (float_clone 1, seq_push/pop 0; stdout solo);
// p188-darrdyn -- sibling-disjunct control `? a[1],
// Zap(a, "bad-value")` over a DArrDyn literal (float_clone
// 3, Lprclone def 1; stdout old-value after). Plus the 147
// round-187/186/185/184/183/182/181/180/179/178/177/176/
// 175/174/173/172/171/170/169 probes as controls. No probe
// can discriminate the fn's own return value: both consumers
// short-circuit on dyn_expr_owned(Index)=false (see FINDING
// above) -- the probes pin the snapshot behaviour of the
// path itself, and the gate + manifest carry the
// byte-identity proof.
use super::{CgLocal, Expr, Ty};

pub(crate) fn hash_cell_borrow(e: &Expr, env: &[CgLocal]) -> bool {
    matches!(e, Expr::Index(v, _) if env.iter().rev().any(|x|x.name==*v && x.ty==Ty::Hash))
}
