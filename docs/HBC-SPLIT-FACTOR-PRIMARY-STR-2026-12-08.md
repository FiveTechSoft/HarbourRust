# HarbourRust round 34 — Tok::Str arm of factor_primary to src/factor_primary.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–33 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-PRIMARY-IDENT-2026-12-08.md).

## 1. What moved and why it was separable

The `Tok::Str` arm of `factor_primary` (lines 1029–1047 of the old
hbc.rs, exactly 19 lines) moved to `src/factor_primary.rs` as a seventh
inherent `impl P` block method, `factor_primary_str(&mut self, s:
String) -> Result<Expr, String>`. The arm in hbc.rs is now one line:
`Some(Tok::Str(s)) => self.factor_primary_str(s),`.

- Contents: the `&name` macro-text scan of a string literal — for each
  `&` followed by a letter/`_` it records the upper-cased name and the
  line in the `AMP_STRINGS` thread-local, then returns
  `Ok(Expr::Str(s))`. The comment (oracle ms1/ms2, PRIVATE/PUBLIC
  substitution not in this increment, parse() rejection) moved verbatim.
- Separability audit (before touching anything): every free variable
  resolves with no thread-local move, no parameter threading, no
  signature change beyond the `s: String` parameter: `AMP_STRINGS`
  (thread-local defined in hbc.rs, imported through `use super::{...}`
  exactly as rounds 32/33 did for `MACRO_CONTEXT` /
  `CURDIR_LINUX_NATIVE`), `self.n`, `Expr`. The arm contains no
  `return`, so the extracted method's tail value is the arm value.
- `src/hbc.rs`: 50,504 -> 50,487 lines (-17 net: -18 arm lines, +1
  call line). `src/factor_primary.rs`: 312 -> 335 lines (+23: 19-line
  body + method wrapper + header comment updated for round 34).
- Non-verbatim changes, forced by the module split (E0624, as in
  rounds 26/27/31/32/33): the helper is `pub(crate)`, and
  `AMP_STRINGS` joins the existing `use super::{...}` line. Body and
  comments are otherwise verbatim apart from a mechanical 8-space
  dedent (the arm body sat one match level deeper in hbc.rs). The
  method was inserted before the `impl P` block's closing brace (round
  33 lesson: never append after it).

## Deliberately NOT moved

The rest of factor_primary (~230 lines: Int/Float/Date/Nil/Self/
`::`, parens, codeblocks, array/hash literals, LogT/LogF/LogNot)
stays in hbc.rs. Next candidates: the codeblock arm (`{|..| ..}`,
needs its own separability study — it calls `check_ident` and the
expression levels, and its body is the largest remaining arm) or the
array/hash literal arms. `dbf_scan_expand` + its thread-locals
(`SCAN_SEQ`, `LAST_LOCATE`, `SCAN_ST`) remains the other deferred
major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` (excluding hbc stdout, which embeds the
output directory path, and the per-program path files) for a
66-program sample (`/tmp/gate34.sh`, before in
`/tmp/gate34-before-out`, after in `/tmp/gate34-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, 18
string/macro-text cluster rows (`tests/macro-string/programs/ms02`
–`ms20`, all `neg` rows rejected at parse time precisely because the
moved code records `&name` into AMP_STRINGS), `tests/macro/m1-values`,
`t1571_text_macro`, `t07_unicode_string`, 10 dyn-string-concat
programs, `str-concat-assign/accumulate`, and t1523, t1534,
t1535_afill_callrhs_pos, t1711. Result: 66/66 identical — 48 `.s`
files byte-identical plus rc identical (48 rc 0, 18 rc 1, the `neg`
rows) and stderr identical.

The pre-move binary sha256 was
`6d3f00efdae9bcb3c4265ae2aab19a0db4d954c1ebeb15fefdb04f54823b9b24`
(round 33's binary — identical hash confirms the tree was untouched
between round 33 and this round's before-build); the post-move binary
is
`be76df4ec39219a765db92e2c1f501d41083466d540fa28befe86555867f4fb4`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m51s, 9 warnings (unchanged from
  rounds 8–33).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r34/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode: **1992/1993**; the sole
  failure is `tests/t230_registry_guard.prg`, the known
  instrument-only guard (expected: in normal mode there is no
  allocation registry, so the program prints instead of hitting the
  guard). Not a regression; not "fixed".

## Next candidates

The codeblock arm of factor_primary (largest remaining arm, needs its
own separability study), then the array/hash literal arms. Or
`dbf_scan_expand` + thread-locals, each with its own study.
