# HarbourRust round 36 — array/hash literal arms of factor_primary to src/factor_primary.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–35 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-PRIMARY-BLOCK-2026-12-08.md).

## 1. What moved and why it was separable

The remaining `Tok::LBrace` body of `factor_primary` — the array/hash
literal arms — moved to `src/factor_primary.rs` as a ninth inherent
`impl P` block method, `factor_primary_brace(&mut self) ->
Result<Expr, String>`. The arm in hbc.rs is now one line:
`Some(Tok::LBrace) => self.factor_primary_brace(),`.

- Contents: the codeblock dispatch kept as its first line (`{|` ->
  `factor_primary_block()`, moved in round 35), `{}` as the empty
  DYNAMIC array (`Expr::DArrNew`, probes d1, e4), `{=>}` as the empty
  hash (`Expr::HashLit(Vec::new())`, probe h2), `{k => v, ...}` hash
  literals (probes d4, h5), and `{e1, ...}` array literals
  (`Expr::ArrLit`, with leading/trailing/double commas binding NIL).
- Separability audit (before touching anything): every free variable
  resolves with no thread-local move, no parameter threading, no
  signature change: `self.peek` / `self.bump` / `self.pos` / `self.n`
  / `self.expr()` (methods/fields of `P`, visible to the child
  module), `Expr` / `Tok` (already imported in factor_primary.rs).
  No thread-local, no free function, no `check_ident`. The `return
  Err(...)`s and `return Ok(...)`s inside the arm are preserved
  verbatim: factor_primary's body is exactly the `match` as a tail
  expression, so `return X` in an arm is the arm value, which is what
  the extracted method returns (same pattern as the Ident/Macro arms
  in rounds 32/33). The final `Ok(Expr::ArrLit(items))` became the
  method's tail value — equivalent.
- `src/hbc.rs`: 50,446 -> 50,400 lines (-46: -47 arm lines, +1 call
  line). `src/factor_primary.rs`: 382 -> 433 lines (+51: 47-line
  method + 4 header-comment lines). No other file changed in this
  round.
- Non-verbatim changes, forced by the module split (E0624, as in
  rounds 26/27/31/32/33/34/35): the helper is `pub(crate)`, and the
  module header comment records round 36. Body and comments are
  otherwise verbatim apart from a mechanical 8-space dedent (the arm
  body sat one match level deeper in hbc.rs). The method was inserted
  before the `impl P` block's closing brace (round 33 lesson: never
  append after it).

## Deliberately NOT moved

The rest of factor_primary (~135 lines: Int/Float/Date/Nil/Self/
`::`, parens, LogT/LogF/LogNot, Inc/Dec, unary +/-) stays in hbc.rs.
Next candidates: the literal arms (Int/Float/Date/Nil) as one
cluster, then parens/LogT/LogF/LogNot. `dbf_scan_expand` + its
thread-locals (`SCAN_SEQ`, `LAST_LOCATE`, `SCAN_ST`) remains the
other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x '*.stdout'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson) for a
252-program sample (`/tmp/gate36.sh`, before in
`/tmp/gate36-before-out`, after in `/tmp/gate36-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, all 219
array/hash manifest rows (107 pos2, 67 neg, 13 posx, 1 posx2, 2 pos,
29 streams2), and t1523, t1534, t1711. Result: 252/252 identical —
`.s` byte-identical plus rc identical (185 rc 0, 67 rc 1, the `neg`
rows rejected at parse time on both sides, producing no `.s` on
either side) and stderr identical.

The pre-move binary sha256 was
`d3e199d9e05057b7e97a0abc1c24f6571922b9c731188404e7f625bdf076e566`
(round 35's binary — identical hash confirms the tree was untouched
between round 35 and this round's before-build); the post-move binary
is
`25b783225105d934da3239c2f1c118931e9ff34fc32824984717853541592dc3`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m34s, 9 warnings (unchanged from
  rounds 8–35).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0 (verified from the manifest records below).
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r36/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  since round 35): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r36/` (header
  `instrument\tfalse`).

## Next candidates

The literal arms of factor_primary (Int/Float/Date/Nil) as one
cluster, then the parens and LogT/LogF/LogNot arms. Or
`dbf_scan_expand` + thread-locals, each with its own study.
