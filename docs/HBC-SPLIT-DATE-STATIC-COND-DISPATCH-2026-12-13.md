# HBC split round 293: date_static_cond whole body (2026-12-13)

Local only, on 197e71f (push-prep6; rounds 278-291
already in remote as 4fd2940 over b7cbb2e, tree
identical) plus the uncommitted round 292. No
commit, no push, no rebase/merge. Rounds
accumulate uncommitted on 197e71f until Antonio
asks for the push directly in chat.

## Study and choice

Re-measured on the current tree: date_static_cond
46 (one-line signature, 44-line body, closing
brace), cg_sarr_store also 46, real_main 407,
check_stmts 970, emit_asm_inner 3,379 -- the
pending three unchanged from the round-292 note.
Took date_static_cond whole-body, the round-292
candidate: it is a pure predicate (no thread-local,
no static, no side effect) where cg_sarr_store is
codegen with label allocation, so the pure one
goes first and cg_sarr_store is the round-294
candidate.

Audit: two function-level returns (the NIL and
ValType comparison decisions) plus one return
inside the vt_letter closure; no break, no
continue. The date_var closure captures env and
vt_letter captures date_var; both move together.
The body recurses three times (the LNot arm and
both sides of the comparison tail); the recursive
calls still resolve to the hbc.rs wrapper,
imported via super::, which delegates to the
dispatch module, so the recursion shape is
unchanged (round-262 apply_moves precedent).
Three production call sites, all in
check_stmt_ret_for (the If arm's static-date-guard
fold: two-branch check failure, poisoned merge,
merge error); hbc.rs keeps the 3-line wrapper
with signature intact, so the caller is unchanged.
No unit test calls it directly.

The span decides whether an If guard's truth is
fixed by a statically date-typed variable: a bare
logical literal; negation, recursively;
HB_ISNUMERIC / HB_ISARRAY of a date variable,
constantly false; a date variable compared to NIL,
never equal (unequal under the Ne operators,
undecided under any other); a ValType(date)
comparison against a letter, in either operand
order, decided by the letter being D; and a
comparison of two recursively decided
sub-conditions under Eq/EqEq/Ne. Everything else
is undecided (None) and the caller keeps the
two-branch check. No thread-local or static is
read or written. Free names via super::: types
CmpOp, Expr, Local and Ty, fns date_static_cond
(the wrapper, for the recursion) and is_builtin.

## Move

Whole body (44 lines; span 46) to new
src/date_static_cond_dispatch.rs (147 lines incl.
header); hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line. hbc.rs 11,138
-> 11,096 (-42 net); date_static_cond 46 -> 3.
Verbatim modulo uniform 4-space dedent, 1 exempt
line (the blank line between the HB_ISNUMERIC /
HB_ISARRAY arm and the comparison arm, moved
byte-exact), inverse check 0/44 different before
writing hbc.rs (move293.py).

## Verification (all measured, gate in ~/workspace/hr-gate293/)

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
  logs byte-identical (6,001 lines): 1,758 probes
  = 30 new p293 static-date-guard probes (23 run,
  each an If whose dead branch assigns a string to
  a date-typed out so only the fold compiles it,
  printing the fixed date 12/06/26 with a unique
  tag and one hbc_fn_f293 call: HB_ISNUMERIC,
  HB_ISARRAY, date == NIL / NIL == date / date =
  NIL, ValType == "N" / == "DD" / != "D",
  .NOT. HB_ISDATE, HB_ISNIL, the two-predicate
  !=, predicate == .T., double negation -- all
  decided false -- and .NOT. HB_ISNUMERIC,
  date != NIL / NIL != date / date # NIL,
  ValType == "D" / "D" == ValType, HB_ISDATE,
  predicate == .F., the two-predicate ==,
  ValType != "N" -- all decided true, live branch
  first; 7 reject: date < NIL, ValType < "E",
  predicate .AND. .T. and .NOT. (date < NIL) stay
  undecided so the dead-branch type mismatch
  surfaces, HB_ISNUMERIC / ValType over a date
  expression stay unmeasured, and a bare .F.
  literal guard keeps the two-branch check) +
  1,728 controls. No control expectation needed
  re-measuring this round.
- Assembler-identity gate 2,623 programs (the
  round-292 list of 2,593 + 30 p293 absolute
  paths), 0 differences in both modes (1,791 .s
  instrument, 1,801 normal, each +23 exactly for
  the new run probes over round 292's 1,768 /
  1,778; gate trees 9,660 / 9,670 files per side,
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

Accumulated patch on 197e71f after round 293:
5 git status entries = 1 modified (src/hbc.rs,
11,096 lines; diff 4 insertions, 90 deletions) +
2 new dispatch modules + 2 notes (rounds 292 and
293).
No commit, no push.

## Next

Re-measure first; the next whole-body candidate
seen this round is cg_sarr_store 46 (codegen,
four call sites in cg_stmt_arrset, label
allocation via fresh_lbl); real_main 407,
check_stmts 970 (enum-observe) and emit_asm_inner
3,379 remain pending.
