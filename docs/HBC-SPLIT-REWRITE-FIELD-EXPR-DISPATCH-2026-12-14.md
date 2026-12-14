# HBC split round 308: rewrite_field_expr whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be), with
round 307 (fd1_floaty) accumulated
uncommitted. No commit, no push, no
rebase/merge. This round accumulates
uncommitted on f1f1a1be in the 307-316
batch.

## Census and choice

Re-measured on the tree after round 307
(hbc.rs 10,610 lines): the pending giants
are emit_asm_inner 3,379, check_stmts 970
and real_main 447 (span to its column-0
close, re-measured; the census script's
string handling skips it). Below them
rewrite_field_expr and cg_stmts are tied
at 37 lines, then validate_persistent and
str_dyn_fail_helper at 36 (census308.py /
census308.log in ~/workspace/hr-gate308/).

Took rewrite_field_expr whole-body first.
cg_stmts is the central statement
dispatcher (13 parameters, twelve
cg_stmt_* module calls, two thread-locals,
the shared-local collect and the
trace/overflow bookkeeping), so its blast
radius is disproportionate for a tied
span; it stays the next candidate.
rewrite_field_expr is separable: it is the
DBF field-name expression rewrite (a bare
undeclared, unshadowed identifier becomes
a dbffieldref call carrying the
FIELD-declared alias when FIELD_MAP has
one), and every other expression arm
recurses into its children. No return, no
break, no continue. Two closures: the
shadows membership test and the FIELD_MAP
read, each capturing only the body local
id, as before. The 23 self-calls resolve
to the hbc.rs wrapper via super::, exactly
as the external call sites in
rewrite_field_stmts_dispatch do (same
arrangement as round 289). Thread-local
audit: FIELD_MAP is only read here, once,
in the Var arm, in the same position; its
declaration stays in hbc.rs and
real_main_prepare still installs the
per-function map before the rewrite.
hbc.rs keeps a 3-line wrapper with the
signature intact, so every caller keeps
calling the wrapper unchanged.

The effect is directly probeable: in a DBF
program each expression arm containing a
field read prints the field value only if
the arm recursed and the Var arm rewrote
it, while declared locals, parameters and
block shadows print their own values.

## Move

Whole body (35 lines; span 37) to new
src/rewrite_field_expr_dispatch.rs (131
lines incl. header); hbc.rs keeps the
3-line wrapper with signature intact plus
one mod line. hbc.rs 10,610 -> 10,577 (-33
net); rewrite_field_expr 37 -> 3.
Verbatim modulo uniform 4-space dedent, 0
exempt lines (no blank, column-0,
backslash-ending, odd-quote or raw-string
lines), inverse check 0/35 different
before writing hbc.rs (move308.py /
move308.log in ~/workspace/hr-gate308/).

## Verification (all measured, gate in ~/workspace/hr-gate308/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical (build logs
  identical except the Finished line).
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force
  and syntactic) before and after; template
  multiset before/after identical (554
  templates, 1,592 occurrences by the
  labels308.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (7,261
  lines): 2,124 probes = 34 new p308 probes
  (29 run, 5 reject; DBF programs with
  FIELD qty, price IN people, qty=7,
  price=3: var with alias / without alias /
  case-insensitive, declared-local,
  parameter and block-shadow guards,
  BlockLit, Bin, Cmp, LAnd/LOr/LNot, Call,
  Index/Index2/Index3, IdxCompound, Set,
  Seq, Send, RefEval-send, second-function
  and method reads without alias, leaves,
  Inc, field assign/read, while and switch
  on the field, unknown-field run-time
  failure; rejects: ArrLit, HashLit value,
  HashLit key, Index4 and field-index
  undefined variable. Markers are the
  call hbc_alloc / hbc_freestr /
  hbc_float_new / hbc_float_release /
  hbc_dfree counts, hbc_dyn, .Ldyn and
  .Ldbffield_ok label counts, plus exact
  stdout, rc and reject text) + 2,090
  controls.
- Assembler-identity gate 3,062 programs
  (the round-307 list of 3,028 + 34 p308
  absolute paths; no program missing on
  disk), 0 differences in both modes (2,115
  .s instrument, 2,127 .s normal;
  +29 / +29 exactly for the new run
  probes over round 307's 2,086 / 2,098).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  2,010 rows, 0 rows false); normal
  2009/2010 (header false, 2,015 lines,
  2,010 rows, only t230_registry_guard
  false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 906d01f7 at
round start (remote-start.log) and
906d01f7 at round end
(remote-end.log) -- it did not move during
this round. No rebase/merge in the
round; nothing upstream was reverted.

Accumulated patch on f1f1a1be after round
308: 5 git status entries = 1 modified
(src/hbc.rs, 10,577 lines; diff 4
insertions, 71 deletions) + 2 new dispatch
modules (src/fd1_floaty_dispatch.rs,
src/rewrite_field_expr_dispatch.rs) + 2
notes (round 307's and this one). No
commit, no push in this round; the batch
continues locally and push preparation
(transplant onto the then-current remote
HEAD plus full re-verification) happens at
batch end.

## Next

Re-measure first. The pending spans
re-measured after this round: real_main
447, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole body
below them is cg_stmts at 37 lines, then
validate_persistent and str_dyn_fail_helper
at 36.
