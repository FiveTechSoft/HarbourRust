# HBC split round 317: bare_block_locals whole body (2026-12-14)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1).
No commit, no push, no rebase/merge. This
is the first round of the 317-326 batch:
it accumulates uncommitted on 48f759d1,
and push preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end, per
Antonio's standing instruction of
2026-12-14 to push everything pending
without waiting to be told.

## Census and choice

Re-measured on the tree at 48f759d1
(hbc.rs 10,334 lines; census317.py /
census317.log in ~/workspace/hr-gate317/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
two whole bodies tie at 32 lines:
cg_data_value and bare_block_locals, then
lift_thread_blocks at 31.

Chosen from the tie: bare_block_locals,
as the smaller blast radius.
cg_data_value is DATA-slot code
generation with some fourteen free names
including fresh_lbl and method_arrays;
bare_block_locals has six free names and
no shared state of its own. cg_data_value
is deferred to a later round.

What it does: a bare LOCAL whose first
mention in its function is a top-level
assignment of a block is a block variable
from its declaration (a Dyn slot cannot
hold a code pointer). It first collects
the names of functions whose last
statement returns a block literal. Then,
per function, for each NIL-initialized
local it scans forward to the first
statement that mentions the name; if that
is an assignment to the name whose
right-hand side does not mention it, a
literal block (pure) moves up into the
declaration and the assignment is
removed, while a call to a
block-returning user function (never the
eval builtin) types the declaration
through hbc_blocknil(call), which emits
no code and no call, and the assignment
itself stays, so the call still runs
exactly once, at the assignment point.
Any other first mention leaves the local
as it was.

Audit: no return, break or continue in
the body; the function returns unit, so
the wrapper tail call is exact. No
closures or nested fn items. No direct
thread-local or static access: shared
state is read only inside is_builtin,
stmt_mentions and expr_mentions, called
the same number of times in the same
short-circuit order, and their
declarations stay where they were. Free
names: Func, Stmt and Expr, and the fns
stmt_mentions, expr_mentions and
is_builtin, all via super::. The one
call site (in parse_units_dispatch, once
per program) keeps calling the hbc.rs
wrapper with name and signature exact.

## Move

Whole body (30 lines; span 32) to new
src/bare_block_locals_dispatch.rs (147
lines incl. header); hbc.rs 10,334 ->
10,306 (-28 net); bare_block_locals
32 -> 3. Verbatim modulo uniform 4-space
dedent, 0 exempt lines (no blank lines in
the body), inverse check 0/30 different
before writing hbc.rs (move317.py /
move317.log in ~/workspace/hr-gate317/).

## Verification (all measured, gate in ~/workspace/hr-gate317/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force
  and syntactic) before and after;
  template multiset before/after
  identical (554 templates, 1,592
  occurrences by the labels317.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (8,344
  lines): 2,448 probes = 35 new p317
  probes (26 run, 9 reject; literal-block
  basic/param/two-params/logical/
  calls-helper/gap-stmts/gap-call/two-bare/
  bare-and-typed/reassign/upper-assign/
  explicit-nil/multi-local/in-helper/
  valtype-after, call-to-block-maker
  plain/side-effect-once/with-arg/
  upper-name/gap/two-makers/
  mixed-literal-call, no-rewrite
  no-assign-nil/assign-int/assign-string/
  eval-call-int run; mention-first/
  int-first/nested-if/while-mention/
  other-assign-mentions/rhs-mentions/
  call-arg-mentions/last-not-block
  type-mismatch and call-nonblock
  eval-expects-codeblock rejects with the
  exact message. Markers are the
  lea hbc_blk count, the call *%r11 Eval
  count and the call hbc_fn_ count over
  the whole .s, plus exact stdout and rc;
  all markers mode-invariant, measured
  with the before binary in both modes)
  + 2,413 controls.
- Assembler-identity gate 3,386 programs
  (the round-316 list of 3,351 + 35 p317
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,332 .s instrument, 2,345 .s normal;
  +26 / +26 over round 316's 2,306 /
  2,319: the 9 rejects produce no .s).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015
  lines, 2,010 data rows, 0 rows false);
  normal 2009/2010 (header false, 2,015
  lines, 2,010 rows, only
  t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 0d5839d at
round start (remote-start.log) and
0d5839d at round end (remote-end.log)
-- it did not move during this round.
No rebase/merge in the round; nothing
upstream was reverted.

Accumulated patch on 48f759d1 after
round 317: 3 git status entries = 1
modified (src/hbc.rs, 10,306 lines;
diff 2 insertions, 30 deletions) + 1 new dispatch module
(src/bare_block_locals_dispatch.rs) + 1
note (this one). No commit, no push in
this round; the batch continues locally
and push preparation happens at batch
end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census317-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
body below them is cg_data_value at 32
lines, then lift_thread_blocks at 31.
