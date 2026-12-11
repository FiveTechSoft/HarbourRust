# HarbourRust round 35 — codeblock arm of factor_primary to src/factor_primary.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–34 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-PRIMARY-STR-2026-12-08.md).

## 1. What moved and why it was separable

The codeblock arm of `factor_primary` — the `Tok::LBrace` +
`Tok::Pipe` branch (`{|p1, p2| e1, ..., eN}` -> `Expr::BlockLit`,
the largest remaining arm, ~43 lines) — moved to
`src/factor_primary.rs` as an eighth inherent `impl P` block method,
`factor_primary_block(&mut self) -> Result<Expr, String>`. The arm in
hbc.rs is now one line: `if self.peek() == Some(&Tok::Pipe) {
return self.factor_primary_block(); }`. The array/hash literal arms
sharing the `Tok::LBrace` arm stay in hbc.rs.

- Contents: parameter loop (duplicate-parameter rejection via
  `check_ident`), body loop at full expression level
  (`assign_expr`, so comparisons/logicals belong in a block body —
  the `{|x| x > 2}` ERP blocker, FiveTechSoft/HarbourRust#1), then
  `new_block_id()` and the `TRACE_BLOCK_LINES` record, returning
  `Ok(Expr::BlockLit(id, params, body))`.
- Separability audit (before touching anything): every free variable
  resolves with no thread-local move, no parameter threading, no
  signature change: `check_ident` (already imported in
  factor_primary.rs), `self.assign_expr` (method on `P`, visible to
  the child module), `new_block_id` (fn in hbc.rs, called through
  `use super::{...}`), `TRACE_BLOCK_LINES` (thread-local defined in
  hbc.rs, imported through `use super::{...}` exactly as rounds
  32/33/34 did for `MACRO_CONTEXT` / `CURDIR_LINUX_NATIVE` /
  `AMP_STRINGS`), `Expr`, `Tok`. The `return Err(...)`s inside the
  arm are preserved verbatim: factor_primary's body is exactly the
  `match` as a tail expression, so `return X` in an arm is the arm
  value, which is what the extracted method returns (same pattern as
  the Ident/Macro arms in rounds 32/33). The final `return
  Ok(BlockLit)` became the method's tail value — equivalent.
- `src/hbc.rs`: 50,487 -> 50,446 lines (-41 net: -42 arm lines, +1
  call line). `src/factor_primary.rs`: 335 -> 382 lines (+47: 43-line
  body + method wrapper + header comment updated for round 35).
- Non-verbatim changes, forced by the module split (E0624, as in
  rounds 26/27/31/32/33/34): the helper is `pub(crate)`, and
  `new_block_id` / `TRACE_BLOCK_LINES` join the existing `use
  super::{...}` line. Body and comments are otherwise verbatim apart
  from a mechanical 12-space dedent (the arm body sat one match level
  deeper in hbc.rs). The method was inserted before the `impl P`
  block's closing brace (round 33 lesson: never append after it).

## Deliberately NOT moved

The rest of factor_primary (~180 lines: Int/Float/Date/Nil/Self/
`::`, parens, array/hash literals, LogT/LogF/LogNot) stays in hbc.rs.
Next candidates: the array/hash literal arms (they share the
`Tok::LBrace` arm with the codeblock dispatch just extracted, so the
remaining `LBrace` body is now a smaller, self-contained cluster), or
the literal arms (Int/Float/Date/Nil). `dbf_scan_expand` + its
thread-locals (`SCAN_SEQ`, `LAST_LOCATE`, `SCAN_ST`) remains the
other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x '*.stdout'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson) for a
67-program sample (`/tmp/gate35.sh`, before in
`/tmp/gate35-before-out`, after in `/tmp/gate35-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, 34
codeblock rows (t444, t445, t1385, t1386, t1391, t33, t1016, t1052,
t818, t830, t497, t621, t157, t160, t162, t446, t447, t1387, t1388,
t1415, t872, t894, t921, t923, t937, t974, t1365, t1438, t1560,
t1689, ms13, ms18, blockret1, asort-block), and t1523, t1534,
t1711. Result: 67/67 identical — 43 `.s` files byte-identical plus
rc identical (43 rc 0, 24 rc 1, the `neg` rows rejected at parse time
on both sides, producing no `.s` on either side) and stderr
identical.

The pre-move binary sha256 was
`be76df4ec39219a765db92e2c1f501d41083466d540fa28befe86555867f4fb4`
(round 34's binary — identical hash confirms the tree was untouched
between round 34 and this round's before-build); the post-move binary
is
`d3e199d9e05057b7e97a0abc1c24f6571922b9c731188404e7f625bdf076e566`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m40s, 9 warnings (unchanged from
  rounds 8–34).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r35/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  this round): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r35/` (header
  `instrument\tfalse`).

## Next candidates

The array/hash literal arms of factor_primary (now the remaining
`Tok::LBrace` body, self-contained after the codeblock dispatch was
extracted), then the literal arms (Int/Float/Date/Nil). Or
`dbf_scan_expand` + thread-locals, each with its own study.
