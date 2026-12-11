# HarbourRust round 33 — Tok::Ident arm of factor_primary to src/factor_primary.rs (2026-12-08)

Local only, not committed, not pushed. Follows the standing instruction to
keep improving HarbourRust round by round, and the rounds 14–32 method
(docs/HBC-SPLIT-FLOAT-LIT-2026-12-08.md through
docs/HBC-SPLIT-FACTOR-PRIMARY-MACRO-2026-12-08.md).

## 1. What moved and why it was separable

The `Tok::Ident` arm of `factor_primary` (lines 1055–1275 of the old
hbc.rs, exactly 221 lines) moved to `src/factor_primary.rs` as a sixth
inherent `impl P` block, method `factor_primary_ident(&mut self, id:
String) -> Result<Expr, String>`. The arm in hbc.rs is now one line:
`Some(Tok::Ident(id)) => self.factor_primary_ident(id),`.

- Contents: the `M->name` / `MEMVAR->name` explicit read
  (CURDIR_LINUX_NATIVE gate), `alias->(expr)` and `alias->field` /
  `FIELD->field` reads, call arguments (empty slots -> NIL, `@x`
  by-ref incl. `@a[i]`, `@o:m`, `@::m`, `@f()` funcrefs, inline `:=`
  args, comparison args, `hb_hash()` empty-hash and the `hb_is*`
  ValType predicates), `f(args)[i]` call-result indexing via the
  `__hbc_aidx` helper (AIDX_USED/AIDX_NAME), `a[i]` / `a[i,j]` /
  `a[i,j,k]` / `a[i,j,k,l]` and the chained `a[i][j]...` forms, and
  the plain `Expr::Var` fallthrough. It is the biggest single arm of
  factor_primary.
- Separability audit (before touching anything): every free variable
  resolves through the existing re-exports or the parent module, with
  one `use super::{...}` line and no thread-local move, no parameter
  threading, no signature change beyond the `id: String` parameter:
  `check_ident` / `check_global_ident` (re-exported from
  ident_check, round 29), `AIDX_USED` / `AIDX_NAME` (re-exported from
  factor, round 31), `INTERNAL_MEMVAR_READ` / `INTERNAL_VALTYPE`
  (re-exported from builtin_names, round 30), `MACRO_CONTEXT` /
  `CURDIR_LINUX_NATIVE` (thread-locals defined in hbc.rs, visible to
  the child module, as in round 32), plus `P` methods/fields
  (`peek`/`bump`/`expr`/`or_expr`/`assign_expr`/`factor_primary`,
  `pos`/`toks`/`n`) and `Expr`/`CmpOp`/`Tok`.
- The `return`s inside the arm are preserved verbatim and are
  semantics-preserving: factor_primary's body is exactly the `match`
  as a tail expression (it closes at the old line 1414, then the fn
  closes; nothing follows the match), so `return X` in an arm is the
  arm value, which is what the extracted method returns.
- `src/hbc.rs`: 50,724 -> 50,504 lines (-220 net: -221 arm lines, +1
  call line). `src/factor_primary.rs`: 76 -> 312 lines (219-line body
  + method wrapper + expanded header comment).
- Non-verbatim changes, forced by the module split (E0624, as in
  rounds 26/27/31/32): the helper is `pub(crate)`, because an inherent
  method's visibility is fixed by the module holding its `impl` block
  and factor_primary in hbc.rs still calls it; and `use super::{...}`
  so the paths resolve from this child module. Body and comments are
  otherwise verbatim apart from a mechanical 8-space dedent (the arm
  body sat one match level deeper in hbc.rs) — asserted at extraction
  time: all 219 body lines were blank or 16-space indented.
- One slip, fixed in-round: the first append put the new method
  outside the `impl P` block (E0599 + "`self` parameter is only
  allowed in associated functions"), because the file was appended
  after the impl's closing `}`. The fix moved the impl close to the
  end of the file; the next build passed. Lesson: when appending a
  method to an existing `impl` block in a child module, insert before
  the block's closing brace, never after it.

## Deliberately NOT moved

The rest of factor_primary (~250 lines: literals, codeblocks,
array/hash literals, LogT/LogF/LogNot, parens) stays in hbc.rs. The
`Tok::Str` arm shares the `AMP_STRINGS` thread-local and is the next
candidate, but needs its own round, not a forced move here.
`dbf_scan_expand` + its thread-locals (`SCAN_SEQ`, `LAST_LOCATE`,
`SCAN_ST`) remains the other deferred major cluster.

## Assembler-identity gate: PASS

Before/after `.s` (Linux target, `--instrument`, `-I tests`) compared
byte-for-byte with `diff -r` for a 97-program sample (`/tmp/gate33.sh`,
before in `/tmp/gate33-before-out`, after in
`/tmp/gate33-after-out`): the first 30 `pos2` manifest rows, 64
call/index-weighted cluster rows (MEMVAR reads, alias paths, by-ref
args incl. `@a[i]`/`@o:m`/`@::m`, empty/omitted/inline-`:=`/
comparison args, no-arg rejections, 1–4 level indexing in comma and
chained forms, call-result `f()[i]` indexing, `hb_hash` / ValType
predicates), and t1523, t1534, t1535, t1711. Result: 97/97 identical
— 78 distinct `.s` files byte-identical plus rc identical (80 rc 0,
17 rc 1, the deliberate rejections) and stderr identical. The only
excluded files were the hbc stdout echo lines, which embed the output
directory path (`gate33-before-out` vs `gate33-after-out`) and are not
compiler output.

Gate-script flaw, found and closed in-round: two cluster programs
share a basename with a later program (`fractions.prg` in
darray-cell-index vs darray-dyn-index, `order.prg` in
mixed-index-groups vs darray-dyn-index), so the main gate compared
only 78 distinct `.s` files and the two earlier programs were
shadowed. Both were re-compared separately with distinct output
names (`/tmp/gate33-shadow-before/` vs `/tmp/gate33-shadow-after/`):
all four programs (the 2 shadowed + their 2 namesakes) rc 0, `.s`
and stderr byte-identical. The "before" binary for that check was
rebuilt in a scratch copy (`/tmp/hr-before33`) by mechanically
reversing the extraction (arm re-inserted from the saved body,
method stripped from factor_primary.rs); the working tree was never
touched. Reconstruction sanity: the rebuilt before binary produces
byte-identical `hello.s` to the round-32 binary's gate output. (Its
sha256 differs from round 32's binary — build-path embedding, not
code: the copy lives under /tmp.) Future gates: use distinct output
names per program path, not bare basenames.

The pre-move binary sha256 was
`a6553f275092b18fd135bb3cf457afbf2f6e23a626edc1b9884914ccdd5c9d5c`
(round 32's binary); the post-move binary is
`6d3f00efdae9bcb3c4265ae2aab19a0db4d954c1ebeb15fefdb04f54823b9b24`.

## General verification (new binary, rustc 1.100.1)

- `cargo build --release`: OK in 2m22s, 9 warnings (unchanged from
  rounds 8–32).
- `cargo test --release`: 142/142 passed.
- `hello`: 50 bytes, byte-exact vs its Linux expectation; `t1711`:
  41 bytes, byte-exact; t1523 (73 bytes) / t1534 (26 bytes)
  byte-exact, all in normal and `--instrument` modes (manifest rows
  "exact channels"), stderr empty, rc 0.
- `tools/audit_labels.py`: 0 brute-force, 0 syntactic collisions
  (533 templates, 1543 occurrences).
- Full Linux-only manifest, `--instrument` mode (runner default):
  **1993/1993**, 0 failures; records in
  `gen/linux-full-instrument-r33/` (`results.tsv`, header
  `instrument\ttrue`); row-by-row audit: 1993 rows with pass `true`,
  none `false`.
- Full Linux-only manifest, normal mode: **1992/1993**; the sole
  failure is `tests/t230_registry_guard.prg`, the known
  instrument-only guard (expected: in normal mode there is no
  allocation registry, so the program prints instead of hitting the
  guard). Not a regression; not "fixed".

## Next candidates

The `Tok::Str` arm of factor_primary (AMP_STRINGS thread-local) as
its own round, with a string/macro-text-weighted gate sample. Then
the remaining literal arms (codeblock, array/hash literals) if they
prove separable, or a note if they do not.
