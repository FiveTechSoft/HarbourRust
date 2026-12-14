# HBC split round 315: mark_stod_argv whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be), with
rounds 307 (fd1_floaty), 308
(rewrite_field_expr), 309 (cg_stmts), 310
(str_dyn_fail_helper), 311
(validate_persistent), 312 (cg_sarr_index),
313 (fd2_scan_float_assigns) and 314
(eval_hints_fn) accumulated uncommitted.
No commit, no push, no rebase/merge. This
round accumulates uncommitted on f1f1a1be
in the 307-316 batch.

## Census and choice

Re-measured on the tree after round 314
(hbc.rs 10,391 lines; census315.py /
census315.log in ~/workspace/hr-gate315/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
the largest whole body is mark_stod_argv
at 33 lines, no tie, then
proc_metadata_needed, cg_data_value and
bare_block_locals tied at 32.

Chosen: mark_stod_argv, deferred in rounds
313/314 for blast radius and taken now
that it stands alone. The audit showed
clean whole-body separation, so no
fallback to the 32 tie was needed.

Audit: three early returns (user-defined
or external hb_stod, Main called or
referenced from any function or method,
and the let-else when there is no Main),
all equivalent in the dispatch function,
which keeps the exact signature and unit
return; no break or continue. Closures
capture only body locals (main_called,
the parameter and statement searches, and
argv in the renaming visitor), in the
same order; no nested fns, no recursion,
no direct thread-local or static access.
Free names: Prog, Expr, Stmt, CmpOp,
visit_stmts_ref, visit_stmts_mut,
retain_readonly_argv and the
builtin_names and expr_shape modules, all
via super:: in the same order and number
of times; their declarations stay where
they were. The one call site in
real_main_prepare keeps calling the
hbc.rs wrapper with name and signature
exact, so the caller is unchanged.

What it does: it proves which Main
parameters are untouched entry arguments
so hb_SToD on them can take the borrowed
Dyn argv path. It bails when hb_stod is
user-defined or external, or when any
function or method calls or references
Main; it then collects Main's parameters,
exempts the one recognised initial
default (an IIf(param == NIL,
DToS(Date()), param) assignment as the
first statement after any SET DATE FORMAT
mask calls, and only with the default
iif/dtos/date/set builtins), lets
retain_readonly_argv drop every parameter
that is written, captured or passed by
reference, and renames the surviving
hb_SToD(param) call sites in Main to the
internal argv name.

## Move

Whole body (span 33, body 31) to
src/mark_stod_argv_dispatch.rs (150
lines); hbc.rs 10,391 -> 10,362 (wrapper
3 lines + 1 mod line). Verbatim modulo a
uniform 4-space dedent, inverse check
0/31 lines different before writing
hbc.rs (move315.py), 0 exempt lines, no
blank lines in the body.

## Verification (~/workspace/hr-gate315/)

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
- Coverage 2,362 probes (42 new p315:
  21 run, 1 runfail, 1 run rc=1, 19
  reject. Run, marked with the
  .Largv_stod_empty label and call
  hbc_stod counts plus exact stdout and
  rc, all mode-invariant measured with
  the before binary in both modes: basic
  one parameter, two parameters, repeated
  reads, second parameter only, LOCAL
  assignment, Year, uppercase, the
  IIf-NIL-DToS(Date()) default (compared
  against DToS(Date()) so the expected
  output is date-independent) with SET
  DATE FORMAT, Set(4, mask) and two SET
  prefixes, default on the second
  parameter, if/while contexts, typed
  hb_SToD in a second function, a method
  present but not calling Main, mixed
  marked+typed, and no-argument hb_SToD;
  unmarked controls typed-only, plain
  SToD and another function's parameter.
  Concat argument runfails BASE/1081;
  CToD on the parameter keeps the Dyn
  limit rc=1. Reject with exact messages:
  user hb_SToD reserved (twice),
  reassigned string/integer, hb_default
  byref, copied alias, generic Dyn, a
  method calling Main, EXTERNAL hb_SToD,
  Date with an argument, default then
  write, shadowed iif/dtos/set/date, late
  default, bad date mask, codeblock
  capture and incremented parameter)
  + 2,320 controls. PASS before/after in
  both modes, logs byte-identical
  (8,028 lines).
- Assembler-identity gate 3,300 programs
  (the round-314 list of 3,258 + 42 p315
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,260 .s instrument, 2,273 .s normal;
  +23 / +23 over round 314's 2,237 /
  2,250: the 19 rejects produce no .s).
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
round 315: 19 git status entries = 1
modified (src/hbc.rs, 10,362 lines;
diff 18 insertions, 300 deletions) + 9
new dispatch modules
(src/fd1_floaty_dispatch.rs,
src/rewrite_field_expr_dispatch.rs,
src/cg_stmts_dispatch.rs,
src/str_dyn_fail_helper_dispatch.rs,
src/validate_persistent_dispatch.rs,
src/cg_sarr_index_dispatch.rs,
src/fd2_scan_float_assigns_dispatch.rs,
src/eval_hints_fn_dispatch.rs,
src/mark_stod_argv_dispatch.rs)
+ 9 notes (rounds 307, 308, 309, 310,
311, 312, 313, 314 and this one). No
commit, no push in this round; the batch
continues locally and push preparation
(transplant onto the then-current remote
HEAD plus full re-verification) happens
at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census315-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them tie at 32 lines:
proc_metadata_needed, cg_data_value and
bare_block_locals, then
lift_thread_blocks at 31.
