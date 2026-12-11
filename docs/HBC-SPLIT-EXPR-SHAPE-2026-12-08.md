# HarbourRust round 28 — expression-shape helpers to src/expr_shape.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–27 method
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
docs/HBC-SPLIT-EXPR-LOW-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 50,958 lines before this round and still the largest
maintainability risk in the repo. Round 27 named `factor` as the next
candidate once its thread-local uses are separable, or a new cluster
elsewhere; `factor` is NOT separable cleanly in one round (it uses the
`AIDX_USED`/`AIDX_NAME` and `DYN_SEND_ID` thread-locals, `check_ident`,
`macro_m1::limit`, and `cell_increment`), so this round took the
smallest pure cluster found instead: the expression-shape / literal
helpers at old lines 1713–1743 (31 lines), moved verbatim to new
`src/expr_shape.rs` (39 lines incl. header): `cell_path`,
`cell_increment`, `standard_date_mask`, `set_date_mask_call` and
`strformat_parts`.

- `src/hbc.rs`: 50,958 -> 50,929 lines, plus one line
  (`mod expr_shape;` after `mod expr_low;`).
- Free variables are only `Expr` and the `INTERNAL_CELL_INC` const,
  which stays in hbc.rs (it is also compared at 5 other sites) and is
  used from the child module via `super::INTERNAL_CELL_INC`. No Ty, no
  thread-locals, no other free functions, no compiler-global state.
- The five moved functions are `pub(crate)` (callers are all in
  hbc.rs); bodies and comments are verbatim. 15 call sites qualified
  `expr_shape::`: `cell_path` 3, `cell_increment` 3 (all three inside
  `factor`/`factor_primary`, which stay in hbc.rs), `standard_date_mask`
  2, `set_date_mask_call` 4, `strformat_parts` 3 (including two
  `.and_then(...)` function-pointer uses).

## Deliberately NOT moved

`factor` stays in hbc.rs for the thread-local reasons above.
`factor_primary` stays too (~513 lines) and is explicitly out of
scope for one round. The `is_builtin` / `is_output_call` /
`is_bitop` / `is_bitindex` cluster next door (old lines 1744–1791)
was considered and left: `is_builtin` reads the `USER_FUNC_NAMES`
thread-local, so it is not pure the way this cluster is.
`check_ident` / `check_global_ident` (pure except for the
`ASM_RESERVED` const) are a candidate for a later round.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 43-program sample
(`/tmp/gate28.sh`, before in `/tmp/gate28-before`, after in
`/tmp/gate28-after`): the first 30 non-AFill `pos2` manifest rows,
10 cluster-relevant programs (`t897_inc_elem_neg`,
`t1662_date_today`, `t1093_date_today`,
`tests/fixed-cell-increment/inc.prg`, `limit-dyn.prg`,
`limit-index.prg`, `tests/date-iso-mask/iso.prg`, `runtime.prg`,
`limit-nearby.prg`, `tests/date-local-inline/memory.prg`) and
t1523, t1534 and t1711. Result: 43/43 identical — 40 `.s` files
byte-identical (the 3 `limit-*` programs are deliberate rejections,
rc 1 with no `.s` in either tree), stderr identical, rc identical.
The only `diff -r` hits were the hbc stdout echo lines, which embed
the output directory path (`gate28-before` vs `gate28-after`) and
are not compiler output. The pre-move binary sha256 was
`7c4adc1bc6209076bf44db135fa4846b2493ed6e6f5c542ebe18ab99d70afc44`
(round 27's binary, re-verified: the gate28-before run reproduced
round 27's after-outputs byte-for-byte); the post-move binary is
`1eebe797be0121998387a4fc45249d7fcba19946c094fc376eb7008397219a68`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m27s, 9 warnings (unchanged from
  rounds 8–27).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r28/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode: **1992/1993**; the sole
  failure is `tests/t230_registry_guard.prg`, the known
  instrument-only guard (expected: in normal mode there is no
  allocation registry, so the program prints instead of hitting the
  guard). Not a regression; not "fixed".
