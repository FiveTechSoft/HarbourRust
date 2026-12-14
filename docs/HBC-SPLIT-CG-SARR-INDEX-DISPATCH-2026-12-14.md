# HBC split round 312: cg_sarr_index whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be), with
rounds 307 (fd1_floaty), 308
(rewrite_field_expr), 309 (cg_stmts), 310
(str_dyn_fail_helper) and 311
(validate_persistent) accumulated
uncommitted. No commit, no push, no
rebase/merge. This round accumulates
uncommitted on f1f1a1be in the 307-316 batch.

## Census and choice

Re-measured on the tree after round 311
(hbc.rs 10,480 lines; census312.py /
census312.log in ~/workspace/hr-gate312/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
cg_sarr_index is the largest whole body at
35 lines, no tie, then mark_stod_argv,
fd2_scan_float_assigns and eval_hints_fn
tied at 33.

Audit: no return, break or continue; the
two for loops (over the leading index
slice and the register table) move whole.
No closures, no nested fns, no recursion.
No thread-local or static is touched
directly -- the shared state (the root
binding, Dyn-ness of the indices) is
reached through the same helper calls
(cg_sarr_root, expr_ty::expr_ty, cg_expr),
in the same order and number, whose
declarations stay in hbc.rs. Five
production call sites keep calling the
hbc.rs wrapper with name and signature
exact, so the callers are unchanged: the
Index2, Index3 and Index4 shared-array
arms in cg_index_builtins, and the
AClone/ATail shared-local cell arms in
cg_array_builtins (one to four index
levels).

What it does: the S4 shared module array
multi-level read. The indices evaluate
left to right, each once with its effects
(a Dyn index converted through
hbc_dyn_to_i64), the leading ones pushed
below the last; then the root loads with
its tag-16 guard (cg_sarr_root: the module
static's shared .data label, or the local
alias slot), each level bounds-checks
against the object length before moving
down and guards the child cell's tag 16,
and the final cell's borrowed pair is left
in rax/rdx. Out of range at any level is
the clean bound error (numeric labels
81/82, each user emits its own); a
non-array child is the type error. Free
names via super::: the types Expr,
CgLocal, Sig, Target and Ty; the module
expr_ty; and the fns cg_expr and
cg_sarr_root.

## Move

Whole body (33 lines; span 35) to new
src/cg_sarr_index_dispatch.rs (144 lines
incl. header); hbc.rs 10,480 -> 10,449
(-31 net); cg_sarr_index 35 -> 3. Verbatim
modulo uniform 4-space dedent, 0 exempt
lines (no blank, backslash-ending,
odd-quote or raw-string lines in the
body), inverse check 0/33 different before
writing hbc.rs (move312.py / move312.log
in ~/workspace/hr-gate312/).

## Verification (all measured, gate in ~/workspace/hr-gate312/)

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
  occurrences by the labels312.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (7,662
  lines): 2,238 probes = 30 new p312
  probes (27 run, of which 8 run-fail
  rc=1, and 3 reject; 2/3/4-level
  module-STATIC reads, Dyn leading/last/
  all indices, int-var and expr indices,
  string and mixed bool/NIL/int cells,
  second fn, nested loop, store-then-read,
  rebuild, shared-local alias root and
  arith/cmp consumers run; bound
  first/second/zero/neg/three-mid/
  four-last and non-array child at level
  2/3 fail rc=1 with the bound/type error
  on stdout; five levels and string/float
  index reject; Len, local nested array
  and whole-array controls emit no marker.
  Markers are the per-level bounds-check
  and child-load sequences only this fn
  emits (cmp (%r11), %rcx/%rdx/%rsi with
  jg 81f and mov 8(%rcx/%rdx/%rsi), %r11)
  plus the hbc_dyn_to_i64 call count, and
  exact stdout and rc; all markers
  mode-invariant, measured with the
  before binary in both modes) + 2,208
  controls.
- Assembler-identity gate 3,176 programs
  (the round-311 list of 3,146 + 30 p312
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,201 .s instrument, 2,214 .s normal;
  +27 / +27 over round 311's 2,174 /
  2,187: the 3 rejects produce no .s).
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
round 312: 13 git status entries = 1
modified (src/hbc.rs, 10,449 lines;
diff 12 insertions, 207 deletions) + 6
new dispatch modules
(src/fd1_floaty_dispatch.rs,
src/rewrite_field_expr_dispatch.rs,
src/cg_stmts_dispatch.rs,
src/str_dyn_fail_helper_dispatch.rs,
src/validate_persistent_dispatch.rs,
src/cg_sarr_index_dispatch.rs) + 6
notes (rounds 307, 308, 309, 310, 311
and this one). No commit, no push in
this round; the batch continues locally
and push preparation (transplant onto
the then-current remote HEAD plus full
re-verification) happens at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census312-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them are mark_stod_argv,
fd2_scan_float_assigns and eval_hints_fn
tied at 33 lines, then proc_metadata_needed,
cg_data_value and bare_block_locals tied
at 32.
