# HarbourRust round 16 — third split of src/hbc.rs: block-return helpers to src/block_ret.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–15 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,893 lines after round 15 and still the largest
maintainability risk in the repo. This round moved the smallest next
candidate from the round-15 note, `block_bool_tail` + `bret_name`:

- `src/block_ret.rs` (new, 21 lines: 13 moved verbatim, comments
  included, + 8-line header): `block_bool_tail` (a logical block tail:
  comparison, logical connective or logical literal, issue #1 3.4) and
  `bret_name` (`BRet` -> "integer" / "NIL" / "logical"). Both are pure:
  their only free variables are `Expr` and `BRet`, both defined in
  `hbc.rs` and imported as `super::{BRet, Expr}`; no `Ty`, no
  compiler-global state.
- `src/hbc.rs`: 51,893 -> 51,881 lines. Added `mod block_ret;` after
  `mod num_fold;` and qualified the 4 call sites as
  `block_ret::block_bool_tail` (in `block_body_kind` and in the
  `final_bool` check) and `block_ret::bret_name` (2, in the codeblock
  arity/return-kind diagnostic), repo convention as in `float_lit::`,
  `num_fold::`, `timestamp::`, `cell_len::`.

Deliberately NOT moved: `block_body_kind` stays in `hbc.rs` — it also
calls `is_output_call`, which has 13 call sites there, so moving it
would have widened the diff far beyond the cluster (same reason it was
deferred in round 15). The `BRet` enum itself also stays in `hbc.rs`:
it is referenced by `Ty::Block(usize, BRet)` and 18 sites there, and
the new module only needs it as a parameter type.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 47-program sample: the first 30
non-AFill `pos2` manifest rows, all block-weighted `pos2` rows
(t150, t151, t156, t444, t445, t818, t830, t848, t870, t992, t1016,
t1052, t1384, t1385), plus t1523, t1534 and t1711. Result: 47/47
identical, 0 failures to compile.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m27s, 9 warnings (unchanged from
  rounds 8–15).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, both in
  `--instrument` mode, stderr empty, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r16`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r16`), sole failure t230, pre-existing and
  expected — see the round-14 note: t230 is an instrument-only guard
  (overflows the >16384 live-allocations register); in normal mode
  there is no register and the program prints 17000 with rc 0. Not a
  regression, not fixed here.

## Method (unchanged from rounds 14–15)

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

- `block_body_kind` itself, once `is_output_call` is separable or is
  passed in (13 call sites in `hbc.rs` today).
- The `Tok` enum + `tokenize` is large (~380 lines) and a later,
  riskier step; do it only with the same byte-identity gate.
