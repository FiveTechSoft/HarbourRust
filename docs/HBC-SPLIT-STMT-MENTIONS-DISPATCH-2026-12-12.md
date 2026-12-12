# HBC split, round 271 (2026-12-12): stmt_mentions_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 270: `stmt_mentions` 104 lines
(body 102, nine call lines in hbc.rs, five `crate::` call
lines in module_static, two call lines in
real_main_prepare which imports it via `super::`),
`emit_block` 88, `real_main` 393, `check_stmts` 935,
`emit_asm_inner` the large remaining span. Candidates
studied: (1) `stmt_mentions` whole body, the mention
predicate over every Stmt variant; (2) `emit_block`, a
clean whole-body candidate but smaller and carrying
thread-local codegen state; (3) `real_main` still needs a
non-self-referential span (`pos` borrows
`args`/`default_output`); (4) `check_stmts` still needs the
enum-observe design for its post-match observe; (5)
`emit_asm_inner` would need a separable contiguous
sub-span study. Chosen: the whole `stmt_mentions` body —
declarations, print and return, try/catch/finally,
if/while/switch, assignment and memvar set, the hash
mutators, array element writes at four depths, self and
send sets, call statements, the array mutators and
sub-array forms, and for / for-each / for-each-multi with
their loop variables, bounds and bodies. The match is
exhaustive over Stmt, so splitting arms across files
would break exhaustiveness checking at one site and
scatter the per-variant mention rules; moving the whole
body keeps every arm in the original order. It is also
the purest remaining candidate: no thread-locals, no
returns, no break or continue, no side effects.

## Move

The 102 body lines moved verbatim modulo a uniform
four-space dedent to new `src/stmt_mentions_dispatch.rs`
(174 lines with header):
`pub(crate) fn stmt_mentions_dispatch(...)` with the
original signature. Zero exempt lines: no blank lines,
no column-0 lines, no backslash-ending lines, no
odd-quote lines, no raw or multiline string literals.
Inverse check in move271.py 0 of 102 different before
writing. `hbc.rs` keeps the 3-line `stmt_mentions`
wrapper with its signature intact, delegating in one
line, so all sixteen call lines resolve exactly as
before. Indirect recursion: the body recurses into
nested statement lists through `stmts_mention`, which
calls the `stmt_mentions` wrapper, exactly as before.
`mod stmt_mentions_dispatch;` after
`mod check_block_body_inner_dispatch;`. hbc.rs
12,152 -> 12,052 (-100 net); stmt_mentions 104 -> 3.

Equivalence: the match evaluates in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same references. There is no return, break
or continue in the span, and no thread-local is read or
written. Closures capture only the name parameter.
Free names via `super::`: fns expr_mentions,
stmts_mention; type Stmt. Header carries no hbc.rs line
numbers.

## Verification

- Coverage probes: 1,307 (14 new p271 + 1,293 controls),
  PASS before and after in both modes, logs byte-identical
  (probe output trees identical excluding .bin/.exe/.stdout).
  New live both modes, exercising the span's branches
  through bare-LOCAL scans: control (if/while/for/switch,
  exit/loop, print), try (BEGIN SEQUENCE recover, TRY /
  CATCH / FINALLY, Break), arrays (AAdd, ArrSet at four
  depths), hash (HSet/HMerge/HDel/HClear), for-each,
  memvar, static, call/return, no-mention scan,
  for-counter, date input, block local; rejects:
  undeclared assignment, integer hash key. Exact raw
  stdout with Chr(92) escapes.
- Assembler gate: 1,894 programs (1,880 + 14 new), 0
  differences both modes (1,321 .s instrument, 1,331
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
  ~/workspace/hr-gate271/ (before-tree rsync excluding
  target/.git/gen). On bfe6bb1 uncommitted: 7 modified
  + 46 modules + 46 notes (99 git status).

Next: emit_block 88 whole-body or escape_analysis 85,
or the real_main 393 non-self-referential span study;
check_stmts 935 still blocked by post-match observe
(enum-observe design); emit_asm_inner is the large
remaining span.
