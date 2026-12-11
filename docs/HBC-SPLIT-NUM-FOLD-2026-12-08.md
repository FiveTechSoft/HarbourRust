# HarbourRust round 15 — second split of src/hbc.rs: numeric constant fold to src/num_fold.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the round-14 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,993 lines after round 14 and still the largest
maintainability risk in the repo. This round moved the next candidate
from the round-14 note, `fold_num_bin` + `num_lit` + `inkey_literal_ms`:

- `src/num_fold.rs` (new, 109 lines: 101 moved verbatim, comments
  included, + 8-line header): `inkey_literal_ms` (INKEY timeout in whole
  ms from a literal), `num_lit` (numeric-literal view: Int / Float /
  FloatV -> (f64, dec)), and `fold_num_bin` (Harbour compile-time fold
  of a constant numeric binary op, oracles hk291/hk296/hk298, hk340,
  hk343-hk345, hk350-hk356). All three are pure: their only free
  variables are `Expr` and `float_lit::harbour_parse_f64`.
- `src/hbc.rs`: 51,993 → 51,893 lines. Added `mod num_fold;` after
  `mod float_lit;` and qualified the 7 call sites as
  `num_fold::fold_num_bin` (3), `num_fold::num_lit` (2) and
  `num_fold::inkey_literal_ms` (2), repo convention as in `float_lit::`,
  `timestamp::`, `cell_len::`.

Why this cluster and not the other round-14 candidate:
`block_bool_tail` / `bret_name` / `block_body_kind` was rejected for this
round because `block_body_kind` calls `is_output_call`, which has 13
call sites in `hbc.rs` — moving it would have widened the diff far
beyond the cluster. `block_bool_tail` + `bret_name` alone (~10 lines,
pure, only `Expr`/`BRet`) remain the smallest next candidate; `Tok` +
`tokenize` (~380 lines) stays a later, riskier step.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 65-program sample: the first 30
non-AFill `pos2` manifest rows, all `pos2` float/decimal rows found in
the manifest (t725–t728, t731–t733, t735, t738–t742, t744, t745, t749–
t756, t768, t798, t805, t851, t983, t999, t1367, t1399, t1681), plus
t1523, t1534 and t1711. Result: 65/65 identical, 0 failures to compile.
(Nine IDs from the round-14 list — t729, t730, t734, t736, t737, t743,
t746–t748 — are not `pos2` rows in the current manifest, so the sample
is 65 rather than 63.)

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m27s, 9 warnings (unchanged from
  rounds 8–14).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, both in
  `--instrument` mode, stderr empty, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions.
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r15`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r15`), sole failure t230, pre-existing and
  expected — see the round-14 note: t230 is an instrument-only guard
  (overflows the >16384 live-allocations register); in normal mode
  there is no register and the program prints 17000 with rc 0. Not a
  regression, not fixed here.

## Method (unchanged from round 14)

1. Pick a cluster whose free variables are only each other / std / one
   already-extracted module. Check with `grep` over the whole `src/`
   tree, not just `hbc.rs`.
2. Snapshot `.s` for a sample weighted toward the moved code's users
   (here: float/decimal programs) plus the usual identity anchors
   (hello, t1523/t1534, t1711) BEFORE touching anything.
3. Move verbatim (comments included), qualify call sites, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- `block_bool_tail` + `bret_name` (tiny, `BRet`-only; `block_body_kind`
  stays until `is_output_call` is separable or is passed in).
- `fold_num_bin`'s callers in the checker (lines ~1382–1423) are now
  the only remaining numeric-fold users in `hbc.rs`; nothing else
  references `num_fold` internals.
- The `Tok` enum + `tokenize` is large (~380 lines) and a later,
  riskier step; do it only with the same byte-identity gate.
