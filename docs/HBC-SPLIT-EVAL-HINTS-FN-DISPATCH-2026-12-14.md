# HBC split round 314: eval_hints_fn whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be), with
rounds 307 (fd1_floaty), 308
(rewrite_field_expr), 309 (cg_stmts), 310
(str_dyn_fail_helper), 311
(validate_persistent), 312 (cg_sarr_index)
and 313 (fd2_scan_float_assigns) accumulated
uncommitted. No commit, no push, no
rebase/merge. This round accumulates
uncommitted on f1f1a1be in the 307-316 batch.

## Census and choice

Re-measured on the tree after round 313
(hbc.rs 10,420 lines; census314.py /
census314.log in ~/workspace/hr-gate314/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
the largest whole bodies tie at 33 lines:
mark_stod_argv and eval_hints_fn, then
proc_metadata_needed, cg_data_value and
bare_block_locals tied at 32.

Chosen: eval_hints_fn, the smaller blast
radius of the tie (precedent 308: defer
the larger). mark_stod_argv rewrites the
whole Prog (three early returns, closures
over the funcs/methods, visit_stmts_ref
and visit_stmts_mut, retain_readonly_argv,
expr_shape and builtin_names) and stays
for a later round.

Audit: no return, break or continue in
the moved code. Two closures, both passed
to visit_stmts_ref and capturing only
body locals by mutable reference, in the
same order; no nested fns, no recursion.
The one shared-state access is the single
EVAL_HINT.with publish at the end; the
thread-local declaration, its clearing and
the ambiguous removal stay in hbc.rs in
eval_hints, reached via super:: in the
same order and number of times. Free
names: Func, Stmt, Expr, Ty,
visit_stmts_ref, is_builtin and EVAL_HINT,
all via super::. The one call site in
eval_hints keeps calling the hbc.rs
wrapper with name and signature exact, so
the caller is unchanged.

What it does: the per-function half of
CLOSURE-2, the Eval string-parameter
hints. A first visit_stmts_ref pass
records block literals bound by Local or
Assign (name to block id, id to arity)
and Local string/integer literal names; a
second pass over Eval call sites types
each block parameter from its arguments
(string literal, or a recorded literal
local, is Str; anything else is I64),
marking a position in conflict when call
sites disagree. It then publishes into
the EVAL_HINT thread-local: the name map
(a name already bound to a different
block id is reported through the
ambiguous set, which the caller
eval_hints removes after every function)
and, only when some parameter is not I64,
the hint vector with conflicted and
unseen positions forced to I64.

## Move

Whole body (span 33, body 31) to
src/eval_hints_fn_dispatch.rs (149 lines);
hbc.rs 10,420 -> 10,391 (wrapper 3 lines
+ 1 mod line). Verbatim modulo a uniform
4-space dedent, inverse check 0/31 lines
different before writing hbc.rs
(move314.py), 0 exempt lines, no blank
lines in the body.

## Verification (~/workspace/hr-gate314/)

- Build release before/after OK (full
  rebuild via touch src/*.rs), 9 warnings
  with identical sorted lists.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B /
  t1523 73 B / t1534 26 B byte-exact in
  both modes.
- Labels 553 templates / 1,645
  occurrences / 0 collisions before and
  after; template multiset 554 / 1,592
  identical.
- Coverage 2,320 probes (46 new p314:
  25 run / 21 reject. Run: string-len
  block with two Eval sites, string-concat
  body, Assign-bound block, string-literal
  local argument, inline block literal,
  two-parameter str+int / int+str /
  str+str, three-parameter middle string,
  second function, two blocks, integer
  control, integer-literal local argument,
  agreeing literal+local sites, extra
  argument, nested Eval, assign/if
  contexts, uppercase EVAL, while context,
  if-local binding, different-name second
  function, sequence/cmp/substr bodies
  and one string local feeding two blocks;
  markers are the block lea hbc_blk_N and
  the indirect call *%r11 counts, plus
  hbc_strcat on the concat body, with
  exact stdout and rc, all mode-invariant
  measured with the before binary in both
  modes. Reject with exact messages:
  fewer arguments, copied block variable,
  ambiguous same variable name across two
  functions (both string, and string+int),
  integer body with string argument,
  string/int conflicts in both orders and
  via a literal local, conflict in the
  second position only, unknown-expression
  local argument, Assign-bound string
  argument, concatenated argument,
  parameter block, returned block,
  user-defined Eval, no argument, empty
  Eval, reassigned block variable,
  Upper body, float and NIL arguments)
  + 2,274 controls. PASS before/after in
  both modes, logs byte-identical
  (7,898 lines). The first before run was
  truncated by a service restart
  (preserved as
  probe314-before-truncated-restart.log,
  tree verified intact) and re-run from
  zero; no figure comes from the
  truncated run.
- Assembler-identity gate 3,258 programs
  (the round-313 list of 3,212 + 46 p314
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,237 .s instrument, 2,250 .s normal;
  +25 / +25 over round 313's 2,212 /
  2,225: the 21 rejects produce no .s).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015
  lines, 2,010 data rows, 0 rows false);
  normal 2009/2010 (header false, 2,015
  lines, 2,010 rows, only
  t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 906d01f7 at
round start (remote-start.log) and
906d01f7 at round end (remote-end.log)
-- it did not move during this round.
No rebase/merge in the round; nothing
upstream was reverted.

Accumulated patch on f1f1a1be after
round 314: 17 git status entries = 1
modified (src/hbc.rs, 10,391 lines;
diff 16 insertions, 269 deletions) + 8
new dispatch modules
(src/fd1_floaty_dispatch.rs,
src/rewrite_field_expr_dispatch.rs,
src/cg_stmts_dispatch.rs,
src/str_dyn_fail_helper_dispatch.rs,
src/validate_persistent_dispatch.rs,
src/cg_sarr_index_dispatch.rs,
src/fd2_scan_float_assigns_dispatch.rs,
src/eval_hints_fn_dispatch.rs)
+ 8 notes (rounds 307, 308, 309, 310,
311, 312, 313 and this one). No commit,
no push in this round; the batch
continues locally and push preparation
(transplant onto the then-current remote
HEAD plus full re-verification) happens
at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census314-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
body below them is mark_stod_argv at 33
lines, then proc_metadata_needed,
cg_data_value and bare_block_locals tied
at 32.
