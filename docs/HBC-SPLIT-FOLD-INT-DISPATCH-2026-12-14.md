# HBC split round 321: fold_int whole body (2026-12-14)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1),
with rounds 317-320 accumulated
uncommitted. No commit, no push, no
rebase/merge. This is the fifth round of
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
317-320 accumulated (hbc.rs 10,225 lines;
census321.py / census321.log in
~/workspace/hr-gate321/): the pending
giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 447 (span
to its column-0 close). Below them
fold_int at 30 lines is the largest
remaining whole body, then ty_name,
scope_check and
finalize_tag_kind_accessors at 29.
fold_int was deferred in round 320 for
its recursion and Option return; both
are audited below and separable, so it
is taken now as the largest remaining
whole body.

What it does: it constant-folds a pure
integer expression, returning Some value
or None. An integer literal parses;
+ - * fold recursively with checked
arithmetic (overflow is None); a
sequence folds its last element only
(provenance only, prefix effects are
never skipped by the caller); Min/Max of
two foldable arguments fold; hb_BitSet
and hb_BitReset fold when value and bit
index fold and the bit is in 0..64
(hb_BitTest is excluded, it is logical);
hb_BitAnd/Or/Xor fold over all arguments
and hb_BitNot folds its one. Anything
else is None. Callers use Some only as
literal display provenance for the value.

Audit: the return type is Option<i64>,
not unit, and the wrapper is a tail call
returning the dispatch result unchanged,
so every exit is exact: the two explicit
returns (None for a bit index outside
0..64, Some(!v) for hb_BitNot) return
from the dispatch with the same value
the wrapper then returns, and each ? on
a recursive call propagates None the
same way. No break or continue; the one
for loop over bitop arguments moves
whole. No closures and no nested fns.
Recursion: the 13 self-calls resolve to
the hbc.rs wrapper via super:: (imported
in the new module), exactly as the
external call sites do, the same
arrangement as rewrite_field_expr in
round 308. No direct thread-local or
static access: shared state is touched
only inside the callees is_builtin,
is_bitop and is_bitindex, which read the
USER_FUNC_NAMES thread-local declared in
builtin_names.rs and re-exported by
hbc.rs; they are called the same number
of times in the same order, and no
declaration moves. Free names, all via
super:: -- type Expr; fns fold_int (the
wrapper, for the self-calls),
is_bitindex, is_bitop and is_builtin.
The three external call sites
(cg_expr_dispatch, llvm_scalar and
type_expr_call_evalval, the last via
super::) keep calling the hbc.rs wrapper
with name and signature exact.

## Move

Whole body (28 lines; span 30) to new
src/fold_int_dispatch.rs (151 lines
incl. header); hbc.rs 10,225 -> 10,199
(-26 net); the function 30 -> 3.
Verbatim modulo uniform 4-space dedent,
0 exempt lines (no blank lines in the
body), inverse check 0/28 different
before writing hbc.rs (move321.py /
move321.log in ~/workspace/hr-gate321/).

## Verification (all measured, gate in ~/workspace/hr-gate321/)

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
  1,592 occurrences by the labels321.py
  count).
- Coverage PASS before and after in both
  modes, logs byte-identical (8,917
  lines): 2,618 probes = 50 new p321
  probes (45 run, 5 reject; fold Some:
  int/add/sub/mul/nested/neg-result/
  zero/big/multi-print/assign/in-helper/
  compare, Min/Max plain/exprs/nested/
  upper/neg/in-arith, hb_BitSet/
  hb_BitReset plain/exprs/bit-62,
  hb_BitAnd/Or/Xor/Not plain/3-arg/
  exprs/nested/in-arith, Seq plain and
  with assignment prefix, hb_BitTest;
  fold None: checked overflow add/mul/
  sub, div, var, var-mul, float, call,
  Min with var, hb_BitSet and hb_BitAnd
  with var; rejects with the exact
  message in both modes for a bit index
  of 64, a negative bit index, a
  non-literal bit index expression, and
  user functions shadowing Min and
  hb_BitAnd, which are reserved. Markers
  are the provenance counts mov $1, %edx
  vs xor %edx, %edx and call hbc_fn_
  counts over the whole .s, plus exact
  stdout, measured with the before
  binary) + 2,568 controls.
- Assembler-identity gate 3,556 programs
  (the round-320 list of 3,506 + 50 p321
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,434 .s instrument, 2,476 .s normal;
  +45 / +45 over round 320's 2,389 /
  2,431: the 45 run probes produce .s in
  both modes and the 5 rejects do not).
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
round 321: 11 git status entries = 1
modified (src/hbc.rs, 10,199 lines;
diff vs 48f759d1: 10 insertions, 145
deletions for rounds 317+318+319+320+
321) + 5 new dispatch modules
(src/bare_block_locals_dispatch.rs,
src/cg_data_value_dispatch.rs,
src/lift_thread_blocks_dispatch.rs,
src/discard_unobserved_forward_blocks_dispatch.rs,
src/fold_int_dispatch.rs)
+ 5 notes (rounds 317, 318, 319, 320 and
this one). No commit, no push in this
round; the batch continues locally and
push preparation happens at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census321-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them are ty_name,
scope_check and
finalize_tag_kind_accessors tied at 29
lines, then operr_helper,
mark_settime_argv, foreach_lv_int_ok
and borrow_expr_ok at 28.
