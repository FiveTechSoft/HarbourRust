# HarbourRust round 45 — dbf_scan_expand to src/dbf_scan.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–44 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-CLASS-BODY-2026-12-08.md).

## 1. What moved and why it was separable

The last big deferred cluster (rounds 22–44 left it in `hbc.rs` because
it uses the `SCAN_SEQ` / `LAST_LOCATE` / `SCAN_ST` thread-locals and the
`LAST_LOCATE` bookkeeping spans `parse_stmts`) **was separable whole**,
via the round-30/31 thread-local trick: move the thread-locals WITH the
cluster.

What moved (lines 1172–1292 of the old `hbc.rs`, ~121 lines) to new
`src/dbf_scan.rs` (155 lines incl. header comment):

- The whole `thread_local!` block: `SCAN_SEQ` (fresh `hbdi{k}` /
  `hbdf{k}` names), `LAST_LOCATE` (FOR/WHILE tokens + NEXT/RECORD flag
  of the last LOCATE in the current function, D7) and `SCAN_ST`
  (LOCATEs seen in this function, nesting flags, LOCAL names declared
  after the last LOCATE, D7b).
- The free function `dbf_scan_expand(kw, toks, n, depth)` — COUNT / SUM /
  LOCATE / CONTINUE expanded into DO WHILE / IF / SKIP / GO TOP lines
  via `scan_line` (oracle probes `d7_*` in
  `tests/dbf/oracle-cmd/probes`, D7b CONTINUE scope rules).

Separability audit (before touching anything): `dbf_scan_expand` is a
free function, not a `P` method, so no `impl`-block visibility issue.
Its only free variables are `Tok`, `scan_line::scan_line` /
`ScanPiece`, `tok_shape::scan_split_commas`, and the three
thread-locals — all importable via `super::`. No `P`, `Expr`, `Stmt`,
`Ty`, no other compiler-global state. The thread-locals' other users
are all in `hbc.rs` and resolve unchanged through the re-export (below):
the single `dbf_scan_expand` call site in `parse_stmts`, and the four
`LAST_LOCATE` / `SCAN_ST` bookkeeping sites — the depth-0 reset at the
top of `parse_stmts`, the STATIC and THREAD STATIC save/restore around
the recursive `parse_stmts` call, and the LOCAL shadow push (the
`SCAN_ST.3` list of names LOCAL-declared after the last LOCATE, which
`CONTINUE` checks for shadowing). `SCAN_SEQ` needs no re-export:
`dbf_scan_expand` is its only user. The bookkeeping itself stays in
`parse_stmts` in `hbc.rs`; only the definitions moved, so the shared
state is still exactly one copy — the known delicacy (round 22) is
preserved, not split.

`src/hbc.rs`: 50,013 → **49,893 lines (net −120)**. The move itself
removed 122 lines; the two lines added below bring the net to −120.
Two lines added in `hbc.rs`: `mod dbf_scan;` (after `mod scan_line;`) and the re-export
`pub(crate) use dbf_scan::{dbf_scan_expand, LAST_LOCATE, SCAN_ST};`
(next to the `visit` / `tokenizer` / `ident_check` / `factor`
re-exports). Zero call-site edits.

## 2. Mechanical changes (all forced by the module split, no behaviour change)

- `pub(crate)` on the three thread-local statics and on
  `dbf_scan_expand` (same as `AIDX_USED` / `AIDX_NAME` in round 31).
- The inner `use scan_line::ScanPiece::{self, *};` becomes
  `use super::scan_line::ScanPiece::{self, *};` — a child module cannot
  reach a sibling by its bare name.
- `use super::{scan_line, tok_shape, Tok}` at the top of the new module
  so the `scan_line::scan_line`, `tok_shape::scan_split_commas` and
  `Tok::...` paths in the moved body resolve.
- One aborted first attempt, honestly recorded: the extraction script's
  boundary asserts were off by 3 lines (it assumed the `thread_local!`
  block closed at line 1179 and the function at 1295; the real lines
  are 1178 and 1292). The script failed before writing anything, the
  boundaries were re-verified with `awk`, and the move was redone with
  the correct numbers. No file was touched by the failed attempt.

## Deliberately NOT moved

Nothing left of this cluster in `hbc.rs` except the four bookkeeping
sites in `parse_stmts` (which belong there: they are about statement
parsing, not scan expansion) and the two `hbc.rs` lines above. The
scan cluster is now closed: `scan_line.rs` (round 22),
`tok_shape.rs` (`scan_split_commas`, round 19) and `dbf_scan.rs`
(round 45).

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x 'stdout.txt'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson; stdout was
spot-checked identical modulo the directory path on a rc-0 and a rc-1
sample) for a 120-program sample (`/tmp/gate45.sh`, before in
`/tmp/gate45-before-out`, after in `/tmp/gate45-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, all 57
D7/D7b oracle-cmd probes, all 19 ours-only DBF programs, all 11
`tests/dbf/programs/*.prg`, and t1523/t1534/t1711. Result: **120/120
identical** — `.s` byte-identical plus rc identical (105×0 / 15×1)
and stderr identical. The 15 rc-1 rows are the known named rejections
(`d7b_two_locates`, the `use_*` negatives, `continue_after_next` /
`continue_after_record` / `continue_no_locate` / `continue_shadow`,
`count_no_to`, `locate_after_deep_continue` /
`locate_record_while` / `locate_two_branches`, `sum_count_mismatch` /
`sum_two_scopes`), identical in both trees.

The before binary sha256 is
`6537cd10ad887b17b55f111319e0244f281aebf14b81274fcd8770d2dfb45f92` —
identical to round 44's post-move binary, confirming the tree was
intact between rounds. The post-move binary is
`9655b2222c399d814f7d75b4decd435ab9a146b3c4ec66aa53aedbe8710ffd8a`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m33s, 9 warnings (unchanged from
  rounds 8–44).
- `cargo test --release`: 142/142 passed.
- `hello`, t1523, t1534, t1711: `exact channels` (byte-exact) in both
  manifest runs below, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- `tests/dbf/oracle-cmd/check_ours_only.py --compiler
  ./target/release/hbc`: **19/19 PASS** — the moved cluster exercised
  end-to-end at run time (compile + assemble + link + run against
  fixtures), including every CONTINUE/LOCATE named rejection.
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r45/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 data rows, all
  `pass\ttrue`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  since round 35): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r45/` (header
  `instrument\tfalse`).

## Base note

Remote `main` is at `dfe1202` (DEL-1, verified in round 41), two
commits ahead of the local base `45f6b8ca`. The local tree was NOT
rebased or merged onto it; the accumulated patch stays on `45f6b8ca`
exactly as in rounds 8–44, and the rebase is a matter for the next
push, not for this round.

## Accumulated patch (local, uncommitted, on 45f6b8ca)

10 modified files + 35 new notes + 21 new modules (this round: +1
note, +1 module). No commit, no push, README and
docs/BASELINE-2026-11-13.md untouched.
