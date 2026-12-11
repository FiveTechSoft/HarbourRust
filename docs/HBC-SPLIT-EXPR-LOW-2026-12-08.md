# HarbourRust round 27 — lower precedence levels of the expression parser P to src/expr_low.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–26 method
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
docs/HBC-SPLIT-EXPR-LEVELS-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,022 lines before this round and still the largest
maintainability risk in the repo. Round 26 left `expr`/`term`/`power`/
`factor`/`factor_primary` in hbc.rs and named `power` (18 lines) or
`term` (23 lines) as the next candidates, with the caveat that the
`expr`/`term`/`power` chain moves as one cluster if the single levels
are not separable without callbacks. That is the case: `expr` calls
`term`, `term` calls `power`, `power` calls `factor`, and each level is
only reachable through the one above it, so this round moved the whole
chain, verbatim except for visibility (see below), lines 936–1000 of
the old `hbc.rs` (65 lines) to new `src/expr_low.rs` (96 lines incl.
header): `expr` (the `+`/`-` level), `term` (the `*`/`/`/`%` level)
and `power` (the `^`/`**` level), as a third inherent `impl P` block
in that child module.

- `src/hbc.rs`: 51,022 -> 50,958 lines, plus one line
  (`mod expr_low;` after `mod expr_levels;`).
- Free variables are only P's own fields (`toks`/`pos`/`n`) plus
  `Tok`/`Expr`, `self.factor()` (still in hbc.rs) and
  `num_fold::fold_num_bin`. No thread-locals, no other free functions,
  no `Ty`, no compiler-global state.
- Verbatim check: the moved bodies match the pre-move working tree
  exactly (the `num_fold::` qualification is round 25's, preserved);
  a diff against HEAD shows only those three pre-existing
  qualifications, because HEAD predates round 25.

## The non-verbatim changes (E0624, as in round 26)

The three moved methods are `pub(crate)` in `src/expr_low.rs`,
because an inherent method's visibility is fixed by the module
holding its `impl` block and hbc.rs (`factor`, `factor_primary`) and
`expr_levels.rs` (`cmp_expr`) still call them; and `use
super::num_fold;` so the `num_fold::fold_num_bin` paths in the moved
bodies resolve from this child module. Bodies and comments are
verbatim. A child module sees the parent's private items, so `P`'s
fields, `Tok`/`Expr` and `factor()` needed no visibility change.

## Deliberately NOT moved

`factor` stays in hbc.rs: it uses the `AIDX_USED`/`AIDX_NAME` and
`DYN_SEND_ID` thread-locals, `check_ident`, `macro_m1::limit` and
`cell_increment`. `factor_primary` stays too (~513 lines: macros,
literals, calls, arrays, codeblocks) and is explicitly out of scope
for one round. The whole of `impl P` is still one logical parser
split across three files. The next round should take `factor` once
its thread-local uses are separable or passed as parameters, or a new
cluster elsewhere in hbc.rs; `factor_primary` remains the big risky
step, do not force it in one round.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 55-program sample
(`/tmp/gate27.sh`, before in `/tmp/gate27-before`, after in
`/tmp/gate27-after`): the first 30 non-AFill `pos2` manifest rows,
the 14 expression-weighted programs from round 26, 10 power-weighted
programs (`t804_pow_literals`, `t805_pow_float_neg`, `t806_pow_vars`,
`t807_pow_edges`, `t808_pow_dec`, `t809_pow_nan_inf`,
`t810_pow_starstar`, `t1164_pp_atoms_power`,
`t1262_pp_reduced_var_power_neg`, `t1679_mod_pow_dyn_assign`) and
2 power rejections (`t811_pow_str_neg`, `t812_pow_arr_neg`), plus
t1523, t1534 and t1711. Result: 55/55 `.s` identical (52 `.s` files;
the 3 `neg` programs produce no `.s` in either tree), stdout/stderr/
rc identical. The pre-move binary sha256 was
`08d3d1e71b7d2a4f5d1da828ac8ff020121e79bc3afb82b382d4c94925221671`
(round 26's binary, re-verified: the gate27-before run reproduced
round 26's after-outputs byte-for-byte); the post-move binary is
`7c4adc1bc6209076bf44db135fa4846b2493ed6e6f5c542ebe18ab99d70afc44`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 2m53s, 9 warnings (unchanged from
  rounds 8–26).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r27/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode: **1992/1993**; the sole
  failure is `tests/t230_registry_guard.prg`, the known
  instrument-only guard (expected: in normal mode there is no
  allocation registry, so the program prints instead of hitting the
  guard). Not a regression; not "fixed".

## Incident note

The `cargo test` run was interrupted once by a service restart
mid-run (no result delivered); the patch and the new binary were
untouched, and the re-run completed cleanly at 142/142. Nothing was
retried blindly: state (`git status`, binary sha256) was re-checked
before re-running.
