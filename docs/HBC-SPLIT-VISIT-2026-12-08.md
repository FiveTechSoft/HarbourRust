# HarbourRust round 18 — fifth split of src/hbc.rs: statement/expression visitors to src/visit.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–17 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-RET-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-BODY-KIND-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,874 lines after round 17 and still the largest
maintainability risk in the repo. This round moved the generic
statement/expression visitors, the most widely shared pure cluster
left in the file:

- `src/visit.rs` (new, 139 lines): `stmt_line` plus the contiguous
  visitor block — `visit_expr_mut`, `foreach_assign_to_writeback`,
  `visit_stmts_mut`, `visit_expr_ref`, `visit_stmts_ref` — moved
  verbatim (comments included), as `pub(crate)`. Free variables are
  only `Expr`, `Stmt` and `PLAIN_SEQ` (all defined in `hbc.rs`); no
  `Ty`, no compiler-global state. `foreach_assign_to_writeback`
  travels with the visitors: it is the FOR EACH write-back lowering
  and only walks `Stmt`/`Expr` like they do.
- `src/hbc.rs`: 51,874 -> 51,750 lines. No call site was touched:
  `hbc.rs` re-exports the six names
  (`pub(crate) use visit::{foreach_assign_to_writeback, stmt_line,
  visit_expr_mut, visit_expr_ref, visit_stmts_mut,
  visit_stmts_ref};`), so the existing paths keep working — the
  unqualified calls inside `hbc.rs`, the `use super::*` glob imports
  in `timestamp`, `cell_len`, `method_arrays`, `method_results`,
  `method_valtype`, `optional_empty`, `shared_local` and
  `llvm_scalar`, the `use crate::{..., visit_stmts_ref,
  visit_stmts_mut}` in `optional_block`, and the `crate::` /
  `super::` paths in `module_static` and `box_gtstd`. Qualifying
  ~170 call sites across 12 files would have been a larger, riskier
  diff for zero behaviour change; the re-export is the one new
  mechanism this round, and the assembler-identity gate below is
  what certifies it.

Deliberately NOT moved: `dbf_result` (hbc.rs:2240) sits between the
moved functions but depends on the `hb_rdd()` thread-local, so it
stays in `hbc.rs`. `is_bitop` / `is_bitindex` and `proc_metadata_needed`
were looked at and left alone: they depend on `is_builtin`, which
reads the thread-local `USER_FUNC_NAMES`, same reason
`is_output_call` stayed behind in round 17.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`)
compared byte-for-byte with `diff -r` for a 99-program sample: the
first 30 non-AFill `pos2` manifest rows, all 66 FOR EACH `pos2` rows
(the moved code's heaviest users, via `foreach_assign_to_writeback`
and `visit_stmts_mut`), plus t1523, t1534 and t1711. Result: 99/99
identical, 0 failures to compile.

Note on the snapshot: the first "before" pass collected only 98
files — the sample list had no trailing newline and the shell loop
dropped the last line (t1711). Rather than trust the 98, the
pre-round-18 `hbc.rs` was reconstructed from the moved text
(re-inserting the two ranges, dropping `mod visit;` and the
re-export), rebuilt, and its sha256 matched the baseline binary
exactly (`c29c082e…aff4e`); t1711's `.s` was then taken from that
byte-identical binary, and the round-18 tree was restored from
backup and rebuilt to the same post-move hash (`e309d40d…838`).
The 99/99 comparison is against that verified baseline.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m29s, 9 warnings (unchanged from
  rounds 8–17).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, both
  in `--instrument` mode, stderr empty, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r18`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r18`), sole failure t230, pre-existing and
  expected — see the round-14 note: t230 is an instrument-only guard
  (overflows the >16384 live-allocations register); in normal mode
  there is no register and the program prints 17000 with rc 0. Not a
  regression, not fixed here.

## Method (unchanged from rounds 14–17)

1. Pick a cluster whose free variables are only each other / std / one
   already-extracted module. Check with `grep` over the whole `src/`
   tree, not just `hbc.rs`.
2. Snapshot `.s` for a sample weighted toward the moved code's users
   (here: FOR EACH programs) plus the usual identity anchors
   (hello, t1523/t1534, t1711) BEFORE touching anything.
3. Move verbatim (comments included), qualify call sites or, as here,
   re-export to keep them, build, and `diff -r` the snapshots. Any
   byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- The `Tok` enum + `tokenize` is large (~380 lines) and a later,
  riskier step; do it only with the same byte-identity gate.
- Small pure cluster, checked this round: `closes_block`,
  `bare_memvar_decl_shape` and `scan_split_commas` (hbc.rs
  ~2496–2553, ~45 lines together, `Tok`-only, 6 + 2 + 4 call sites).
  `scan_line` is NOT separable with them — it calls `tokenize` —
  and `dbf_scan_expand` uses the `SCAN_SEQ` / `LAST_LOCATE` /
  `SCAN_ST` thread-locals.
- `visit.rs` now holds the complete statement/expression traversal
  (`visit_expr_mut`, `visit_stmts_mut`, `visit_expr_ref`,
  `visit_stmts_ref`, `stmt_line`, `foreach_assign_to_writeback`);
  the next split should pick a fresh cluster rather than extend it
  further.
