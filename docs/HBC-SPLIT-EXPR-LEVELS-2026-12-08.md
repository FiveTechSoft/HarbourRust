# HarbourRust round 26 — first split of the expression parser P: the top precedence levels to src/expr_levels.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–25 method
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
docs/HBC-SPLIT-PARSE-PARAMS-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,224 lines before this round and still the largest
maintainability risk in the repo. The task asked for the expression
parser P (`impl P`, ~1,100 lines) to be split by precedence level, one
level per round, without forcing the whole parser in one round.

The separable level turned out to be the TOP of the precedence chain,
not a single level in isolation, because the levels call each other in
a tight chain:

- `assign_expr` -> `or_expr` -> `and_expr` -> `cmp_expr` -> `expr`
  (the `+`/`-` level, which stays in hbc.rs)
- `try_index_compound` (called by `assign_expr`) also calls
  `or_expr`/`assign_expr`, and `done` closes the entry point.

Moving any one of these alone would have meant passing the rest as
callbacks; moving the whole top cluster keeps every call a plain
method call. So this round moved, verbatim except for visibility (see
below), lines 1613–1815 of the old `hbc.rs` (~203 lines) to new
`src/expr_levels.rs` (226 lines incl. header): `peek_cmp`, `cmp_expr`,
`and_expr`, `or_expr`, `assign_expr`, `try_index_compound` and `done`,
as a second inherent `impl P` block in that child module.

- `src/hbc.rs`: 51,224 -> 51,021 lines, plus one line
  (`mod expr_levels;` after `mod parse_params;`).
- Free variables are only P's own fields (`toks`/`pos`/`n`) plus
  `Tok`/`Expr`/`CmpOp` and `self.expr()` (the `+`/`-` level, still in
  hbc.rs). No thread-locals, no other free functions, no `Ty`, no
  compiler-global state.

## The one non-verbatim change (E0624)

The first build failed with 9 × E0624 ("method `assign_expr` /
`or_expr` / `cmp_expr` / `done` is private"): an inherent method's
visibility is fixed by the module holding its `impl` block, and
`factor_primary` (in hbc.rs) still calls `cmp_expr`/`assign_expr`
while `parse_expr_tokens` (in hbc.rs) still calls `assign_expr`/
`done`. The fix was to mark the seven moved methods `pub(crate)` in
`src/expr_levels.rs`; bodies and comments are verbatim. This is a
property of splitting an `impl` across modules, not a behaviour
change, and the assembler gate below confirms it. A child module sees
the parent's private items, so `P`'s fields and `Tok`/`Expr`/`CmpOp`
needed no visibility change.

## Deliberately NOT moved

`expr`/`term`/`power`/`factor`/`factor_primary` (the lower levels)
stay in hbc.rs: they are mutually recursive with this cluster
(`factor` calls `expr`, `factor_primary` calls `factor`/`expr`/
`assign_expr`/`cmp_expr`), and `factor_primary` alone is ~513 lines
(macros, literals, calls, arrays, codeblocks). The whole of `impl P`
is still one logical parser split across two files; the next round
should take the next separable piece (e.g. `power`, 18 lines, or
`term`, 23 lines — both only call the level below plus
`num_fold::fold_num_bin` — as free-standing levels only if their
callers can be re-pointed without a callback; otherwise the
`expr`/`term`/`power` chain moves as one cluster the same way this
round's did).

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 43-program sample: the first 30
non-AFill `pos2` manifest rows, 10 expression-weighted programs
(`t20_assign`, `t67_strparam_cmp`, `t267_nilslot_cmp`,
`t268_nilslot_cmp2`, `t599_log_literals`, `t600_cmp_produces_log`,
`t601_shortcircuit`, `t602_log_fn`, `t1370_parexpr_inline_assign`,
`t1371_parexpr_if_seqcond`, `t1372_parexpr_iif_strseq`), plus t1523,
t1534 and t1711. Result: 43/43 `.s` identical, stdout/stderr/rc
identical. The pre-move binary sha256 was
`73dd2aeb4ba029eb99c49333c9e255c0081ae9c967666385a54de2b5c2e9cd11`;
the post-move binary is
`08d3d1e71b7d2a4f5d1da828ac8ff020121e79bc3afb82b382d4c94925221671`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m36s, 9 warnings (unchanged from
  rounds 8–25).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r26/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode: **1992/1993**; the sole
  failure is `tests/t230_registry_guard.prg`, the known
  instrument-only guard (expected: in normal mode there is no
  allocation registry, so the program prints instead of hitting the
  guard). Not a regression; not "fixed".
