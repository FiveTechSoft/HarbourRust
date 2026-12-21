# HBC split round 389: fd1_final_check whole body (2026-12-20)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f) plus the uncommitted
round-387 and round-388 splits. No commit, no push, no
rebase/merge. This is the THIRD round of the 387-396 batch
(3 of 10): the batch accumulates uncommitted in local, and
push preparation comes at batch close (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to
be told. Round 390 is not started by this round; the
coordinator chains it.

Remote HEAD dc08a72 by ls-remote at the start and dc08a72
by ls-remote at the end. Nothing was rebased, merged or
reverted. One incident: the verify run was killed by a
runtime restart during the coverage-after shards (cargo
test, bytecheck, labels and both assembler gates had
already completed and are recorded in verify389.log); the
truncated shard logs are preserved in
~/workspace/hr-gate389/truncated-restart1/, no figure was
taken from them, the tree was verified intact (hbc.rs
9,272 lines, 6 git status entries before this note) and
the coverage-after run was repeated from scratch, then
the two manifests were run.

## Census and choice

Re-measured on the round-388 tree (hbc.rs 9,281 lines;
census389.log in ~/workspace/hr-gate389/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, above four
bodies at 13. fd1_final_check goes next as the smallest
blast radius of the 13 tie: no arguments, no labels
minted and no asm emitted of its own, one production
caller (in real_main, after pass1), and its only effects
are the fixpoint write to FD1_OPEN and the Ok/Err verdict
over the three thread-locals it reads (FD2_DEPS,
FD1_OPEN, FD1_PENDING). compute_int_only writes four
thread-locals the checker reads program-wide (FD1_OPEN,
FD1_PENDING, FD2_DEPS, INT_ONLY_DATA) and dereferences
raw store pointers under unsafe; cg_dyn_string_unary
emits asm with fresh labels. Of the other 13s:
trace_location and cg_dyn_substr emit asm (trace_location
also writes TRACE_LINE and reads three more
thread-locals, with seven production callers);
first_nested_counter is indented one space, not four, so
the uniform dedent does not apply verbatim.

What it does: closes the FD1 covered-LIMIT rule after
inference. FD1_OPEN arrives seeded by compute_int_only
(non-integer INIT, method names) and by fd1_note_store
(non-integer typed stores that are not Dyn +,-,* over
DATA reads); FD2_DEPS holds (name, members read) for
those Dyn arithmetic stores; FD1_PENDING holds
deduplicated (line, op, name) for non-int-only members
read on a +,-,* Dyn side outside a Dyn-aware consumer.
The body propagates openness through FD2_DEPS to a
fixpoint, sorts the pending tuples by (line, op, name)
and returns Err naming the first pending member that is
open, else Ok; the caller prints the error and exits 1.
Measured bounds, kept as they are: openness travels one,
two and three dep hops, in either store order, through
diamonds, cycles with an open seed and cross-class Send
stores, and a dep store in a never-called method still
propagates, as does a direct open store after the use,
inside an IF or a loop; a closed dep chain or cycle with
no open seed runs, as do pending members whose only
stores are integer typed; an open member that is never
pending (printed, or under %) passes; the reported entry
is the first open one in (line, op, name) order, so an
earlier line beats a smaller name, a closed pending
entry is skipped, and statements separated by ';' are
attributed successive lines, so the first attributed line
wins whatever the op; the member name is reported
lowercased; a string INIT rejects with no float source
anywhere; a NIL member with no INIT is closed by syntax
and fails at run time, as does a closed dep chain over
one.

## Audit

Five closures (the four thread-local with() calls and the
any() predicate), one return (the Err arm), one break
(the fixpoint loop), no continue, no unsafe and no
recursion; FD2_DEPS is read once, FD1_OPEN twice (the
fixpoint write and the snapshot read) and FD1_PENDING
once, all via the same use super:: line, in the same
order and number of uses. Nothing else is read from or
written to any thread-local or static by the body itself.
No blank lines, no comment lines, and the only literal
is the one-line rejection message, so no string-content
line is exempt from the dedent (the round-379 lesson
checked before moving).

DESIGN (whole body as one helper): the fixpoint
propagation and the sorted pending verdict are one
decision over the same three thread-locals; splitting
them would publish a propagation whose caller could no
longer tell a closed pending member from an
unpropagated one. The whole-body input is already
exactly the caller's: no arguments in, the Ok/Err
verdict out.

EQUIVALENCE: the same deps are folded into the same open
set to the same fixpoint, the same pending tuples are
sorted the same way, and the same first open entry
yields the same Err text, exactly as before.

## Move

Span 13 lines, body 11, moved verbatim modulo a uniform
four-space dedent to src/fd1_final_check_dispatch.rs (160
lines with header), 0 lines exempt. Inverse check 0/11
lines different, run before writing hbc.rs
(move389.py). hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line: 9,281 -> 9,272
lines. Batch total so far: 9,299 -> 9,272 lines.
Accumulated against ff8a6203: +6/-33 tracked, 6 git
status entries before this note (M src/hbc.rs + 3
dispatch modules + 2 notes; this note makes 7: M
src/hbc.rs + 3 modules + 3 notes).

## Verification

Evidence in ~/workspace/hr-gate389/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, after); labels389.py multiset
  identical before/after (554 templates, 1,592
  occurrences by its own pattern).
- Coverage: 6,162 probes (52 new p389: 12 run, 32
  reject, 2 runfail, 2 winplain, 2 machoplain, 1
  winreject, 1 machoreject) PASS before/after in both
  modes, logs 20,125 lines each (4 parallel shards
  merged to the exact sequential log), byte-identical
  (the known p323-memvarnum-dbf stdout flake did not
  appear this round; both logs PROBE389 OK). The first
  after run was killed by a runtime restart and
  repeated from scratch (see above).
- Assembler-identity gate: 7,060 programs, 0
  differences in both modes, 4,767 .s instrument /
  4,929 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Batch state and next candidates

Batch 387-396 is at 3 of 10: concat_operand_vars,
fd1_data_read and fd1_final_check, whole-body dispatch
splits fully verified in their rounds, accumulated
uncommitted on ff8a6203. No commit, no push, no round
390 started here; the coordinator chains the next round,
and push preparation comes at batch close.

Re-measured after this round (census389-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above three at 13 (trace_location,
first_nested_counter, cg_dyn_substr); giants
emit_asm_inner 3,379, check_stmts 970, real_main 628.
The chain chooses; nothing is queued.
