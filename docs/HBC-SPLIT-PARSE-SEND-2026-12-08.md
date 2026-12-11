# HarbourRust round 23 — tenth split of src/hbc.rs: parse_send_assign_stmt to src/parse_send.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–22 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md,
docs/HBC-SPLIT-NUM-FOLD-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-RET-2026-12-08.md,
docs/HBC-SPLIT-BLOCK-BODY-KIND-2026-12-08.md,
docs/HBC-SPLIT-VISIT-2026-12-08.md,
docs/HBC-SPLIT-TOK-SHAPE-2026-12-08.md,
docs/HBC-SPLIT-TOKENIZER-2026-12-08.md,
docs/HBC-SPLIT-TOK-2026-12-08.md,
docs/HBC-SPLIT-SCAN-LINE-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 51,308 lines before this round and still the largest
maintainability risk in the repo. Round 22 left the parser as the next
fresh cluster (the scan cluster is down to `dbf_scan_expand` +
`SCAN_SEQ` / `LAST_LOCATE` / `SCAN_ST`, deliberately not moved here:
its `LAST_LOCATE` bookkeeping spans `parse_stmts`).

- `src/parse_send.rs` (new, 55 lines): `parse_send_assign_stmt` moved
  verbatim, comments included, as `pub(crate)`. It parses the
  member-chain / compound send-assignment statements
  (`::peer:n := e`, `Self:peer:n := e`, `r:n op= e` with op in `+ - *`).
  Free variables are only `Tok` / `Expr` / `Stmt` (defined in `hbc.rs`)
  plus `parse_expr_tokens` and `check_ident`, which stay in `hbc.rs`
  and are called via `super::` (same pattern as `macro_m1.rs`). No
  `Ty`, no compiler-global state, no thread-locals. Callers use the
  qualified path `parse_send::...` (repo convention).
- `src/hbc.rs`: 51,308 -> 51,266 lines. One `mod parse_send;` line
  added; the function (42 lines incl. its comment) removed; the 3 call
  sites inside `parse_stmts` qualified as
  `parse_send::parse_send_assign_stmt(...)`.

Candidates considered and rejected for this round: `parse_param_names`
(17 lines, only `check_ident`) is smaller but only serves declaration
parsing in `parse()`; `parse_ret_expr` (7 lines) is trivial and drags
in nothing on its own; `self_slot_store` (~30 lines, pure `Tok`) is a
good later candidate. `parse_expr_tokens` itself was NOT moved: it
builds the expression parser `P` (~1,100 lines of `impl P` in
`hbc.rs`), a much bigger step for a later round.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 49-program sample: the first 30
non-AFill `pos2` manifest rows, 4 send-assign-weighted manifest rows
(`t290_neg_class_gate`, `t291_neg_class_multi`, `t292_neg_class_scope`,
`t292b_class_scope_hbclass`), 11 class programs using `::name :=`
heavily (`p03_readwrite`, `p07_self_chain`,
`p100_object_data_retained_discard_stmt_send`,
`p101_object_data_chain_cycle`, `p102_object_data_empty_copy`,
`p103_object_data_alias_reassign`,
`p104_object_data_subclass_in_slot`, `p105_object_data_deep_release`,
`p106_object_data_break_during_store`,
`p107_object_data_nil_over_aliased`,
`p108_object_data_two_classes_one_slot`,
`p109_object_data_scalar_in_object_slot`), plus t1523, t1534 and t1711.
Result: 45/45 `.s` identical; the same 4 programs fail to compile in
both trees (all deliberate compile-time rejections — multiple
inheritance `t291`, `p07` statement not in the subset, `p108`/`p109`
object-DATA class limits), with stderr byte-identical for all 49. The
pre-move binary sha256 was `8af8d431…254c` (identical to round 22's
post-move binary, confirming the tree was untouched since); the
post-move binary is `b53e334a…36246`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m30s, 9 warnings (unchanged from
  rounds 8–22).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact; `t1711`: 41 bytes, byte-exact, stderr
  empty, rc 0; t1523 (73 bytes) / t1534 (26 bytes) byte-exact against
  their Linux expectations, all in normal and `--instrument` modes.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full manifest, `--instrument` mode: **1993/1993**
  (`gen/linux-full-instrument-r23`).
- Full manifest, normal mode: **1992/1993**
  (`gen/linux-full-normal-r23`), sole failure t230 (`t230_registry_guard`),
  pre-existing and expected — see the round-14 note: t230 is an
  instrument-only guard (overflows the >16384 live-allocations
  register); in normal mode there is no register and the program prints
  17000 with rc 0. Not a regression, not fixed here.

## Method (unchanged from rounds 14–22)

1. Check free variables / import paths with `grep` over the whole
   `src/` tree, not just `hbc.rs` (here: `Tok` / `Expr` / `Stmt`,
   `parse_expr_tokens`, `check_ident` only; all 3 call sites are inside
   `parse_stmts`).
2. Snapshot `.s` for a sample weighted toward the moved code's users
   plus the usual identity anchors (hello, t1523/t1534, t1711) BEFORE
   touching anything; keep the pre-move `hbc.rs` as a backup.
3. Move verbatim (comments included), qualify call sites, build, and
   `diff -r` the snapshots. Any byte difference means revert, not patch.
4. Re-run cargo test, hello/t1711, and the full manifest in both modes.

## Next candidates

- `parse_param_names` (17 lines) or `self_slot_store` (~30 lines,
  pure `Tok`) are the next smallest parser helpers.
- The expression parser `P` (`impl P`, ~1,100 lines) is the big parser
  step; do not force it into one round — split it by precedence level
  if attempted.
- The scan cluster (`dbf_scan_expand` + `SCAN_SEQ` / `LAST_LOCATE` /
  `SCAN_ST`) remains the other major step, still deferred.
