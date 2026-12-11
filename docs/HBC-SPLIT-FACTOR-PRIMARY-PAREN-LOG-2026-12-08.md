# HarbourRust round 38 — parens + LogT/LogF/LogNot arms of factor_primary to src/factor_primary.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–37 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-PRIMARY-LITERALS-2026-12-08.md).

## 1. What moved and why it was separable

The parens and LogT/LogF/LogNot arms of `factor_primary` moved to
`src/factor_primary.rs` as inherent `impl P` block methods:

- `factor_primary_paren(&mut self)` — `Tok::LParen`: the `(@x)`
  message-receiver form (oracle a1/a2/a5/a12, `check_ident` + the
  `Expr::RefEval` return), and the parenthesized full-assignment
  expression with comma elements (`( y := 10, y )` -> `Expr::Seq`).
- `factor_primary_log(&mut self, v: bool)` — `Tok::LogT` / `Tok::LogF`:
  `.T.` / `.F.` -> `Expr::Log(v)`.
- `factor_primary_lognot(&mut self)` — `Tok::LogNot`: `.NOT.` over the
  complete comparison operand (`self.cmp_expr()` -> `Expr::LNot`).

The arms in hbc.rs are now one line each
(`Some(Tok::LParen) => self.factor_primary_paren(),` and so on).

- Separability audit (before touching anything): every free variable
  resolves with no thread-local move, no parameter threading, no
  signature change: `self.n` / `self.pos` / `self.toks` (fields of `P`,
  visible to the child module), `Tok` / `Expr` (already imported in
  factor_primary.rs), `check_ident` (already imported), and the parser
  methods `self.assign_expr()` / `self.cmp_expr()` (inherent `impl P`
  methods from expr_levels.rs, callable on `self` exactly as from
  hbc.rs — the round-37 note flagged these calls as needing their own
  audit, and the audit passes: they are plain `&mut self` methods with
  no extra state). The `return Ok(...)` / `return Err(...)`s inside the
  paren arm are preserved verbatim: factor_primary's body is exactly
  the `match` as a tail expression, so `return X` in an arm is the arm
  value, which is what the extracted method returns (same pattern as
  the Ident/Macro/Int arms in rounds 32/33/37). One deliberate
  non-verbatim simplification: LogT/LogF share a single
  `factor_primary_log(v: bool)` instead of two one-line methods.
- `src/hbc.rs`: 50,370 -> 50,328 lines (-42: -47 arm lines, +5 call
  lines). `src/factor_primary.rs`: 476 -> 529 lines (+53: 3 methods +
  header-comment lines). No other file changed in this round.
- Non-verbatim changes, forced by the module split (E0624, as in
  rounds 26/27/31/32/33/34/35/36/37): the helpers are `pub(crate)`,
  and the module header comment records round 38. Body and comments
  are otherwise verbatim apart from a mechanical 8-space dedent (the
  arm bodies sat one match level deeper in hbc.rs). The methods were
  inserted before the `impl P` block's closing brace (round 33 lesson:
  never append after it).

## Deliberately NOT moved

The rest of factor_primary (~50 lines: `Self`/`::`, Inc/Dec, unary
+/-) stays in hbc.rs. Next candidates: Inc/Dec arms
(`self.factor()` + `expr_shape::cell_increment`, same audit) and the
unary +/- arms (float/int literal folding) as one cluster.
`dbf_scan_expand` + its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`,
`SCAN_ST`) remains the other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x '*.stdout'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson) for a
198-program sample (`/tmp/gate38.sh`, before in
`/tmp/gate38-before-out`, after in `/tmp/gate38-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, all
manifest rows whose program path mentions paren/lognot/logical/bool/
parexpr/comma/seq/refeval/byref/iif (168 rows, incl. the `t93*`–`t96*`
sequence rows, `cb-logical`, `hash-logical`, `parexpr`, `byref` and
`logical` programs), and t1523, t1534, t1711. Result: 198/198
identical — `.s` byte-identical plus rc identical and stderr
identical (130 `.s` files on each side; the other 68 programs are
expected compile rejections producing no `.s` on either side).

The pre-move binary sha256 was
`b56a4f9a081b6586f0c158535b6b07cacfe5c9507c986a4e8dc66f44ddcfc0e9`
(round 37's binary — identical hash confirms the tree was untouched
between round 37 and this round's before-build); the post-move binary
is
`af7a71641a7ac5ae0c253794f08d9e8740832ff17e32a9be83670390c9ed36bd`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m32s, 9 warnings (unchanged from
  rounds 8–37).
- `cargo test --release`: 142/142 passed.
- `hello`, t1523, t1534, t1711: `exact channels` (byte-exact) in both
  manifest runs below, rc 0. hello stdout 50 bytes, stderr empty;
  t1711 stdout 41 bytes, byte-exact vs its Linux expectation.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r38/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 data rows, all
  `pass\ttrue`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  since round 35): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r38/` (header
  `instrument\tfalse`).

## Next candidates

Inc/Dec and unary +/- arms of factor_primary as one cluster, then the
class-declaration parser cluster; `dbf_scan_expand` still deferred.
