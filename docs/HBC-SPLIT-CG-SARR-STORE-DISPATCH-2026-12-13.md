# HBC split round 294: cg_sarr_store whole body (2026-12-13)

Local only, on 197e71f (push-prep6; rounds 278-291
already in remote as 4fd2940 over b7cbb2e, tree
identical) plus the uncommitted rounds 292-293. No
commit, no push, no rebase/merge. Rounds
accumulate uncommitted on 197e71f until Antonio
asks for the push directly in chat.

## Study and choice

Re-measured on the current tree: cg_sarr_store
46 (one-line signature, 44-line body, closing
brace), real_main 407, check_stmts 970,
emit_asm_inner 3,379 -- the pending three
unchanged from the round-293 note. Took
cg_sarr_store whole-body, the round-293
candidate; collect_blocks_stmts 44 is the next
whole-body candidate seen this round.

Audit: no return, no break, no continue, no
closure, no recursion. fresh_lbl is called
exactly once, first in the body, so label
allocation order and numbering are unchanged.
No thread-local or static is touched directly;
shared_local::screen_value and the two
shared_local::active reads (the aux push/pop
guard for the shared-local path) run in the same
order and number through the same sibling
module. Four production call sites, all in
cg_stmt_arrset (the ArrSet, ArrSet2, ArrSet3 and
ArrSet4 shared-array arms, one to four index
levels); hbc.rs keeps the 3-line wrapper with
signature intact, so the caller is unchanged.
No unit test calls it directly.

The span is the S4 shared module array
multi-level store: the RHS evaluates first
(tagged, strings cloned to owned tag-4, a
borrowed Dyn boundary-cloned, screened for the
shared-local path), then the leading indices
left to right (Dyn indices converted) and the
last index, then the root is loaded, so a RHS
that grows or replaces the array is seen by the
store. Every level bounds checks against the
count word and guards the child cell's tag 16;
the final cell's old payload is released (float,
then an owned tag-4 string; a tag-16 payload is
registry-owned, never freed here) and the new
pair lands; out of range at any level is the
clean bound error. Free names via super::: types
CgLocal, Expr, Sig, Target and Ty, fns
cg_data_value, cg_expr, cg_sarr_root and
fresh_lbl, sibling modules expr_ty and
shared_local.

## Move

Whole body (44 lines; span 46) to new
src/cg_sarr_store_dispatch.rs (143 lines incl.
header); hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line. hbc.rs 11,096
-> 11,054 (-42 net); cg_sarr_store 46 -> 3.
Verbatim modulo uniform 4-space dedent, 0 exempt
lines, inverse check 0/44 different before
writing hbc.rs (move294.py).

## Verification (all measured, gate in ~/workspace/hr-gate294/)

- Build release OK (touch src/*.rs full rebuild),
  9 warnings before and after, warning lists
  identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B
  byte-exact in both modes (instrument and normal).
- Label audit 553 templates, 1,645 occurrences, 0
  collisions (brute-force and syntactic); template
  multiset before/after identical.
- Coverage PASS before and after in both modes,
  logs byte-identical (6,077 lines): 1,780 probes
  = 22 new p294 shared-array store probes (16 run,
  each with .Lsb/.Lsnf label-def markers counted
  per store: one/two/three/four index levels,
  string/logical/NIL overwrite of string cells,
  Dyn leading and last indices, Dyn RHS, RHS
  before index effect order, root rebuilt by the
  RHS, shared-local alias store, loop overwrite,
  string-var and logical RHS, store from another
  function, and three runtime errors -- bound
  high, bound zero at level two, non-array child
  -- each rc 1; 6 reject: float, array, concat
  and date RHS, string index, five index levels)
  + 1,758 controls. No control expectation needed
  re-measuring this round.
- Assembler-identity gate 2,645 programs (the
  round-293 list of 2,623 + 22 p294 absolute
  paths), 0 differences in both modes (1,807 .s
  instrument, 1,817 normal, each +16 exactly for
  the new run probes over round 293's 1,791 /
  1,801; gate trees 9,742 / 9,752 files per side,
  0 diffs).
- Manifest instrument 2010/2010 (header instrument
  true, results.tsv 2,015 lines, 2,010 rows true);
  normal 2009/2010 (header false, 2,015 lines,
  2,009 rows true, only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 4fd2940 at round start,
4fd2940 at round end -- it did not move during the
round. No rebase/merge in the round; nothing
upstream was reverted.

Accumulated patch on 197e71f after round 294:
7 git status entries = 1 modified (src/hbc.rs,
11,054 lines; diff 6 insertions, 134 deletions) +
3 new dispatch modules + 3 notes (rounds 292,
293 and 294).
No commit, no push.

## Next

Re-measure first; the next whole-body candidate
seen this round is collect_blocks_stmts 44
(statement walk collecting codeblocks, recursive,
one production call site in cg_func_dispatch);
real_main 407, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379 remain pending.
