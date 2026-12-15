# HBC split round 320: discard_unobserved_forward_blocks whole body (2026-12-14)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1),
with rounds 317-319 accumulated
uncommitted. No commit, no push, no
rebase/merge. This is the fourth round of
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
317-319 accumulated (hbc.rs 10,251 lines;
census320.py / census320.log in
~/workspace/hr-gate320/): the pending
giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 447 (span
to its column-0 close). Below them
fold_int and
discard_unobserved_forward_blocks tie at
30 lines as the largest remaining whole
bodies, then ty_name, scope_check and
finalize_tag_kind_accessors at 29.
discard_unobserved_forward_blocks is
taken first: unit return, one call site
and no self-recursion, against fold_int's
recursive calls and Option return.

What it does: it scans one function body
for a LOCAL whose value is a codeblock
literal with a single binary arithmetic
expression (only + - *, variables and
parseable integer literals). When every
other statement of the body is scalar (a
LOCAL of another name holding an integer
or NIL, a print of integers and variables
other than the block's name, or a bare
return), and the expression reads at
least one name that is not a block
parameter and every such read is declared
as an integer LOCAL after the block, the
block value is replaced by NIL: the block
is never observed, and discarding it keeps
the checker from rejecting its forward
capture. Anything else is left untouched.

Audit: no return, break or continue
leaves the function; the continues in the
body continue the same for loop, which
moves whole. The function returns unit,
so the wrapper tail call is exact. The
nested fn arithmetic and the
scalar_statement closure (capturing name
by reference) move with the body. No
direct thread-local or static access:
shared state is touched only inside the
callee free_vars, called the same number
of times in the same order, and its
declaration stays where it was. Free
names, all via super:: -- types Expr and
Stmt; fn free_vars. The single call site,
in real_main_prepare via super::, keeps
calling the hbc.rs wrapper with name and
signature exact.

## Move

Whole body (28 lines; span 30) to new
src/discard_unobserved_forward_blocks_dispatch.rs
(135 lines incl. header); hbc.rs 10,251 ->
10,225 (-26 net); the function 30 -> 3.
Verbatim modulo uniform 4-space dedent,
0 exempt lines (no blank lines in the
body), inverse check 0/28 different
before writing hbc.rs (move320.py /
move320.log in ~/workspace/hr-gate320/).

## Verification (all measured, gate in ~/workspace/hr-gate320/)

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
  1,592 occurrences by the labels320.py
  count).
- Coverage PASS before and after in both
  modes, logs byte-identical (8,727
  lines): 2,568 probes = 41 new p320
  probes (23 run, 18 reject; discard
  basic/no-params/two-params/two-reads/
  minus/times/nested-arith/int-literal/
  print-var/print-ints/before-local/
  nil-local/param-shadows/in-helper/
  upper-name/read-twice/no-print, where
  the forward-capture block is discarded
  to NIL and no hbc_blk is emitted; keep
  no-free/eval/valtype/string-local/
  two-blocks/assign, where a param-only
  block keeps its hbc_blk; rejects with
  the exact message in both modes for
  capture plus a failed discard condition
  -- observed print, eval, read before,
  read undefined, string local, assign
  after, div, float, call expr, two
  exprs, var expr, two blocks, while, if,
  return value, read string, print string
  -- and for a param-only div block body.
  Markers are the hbc_blk label and
  reference counts, lea hbc_blk,
  call *%r11 and call hbc_fn_ counts over
  the whole .s, measured with the before
  binary) + 2,527 controls.
- Assembler-identity gate 3,506 programs
  (the round-319 list of 3,465 + 41 p320
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,389 .s instrument, 2,431 .s normal;
  +23 / +23 over round 319's 2,366 /
  2,408: the 23 run probes produce .s in
  both modes and the 18 rejects do not).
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
round 320: 9 git status entries = 1
modified (src/hbc.rs, 10,225 lines;
diff vs 48f759d1: 8 insertions, 117
deletions for rounds 317+318+319+320) + 4
new dispatch modules
(src/bare_block_locals_dispatch.rs,
src/cg_data_value_dispatch.rs,
src/lift_thread_blocks_dispatch.rs,
src/discard_unobserved_forward_blocks_dispatch.rs)
+ 4 notes (rounds 317, 318, 319 and this
one). No commit, no push in this round;
the batch continues locally and push
preparation happens at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census320-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole body
below them is fold_int at 30 lines, then
ty_name, scope_check and
finalize_tag_kind_accessors at 29.
