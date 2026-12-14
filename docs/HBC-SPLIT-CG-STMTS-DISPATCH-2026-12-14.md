# HBC split round 309: cg_stmts whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be), with
rounds 307 (fd1_floaty) and 308
(rewrite_field_expr) accumulated
uncommitted. No commit, no push, no
rebase/merge. This round accumulates
uncommitted on f1f1a1be in the 307-316
batch.

## Census and choice

Re-measured on the tree after round 308
(hbc.rs 10,577 lines; census309.py /
census309.log in ~/workspace/hr-gate309/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
cg_stmts at 37 lines is now the largest
whole body without a tie, then
validate_persistent and str_dyn_fail_helper
at 36, cg_sarr_index at 35.

Round 308 deferred cg_stmts for blast
radius disproportionate to a tied span.
Audited in full this round, it is
separable cleanly with the whole-body
pattern, so it is taken: the central
statement dispatcher, 13 parameters, 17
match arms calling 16 cg_stmt_* modules
(the asize/ains/adel module twice: the
Dyn-guarded ASize arm and the AIns/ADel
arm; the round-308 note's "twelve
cg_stmt_* module calls" undercounted),
the shared-local collect emitted before
every statement when shared_local is
active, and the trace/overflow
bookkeeping: the previous statement's
overflow entry is closed at the top of
the next iteration and after the loop
(the `open` flag), traced statements get
trace_location with the fname split at
"__br", and every statement sets
CUR_STMT_LINE and pushes its OVF_SITES
entry (None when traced, Some with
name/line when not). No return, no break,
no continue in code (the word `continue`
appears only in the opening comment).
Three closures (CUR_STMT_LINE set,
OVF_SITES push, ASize Dyn guard env
test), each capturing only parameters
and body locals. Thread-locals
CUR_STMT_LINE and OVF_SITES are touched
once each per statement in the original
order; declarations stay in hbc.rs,
access via super::. Mutual recursion is
unchanged: the cg_stmt_* arm modules
call the hbc.rs cg_stmts wrapper for
nested bodies, as does every other
caller, so no call site anywhere is
touched. hbc.rs keeps a 3-line wrapper
with the signature intact plus one mod
line.

## Move

Whole body (35 lines; span 37) to new
src/cg_stmts_dispatch.rs (149 lines incl.
header); hbc.rs 10,577 -> 10,544 (-33
net); cg_stmts 37 -> 3. Verbatim modulo
uniform 4-space dedent, 0 exempt lines
(no blank, column-0, backslash-ending,
odd-quote or raw-string lines), inverse
check 0/35 different before writing
hbc.rs (move309.py / move309.log in
~/workspace/hr-gate309/).

## Verification (all measured, gate in ~/workspace/hr-gate309/)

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
  occurrences by the labels309.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (7,361
  lines): 2,149 probes = 25 new p309
  probes (all run; sequence/order and
  open-close overflow bookkeeping,
  traced vs untraced overflow stubs
  (.Lovs / jo / jmp hbc_static_overflow),
  shared-local collect per statement
  (call hbc_sarr_collect x6), trace
  strings (.Lstr counts), and the 17
  match arms: send/selfset, print/ret/
  switch, if/while, for with exit/loop,
  foreach, foreach-multi, try/catchbind/
  break, memvar, assign, aadd,
  asize-dyn guard, ains/adel, afill,
  asize-sub, hash (hset/hmerge/hdel/
  hcopy/hdelat/hsetcasematch/hclear),
  arrset nested; nested recursion,
  block branch, second function,
  single-statement and empty bodies.
  Markers are the call hbc_alloc /
  hbc_freestr / hbc_float_new /
  hbc_float_release / hbc_dfree /
  hbc_sarr_collect counts, hbc_dyn,
  .Ldyn, .Lovs, jo .Lovs, jmp
  hbc_static_overflow and .Lstr label
  counts, plus exact stdout and rc;
  all markers mode-invariant, measured
  with the before binary in both modes)
  + 2,124 controls.
- Assembler-identity gate 3,087 programs
  (the round-308 list of 3,062 + 25 p309
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,140 .s instrument, 2,152 .s normal;
  +25 / +25 exactly for the new run
  probes over round 308's 2,115 / 2,127).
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
round 309: 7 git status entries = 1
modified (src/hbc.rs, 10,544 lines;
diff 6 insertions, 106 deletions) + 3
new dispatch modules
(src/fd1_floaty_dispatch.rs,
src/rewrite_field_expr_dispatch.rs,
src/cg_stmts_dispatch.rs) + 3 notes
(rounds 307, 308 and this one). No
commit, no
push in this round; the batch continues
locally and push preparation (transplant
onto the then-current remote HEAD plus
full re-verification) happens at batch
end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census309-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them are validate_persistent
and str_dyn_fail_helper tied at 36
lines, then cg_sarr_index at 35.
