# HarbourRust round 25 — twelfth split of src/hbc.rs: parse_param_names to src/parse_params.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–24 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-RET-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-BODY-KIND-2026-12-08.md,
docs/HBC-SPLIT-VISIT-2026-12-08.md,
docs/HBC-SPLIT-TOK-SHAPE-2026-12-08.md,
docs/HBC-SPLIT-TOKENIZER-2026-12-08.md,
docs/HBC-SPLIT-TOK-2026-12-08.md,
docs/HBC-SPLIT-SCAN-LINE-2026-12-08.md,
docs/HBC-SPLIT-PARSE-SEND-2026-12-08.md,
docs/HBC-SPLIT-SELF-SLOT-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,241 lines before this round and still the largest
maintainability risk in the repo. Round 24 named `parse_param_names`
(17 lines, only `check_ident`) as the next smallest parser helper, and
it proved cleanly separable — nothing had to be forced.

- `src/parse_params.rs` (new, 35 lines): `parse_param_names` moved
  verbatim, comments included, as `pub(crate)`. It parses a
  comma-separated parameter-name list out of a method declaration's
  token slice (same rules as `function name(a, b)`), rejecting
  duplicates and non-`Ident`/non-`,` tokens. Free variables are only
  `Tok` and `check_ident` (defined in hbc.rs, called via `super::` —
  same pattern as `parse_send.rs`, which also calls `check_ident` via
  `super::`); no `Ty`, no `Expr`, no compiler-global state, no
  thread-locals. Callers use the qualified path
  `parse_params::...` (repo convention).
- `src/hbc.rs`: 51,241 -> 51,224 lines. One `mod parse_params;` line
  added; the function (17 lines incl. its comment) removed; the 9 call
  sites qualified as `parse_params::parse_param_names(...)`. All 9 are
  class parsing: INLINE `METHOD name(params)` and bare/multi `DATA`
  lists inside `CREATE CLASS`, `METHOD name(params)` / `SETGET` /
  `CONSTRUCTOR` member lines, and the three `METHOD Name(params) CLASS
  ClassName` implementation-header spellings (plain, `METHOD FUNCTION`,
  `Class:Name(params)`).

## Deliberately NOT moved

- `check_ident` itself stays in hbc.rs: it is called from ~30 places
  there, so moving it would drag the whole identifier-checking surface
  along. Passing it as a `fn` parameter (the round-17 precedent for
  `is_output_call`) was considered and rejected — `super::check_ident`
  already works for sibling modules, as `parse_send.rs` proves.
- The class-declaration parser that calls this (it builds
  `ClassDecl`/`MethodDef` and spans `parse_stmts`) stays in hbc.rs;
  a bigger step for a later round.

## Reachability of the moved code (verified, not assumed)

Every class program in the gate exercises it through a different call
site: `p01_defaults`/`p02_nil_default` (bare `DATA` + `METHOD New()
CONSTRUCTOR` + `METHOD New() CLASS T`), `p03_readwrite` and the
`p100`–`p109` object-data programs (METHOD params + DATA lists),
`t290`/`t292`/`t292b` (class gate/scope manifest rows), and the
`t57`–`t60` params rows as anchors. `t291` (multiple inheritance) and
`p07`/`p108`/`p109` fail to compile identically in both trees — all
deliberate compile-time rejections, with stderr byte-identical.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 55-program sample: the first 30
non-AFill `pos2` manifest rows, the params rows t57–t60, the class
gate/scope rows t290/t291/t292/t292b, 13 class programs
(`p01 p02 p03 p07 p100–p109`), plus t1523, t1534 and t1711. Result:
51/51 `.s` identical; the same 4 programs fail to compile in both
trees (all deliberate compile-time rejections — multiple inheritance,
unrelated-class DATA assignment, non-object DATA store, identifier-led
line not in the subset), with stderr byte-identical for all 55 and rc
identical. Compiler stdout is identical modulo the snapshot directory
name embedded in hbc's own `-> out.s` line. The pre-move binary sha256
was `fd7163a4…a9be61fa` (identical to round 24's post-move binary,
confirming the tree was untouched since); the post-move binary is
`73dd2aeb…c2e9cd11`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m30s, 9 warnings (unchanged from
  rounds 8–24).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, stderr
  empty, rc 0; t1523 (73 bytes) / t1534 (26 bytes) byte-exact against
  their Linux expectations, all in normal and `--instrument` modes.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r25`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r25`), sole failure t230 (`t230_registry_guard`),
  pre-existing and expected — see the round-14 note: t230 is an
  instrument-only guard (overflows the >16384 live-allocations
  register); in normal mode there is no register and the program prints
  17000 with rc 0. Not a regression, not fixed here.

## Method (unchanged from rounds 14–24)

1. Check free variables / import paths with `grep` over the whole
   `src/` tree, not just `hbc.rs` (here: `Tok` + `check_ident` only;
   all 9 call sites are class parsing in hbc.rs).
2. Snapshot `.s` for a sample weighted toward the moved code's users
   plus the usual identity anchors (hello, t1523/t1534, t1711) BEFORE
   touching anything; keep the pre-move `hbc.rs` as a backup
   (`/tmp/hbc-before-r25.rs`).
3. Move verbatim (comments included), qualify call sites, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- The expression parser `P` (`impl P`, ~1,100 lines) is the big parser
  step; do not force it into one round — split it by precedence level
  if attempted.
- The scan cluster (`dbf_scan_expand` + `SCAN_SEQ` / `LAST_LOCATE` /
  `SCAN_ST`) remains the other major step, still deferred.
- The class-declaration parser itself (builds `ClassDecl`/`MethodDef`,
  spans `parse_stmts`) is the next parser cluster after `P` is
  approachable; it is large and entangled with `parse_stmts`, so scope
  it before attempting.
