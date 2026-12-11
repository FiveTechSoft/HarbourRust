# HarbourRust round 30 — builtin-name cluster to src/builtin_names.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–29 method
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
docs/HBC-SPLIT-EXPR-SHAPE-2026-12-08.md,
docs/HBC-SPLIT-IDENT-CHECK-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 50,901 lines before this round and still the largest
maintainability risk in the repo. Round 29 named the `is_builtin` /
`is_output_call` / `is_bitop` / `is_bitindex` cluster as the next
candidate "once its thread-local is separable" — and it IS separable,
in the way rounds 17, 27–29 assumed it was not: the thread-local moves
WITH the cluster instead of being passed as a parameter.

- The blocker, as stated in rounds 17/27–29: `is_builtin` reads the
  `USER_FUNC_NAMES` thread-local (the set of user-defined function
  names, lowercased; a program's own function shadows an RTL builtin
  of the same name). Passing that set as a parameter was never a real
  option: there are 762 `is_builtin` mentions in hbc.rs alone (plus
  `is_output_call` / `is_bitop` / `is_bitindex`), and a dozen sibling
  modules call `is_builtin` too (`box_gtstd`, `cell_len`,
  `llvm_scalar`, `method_results`, `method_valtype`, `module_static`,
  `optional_empty`, `shared_local`, `timestamp`). Threading a
  parameter through all of them would have been a rewrite, not a
  split.
- The separable form: move the thread-local itself into the new
  module, next to the only predicate that reads it for classification.
  `thread_local!` statics live in any module; the set is written from
  only two sites in hbc.rs (`init_retyped_val_functions`,
  `build_signatures`-area), read for membership from one site
  (line 9383) plus the unit tests, and read by `timestamp.rs`
  (`foreach_calls`). All of those keep working through the re-export
  below, with no call-site edits at all.
- Moved verbatim, comments included, to new `src/builtin_names.rs`
  (49 lines): the `USER_FUNC_NAMES` thread-local (now
  `pub(crate) static` inside `thread_local!`), the six `INTERNAL_*`
  consts (the `\0`-prefixed sentinel ids `is_builtin` matches on:
  `INTERNAL_VALTYPE`, `INTERNAL_STOD`, `INTERNAL_DECL_ARRAY`,
  `INTERNAL_STR_ARRAY`, `INTERNAL_MEMVAR_READ`,
  `INTERNAL_CELL_INC`), and the four functions `is_builtin`,
  `is_output_call`, `is_bitop`, `is_bitindex`, all as `pub(crate)`.
  The six consts move too because they are the sentinel ids the
  predicate matches on, and they are used outside the cluster as well
  (28 uses in hbc.rs, `INTERNAL_CELL_INC` in `expr_shape.rs`).
- `src/hbc.rs`: 50,901 -> 50,867 lines (-34 net: -36 moved, +2 for
  `mod builtin_names;` and the re-export line). No call site was
  edited: hbc.rs re-exports all four functions, the thread-local and
  the six consts (`pub(crate) use builtin_names::{is_bitindex,
  is_bitop, is_builtin, is_output_call, USER_FUNC_NAMES,
  INTERNAL_CELL_INC, INTERNAL_DECL_ARRAY, INTERNAL_MEMVAR_READ,
  INTERNAL_STOD, INTERNAL_STR_ARRAY, INTERNAL_VALTYPE};`, same
  pattern as visit.rs / Tok / ident_check in rounds 18, 21 and 29),
  so the ~780 call sites in hbc.rs, the `super::{..., is_builtin}`
  uses in `box_gtstd.rs`, the `super::*` uses in `cell_len.rs`,
  `llvm_scalar.rs`, `timestamp.rs` and others, the `crate::is_builtin`
  uses in `module_static.rs`, and the unit tests in
  `internal_valtype_dispatch_tests` resolve unchanged.
- One stale comment fixed: `src/block_ret.rs` said `is_output_call`
  "stays in hbc.rs" because of the thread-local; it now says it lives
  in `builtin_names.rs` (round 30). `block_body_kind` still takes
  `is_output` as a parameter — that design is unchanged, only the
  stated reason was outdated.

## Deliberately NOT moved

`check_iif_out_rawdyn`, which sits between the two moved blocks in
hbc.rs and calls `is_builtin(id, "iif")`, stays: it needs `Expr`,
`Local`, `Sig` and `type_expr`, i.e. the checker, not just names.
`factor` / `factor_primary` stay too (thread-locals `AIDX_USED` /
`AIDX_NAME`, `DYN_SEND_ID`, `check_ident`, `macro_m1::limit`;
`factor_primary` ~513 lines, out of scope for one round). The same
"move the thread-local with the cluster" trick may or may not apply
to them — each thread-local there is written from several distant
sites, so that needs its own study, not an assumption from this
round.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` / `cmp` for a 50-program sample
(`/tmp/gate30.sh`, before in `/tmp/gate30-before-out`, after in
`/tmp/gate30-after-out`): the first 30 non-AFill `pos2` manifest rows,
17 cluster-relevant programs (output verbs `t1035_outstd_values`,
`t1042_outerr_streams`; bitops `t1071_bitops_values`,
`t1072_bitops_nested_effects`, `dyn-bitops/kinds`,
`dyn-bitops/guards`, `fd1/builtins-probe/hb_bitand`,
`hb_bittest`; user-overridden builtins
`user-overrides/builtin_names`, `procname-oracle/recurse`
(DESCEND), `limit-user-chr`, `limit-user-valtype`,
`t414_valtype_usercall`, `t409_valtype_static`; `t782_iif_lazy`;
chr/asc aliases `fd1/builtins-probe/hb_bchar`, `hb_bcode`) and
t1523, t1534 and t1711. Result: 50/50 identical — 44 `.s` files
byte-identical (the 6 deliberate rejections have rc 1 with no `.s`
in either tree), stderr identical (50/50), rc identical (50/50).
The only `diff -r` hits were the hbc stdout echo lines, which embed
the output directory path (`gate30-before-out` vs
`gate30-after-out`) and are not compiler output. The pre-move binary
sha256 was `a8e21cec17982c5d8882100d9889721b5ccd3364053f26a8e6ec068920ccaff1`
(round 29's binary, re-verified: the gate30-before run reproduced
round 29's outputs); the post-move binary is
`044e9b2b1935a9186e940bc2e150d11d59c517f7de5a177d09509adbd075fa0b`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m31s, 9 warnings (unchanged from
  rounds 8–29).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r30/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode: **1992/1993**; the sole
  failure is `tests/t230_registry_guard.prg`, the known
  instrument-only guard (expected: in normal mode there is no
  allocation registry, so the program prints instead of hitting the
  guard). Not a regression; not "fixed".

## Next candidates

`factor` / `factor_primary` (~513 lines) remains the big risky step;
its thread-locals need the same separability study this round did for
`USER_FUNC_NAMES`, with no assumption that the answer is the same.
`dbf_scan_expand` + its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`,
`SCAN_ST`) is the other deferred major cluster. Either is a
multi-round-scale study, not a single forced move.
