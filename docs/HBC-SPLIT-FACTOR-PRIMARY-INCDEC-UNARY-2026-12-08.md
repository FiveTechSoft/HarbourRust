# HarbourRust round 39 — Inc/Dec + unary minus arms of factor_primary to src/factor_primary.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–38 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-PRIMARY-PAREN-LOG-2026-12-08.md).

## 1. What moved and why it was separable

The Inc/Dec and unary-minus arms of `factor_primary` moved to
`src/factor_primary.rs` as inherent `impl P` block methods:

- `factor_primary_incdec(&mut self, delta: i8)` — `Tok::IncTok` /
  `Tok::DecTok`: prefix `++`/`--` over `self.factor()`, `Expr::Var`
  -> `Expr::Inc(id, delta, true)`, indexed lvalues ->
  `expr_shape::cell_increment(e, delta, true)`, anything else the
  original lvalue rejection. One deliberate non-verbatim
  simplification (same pattern as `factor_primary_log(v: bool)` in
  round 38): the two near-identical arms share one method with a
  `delta: i8` parameter (`Expr::Inc`'s delta field is `i8`).
- `factor_primary_unary_minus(&mut self)` — `Tok::Minus`: float/int
  literal folding at parse time (hk278 `-5.5`, hk291 `-8/2` -> LONG
  -4), `FloatV` sign-bit flip, else `0 - e`.

The arms in hbc.rs are now one line each
(`Some(Tok::IncTok) => self.factor_primary_incdec(1),` and so on).
The unary-plus arm stays in hbc.rs as the one-liner
`Some(Tok::Plus) => self.factor(),` — it has no arm body to move.

- Separability audit (before touching anything): every free variable
  resolves with no thread-local move, no parameter threading, no
  signature change: `self.n` / `self.pos` / `self.toks` (fields of
  `P`), `Tok` / `Expr` (already imported in factor_primary.rs),
  `expr_shape` (imported via `use super::{...}`, the same pattern
  `factor.rs` uses for `cell_increment`), and the parser method
  `self.factor()` (inherent `impl P` method, callable on `self`
  exactly as from hbc.rs). The `return Ok(...)` / `return Err(...)`s
  inside the unary-minus arm are preserved verbatim: factor_primary's
  body is exactly the `match` as a tail expression, so `return X` in
  an arm is the arm value, which is what the extracted method returns
  (same pattern as rounds 32/33/37/38).
- `src/hbc.rs`: 50,328 -> 50,293 lines (-35: -38 arm lines, +3 call
  lines). `src/factor_primary.rs`: 529 -> 561 lines (+32: 2 methods
  + header-comment lines). No other file changed in this round.
- Non-verbatim changes, forced by the module split (E0624, as in
  rounds 26/27/31/32/33/34/35/36/37/38): the helpers are `pub(crate)`,
  and the module header comment records round 39. Body and comments
  are otherwise verbatim apart from a mechanical 8-space dedent (the
  arm bodies sat one match level deeper in hbc.rs). The methods were
  inserted before the `impl P` block's closing brace (round 33 lesson:
  never append after it).

## Deliberately NOT moved

The rest of factor_primary is now only a handful of lines in hbc.rs:
`Self`/`::` and the unary-plus one-liner. Next candidates: the
`Self`/`::` arm (needs a `check_ident` audit, already imported in
factor_primary.rs), then the class-declaration parser cluster;
`dbf_scan_expand` + its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`,
`SCAN_ST`) remains the other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x '*.stdout'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson) for a
106-program sample (`/tmp/gate39.sh`, before in
`/tmp/gate39-before-out`, after in `/tmp/gate39-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, all
manifest rows whose program path mentions incr/inc/unary/plus/minus/
hk27x/hk28x/hk29x or the fixed-cell-increment, shared-cell-increment,
dyn-string-unary and unary-postreset-controls dirs (incl. t668/t672
increment, t888/t895/t901/t903-t905 inc-overflow/neg, t910-t916
unary-plus, t1698/t1699 iif mixed minus/plus), and t1523, t1534,
t1711. Result: 106/106 identical — `.s` byte-identical plus rc
identical and stderr identical (48 `.s` files on each side; the
other 58 programs are expected compile rejections producing no `.s`
on either side).

The pre-move binary sha256 was
`af7a71641a7ac5ae0c253794f08d9e8740832ff17e32a9be83670390c9ed36bd`
(round 38's binary — identical hash confirms the tree was untouched
between round 38 and this round's before-build); the post-move binary
is
`ce80192572dde0b849482df098f4d9e57959dc706d499a1c81207a1de3f49e41`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m27s, 9 warnings (unchanged from
  rounds 8–38).
- `cargo test --release`: 142/142 passed.
- `hello`, t1523, t1534, t1711: `exact channels` (byte-exact) in both
  manifest runs below, rc 0. hello stdout 50 bytes, stderr empty;
  t1711 stdout 41 bytes, byte-exact vs its Linux expectation.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r39/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 data rows, all
  `pass\ttrue`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  since round 35): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r39/` (header
  `instrument\tfalse`).

## Next candidates

The `Self`/`::` arm of factor_primary (last arm with a body), then
the class-declaration parser cluster; `dbf_scan_expand` still
deferred.
