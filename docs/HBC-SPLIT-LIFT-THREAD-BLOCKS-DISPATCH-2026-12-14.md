# HBC split round 319: lift_thread_blocks whole body (2026-12-14)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1),
with rounds 317-318 accumulated
uncommitted. No commit, no push, no
rebase/merge. This is the third round of
the 317-326 batch: it accumulates
uncommitted on 48f759d1, and push
preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end, per
Antonio's standing instruction of
2026-12-14 to push everything pending
without waiting to be told.

## Census and choice

Re-measured on the tree with rounds
317-318 accumulated (hbc.rs 10,278 lines;
census319.py / census319.log in
~/workspace/hr-gate319/): the pending
giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 447 (span
to its column-0 close). Below them
lift_thread_blocks at 31 lines is the
largest remaining whole body, then
fold_int and
discard_unobserved_forward_blocks at 30.
It is the chain's next piece and moves
whole.

What it does: it rewrites hb_threadStart
targets before checking. A name string
that names a function of this program
(case-insensitively) becomes a function
reference to it. A codeblock literal that
captures nothing but its own parameters,
is non-empty, names only expressions the
name collector understands, and has only
calls before its last expression is lifted
into a new function hbthreadblock__N
whose body is those calls as statements
plus a return of the last expression, and
the start target becomes a reference to
it. Anything else is left untouched for
the checker to reject by name (captures,
nested blocks, non-call prefixes,
variables, unknown shapes). Lifted
functions are appended after every
existing function has been visited, in
visit order, and their names count from
the original function count plus the
number already lifted.

Audit: the five returns in the body all
return from the inner visit closure, never
from the function itself; no break or
continue; the function returns unit, so
the wrapper tail call is exact. The
closure moves with the body and captures
names by reference and lifted by mutable
reference exactly as before. No nested fn
items. No direct thread-local or static
access: shared state is touched only
inside the callees expr_names and
visit_stmts_mut, called the same number
of times in the same order, and their
declarations stay where they were. Free
names, all via super:: -- types Expr,
Func and Stmt; fns expr_names and
visit_stmts_mut. The single call site, in
real_main_prepare via super::, keeps
calling the hbc.rs wrapper with name and
signature exact.

## Move

Whole body (29 lines; span 31) to new
src/lift_thread_blocks_dispatch.rs (144
lines incl. header); hbc.rs 10,278 ->
10,251 (-27 net); lift_thread_blocks
31 -> 3. Verbatim modulo uniform 4-space
dedent, 0 exempt lines (no blank lines in
the body), inverse check 0/29 different
before writing hbc.rs (move319.py /
move319.log in ~/workspace/hr-gate319/).

## Verification (all measured, gate in ~/workspace/hr-gate319/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force
  and syntactic); template multiset
  before/after identical (554 templates,
  1,592 occurrences by the labels319.py
  count).
- Coverage PASS before and after in both
  modes, logs byte-identical (8,599
  lines): 2,527 probes = 37 new p319
  probes (29 threadrun, 8 reject; block
  basic/zero/two-params/three-params/
  sequence/two-calls/calls-helper/
  string-result/string-param/bool/
  param-case/upper-call/two-sites/
  in-helper/nested-start/arith/
  unused-param/extra-args, name basic/
  upper/lower/mixed-call/two-sites/
  and-block/zero/string-arg, block
  in-if/in-while/join-bool run in normal
  mode with exact stdout and rc, and
  --instrument rejecting threads exactly
  as before; capture read/write, nested
  block, non-call prefix, block variable,
  int target, no-args and empty-block
  rejects with the exact message in both
  modes. Markers are the lifted
  hbc_fn_hbthreadblock__ label and
  reference counts plus the
  hbc_thread_start / hbc_thread_join /
  hbc_fn_ call counts over the whole .s,
  measured with the before binary) +
  2,490 controls.
- Assembler-identity gate 3,465 programs
  (the round-318 list of 3,428 + 37 p319
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,366 .s instrument, 2,408 .s normal;
  +0 / +29 over round 318's 2,366 /
  2,379: under --instrument every p319
  program is rejected, threads or shape,
  and produces no .s; in normal mode the
  29 threadrun probes produce .s and the
  8 rejects do not).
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
round 319: 7 git status entries = 1
modified (src/hbc.rs, 10,251 lines;
diff vs 48f759d1: 6 insertions, 89
deletions for rounds 317+318+319) + 3
new dispatch modules
(src/bare_block_locals_dispatch.rs,
src/cg_data_value_dispatch.rs,
src/lift_thread_blocks_dispatch.rs) + 3
notes (rounds 317, 318 and this one).
No commit, no push in this round; the
batch continues locally and push
preparation happens at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census319-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them are fold_int and
discard_unobserved_forward_blocks, tied
at 30 lines, then ty_name, scope_check
and finalize_tag_kind_accessors at 29.
