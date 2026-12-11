# HarbourRust round 21 — eighth split of src/hbc.rs: the Tok enum to src/tokenizer.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–20 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-RET-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-BODY-KIND-2026-12-08.md,
docs/HBC-SPLIT-VISIT-2026-12-08.md,
docs/HBC-SPLIT-TOK-SHAPE-2026-12-08.md,
docs/HBC-SPLIT-TOKENIZER-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,345 lines before this round and still the largest
maintainability risk in the repo. This round took the last piece of the
tokenizer cluster that round 20 deliberately left behind.

- `src/tokenizer.rs` (390 -> 419 lines): the `Tok` enum (lines 197–225
  of the old `hbc.rs`, 29 lines incl. the `#[derive(Clone, PartialEq,
  Debug)]`), moved verbatim, comments included, as `pub(crate)`. It has
  no type parameters, no lifetimes and no `impl` blocks anywhere, so the
  move is a pure relocation.
- `src/hbc.rs`: 51,345 -> 51,316 lines. Added one line next to the
  round-18 re-export:
  `pub(crate) use tokenizer::Tok;`
  so every existing import keeps working untouched. The enum definition
  itself is gone from `hbc.rs`.

## Why the re-export covers all uses (mapped, not assumed)

Word-boundary `Tok` uses counted before the move: 1,643 total —
`hbc.rs` 1,026, `atsay.rs` 261, `class_var.rs` 120, `tokenizer.rs` 147,
`macro_m1.rs` 37, `setcolor.rs` 30, `tok_shape.rs` 18, `prelude.rs` 4
(round 20 counted ~914 by a narrower measure; the true count is higher,
which only strengthens the case for the re-export). Every file outside
`hbc.rs` reaches `Tok` through the crate root:

- `use crate::Tok;` — `atsay.rs`, `class_var.rs`, `setcolor.rs`.
- `use super::{..., Tok, ...};` — `macro_m1.rs`, `prelude.rs`.
- `use super::Tok;` — `tok_shape.rs`, and (before this round)
  `tokenizer.rs` itself.

`hbc.rs` IS the crate root (the `mod` declarations live there), so the
root re-export resolves all seven import sites with zero edits to them.
The only import touched is tokenizer.rs's own `use super::Tok;`, deleted
because `Tok` is now defined in that same module. No other file was
edited in this round. `pp.rs` mentions "Tokens" only in comments.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for the same 50-program sample as round 20:
the first 30 non-AFill `pos2` manifest rows, 17 tokenizer-weighted
programs (dotted words `t606`, floats `t725`/`t726`/`t727`/`t741`, dates
`t1660`/`t1662`, SET `t814`, macros `t828`/`t1032`/`t1175`, bracket
strings `t1210`/`t1211`/`t1212`/`t1214`, escape literals `t1219`,
bracket indexing `t456`), plus t1523, t1534 and t1711. Result: 50/50
`.s` identical, stderr identical, rc identical (0 for all 50 in both
trees). The captured stdout files differ only in the echoed output path
(`/tmp/hr21/before/...` vs `/tmp/hr21/after/...`), a snapshot-directory
artefact, not a compiler difference. The pre-move binary sha256 was
`a96c440e…867d7` (identical to round 20's post-move binary, confirming
the tree was untouched since); the post-move binary is
`f1117b8d…3180`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m32s, 9 warnings (unchanged from
  rounds 8–20).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, stderr
  empty, rc 0; t1523/t1534 byte-exact, all in `--instrument` mode.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r21`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r21`), sole failure t230, pre-existing and
  expected — see the round-14 note: t230 is an instrument-only guard
  (overflows the >16384 live-allocations register); in normal mode there
  is no register and the program prints 17000 with rc 0. Not a
  regression, not fixed here.

## Method (unchanged from rounds 14–20)

1. Check free variables / import paths with `grep` over the whole
   `src/` tree, not just `hbc.rs` (here: the seven import sites above,
   all root-relative).
2. Snapshot `.s` for a sample weighted toward the moved code's users
   plus the usual identity anchors (hello, t1523/t1534, t1711) BEFORE
   touching anything; keep the pre-move `hbc.rs` as a backup.
3. Move verbatim (comments included), add the re-export, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- The tokenizer cluster is now closed (`tokenize` + `Tok` both live in
  `src/tokenizer.rs`). The next fresh cluster should be picked from the
  parser (statement/expression parsing), not by extending
  `tokenizer.rs` further.
- `scan_line` + the `ScanPiece` plumbing, once the scan cluster's
  remaining anchor in `hbc.rs` is mapped; `dbf_scan_expand` still uses
  the `SCAN_SEQ` / `LAST_LOCATE` / `SCAN_ST` thread-locals.
