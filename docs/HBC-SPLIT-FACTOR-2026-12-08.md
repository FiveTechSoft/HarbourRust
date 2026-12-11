# HarbourRust round 31 — factor to src/factor.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–30 method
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
docs/HBC-SPLIT-IDENT-CHECK-2026-12-08.md,
docs/HBC-SPLIT-BUILTIN-NAMES-2026-12-08.md).

## What moved and why

`src/hbc.rs` is 50,867 lines before this round and still the largest
maintainability risk in the repo. Round 30 left `factor` /
`factor_primary` as the next candidate "with no assumption" that the
round-30 trick would apply — and for `factor` it DOES apply.

- The blocker, as stated in rounds 17, 27–30: `factor` reads the
  `AIDX_USED` / `AIDX_NAME` and `DYN_SEND_ID` thread-locals, plus
  `check_ident` and `macro_m1::limit`. Passing the thread-locals as
  parameters was never a real option: `AIDX_USED` / `AIDX_NAME` are
  written from three distant sites (factor itself, factor_primary's
  `f()[i, j]` call-result indexing, and the main compile flow that
  resets them before parse and appends the `__hbc_aidx` helper after
  parse), so threading them through would have been a rewrite, not a
  split.
- The separable form, the round-30 way: the thread-locals move WITH
  the cluster. `AIDX_USED` / `AIDX_NAME` and `DYN_SEND_ID` are now
  defined in the new module as `pub(crate) static` inside
  `thread_local!`, and hbc.rs re-exports the two AIDX ones
  (`pub(crate) use factor::{AIDX_NAME, AIDX_USED};`, same pattern as
  visit.rs / Tok / ident_check / builtin_names in rounds 18, 21, 29
  and 30), so factor_primary and the main flow resolve unchanged with
  zero call-site edits. `DYN_SEND_ID` needs no re-export: factor is
  its only user (old definition site plus the single use). Its
  neighbour `DYN_SEND_LOWER` stays in hbc.rs: it is the dynamic-send
  lowering cache read by the typer/codegen, not by factor.
- Moved verbatim, comments included, to new `src/factor.rs` (151
  lines): `factor` (lines 942–1041 of the old hbc.rs, 100 lines) as a
  fourth inherent `impl P` block — the postfix level after
  `factor_primary`: `::Method(args)` sends to Self, `::slot[i]`
  indexed member reads, the `o:name` / `o:name(args)` /
  `o:M():N()` message-send chains (oracles cl1/cl2/cl10), dynamic
  sends `o:&m(args)` / `o:&("expr")(args)`, and the trailing `++` /
  `--` on variables and indexed cells.
- `src/hbc.rs`: 50,867 -> 50,766 lines (-101 net: -100 factor, -1
  `DYN_SEND_ID` line, -2 AIDX lines, +2 for `mod factor;` and the
  re-export line). No call site was edited: `term` in expr_low.rs and
  the four `self.factor()` sites in factor_primary keep calling it
  unchanged.
- Non-verbatim changes, both forced by the module split (E0624, as in
  rounds 26/27): `factor` is `pub(crate)` here, because an inherent
  method's visibility is fixed by the module holding its `impl` block
  and expr_low.rs plus factor_primary still call it; and `use
  super::{check_ident, expr_shape, macro_m1, Expr, P, Tok};` so the
  paths in the moved body resolve from this child module. Body and
  comments are verbatim — checked by diff against the factor text in
  the committed hbc.rs: 99/100 lines identical, the one difference
  being the pre-existing round-28 qualification
  `expr_shape::cell_increment` (already qualified in the working
  tree before this round).

## Deliberately NOT moved

`factor_primary` (~513 lines: macros, literals, calls, arrays,
codeblocks) stays in hbc.rs: it is the big risky step, not this one.
It still shares the AIDX thread-locals through the re-export, which
is exactly why the re-export exists. `dbf_scan_expand` + its
thread-locals (`SCAN_SEQ`, `LAST_LOCATE`, `SCAN_ST`) remains the
other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `cmp` for a 56-program sample (`/tmp/gate31.sh`,
before in `/tmp/gate31-before-out`, after in
`/tmp/gate31-after-out`): the first 30 non-AFill `pos2` manifest rows,
23 cluster-relevant programs (dynamic sends
`dyndisp/dyndisp_basic`, `dyndisp_expr`, `dyndisp_self`,
`dyndisp/rej/assign`, `dyndisp/rej/colon_self`; message chains
`chain-send-linux/chain_ctrl`, `chain_order`, `chain_self`,
`chain_rej_dynrecv`, `chain_rej_index`, `chain_rej_method`;
`::slot[i]` indexed member reads
`selfmember-compound-linux/member_compound`,
`member_string_concat`, `member_slash_assign_rejected`;
call-result indexing `darray-dyn-index/basic`, `fractions`,
`order`, `owned`, `errors`; compound-send operands
`classes/programs/p124_...`, `p125_...`; `++`/`--` lvalue
rejection `t900_inc_chain_neg`; `t1020_procline_dynamic_neg`) and
t1523, t1534 and t1711. Result: 56/56 identical — 49 `.s` files
byte-identical (the 7 deliberate rejections have rc 1 with no `.s`
in either tree), stderr identical (56/56), rc identical (56/56).
The only `diff -r` hits were the hbc stdout echo lines, which embed
the output directory path (`gate31-before-out` vs
`gate31-after-out`) and are not compiler output. The pre-move binary
sha256 was `044e9b2b1935a9186e940bc2e150d11d59c517f7de5a177d09509adbd075fa0b`
(round 30's binary, re-verified: the gate31-before run reproduced
round 30's outputs); the post-move binary is
`619cba79e879c2b169e379e749b9a28727c7d19d4ffe482c77fe46da70b27017`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 1m44s, 9 warnings (unchanged from
  rounds 8–30).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes, stderr empty,
  rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r31/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode: **1992/1993**; the sole
  failure is `tests/t230_registry_guard.prg`, the known
  instrument-only guard (expected: in normal mode there is no
  allocation registry, so the program prints instead of hitting the
  guard). Not a regression; not "fixed".

## Next candidates

`factor_primary` (~513 lines) remains the big risky step; it now
shares the AIDX thread-locals with factor.rs through the re-export,
so a future split of factor_primary would move the parser core but
leave the thread-locals where they are. `dbf_scan_expand` +
its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`, `SCAN_ST`) is the other
deferred major cluster. Either is a multi-round-scale study, not a
single forced move.
