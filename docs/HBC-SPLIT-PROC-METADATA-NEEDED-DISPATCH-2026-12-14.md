# HBC split round 316: proc_metadata_needed whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be), with
rounds 307 (fd1_floaty), 308
(rewrite_field_expr), 309 (cg_stmts), 310
(str_dyn_fail_helper), 311
(validate_persistent), 312 (cg_sarr_index),
313 (fd2_scan_float_assigns), 314
(eval_hints_fn) and 315 (mark_stod_argv)
accumulated uncommitted. No commit, no
push, no rebase/merge. This is the last
round of the 307-316 batch: the chain
stops here for push preparation
(transplant onto the then-current remote
HEAD plus full re-verification), per
Antonio's standing instruction of
2026-12-14 to push everything pending
without waiting to be told. No round 317
in this batch.

## Census and choice

Re-measured on the tree after round 315
(hbc.rs 10,362 lines; census316.py /
census316.log in ~/workspace/hr-gate316/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
three whole bodies tie at 32 lines:
proc_metadata_needed, cg_data_value and
bare_block_locals, then
lift_thread_blocks at 31.

Chosen from the tie: proc_metadata_needed,
as the smallest blast radius (precedent
round 308). cg_data_value is DATA-slot
code generation with some fourteen free
names including fresh_lbl and
method_arrays; bare_block_locals rewrites
the statement list of every function;
proc_metadata_needed is a pure read-only
predicate over the checked program. Both
others are deferred.

Audit: one early return, inside the
nested expr helper (the
procname/procline/eval arm), equivalent
in the dispatch function, which keeps the
exact signature and bool return; no break
or continue. The two nested fn items
expr and stmts cannot capture and
recurse only into themselves and each
other, in the same order; closures
capture only the nested helpers' own
parameters (funcs, id). No direct
thread-local or static access: shared
state is read only inside is_builtin,
called the same number of times in the
same short-circuit order. Free names:
Func, Expr, Stmt and is_builtin, all via
super::; their declarations stay where
they were. The one call site in real_main
keeps calling the hbc.rs wrapper with
name and signature exact, and the caller
still stores the verdict in
PROC_METADATA_LINES, so the caller is
unchanged.

What it does: it is the program-wide
fail-closed proof that lets code
generation skip the per-statement
proc-line stores. Metadata stays enabled
when there are externs, or when any
function contains a node that could
invoke stack introspection: a procname,
procline or eval builtin call, a call
that is neither a direct user function
nor one of the 39 listed safe builtins,
or any expression or statement kind
outside the explicitly walked set (a
future kind lands in the conservative
true arm). Literals, variables, binary,
comparison and logical operators,
negation and assignment expressions are
walked through; local, static, assign,
call, print, return, if, while, for, try
and break statements recurse into their
parts; catch-bind, exit and loop need
nothing.

## Move

Whole body (span 32, body 30) to
src/proc_metadata_needed_dispatch.rs (151
lines); hbc.rs 10,362 -> 10,334 (wrapper
3 lines + 1 mod line). Verbatim modulo a
uniform 4-space dedent, inverse check
0/30 lines different before writing
hbc.rs (move316.py), 0 exempt lines, no
blank lines in the body.

## Verification (~/workspace/hr-gate316/)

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
- Coverage 2,413 probes (51 new p316:
  46 run, 5 reject. Run, marked with the
  HBC_META_DUMP verdict in compile stderr
  (PROC metadata-lines=true/false, the
  moved function's own result) plus the
  asm triple movq-store count against the
  trace-location count (equal when true,
  one per function when false) and exact
  stdout/rc, all mode-invariant measured
  with the before binary in both modes:
  22 metadata-lines=false -- literals,
  arithmetic/comparison/negation,
  .AND./.OR., assignment expression, safe
  builtins nested, with arithmetic
  arguments and the wider safe list
  (PadR/StrZero/Replicate/At/IsDigit),
  direct user calls with a safe argument
  and a safe body, if/while/for,
  exit/loop, static/local, safe return,
  QOut call statement, empty Main,
  float/logical locals, a string merely
  mentioning ProcName/Eval, safe
  comparison, an unused safe function,
  try-safe and Break/RECOVER USING;
  24 metadata-lines=true -- ProcName,
  ProcLine, ProcName(0)/ProcLine(0),
  uppercase PROCNAME, Eval of a block, a
  block literal never evaluated, nonsafe
  Date and hb_SToD, array literal/index,
  hash literal, FOR EACH, an EXTERNAL
  declaration with no other trigger, a
  safe builtin and a direct user call
  each with a true argument, a direct
  body returning ProcName, unexecuted
  if/while/for/try bodies, assignment,
  call statement and multi-item print
  carrying ProcName, an unused function
  returning ProcName, and a macro.
  Reject with exact messages: @Helper()
  funcref token, ProcName arity, user
  ProcName/Upper reserved, unknown
  function) + 2,362 controls. PASS
  before/after in both modes, logs
  byte-identical (8,222 lines).
- Assembler-identity gate 3,351 programs
  (the round-315 list of 3,300 + 51 p316
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,306 .s instrument, 2,319 .s normal;
  +46 / +46 over round 315's 2,260 /
  2,273: the 5 rejects produce no .s).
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
round 316, closing the 307-316 batch:
21 git status entries = 1 modified
(src/hbc.rs, 10,334 lines; diff 20
insertions, 330 deletions) + 10 new
dispatch modules
(src/fd1_floaty_dispatch.rs,
src/rewrite_field_expr_dispatch.rs,
src/cg_stmts_dispatch.rs,
src/str_dyn_fail_helper_dispatch.rs,
src/validate_persistent_dispatch.rs,
src/cg_sarr_index_dispatch.rs,
src/fd2_scan_float_assigns_dispatch.rs,
src/eval_hints_fn_dispatch.rs,
src/mark_stod_argv_dispatch.rs,
src/proc_metadata_needed_dispatch.rs)
+ 10 notes (rounds 307, 308, 309, 310,
311, 312, 313, 314, 315 and this one).
No commit, no push in this round; the
chain stops here and push preparation
(transplant onto the then-current remote
HEAD plus full re-verification) is next,
per Antonio's standing instruction.

## Next

Re-measure first, and only after the
307-316 push is confirmed in remote. The
pending spans re-measured after this
round (census316-after.log): real_main
447, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them tie at 32 lines:
cg_data_value and bare_block_locals,
then lift_thread_blocks at 31.
