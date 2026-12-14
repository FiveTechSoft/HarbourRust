# HBC split round 311: validate_persistent whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be), with
rounds 307 (fd1_floaty), 308
(rewrite_field_expr), 309 (cg_stmts) and
310 (str_dyn_fail_helper) accumulated
uncommitted. No commit, no push, no
rebase/merge. This round accumulates
uncommitted on f1f1a1be in the 307-316 batch.

## Census and choice

Re-measured on the tree after round 310
(hbc.rs 10,512 lines; census311.py /
census311.log in ~/workspace/hr-gate311/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
validate_persistent is the largest whole
body at 36 lines, now without a tie, then
cg_sarr_index at 35.

validate_persistent was deferred in round
310 for blast radius (the persistent-root
escape validator run over every function,
two nested recursive fns, eleven free
names). Audited in full this round, it
separates cleanly whole-body, so it is
taken: the two nested fns ex and walk are
fn items (they cannot capture; the root
set arrives as a parameter), recursive
only through each other and themselves;
seven closures capture only body locals
(f, roots, id); two returns, both inside
moved code (the closure in ex's Call arm
and walk's Err return), no
break/continue; no thread-local or static
is touched directly -- the shared state
(module_static kind, root
params/positions) is reached through the
same helper calls, in the same order and
number, whose declarations stay in
hbc.rs. One call site (real_main_prepare,
once per function) and its import are
untouched via the 3-line wrapper with the
signature intact.

What it does: collects the persistent
roots of one function -- NIL-initialized
STATICs that are not module Obj/RefDyn
statics, plus the root parameters
discovered for it -- then walks every
statement (nested ex/walk) rejecting any
use that would let a whole root escape,
alias or be borrowed: scalar/index uses,
printing the whole root, root-to-root
assignment, ArrSet on a root, and byref
at a root position (or hb_threadonce)
stay allowed; anything else that mentions
a root is the named persistent error,
with the statement line. Free names via
super::: the types Func, Stmt, Expr and
Ty; the module module_static; and the fns
root_param, root_position, is_builtin,
expr_mentions, stmt_mentions and
stmt_line.

## Move

Whole body (34 lines; span 36) to new
src/validate_persistent_dispatch.rs (152
lines incl. header); hbc.rs 10,512 ->
10,480 (-32 net); validate_persistent
36 -> 3. Verbatim modulo uniform 4-space
dedent, 0 exempt lines (no blank,
backslash-ending, odd-quote or raw-string
lines in the body), inverse check 0/34
different before writing hbc.rs
(move311.py / move311.log in
~/workspace/hr-gate311/).

## Verification (all measured, gate in ~/workspace/hr-gate311/)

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
  occurrences by the labels311.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (7,548
  lines): 2,208 probes = 34 new p311
  probes (15 run, 19 reject; scalar/
  index/print-whole/root-to-root/
  two-roots/call-scalar/root-param/
  inc-index/if-while-for/switch/
  binop-cmp/local-ret/assign-nil uses
  run, whole-root escape to local/
  return/cmp/hash/arrlit/call/callstmt/
  set/arrset/binop/inc/foreach/try and
  nested if/while/for/switch/second-fn/
  root-param rejects with the exact
  persistent message and statement line;
  no-static, non-NIL static and
  module-static controls. Markers are the
  hbc_static slot definition count, the
  persistent cleanup call, the persistent
  release definition and call counts and
  the static-slot lea count, plus exact
  stdout and rc; all markers
  mode-invariant, measured with the
  before binary in both modes) + 2,174
  controls.
- Assembler-identity gate 3,146 programs
  (the round-310 list of 3,112 + 34 p311
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,174 .s instrument, 2,187 .s normal;
  +15 / +15 over round 310's 2,159 /
  2,172: the 19 rejects produce no .s).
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
round 311: 11 git status entries = 1
modified (src/hbc.rs, 10,480 lines;
diff 10 insertions, 174 deletions) + 5
new dispatch modules
(src/fd1_floaty_dispatch.rs,
src/rewrite_field_expr_dispatch.rs,
src/cg_stmts_dispatch.rs,
src/str_dyn_fail_helper_dispatch.rs,
src/validate_persistent_dispatch.rs) + 5
notes (rounds 307, 308, 309, 310 and
this one). No commit, no push in this
round; the batch continues locally and
push preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census311-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
body below them is cg_sarr_index at 35
lines, then mark_stod_argv,
fd2_scan_float_assigns and eval_hints_fn
tied at 33.
