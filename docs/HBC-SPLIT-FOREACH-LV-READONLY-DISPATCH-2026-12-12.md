# HBC split, round 275 (2026-12-12): foreach_lv_readonly_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 274: `foreach_lv_readonly` 83 lines
(body 81 under a one-line signature, one external call line
in hbc.rs — the for-each arm of `check_stmts` — one in
`check_stmt_foreach_multi_loop`, and three recursive call
lines in its own If/While/For arms), `prescan_dyn` 82,
`borrow_stmts_ok` 77, `real_main` 393, `check_stmts` 935,
`emit_asm_inner` 3,357. Candidates studied: (1)
`foreach_lv_readonly` whole body, recursion through the
wrapper from its If/While/For arms, five nested helper fns
(`mentions`, `at_observer`, `hex_slice_observer` with its
own nested `bound`, `decode_observer`, `format_observer`,
`in_call` — six counting `bound`), all local to the body;
(2) `prescan_dyn`, nearly as large, one call line in
`real_main_pass1`, left as next candidate; (3) `real_main`
still needs a non-self-referential span (`pos` borrows
`args`/`default_output`); (4) `check_stmts` still needs the
enum-observe design for its post-match observe; (5)
`emit_asm_inner` would need a separable contiguous
sub-span study. Chosen: the whole `foreach_lv_readonly`
body — the borrowed-element read-only predicate for a
for-each loop variable: print items must not pass it to a
call (`in_call`, with the Empty/ValType and `__enumbase`
observer exemptions), assignments must not mention it
(`mentions`, with the hb_at / hb_hextonum(SubStr) /
hb_base64decode / hb_strformat / hb_atokens observer
exemptions, the `__enumkey` store and the `arith_operand`
form), array writes and mutators must not mention it in
index or value, and nested If/While/For/ForEach/
ForEachMulti bodies recurse. Splitting the observer
exemptions from the statement match would scatter the
read-only rules across two files.

## Move

The 81 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/foreach_lv_readonly_dispatch.rs` (174 lines with
header): `pub(crate) fn foreach_lv_readonly_dispatch(...)`
with the original signature. Zero exempt lines: no blank
lines, no column-0 lines, no backslash-ending lines, no
odd-quote lines, no raw or multiline string literals.
Inverse check in move275.py 0 of 81 different before
writing. `hbc.rs` keeps the `foreach_lv_readonly` wrapper
(signature intact, one delegating line), so both external
call lines and the three recursive arms (via the `super::`
import of the wrapper) resolve exactly as before. No
return/break/continue. `mod foreach_lv_readonly_dispatch;`
after `mod emit_strings_dispatch;`. hbc.rs
11,813 -> 11,734 (-79 net); foreach_lv_readonly 83 -> 3.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same references. The only side effect is
reading the `CURDIR_LINUX_NATIVE` thread-local, on the
same static via `super::`, exactly as often and in the
same short-circuit order as before. Closures capture only
locals and parameters of the span. Free names via
`super::`: types `Expr`, `Stmt`; fns `arith_operand`,
`foreach_lv_readonly` (the wrapper), `is_builtin`; module
`expr_shape`; thread-local `CURDIR_LINUX_NATIVE`. Header
carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,363 (14 new p275 + 1,349 controls),
  PASS before and after in both modes, logs
  byte-identical (probe output trees identical excluding
  .bin/.exe/.stdout). New live both modes, exercising the
  span: print with __enumindex/__enumisfirst/__enumislast,
  ValType/Empty and Len/ValType of __enumbase; arithmetic
  assignment (`s := s + x`, `t := x * 2 + t`) under If;
  nested If/While/For recursion; inner ForEach recursion;
  hash __enumkey store; hb_at/hb_base64decode/
  hb_strformat observer assignments; hb_atokens and
  hb_hextonum(SubStr) assignments; AAdd/ArrSet/ArrSet2/
  ASize mutators without mention; Local init and call
  statement in the body; ForEachMulti over two dynamic
  arrays; rejects: plain assignment `y := x`,
  `y := Upper(x)`, nested If/While assignment, and
  `AAdd(b, x)` store — all with the registered-limitation
  message. Exact raw stdout with Chr(92) escapes.
- Assembler gate: 1,950 programs (1,936 + 14 new), 0
  differences both modes (1,367 .s instrument, 1,377
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (touch src/hbc.rs and the new module):
  9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after,
  logs identical; template multiset identical
  (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (header instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate275/. On bfe6bb1 uncommitted:
  7 modified + 50 modules + 50 notes (107 git status).

## Next candidate

`prescan_dyn` 82 whole-body (body 80, one call line in
real_main_pass1, nested scan_darr/collect helpers, loop
with break); then borrow_stmts_ok 77; check_stmts 935
enum-observe pending; emit_asm_inner 3,357 large
remaining span.
