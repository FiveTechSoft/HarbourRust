# HarbourRust round 29 — identifier checks to src/ident_check.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–28 method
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
docs/HBC-SPLIT-SELF-SLOT-2026-12-08.md,
docs/HBC-SPLIT-PARSE-PARAMS-2026-12-08.md,
docs/HBC-SPLIT-EXPR-LEVELS-2026-12-08.md,
docs/HBC-SPLIT-EXPR-LOW-2026-12-08.md,
docs/HBC-SPLIT-EXPR-SHAPE-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 50,929 lines before this round and still the largest
maintainability risk in the repo. Round 28 named `check_ident` /
`check_global_ident` (pure except for the `ASM_RESERVED` const) as the
next candidate, and it IS separable cleanly in one round: `check_ident`
only checks identifier length, `check_global_ident` only adds the
`ASM_RESERVED` membership test, and `ASM_RESERVED` is used nowhere else
(its only other occurrence was its own definition). All three moved
verbatim, comments included, to new `src/ident_check.rs` (40 lines):
the const (kept private, only used inside the module) plus both
functions as `pub(crate)`.

- `src/hbc.rs`: 50,929 -> 50,901 lines (-28), plus two lines
  (`mod ident_check;` after `mod expr_shape;`, and a re-export).
- No call site was edited: hbc.rs re-exports both functions
  (`pub(crate) use ident_check::{check_global_ident, check_ident};`,
  same pattern as visit.rs / Tok in rounds 18 and 21), so the 58 call
  sites in hbc.rs and the `super::{check_ident}` uses in
  parse_send.rs and parse_params.rs resolve unchanged.

## Deliberately NOT moved

`factor` / `factor_primary` stay in hbc.rs (thread-locals
`AIDX_USED`/`AIDX_NAME`, `DYN_SEND_ID`, `check_ident`,
`macro_m1::limit`; `factor_primary` ~513 lines, out of scope for one
round). The `is_builtin` / `is_output_call` / `is_bitop` /
`is_bitindex` cluster next door stays too: `is_builtin` reads the
`USER_FUNC_NAMES` thread-local, so it is not pure the way this cluster
is. Next candidates: that `is_builtin` cluster once its thread-local
is separable, or `factor` once its thread-locals are, or a new pure
cluster elsewhere (e.g. `dbf_result`, which reads the `hb_rdd()`
thread-local — same blocker, not separable as-is).

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` / `cmp` for a 41-program sample
(`/tmp/gate29.sh`, before in `/tmp/gate29-before-out`, after in
`/tmp/gate29-after-out`): the first 30 non-AFill `pos2` manifest rows,
8 cluster-relevant programs (reserved-name rejection
`tests/foreach-string-ends/limit-user-str.prg` — `FUNCTION str(x)`,
rejected by `check_global_ident`; MEMVAR `t685_memvar_ref_neg`,
`tests/module-static/negative/memvar.prg`; class gates
`t290_neg_class_gate`, `t291_neg_class_multi`,
`t292_neg_class_scope`; `t677_filescope_skip`;
`t04_unicode_ident`) and t1523, t1534 and t1711. Result: 41/41
identical — 36 `.s` files byte-identical (the 5 deliberate rejections
— limit-user-str, t685, memvar, t291, t04 — have rc 1 with no `.s`
in either tree), stderr identical (41/41), rc identical (41/41).
The only `diff -r` hits were the hbc stdout echo lines, which embed
the output directory path (`gate29-before-out` vs
`gate29-after-out`) and are not compiler output. The pre-move binary
sha256 was `1eebe797be0121998387a4fc45249d7fcba19946c094fc376eb7008397219a68`
(round 28's binary, re-verified: the gate29-before run reproduced
round 28's after-outputs); the post-move binary is
`a8e21cec17982c5d8882100d9889721b5ccd3364053f26a8e6ec068920ccaff1`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m52s, 9 warnings (unchanged from
  rounds 8–28).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r29/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode: **1992/1993**; the sole
  failure is `tests/t230_registry_guard.prg`, the known
  instrument-only guard (expected: in normal mode there is no
  allocation registry, so the program prints instead of hitting the
  guard). Not a regression; not "fixed".
