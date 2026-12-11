# HarbourRust round 44 — class-body loop to src/class_body.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–43 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-METHOD-HEADER-2026-12-08.md).

## 1. What moved and why it was separable

The whole class-body loop of `fn parse` in `src/hbc.rs` (the `CREATE
CLASS` / `CLASS` branch: DATA / VAR / METHOD / INLINE / ACCESS / ASSIGN
member lines, scope marks `HIDDEN:` / `PROTECTED:` / `EXPORT:`, READONLY
handling, and the SCOPES post-processing block that registers member
scope codes and rejects scoped parent-member redeclarations) moved to
new `src/class_body.rs` as a free function:

- `parse_class_body(lines: &[(usize, Vec<Tok>)], i: &mut usize, mut decl: ClassDecl, classes: &[ClassDecl], methods: &mut Vec<MethodDef>) -> Result<ClassDecl, String>`

- Separability audit (before touching anything): the loop's only shared
  state with the rest of `parse()` is `i` (line cursor, advanced past
  ENDCLASS), `lines` (read-only), `decl` (the ClassDecl being built,
  taken by value and returned), `classes` (read-only parent walk in the
  SCOPES post-processing block) and `methods` (inline / ACCESS / ASSIGN
  MethodDefs are pushed) — all passed as parameters, so no struct and
  no signature change were needed. `marks` and `ro_names` are
  loop-local. The loop never reads `classes` itself and never uses `n`
  (the CREATE CLASS line number); all its diagnostics use the member
  line `ln`. The SCOPES thread-local stays in hbc.rs (codegen reads it
  too, ~line 5987) and is accessed via `super::SCOPES`, same pattern as
  AMP_STRINGS in factor_primary.rs (round 34). Free functions resolve
  via `super::`: `parse_expr_tokens` and `check_ident` (as in
  parse_send.rs) and `parse_params::parse_param_names`. The loop's
  `return Err(...)` arms now return from this function; the caller
  propagates with `?`, so error behaviour is identical. The call site
  in `parse()` is two lines (`let decl =
  class_body::parse_class_body(&lines, &mut i, decl, &classes, &mut
  methods)?; classes.push(decl);`).
- `src/hbc.rs`: 50,253 -> 50,013 lines (-240). `src/class_body.rs`:
  274 lines (1 function + header-comment lines). No other file changed
  in this round except the one-line `mod class_body;` declaration.

## 2. Two mechanical fixes during the move (both documented, no behaviour change)

- `i` arrives as `&mut usize`, so the moved body uses `*i` in its 14
  `i += 1` sites, in `&lines[*i]` and in `*i >= lines.len()` (26
  compiler errors before this fix, all E0277/E0308/E0368 on the
  reference type — no logic touched).
- The move left `let mut decl` in `parse()` without a later mutation
  (decl is now moved by value), which added a 10th `unused_mut`
  warning; removing the `mut` restores the standing 9 warnings.

## Deliberately NOT moved

The CREATE CLASS header parse (class_header.rs, round 42), the METHOD
implementation-header parse (method_header.rs, round 43), and
`dbf_scan_expand` + its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`,
`SCAN_ST`) — still the deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r -x '*.stdout'` (hbc stdout embeds the
output directory path, so it is excluded — round-34 lesson; a second
diff excluding `.s` and `.stdout` covered rc and stderr) for an
811-program sample (`/tmp/gate44.sh`, before in
`/tmp/gate44-before-out`, after in `/tmp/gate44-after-out`,
index-prefixed outputs so same-basename programs never shadow each
other — round-33 lesson): the first 30 `pos2` manifest rows, all
manifest rows whose program path mentions class/member/method/oop/
self/send/peer, every manifest program whose source declares a class
or a method implementation (602 with `CREATE CLASS`, 160 with a bare
`CLASS` header, plus METHOD impl headers in `CLASS`-suffix and
`Class:Name(` spellings), and t1523, t1534, t1711. Result: 811/811
identical — `.s` byte-identical plus rc identical and stderr
identical.

The before-tree was reconstructed mechanically in `/tmp/hr-before`
from the moved code (re-indented, `*i` reversed, `mod class_body;`
removed); its binary sha256 is
`ad52dd4d6592ce7e43ab74b50b0e7699e84ca13e67f93570979965f1594c6ab0` —
identical to round 43's post-move binary, confirming the
reconstruction is exact. The post-move binary is
`6537cd10ad887b17b55f111319e0244f281aebf14b81274fcd8770d2dfb45f92`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in ~1m28s, 9 warnings (unchanged from
  rounds 8–43).
- `cargo test --release`: 142/142 passed.
- `hello`, t1523, t1534, t1711: `exact channels` (byte-exact) in both
  manifest runs below, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r44/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 data rows, all
  `pass\ttrue`.
- Full Linux-only manifest, normal mode (`--normal` flag — without it
  the runner silently stays in instrument mode, caught and re-run
  since round 35): **1992/1993**; the sole failure is
  `tests/t230_registry_guard.prg`, the known instrument-only guard
  (expected: in normal mode there is no allocation registry, so the
  program prints instead of hitting the guard). Not a regression; not
  "fixed". Records in `gen/linux-full-normal-r44/` (header
  `instrument\tfalse`).

## Base note

Remote `main` is at `dfe1202` (DEL-1, verified in round 41), two
commits ahead of the local base `45f6b8ca`. The local tree was NOT
rebased or merged onto it; the accumulated patch stays on `45f6b8ca`
exactly as in rounds 8–43, and the rebase is a matter for the next
push, not for this round.

## Accumulated patch (local, uncommitted, on 45f6b8ca)

10 modified files + 34 new notes + 20 new modules (this round: +1
note, +1 module). No commit, no push, README and
docs/BASELINE-2026-11-13.md untouched.

## Next candidates

`dbf_scan_expand` + its thread-locals (the remaining deferred major
cluster); the METHOD/FUNCTION body branch of `parse()` (parse_stmts +
closing-return handling, shared between METHOD and FUNCTION bodies)
as a separability study.
