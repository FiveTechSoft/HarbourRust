# HBC split round 387: concat_operand_vars whole body (2026-12-20)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f). No commit, no push, no
rebase/merge. This is the FIRST round of the 387-396 batch
(1 of 10): the batch accumulates uncommitted in local, and
push preparation comes at batch close (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told. Round 388 is not started by this round; the
coordinator chains it.

Remote HEAD dc08a72 by ls-remote at the start and dc08a72
by ls-remote at the end. Nothing was rebased, merged or
reverted. One incident: the verify run was killed by a
runtime restart during the coverage-after shards (cargo
test, bytecheck, labels and both assembler gates had
already completed and are recorded in verify387.log); the
truncated shard logs are preserved in
~/workspace/hr-gate387/truncated-restart1/, no figure was
taken from them, the tree was verified intact (hbc.rs
9,290 lines, 2 git status entries before this note) and
the coverage-after run was repeated from scratch, then
the two manifests were run. The trial expectations were
adjusted to measured bounds before the coverage runs (see
below), which is measurement, not an incident.

## Census and choice

Re-measured on the ff8a6203 tree (hbc.rs 9,299 lines;
census387.log in ~/workspace/hr-gate387/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, above six
bodies at 13. concat_operand_vars goes next as the
smallest blast radius of the 13 tie: a pure expression
traversal with no thread-local, no labels minted, no asm
emitted and no mutation except pushes into the caller's
Vec; its one production caller (collect_concat_operands,
on the Bin('+') arm only, itself a dispatch module since
round 386 importing this name from super::) keeps the
wrapper with name and signature exact, so no caller
changes. compute_int_only writes four thread-locals
the checker reads program-wide (FD1_OPEN, FD1_PENDING,
FD2_DEPS, INT_ONLY_DATA) and dereferences raw store
pointers under unsafe; cg_dyn_string_unary emits asm with
fresh labels. Of the other 13s: trace_location and
cg_dyn_substr emit asm (trace_location also writes
TRACE_LINE and reads three more thread-locals, with seven
production callers); fd1_final_check writes FD1_OPEN and
reads FD2_DEPS/FD1_PENDING; fd1_data_read calls type_expr,
which mutates env/sigs; first_nested_counter is indented
one space, not four, so the uniform dedent does not apply
verbatim.

What it does: gathers the variables of one '+' operand
subtree for the arena-eligibility guard scan (hbc_strcat
frees its owned operands, so a routed slot may never be a
direct concat operand). A Var pushes its name; a Call,
Str, Int or Log contributes nothing (a call result is a
fresh temporary); Bin/Cmp, LNot/Index, IdxCompound,
LAnd/LOr and Seq recurse into their subtrees; every other
shape falls back to free_vars. Measured bounds, kept as
they are: a concat inside a Call argument of a '+' operand
(Upper(s + "c") + "d", or a[Len(s + "c")] as a numeric
operand) does not gather s, so s stays arena-eligible
(hbc_arena_ok markers for s present), while the same s as
a direct Var operand, nested under Bin, or mentioned
under Cmp/LNot/LAnd/LOr inside a Seq operand is gathered
and the arena moves to the result slot or stays off; an
inline string assignment operand ((t := s) + "c"), string
array literals and string arguments to user functions or
methods are rejected by the checker before this scan
matters; macho emits no arena markers at all, windows
does.

## Audit

No closures (the five '|' are match alternation), no
return, break, continue or unsafe in the body (the Seq
arm's for loop has no break or continue); nothing is
read from or written to any thread-local or static. The
eight recursive calls keep the wrapper name
concat_operand_vars via use super::, so the recursion
goes through the wrapper exactly as before; free_vars
is called once, on the fallback arm only, and Expr is
named 13 times, all via the same use super:: line, in
the same order and number of uses. No blank lines, no
comment lines, and the body has no literals at all, so
no string-content line is exempt from the dedent (the
round-379 lesson checked before moving).

DESIGN (whole body as one helper): the gathering arms
and the free_vars fallback are one verdict over one
operand subtree; splitting them would publish a partial
gather whose caller could no longer tell a gathered
operand from an unscanned shape. The whole-body input is
already exactly the caller's: operand expression in,
gathered names out through the Vec.

EQUIVALENCE: the same operand subtree is walked by the
same arms in the same order, gathering the same names,
so the same arena eligibility and the same codegen are
taken, exactly as before.

## Move

Span 13 lines, body 11, moved verbatim modulo a uniform
four-space dedent to
src/concat_operand_vars_dispatch.rs (151 lines with
header), 0 lines exempt. Inverse check 0/11 lines
different, run before writing hbc.rs (move387.py). hbc.rs
keeps the 3-line wrapper with signature intact plus one
mod line: 9,299 -> 9,290 lines. Batch total so far:
9,299 -> 9,290 lines. Accumulated against ff8a6203:
+2/-11 tracked, 2 git status entries before this note (M
src/hbc.rs + 1 dispatch module; this note makes 3: M
src/hbc.rs + 1 module + 1 note).

## Verification

Evidence in ~/workspace/hr-gate387/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, after); labels387.py
  multiset identical before/after (554 templates,
  1,592 occurrences by its own pattern).
- Coverage: 6,056 probes (45 new p387: 30 run,
  9 reject, 3 winplain, 3 machoplain) PASS
  before/after in both modes, logs 19,825 lines each (4
  parallel shards merged to the exact sequential log),
  byte-identical; the p323-memvarnum-dbf flake did not
  fire. The first after run was killed by a runtime
  restart and repeated from scratch (see above).
- Assembler-identity gate: 6,954 programs, 0
  differences in both modes, 4,715 .s instrument /
  4,877 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Batch state and next candidates

Batch 387-396 is at 1 of 10: concat_operand_vars, a
whole-body dispatch split fully verified in its round,
accumulated uncommitted on ff8a6203. No commit, no push,
no round 388 started here; the coordinator chains the
next round, and push preparation comes at batch close.

Re-measured after this round (census387-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above five at 13 (trace_location,
first_nested_counter, fd1_final_check, fd1_data_read,
cg_dyn_substr); giants emit_asm_inner 3,379,
check_stmts 970, real_main 628. The chain chooses;
nothing is queued.
