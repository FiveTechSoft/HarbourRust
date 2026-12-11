# HarbourRust round 42 — class-declaration header to src/class_header.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–41 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-PRIMARY-SELFGET-2026-12-08.md).

## 1. What moved and why it was separable

The `CREATE CLASS` / `CLASS` header parse moved to new
`src/class_header.rs` as a free function:

- `parse_class_header(toks: &[Tok], n: usize) -> Result<(String, Option<String>), String>`
  — the whole header `match`: bare `CLASS Name` / `CREATE CLASS Name`,
  `INHERIT Base`, `FROM Base` (case-insensitive `from`), the multiple-
  inheritance rejection (oracle cl21), and the expected-header error.
  The branch in `parse_program` (hbc.rs) is now one line
  (`class_header::parse_class_header(toks, n)?`).

- Separability audit (before touching anything): every free variable
  resolves with no thread-local move, no parameter threading, no
  signature change: `Tok` and `check_global_ident` (re-exported at the
  crate root from ident_check.rs, called via `super::` — same pattern
  as parse_params.rs). No Ty, no Expr, no ClassDecl, no compiler-
  global state, no thread-locals. The two `return Err(...)` arms
  return from `parse_class_header` exactly as they returned from
  `parse_program` before the move; the Ok arms yield the tuple,
  wrapped by the outer `Ok(...)` — the only non-verbatim change apart
  from the `pub(crate)` visibility and a mechanical 8-space dedent.
- `src/hbc.rs`: 50,288 -> 50,271 lines (-17). `src/class_header.rs`:
  45 lines (1 function + header-comment lines). No other file
  changed in this round.

## Deliberately NOT moved

The class-body loop (DATA / METHOD / INLINE / ACCESS / ASSIGN / scope
marks, ~270 lines) shares `decl`, `marks`, `ro_names`, `classes`,
`methods`, `i` and the SCOPES thread-local with the rest of
`parse_program`; it is not a separable piece and was not forced. The
METHOD implementation-header parse (`METHOD Name(params) CLASS
ClassName`, incl. the METHOD FUNCTION and `Class:Name` spellings) is
the next small candidate: same shape as this round (pure function of
`toks` + `check_ident` + `parse_param_names`). `dbf_scan_expand` +
its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`, `SCAN_ST`) remains the
other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x '*.stdout'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson) for an
811-program sample (`/tmp/gate42.sh`, before in
`/tmp/gate42-before-out`, after in `/tmp/gate42-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, all
manifest rows whose program path mentions class/member/method/oop/
self/send/peer, every manifest program whose source declares a class
or a method implementation (602 with `CREATE CLASS`, 160 with a bare
`CLASS` header), and t1523, t1534, t1711. Result: 811/811 identical —
`.s` byte-identical plus rc identical and stderr identical (459 `.s`
files on each side; the other 352 programs are expected compile
rejections producing no `.s` on either side).

The pre-move binary sha256 was
`0b412e63f094e8e33d93984a86ef54a16798b343deda24070e554ba4d286d3ab`
(round 40's binary — identical hash confirms the tree was untouched
between round 40 and this round's before-build); the post-move binary
is
`0ca81fc7168889c25b82d43d74bc794b19eff575b2f25356e8c5a0f5c218129d`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m28s, 9 warnings (unchanged from
  rounds 8–41).
- `cargo test --release`: 142/142 passed.
- `hello`, t1523, t1534, t1711: `exact channels` (byte-exact) in both
  manifest runs below, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r42/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 data rows, all
  `pass\ttrue`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  since round 35): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r42/` (header
  `instrument\tfalse`).

## Base note

Remote `main` is at `dfe1202` (DEL-1, verified in round 41), two
commits ahead of the local base `45f6b8ca`. The local tree was NOT
rebased or merged onto it; the accumulated patch stays on `45f6b8ca`
exactly as in rounds 8–41, and the rebase is a matter for the next
push, not for this round.

## Next candidates

METHOD implementation-header parse (same shape as this round);
class-body loop (needs its own separability study); `dbf_scan_expand`
still deferred.
