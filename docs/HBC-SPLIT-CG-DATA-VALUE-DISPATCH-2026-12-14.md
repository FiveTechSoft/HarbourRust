# HBC split round 318: cg_data_value whole body (2026-12-14)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1),
with round 317 accumulated uncommitted.
No commit, no push, no rebase/merge. This
is the second round of the 317-326 batch:
it accumulates uncommitted on 48f759d1,
and push preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end, per
Antonio's standing instruction of
2026-12-14 to push everything pending
without waiting to be told.

## Census and choice

Re-measured on the tree with round 317
accumulated (hbc.rs 10,306 lines;
census318.py / census318.log in
~/workspace/hr-gate318/): the pending
giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 447 (span
to its column-0 close). Below them
cg_data_value at 32 lines is the largest
remaining whole body, then
lift_thread_blocks at 31.

cg_data_value was deferred in rounds 316
and 317 for its blast radius (DATA-slot
code generation, fifteen free names
including fresh_lbl and method_arrays).
Now it is the chain's next piece and
moves whole.

What it does: it emits the tagged
DATA-slot value pair (tag in eax, payload
in rdx) for a scalar expression,
dispatching on its checked type. Integers
are tagged in place; floats are boxed
with hbc_float_new; strings are copied
with hbc_strcpy so DATA owns an
independent copy, disposing of a fresh
owned temporary after the copy; logicals
and dates get their tags; a Dyn value is
cloned if it holds a string (unless
already owned) and screened when method
arrays are active; an object is retained
unless fresh, and an empty object payload
stays NIL instead of taking the object
tag. Any other type is unreachable: the
checker admits scalar DATA only.

Audit: no return, break or continue in
the body; the function returns unit, so
the wrapper tail call is exact. No
closures or nested fn items. No direct
thread-local or static access: shared
state is touched only inside the callees
(fresh_lbl's label counter in the Obj
arm, method_arrays' active flag and
screen in the Dyn arm, and whatever the
value emitters touch), called the same
number of times in the same order, and
their declarations stay where they were.
Free names, all via super:: -- types Expr,
CgLocal, Sig, Target and Ty; modules
expr_ty, cg_value, dyn_expr_owned,
cg_dyn_clone_if_str, method_arrays and
obj_fresh; fns cg_i64_tagged, cg_f64_load,
cg_expr and fresh_lbl. Every call site,
in hbc.rs and in the modules that import
cg_data_value via super::, keeps calling
the hbc.rs wrapper with name and
signature exact.

## Move

Whole body (30 lines; span 32) to new
src/cg_data_value_dispatch.rs (147 lines
incl. header); hbc.rs 10,306 -> 10,278
(-28 net); cg_data_value 32 -> 3.
Verbatim modulo uniform 4-space dedent,
0 exempt lines (no blank lines in the
body), inverse check 0/30 different
before writing hbc.rs (move318.py /
move318.log in ~/workspace/hr-gate318/).

## Verification (all measured, gate in ~/workspace/hr-gate318/)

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
  1,592 occurrences by the labels318.py
  count).
- Coverage PASS before and after in both
  modes, logs byte-identical (8,496
  lines): 2,490 probes = 42 new p318
  probes (34 run, 8 reject; DATA int/
  int-expr/neg/zero, float/float-expr,
  str-lit/str-var/str-own-expr/str-upper/
  empty-str, bool-true/bool-expr, date/
  date-var, dyn-param/dyn-str/dyn-nil/
  dyn-obj (child object through a Dyn
  parameter, exercising the Obj labels),
  obj-empty, two-slots, reassign-types,
  self-assign, init-int/init-str, AAdd
  int/str/bool, memvar int/str and
  hb_defaultValue int/str/float/bool run;
  AAdd-float, AAdd-mixed, DATA-obj fresh/
  var/copy, defaultValue-obj, DATA-array
  and DATA-block rejects with the exact
  message. Markers are the hbc_float_new/
  hbc_strcpy/hbc_freestr/hrobj_retain
  call counts, the .Lobjnp/.Lobjnt label
  counts and the tag-13/11/3/4 mov counts
  over the whole .s, plus exact stdout
  and rc; all markers mode-invariant,
  measured with the before binary in both
  modes) + 2,448 controls.
- Assembler-identity gate 3,428 programs
  (the round-317 list of 3,386 + 42 p318
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,366 .s instrument, 2,379 .s normal;
  +34 / +34 over round 317's 2,332 /
  2,345: the 8 rejects produce no .s).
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
round 318: 5 git status entries = 1
modified (src/hbc.rs, 10,278 lines;
diff vs 48f759d1: 4 insertions, 60
deletions for rounds 317+318) + 2 new
dispatch modules
(src/bare_block_locals_dispatch.rs,
src/cg_data_value_dispatch.rs) + 2 notes
(round 317's and this one).
No commit, no push in this round; the
batch continues locally and push
preparation happens at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census318-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
body below them is lift_thread_blocks at
31 lines, then fold_int and
discard_unobserved_forward_blocks at 30.
