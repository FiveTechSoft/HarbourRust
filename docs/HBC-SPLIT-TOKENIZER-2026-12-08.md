# HarbourRust round 20 — seventh split of src/hbc.rs: tokenize to src/tokenizer.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–19 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-RET-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-BODY-KIND-2026-12-08.md,
docs/HBC-SPLIT-VISIT-2026-12-08.md,
docs/HBC-SPLIT-TOK-SHAPE-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,718 lines before this round and still the largest
maintainability risk in the repo. This round took the big step reserved
since round 19: the lexer.

- `src/tokenizer.rs` (new, 390 lines): `tokenize` (lines 843–1216 of the
  old `hbc.rs`, 374 lines), moved verbatim, comments included, as
  `pub(crate)`. Free variables are only `Tok` (defined in `hbc.rs`) and
  the `pp` escape-literal helpers (`pp::escape_literal_end`,
  `pp::decode_escape_literal`, both `pub` in `pp.rs`); no `Ty`, no
  `Expr`, no compiler-global state. The recursive SET-path self-call
  moves with it. Header comment records the scope decision below.
- `src/hbc.rs`: 51,718 -> 51,345 lines. Added `mod tokenizer;` and
  qualified the call sites as `tokenizer::...` (repo convention):
  `scan_line` (1), the two other `hbc.rs` body sites (1 each), and the
  two `internal_valtype_dispatch_tests` assertions (which use
  `use super::*;`, so the `tokenizer` module name resolves there).
- Cross-file call sites, qualified the same way: `macro_m1.rs` (import
  + 1 call), `prelude.rs` (import + 1 call), `atsay.rs` and
  `setcolor.rs` (`crate::tokenize` -> `crate::tokenizer::tokenize`, 1
  each). Total: 9 qualified `tokenizer::tokenize` references.

Deliberately NOT moved: the `Tok` enum stays in `hbc.rs`. It has ~914
uses across 7 files (`hbc.rs` 699, `atsay.rs` 119, `class_var.rs` 61,
`macro_m1.rs` 12, `setcolor.rs` 15, `tok_shape.rs` 5, `prelude.rs` 3);
moving it would churn every import site for no behaviour gain. A later
round may move it with a crate-root re-export (`pub(crate) use
tokenizer::Tok;`) if that churn is judged worth it. `scan_line` also
stays in `hbc.rs` for now: it calls `tokenize`, but it also owns the
`ScanPiece` plumbing that the scan cluster still anchors there.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 50-program sample: the first 30
non-AFill `pos2` manifest rows, 17 tokenizer-weighted programs
(dotted words `t606`, floats `t725`/`t726`/`t727`/`t741`, dates
`t1660`/`t1662`, SET `t814`, macros `t828`/`t1032`/`t1175`, bracket
strings `t1210`/`t1211`/`t1212`/`t1214`, escape literals `t1219`,
bracket indexing `t456`), plus t1523, t1534 and t1711. Result: 50/50
`.s` identical and stderr identical, 0 failures to compile in either
tree. The pre-move binary sha256 was
`3447d7aa…553`; the post-move binary is `a96c440e…67d7`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m29s, 9 warnings (unchanged from
  rounds 8–19).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, stderr
  empty, rc 0; t1523/t1534 byte-exact, all in `--instrument` mode.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r20`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r20`), sole failure t230, pre-existing and
  expected — see the round-14 note: t230 is an instrument-only guard
  (overflows the >16384 live-allocations register); in normal mode
  there is no register and the program prints 17000 with rc 0. Not a
  regression, not fixed here.

## Method (unchanged from rounds 14–19)

1. Check free variables with `grep` over the whole `src/` tree, not
   just `hbc.rs` (here: `Tok`, `pp::escape_literal_end`,
   `pp::decode_escape_literal` only).
2. Snapshot `.s` for a sample weighted toward the moved code's users
   plus the usual identity anchors (hello, t1523/t1534, t1711) BEFORE
   touching anything; keep the pre-move `hbc.rs` as a backup.
3. Move verbatim (comments included), qualify call sites, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- The `Tok` enum itself (~60 lines, ~914 uses in 7 files), with a
  crate-root re-export so existing `use super::Tok` / `use crate::Tok`
  sites keep working — the last piece of the tokenizer cluster.
- `scan_line` + the `ScanPiece` plumbing, once the scan cluster's
  remaining anchor in `hbc.rs` is mapped; `dbf_scan_expand` still uses
  the `SCAN_SEQ` / `LAST_LOCATE` / `SCAN_ST` thread-locals.
- After the tokenizer cluster closes, the next fresh cluster should be
  picked from the parser (statement/expression parsing), not by
  extending `tokenizer.rs` further.
