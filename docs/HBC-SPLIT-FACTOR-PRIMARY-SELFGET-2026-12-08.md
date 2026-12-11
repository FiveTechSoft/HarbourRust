# HarbourRust round 40 — Self/:: arm of factor_primary to src/factor_primary.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–39 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-PRIMARY-INCDEC-UNARY-2026-12-08.md).

## 1. What moved and why it was separable

The `::` arm of `factor_primary` moved to `src/factor_primary.rs` as an
inherent `impl P` block method:

- `factor_primary_selfget(&mut self)` — `Tok::ColonColon`: `::name`
  inside a method -> `Expr::SelfGet(id)` after `check_ident`, anything
  else the original rejection (`expected a member name after '::'`).
  The arm in hbc.rs is now one line
  (`Some(Tok::ColonColon) => self.factor_primary_selfget(),`).

- Separability audit (before touching anything): every free variable
  resolves with no thread-local move, no parameter threading, no
  signature change: `self.n` / `self.bump()` (fields/methods of `P`),
  `Tok` / `Expr` (already imported in factor_primary.rs), and
  `check_ident` (already imported there via `use super::{...}` — the
  audit the round-39 note asked for). The `return Err(...)` inside the
  arm is preserved verbatim: factor_primary's body is exactly the
  `match` as a tail expression, so `return X` in an arm is the arm
  value, which is what the extracted method returns (same pattern as
  rounds 32/33/37/38/39). The `::name := e` / `::name op= e` statement
  forms are untouched: they are handled by parse_stmts via
  `self_slot`, not by this expression arm.
- `src/hbc.rs`: 50,293 -> 50,288 lines (-5: -6 arm lines, +1 call
  line). `src/factor_primary.rs`: 561 -> 572 lines (+11: 1 method +
  header-comment lines). No other file changed in this round.
- Non-verbatim changes, forced by the module split (E0624, as in
  rounds 26/27/31/32/33/34/35/36/37/38/39): the helper is
  `pub(crate)`, and the module header comment records round 40. Body
  and comments are otherwise verbatim apart from a mechanical 8-space
  dedent (the arm body sat one match level deeper in hbc.rs). The
  method was inserted before the `impl P` block's closing brace
  (round 33 lesson: never append after it).

## Deliberately NOT moved

`factor_primary` in hbc.rs is now only two one-liners, neither with an
arm body to move: `Self` (`Some(Tok::KwSelfTok) => Ok(Expr::SelfObj)`)
and unary plus (`Some(Tok::Plus) => self.factor()`). The dispatch
itself (the `match self.bump()` plus the `KwIf`/`iif` alias arm, the
`None`/unexpected-token errors) stays in hbc.rs as the entry point —
it is the function all the extracted helpers hang off, not a cluster
to move. Next candidates: the class-declaration parser cluster;
`dbf_scan_expand` + its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`,
`SCAN_ST`) remains the other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x '*.stdout'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson) for a
100-program sample (`/tmp/gate40.sh`, before in
`/tmp/gate40-before-out`, after in `/tmp/gate40-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, all
manifest rows whose program path mentions self/class/member/send/
peer/method/object/oop, every manifest program whose source contains
`::` (all 12, incl. t290 `return ::n` and t292b `RETURN ::s`, the two
programs that exercise this arm as an expression), and t1523, t1534,
t1711. Result: 100/100 identical — `.s` byte-identical plus rc
identical and stderr identical (75 `.s` files on each side; the
other 25 programs are expected compile rejections producing no `.s`
on either side).

The pre-move binary sha256 was
`ce80192572dde0b849482df098f4d9e57959dc706d499a1c81207a1de3f49e41`
(round 39's binary — identical hash confirms the tree was untouched
between round 39 and this round's before-build); the post-move binary
is
`0b412e63f094e8e33d93984a86ef54a16798b343deda24070e554ba4d286d3ab`
(stable across a touch-rebuild of the touched crate).

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m29s, 9 warnings (unchanged from
  rounds 8–39).
- `cargo test --release`: 142/142 passed.
- `hello`, t1523, t1534, t1711: `exact channels` (byte-exact) in both
  manifest runs below, rc 0. The `::` expression programs t290 and
  t292b pass in both runs (`legacy pos trims final LF only`).
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r40/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 data rows, all
  `pass\ttrue`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  since round 35): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r40/` (header
  `instrument\tfalse`).

## Base note

Remote `main` moved while this round ran: at fetch time it was
`dfe1202` (DEL-1: SET DELETED / Set(11) for DBF reads, plus `fd9a909`
tests: ManifestInventoryTests expects 1432 executable rows), two
commits ahead of the local base `45f6b8ca`. The local tree was NOT
rebased or merged onto it; the accumulated patch stays on `45f6b8ca`
exactly as in rounds 8–39, and the new commits are a matter for the
next push, not for this round.

## Next candidates

The class-declaration parser cluster; `dbf_scan_expand` still
deferred.
