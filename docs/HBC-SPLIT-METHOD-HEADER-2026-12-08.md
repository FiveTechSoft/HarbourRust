# HarbourRust round 43 — METHOD implementation header to src/method_header.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–42 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-CLASS-HEADER-2026-12-08.md).

## 1. What moved and why it was separable

The `METHOD Name(params) CLASS ClassName` implementation-header parse
moved to new `src/method_header.rs` as a free function:

- `parse_method_header(toks: &[Tok], n: usize) -> Result<(String, Vec<String>, String), String>`
  — the whole header `match`: `METHOD Name(params) CLASS Class`,
  `METHOD FUNCTION Name(params) CLASS Class` (hbclass two-word spelling;
  oracle mf1), and `METHOD Class:Name(params)` (hbclass's other spelling,
  same meaning). The branch in `parse_program` (hbc.rs) is now one line
  (`method_header::parse_method_header(toks, n)?`).

- Separability audit (before touching anything): every free variable
  resolves with no thread-local move, no parameter threading, no
  signature change: `Tok` and `check_ident` (re-exported at the crate
  root from ident_check.rs, called via `super::` — same pattern as
  parse_params.rs and class_header.rs) and `parse_param_names` (sibling
  module, called via `super::parse_params::`). No Ty, no Expr, no
  ClassDecl, no MethodDef, no compiler-global state, no thread-locals.
  The `return Err(...)` arm returns from `parse_method_header` exactly
  as it returned from `parse_program` before the move; the Ok arms yield
  the tuple, wrapped by the outer `Ok(...)` — the only non-verbatim
  change apart from the `pub(crate)` visibility and a mechanical
  8-space dedent.
- `src/hbc.rs`: 50,271 -> 50,253 lines (-18). `src/method_header.rs`:
  53 lines (1 function + header-comment lines). No other file changed
  in this round.

## Deliberately NOT moved

The unknown-class check that follows the header (it reads
`parse_program`'s `classes` vec), the method-body parse (`parse_stmts`
+ closing-return handling, shared with FUNCTION bodies), and the
class-body loop (~270 lines sharing `decl`, `marks`, `ro_names`,
`classes`, `methods`, `i` and the SCOPES thread-local with the rest of
`parse_program`). `dbf_scan_expand` + its thread-locals (`SCAN_SEQ`,
`LAST_LOCATE`, `SCAN_ST`) remains the other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x '*.stdout'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson; a second
diff excluding `.s` and `.stdout` covered rc and stderr) for an
811-program sample (`/tmp/gate43.sh`, before in
`/tmp/gate43-before-out`, after in `/tmp/gate43-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, all
manifest rows whose program path mentions class/member/method/oop/
self/send/peer, every manifest program whose source declares a class
or a method implementation (602 with `CREATE CLASS`, 160 with a bare
`CLASS` header, plus METHOD impl headers in `CLASS`-suffix and
`Class:Name(` spellings — the extra grep added no programs beyond
round 42's sample, i.e. all of them were already covered), and t1523,
t1534, t1711. Result: 811/811 identical — `.s` byte-identical plus rc
identical and stderr identical.

The pre-move binary sha256 was
`0ca81fc7168889c25b82d43d74bc794b19eff575b2f25356e8c5a0f5c218129d`
(round 42's binary — identical hash confirms the tree was untouched
between round 42 and this round's before-build); the post-move binary
is
`ad52dd4d6592ce7e43ab74b50b0e7699e84ca13e67f93570979965f1594c6ab0`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m31s, 9 warnings (unchanged from
  rounds 8–42).
- `cargo test --release`: 142/142 passed.
- `hello`, t1523, t1534, t1711: `exact channels` (byte-exact) in both
  manifest runs below, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r43/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 data rows, all
  `pass\ttrue`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  since round 35): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r43/` (header
  `instrument\tfalse`).

## Base note

Remote `main` is at `dfe1202` (DEL-1, verified in round 41), two
commits ahead of the local base `45f6b8ca`. The local tree was NOT
rebased or merged onto it; the accumulated patch stays on `45f6b8ca`
exactly as in rounds 8–42, and the rebase is a matter for the next
push, not for this round.

## Next candidates

Class-body loop (needs its own separability study — shares `decl`,
`marks`, `ro_names`, `classes`, `methods`, `i` and the SCOPES
thread-local with `parse_program`); `dbf_scan_expand` still deferred.
