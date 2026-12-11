# HarbourRust round 17 — fourth split of src/hbc.rs: block_body_kind to src/block_ret.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–16 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-RET-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,881 lines after round 16 and still the largest
maintainability risk in the repo. This round moved the last piece of the
round-15/16 candidate, `block_body_kind`:

- `src/block_ret.rs` (21 -> 37 lines): `block_body_kind` moved verbatim,
  with the `BRet` comment that sat above it in `hbc.rs` (the comment
  describes what the returned kind means, so it travels with the
  classifier; the `BRet` enum itself stays in `hbc.rs` and keeps its
  own copy of that comment). The function now takes `is_output_call`
  as a parameter —
  `pub(crate) fn block_body_kind(body: &[Expr], sigs: &[Sig], is_output: fn(&str) -> bool) -> BRet`
  — instead of calling it directly, and calls the in-module
  `block_bool_tail` unqualified. `Sig` is imported as
  `use super::{BRet, Expr, Sig};`; it is visible from the child module
  with no further change. The header comment is updated: it now says
  `block_body_kind` moved here in round 17 and why the parameter exists.
- `src/hbc.rs`: 51,881 -> 51,874 lines. The 2 call sites are qualified
  as `block_ret::block_body_kind(body, sigs, is_output_call)` (in the
  codeblock checker, line ~14665, and in `type_expr`'s `BlockLit` arm,
  line ~28305), repo convention as in `float_lit::`, `num_fold::`,
  `timestamp::`, `cell_len::`.

Deliberately NOT moved: `is_output_call` (hbc.rs:2571) stays in
`hbc.rs`. It depends on `is_builtin` (hbc.rs:2538, 762 call sites in
`hbc.rs`), which reads the thread-local `USER_FUNC_NAMES` (hbc.rs:2496)
and the `INTERNAL_DECL_ARRAY` / `INTERNAL_STR_ARRAY` /
`INTERNAL_VALTYPE` / `INTERNAL_STOD` consts (hbc.rs:2501-2504).
Moving it would have dragged compiler-global state into the module;
passing it as a `fn(&str) -> bool` parameter keeps the split pure.
The `BRet` enum itself also stays in `hbc.rs`: it is referenced by
`Ty::Block(usize, BRet)` and 18 sites there, and the new module only
needs it as a parameter/return type.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 47-program sample: the first 30
non-AFill `pos2` manifest rows, all block-weighted `pos2` rows
(t150, t151, t156, t444, t445, t818, t830, t848, t870, t992, t1016,
t1052, t1384, t1385), plus t1523, t1534 and t1711. Result: 47/47
identical, 0 failures to compile.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m26s, 9 warnings (unchanged from
  rounds 8–16).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, both in
  `--instrument` mode, stderr empty, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r17`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r17`), sole failure t230, pre-existing and
  expected — see the round-14 note: t230 is an instrument-only guard
  (overflows the >16384 live-allocations register); in normal mode
  there is no register and the program prints 17000 with rc 0. Not a
  regression, not fixed here.

## Method (unchanged from rounds 14–16)

1. Pick a cluster whose free variables are only each other / std / one
   already-extracted module. Check with `grep` over the whole `src/`
   tree, not just `hbc.rs`.
2. Snapshot `.s` for a sample weighted toward the moved code's users
   (here: codeblock programs) plus the usual identity anchors
   (hello, t1523/t1534, t1711) BEFORE touching anything.
3. Move verbatim (comments included), qualify call sites, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- The `Tok` enum + `tokenize` is large (~380 lines) and a later,
  riskier step; do it only with the same byte-identity gate.
- `block_ret.rs` now holds the complete block-return classification
  (`block_bool_tail`, `bret_name`, `block_body_kind`); the next split
  should pick a fresh cluster rather than extend it further.
