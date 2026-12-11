# HarbourRust round 22 — ninth split of src/hbc.rs: scan_line + ScanPiece to src/scan_line.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–21 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-RET-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-BODY-KIND-2026-12-08.md,
docs/HBC-SPLIT-VISIT-2026-12-08.md,
docs/HBC-SPLIT-TOK-SHAPE-2026-12-08.md,
docs/HBC-SPLIT-TOKENIZER-2026-12-08.md,
docs/HBC-SPLIT-TOK-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,316 lines before this round and still the largest
maintainability risk in the repo. This round took the anchor the scan
cluster still had in `hbc.rs` (rounds 19–21 left it there because it
calls `tokenize`; `tokenize` has lived in `tokenizer.rs` since round 20).

- `src/scan_line.rs` (new, 23 lines): the `ScanPiece<'a>` enum
  (`S(&str)` / `X(&[Tok])`) and `scan_line`, moved verbatim, comments
  included, as `pub(crate)`. Free variables are only `Tok` (re-exported
  at the crate root) and `tokenizer::tokenize`; no `Ty`, no
  compiler-global state, no thread-locals. Callers use the qualified
  path `scan_line::...` (repo convention).
- `src/hbc.rs`: 51,316 -> 51,308 lines. One `mod scan_line;` line added;
  the enum + function (9 lines) removed; the 26 call sites inside
  `dbf_scan_expand` qualified as `scan_line::scan_line(...)`, and its
  `use ScanPiece::*;` became `use scan_line::ScanPiece::{self, *};` —
  the plain glob imports only the variants `S`/`X`, not the type name,
  and the function also names `Vec<ScanPiece>` twice (first build
  failed with E0425 on those two lines; the `{self, *}` form fixed it
  with no other change).

Deliberately NOT moved: `dbf_scan_expand` itself stays in `hbc.rs` — it
uses the `SCAN_SEQ` / `LAST_LOCATE` / `SCAN_ST` thread-locals, and the
`LAST_LOCATE` bookkeeping spans `parse_stmts`, not just the scan
expansion. The scan cluster in `hbc.rs` is now just that one function
plus its three thread-locals.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 51-program sample: the first 30
non-AFill `pos2` manifest rows, 18 scan/DBF-weighted programs (the D7
oracle probes `d7_count` / `d7_locate` / `d7_sum` / `d7_scan_more`,
`d7b_continue_scope` / `d7b_locate_record` / `d7b_target_in_for` /
`d7b_two_locates`, and the ours-only probes `continue_after_next` /
`continue_after_record` / `continue_shadow` / `locate_keeps_found` /
`locate_record_while` / `locate_two_branches` / `sum_two_scopes` /
`locate_after_deep_continue` / `sum_count_mismatch` / `count_no_to`),
plus t1523, t1534 and t1711. Result: 41/41 `.s` identical; the same 10
programs fail to compile in both trees (all deliberate compile-time
rejections — e.g. `CONTINUE after LOCATE ... NEXT`, `SUM needs as many
variables as expressions`, `COUNT expects TO <variable>`), with stderr
byte-identical for all 51. The pre-move binary sha256 was
`f1117b8d…3180` (identical to round 21's post-move binary, confirming
the tree was untouched since); the post-move binary is
`8af8d431…254c`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK, 9 warnings (unchanged from rounds 8–21).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, stderr
  empty, rc 0; t1523/t1534 byte-exact, all in normal and `--instrument`
  modes.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r22`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r22`), sole failure t230 (`t230_registry_guard`),
  pre-existing and expected — see the round-14 note: t230 is an
  instrument-only guard (overflows the >16384 live-allocations
  register); in normal mode there is no register and the program prints
  17000 with rc 0. Not a regression, not fixed here.

## Method (unchanged from rounds 14–21)

1. Check free variables / import paths with `grep` over the whole
   `src/` tree, not just `hbc.rs` (here: `Tok` and
   `tokenizer::tokenize` only; all 27 `scan_line`/`ScanPiece` uses are
   inside `dbf_scan_expand`).
2. Snapshot `.s` for a sample weighted toward the moved code's users
   plus the usual identity anchors (hello, t1523/t1534, t1711) BEFORE
   touching anything; keep the pre-move `hbc.rs` as a backup.
3. Move verbatim (comments included), qualify call sites, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- The scan cluster in `hbc.rs` is now only `dbf_scan_expand` + its
  three thread-locals; moving it would mean moving the `LAST_LOCATE`
  bookkeeping out of `parse_stmts` too, a bigger step — judge it on its
  own in a later round, do not force it.
- Otherwise the next fresh cluster should come from the parser
  (statement/expression parsing), as round 21 already suggested.
