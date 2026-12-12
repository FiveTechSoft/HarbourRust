# HBC split, round 274 (2026-12-12): emit_strings_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 273: `emit_strings` 83 lines
(body 81 under a one-line signature, two call lines in
hbc.rs — the Windows `.rdata` tail and the Linux
`.rodata` tail — and none elsewhere),
`foreach_lv_readonly` 83, `real_main` 393,
`check_stmts` 935, `emit_asm_inner` 3,357.
Candidates studied: (1) `emit_strings` whole body;
(2) `foreach_lv_readonly`, equally sized but recursing
through the wrapper from its If/While/For arms and
carrying five nested helper fns, so less clean;
(3) `real_main` still needs a non-self-referential span
(`pos` borrows `args`/`default_output`); (4)
`check_stmts` still needs the enum-observe design for
its post-match observe; (5) `emit_asm_inner` would need
a separable contiguous sub-span study. Chosen: the
whole `emit_strings` body — every interned string as
`.LstrN` in 16-byte `.byte` chunks, then the fixed
read-only tail (newline, pad, NIL/.T./.F., Dyn width
bounds, bound/div0/limit/range messages, the Round and
Val pow10 tables and masks, OOM/internal/object/
argument/type messages, the TRY/CATCH borrowed-Dyn
descriptions with their `.quad` lengths, and the two
conditional FEDATAWB messages gated on
`FEDATAWB_USED`). Splitting the string table from the
fixed tail would scatter one emission order across two
files.

## Move

The 81 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/emit_strings_dispatch.rs` (150 lines with header):
`pub(crate) fn emit_strings_dispatch(...)` with the
original signature. Zero exempt lines: no blank lines,
no column-0 lines, no backslash-ending lines, no
odd-quote lines, no raw or multiline string literals.
Inverse check in move274.py 0 of 81 different before
writing. `hbc.rs` keeps the `emit_strings` wrapper
(signature intact, one delegating line), so both call
lines resolve exactly as before. No recursion, no
return/break/continue. `mod emit_strings_dispatch;`
after `mod escape_analysis_dispatch;`. hbc.rs
11,892 -> 11,813 (-79 net); emit_strings 83 -> 3.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same references. Side effects (appends to
`out` and the two `FEDATAWB_USED` reads) run exactly
once, inside the helper, on the same static via
`super::`, as before. The chunk closure captures only
locals of the span. Free names via `super::`: the
thread-local `FEDATAWB_USED` only. Header carries no
hbc.rs line numbers.

## Verification

- Coverage probes: 1,349 (14 new p274 + 1,335 controls),
  PASS before and after in both modes, logs
  byte-identical (probe output trees identical excluding
  .bin/.exe/.stdout). New live both modes, exercising the
  span: no string literals, one string, a 40-char string
  (multi-chunk), 16/17-char chunk boundary, many
  strings, empty/space strings, duplicated literal,
  NIL/.T./.F. print forms, Round/Val tables, TRY/CATCH
  bound and div0 descriptions, the FEDATAWB conditional
  messages via FOR EACH over object DATA, hash keys and
  class DATA strings; rejects: undeclared assignment,
  type mismatch. Exact raw stdout with Chr(92) escapes,
  `.LstrN:`/message-label marker counts per probe.
- Assembler gate: 1,936 programs (1,922 + 14 new), 0
  differences both modes (1,357 .s instrument, 1,367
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
  ~/workspace/hr-gate274/ (before-tree rsync excluding
  target/.git/gen; splice diff vs before-tree is only
  src/hbc.rs plus the new module). On bfe6bb1
  uncommitted: 7 modified + 49 modules + 49 notes
  (105 git status).

Next: foreach_lv_readonly 83 whole-body (body 81,
recursion via wrapper), or the real_main 393
non-self-referential span study; check_stmts 935 still
blocked by post-match observe (enum-observe design);
emit_asm_inner 3,357 is the large remaining span.
