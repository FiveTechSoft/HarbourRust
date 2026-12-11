# HarbourRust round 19 — sixth split of src/hbc.rs: token-shape helpers to src/tok_shape.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–18 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-RET-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-BODY-KIND-2026-12-08.md,
docs/HBC-SPLIT-VISIT-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,750 lines after round 18 and still the largest
maintainability risk in the repo. This round moved the small `Tok`-only
cluster identified at the end of round 18:

- `src/tok_shape.rs` (new, 42 lines): `closes_block`,
  `bare_memvar_decl_shape` and `scan_split_commas`, moved verbatim
  (comments included), as `pub(crate)`. Free variables are only `Tok`
  (defined in `hbc.rs`); no `Ty`, no compiler-global state. The three
  functions together are 30 lines of code/comments (the "~45 lines"
  estimate in the round brief counted the surrounding blank lines and
  the neighbouring `scan_line`/`dbf_scan_expand` bodies, which did not
  move).
- `src/hbc.rs`: 51,750 -> 51,719 lines. Added `mod tok_shape;` and
  qualified the 9 call sites as `tok_shape::...` (repo convention, as
  in `float_lit::`, `num_fold::`, `block_ret::`): `closes_block` x5
  (the NEXT/ENDDO/ENDIF closers in the block parsers),
  `bare_memvar_decl_shape` x1, `scan_split_commas` x3 (all inside
  `dbf_scan_expand`).

One judgement call, recorded so a later reader does not "fix" it: the
three-line comment directly above `bare_memvar_decl_shape` ("Parses
statements until a line starting with else / endif / return / function
...") does NOT describe that function — it describes statement parsing
in general — so it was left in `hbc.rs` exactly where it was, rather
than being carried into `tok_shape.rs` as if it documented the MEMVAR
shape check. The function's own documentation is its inner comment
(oracle mm1-mm4), which did move with it.

Deliberately NOT moved: `scan_line` calls `tokenize`, and
`dbf_scan_expand` uses the `SCAN_SEQ` / `LAST_LOCATE` / `SCAN_ST`
thread-locals, so both stay in `hbc.rs`.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 52-program sample: the first 30
non-AFill `pos2` manifest rows (heavy `closes_block` users: IF / FOR /
WHILE / ENDDO / ENDIF / NEXT closers), all 8 D7/D7b probes plus 4
ours-only COUNT/SUM/LOCATE/CONTINUE programs (the `scan_split_commas`
users, via `dbf_scan_expand`), 6 `memvar-decl-linux` programs plus
`m0-memvars` (the `bare_memvar_decl_shape` users), and t1523, t1534
and t1711. Result: 48/48 `.s` identical, 0 failures to compile.

The other 4 sample programs fail to compile in both the before and the
after tree, identically: `count_no_to` (COUNT expects TO), `sum_two_scopes`
(SUM: only one of RECORD/NEXT/REST/ALL), `continue_after_next`
(CONTINUE after LOCATE ... NEXT not in this increment) and
`d7b_two_locates` (CONTINUE with several LOCATEs in blocks). These are
deliberate compile-time rejections, and their stderr is byte-identical
before/after — they exercise the moved code up to the rejection point.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m33s, 9 warnings (unchanged from
  rounds 8–18).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, stderr
  empty, rc 0; t1523/t1534 byte-exact, all in `--instrument` mode.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r19`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r19`), sole failure t230, pre-existing and
  expected — see the round-14 note: t230 is an instrument-only guard
  (overflows the >16384 live-allocations register); in normal mode
  there is no register and the program prints 17000 with rc 0. Not a
  regression, not fixed here.

## Method (unchanged from rounds 14–18)

1. Pick a cluster whose free variables are only each other / std / one
   already-extracted module. Check with `grep` over the whole `src/`
   tree, not just `hbc.rs`.
2. Snapshot `.s` for a sample weighted toward the moved code's users
   plus the usual identity anchors (hello, t1523/t1534, t1711) BEFORE
   touching anything; keep the pre-move `hbc.rs` as a backup.
3. Move verbatim (comments included), qualify call sites, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- The `Tok` enum + `tokenize` is large (~380 lines) and a later,
  riskier step; do it only with the same byte-identity gate. It is now
  the obvious next target, since `scan_line` (which calls `tokenize`)
  is the main thing still anchoring the scan cluster in `hbc.rs`.
- `tok_shape.rs` now holds the complete token-shape cluster
  (`closes_block`, `bare_memvar_decl_shape`, `scan_split_commas`); the
  next split should pick a fresh cluster rather than extend it further.
