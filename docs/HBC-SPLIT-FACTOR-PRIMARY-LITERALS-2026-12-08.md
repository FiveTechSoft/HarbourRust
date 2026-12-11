# HarbourRust round 37 — Int/Float/Date/Nil literal arms of factor_primary to src/factor_primary.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–36 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-PRIMARY-BRACE-2026-12-08.md).

## 1. What moved and why it was separable

The four literal arms of `factor_primary` moved to
`src/factor_primary.rs` as inherent `impl P` block methods:

- `factor_primary_int(&mut self, v: String)` — `Tok::Int`: negative
  tokens from wrapped binary bits, `u128` parse with the `i64::MAX`
  bound, oversized digit strings becoming doubles via
  `float_lit::harbour_parse_f64` (spec F: 1e19..1e308).
- `factor_primary_float(&mut self, txt: String, dec: u8)` —
  `Tok::Float`: the hk278-hk288 precision-frontier comment and the
  `harbour_parse_f64` validity check, admitting all literals.
- `factor_primary_date(&mut self, s: String)` — `Tok::Date`: one line,
  `Expr::Call(INTERNAL_STOD, [Expr::Str(s)])`.
- `factor_primary_nil(&mut self)` — `Tok::KwNil`: one line,
  `Ok(Expr::Nil)`.

The arms in hbc.rs are now one line each
(`Some(Tok::Int(v)) => self.factor_primary_int(v),` and so on).

- Separability audit (before touching anything): every free variable
  resolves with no thread-local move, no parameter threading, no
  signature change: `self.n` (a field of `P`, visible to the child
  module), `Tok` / `Expr` (already imported in factor_primary.rs),
  `float_lit` (imported through `use super::{...}`, the same pattern
  `num_fold.rs` uses for `float_lit::harbour_parse_f64`), and
  `INTERNAL_STOD` (re-exported by hbc.rs from `builtin_names.rs`,
  imported through `use super::{...}`). No thread-local, no free
  function, no `check_ident`, no call to another parser method — unlike
  the Inc/Dec arms (`self.factor()`), LogNot (`self.cmp_expr()`) and
  LParen (`self.assign_expr()`), which is why this cluster was cleanly
  separable and those are not part of it. The `return Err(...)`s inside
  the Int arm are preserved verbatim: factor_primary's body is exactly
  the `match` as a tail expression, so `return X` in an arm is the arm
  value, which is what the extracted method returns (same pattern as
  the Ident/Macro arms in rounds 32/33).
- `src/hbc.rs`: 50,400 -> 50,370 lines (-30: -34 arm lines, +4 call
  lines). `src/factor_primary.rs`: 433 -> 476 lines (+43: 4 methods +
  header-comment lines). No other file changed in this round.
- Non-verbatim changes, forced by the module split (E0624, as in
  rounds 26/27/31/32/33/34/35/36): the helpers are `pub(crate)`, and
  the module header comment records round 37. Body and comments are
  otherwise verbatim apart from a mechanical 8-space dedent (the arm
  bodies sat one match level deeper in hbc.rs). The methods were
  inserted before the `impl P` block's closing brace (round 33 lesson:
  never append after it).

## Deliberately NOT moved

The rest of factor_primary (~100 lines: `Self`/`::`, parens,
LogT/LogF/LogNot, Inc/Dec, unary +/-) stays in hbc.rs. Next
candidates: the parens and LogT/LogF/LogNot arms as one cluster
(LogNot calls `self.cmp_expr()` and the paren arm calls
`self.assign_expr()`, so they need the same separability audit the
other extracted arms passed — method calls on `self` are fine, they
just were not this round's cluster), then Inc/Dec and unary +/-.
`dbf_scan_expand` + its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`,
`SCAN_ST`) remains the other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x '*.stdout'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson) for a
181-program sample (`/tmp/gate37.sh`, before in
`/tmp/gate37-before-out`, after in `/tmp/gate37-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, all
manifest rows whose program path mentions float/date/nil/i64-literal
(151 rows: `float-*`, `date-*`, `*nil*`, `hk27*`/`hk28*`,
`hash-i64-literal`, `dyn-float-*` and friends), and t1523, t1534,
t1711. Result: 181/181 identical — `.s` byte-identical plus rc
identical (151 rc 0, 30 rc 1, the `neg` rows rejected at parse time on
both sides, producing no `.s` on either side) and stderr identical.

The pre-move binary sha256 was
`25b783225105d934da3239c2f1c118931e9ff34fc32824984717853541592dc3`
(round 36's binary — identical hash confirms the tree was untouched
between round 36 and this round's before-build); the post-move binary
is
`b56a4f9a081b6586f0c158535b6b07cacfe5c9507c986a4e8dc66f44ddcfc0e9`.

Harness slip, caught in-round: the first before-pass was launched
from `~` instead of the repo root, so every program failed with
`cannot read <relative path>`; the diff was all noise. Re-ran both
passes from the repo root and compared those outputs.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m31s, 9 warnings (unchanged from
  rounds 8–36).
- `cargo test --release`: 142/142 passed.
- `hello`, t1523, t1534, t1711: `exact channels` (byte-exact) in both
  manifest runs below, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r37/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 data rows, all
  `pass\ttrue`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  since round 35): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r37/` (header
  `instrument\tfalse`).

## Next candidates

The parens and LogT/LogF/LogNot arms of factor_primary as one
cluster, then Inc/Dec and unary +/-; `dbf_scan_expand` still deferred.
