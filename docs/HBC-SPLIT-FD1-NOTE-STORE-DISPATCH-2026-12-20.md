# HBC split round 395: fd1_note_store whole body (2026-12-20)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f) plus the uncommitted
round-387 to round-394 splits. No commit, no push, no
rebase/merge. This is the NINTH round of the 387-396 batch
(9 of 10): the batch accumulates uncommitted in local, and
push preparation comes at batch close (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to
be told. Round 396 is not started by this round; the
coordinator chains it.

Remote HEAD dc08a72 by ls-remote at the start
(remote-start.log) and dc08a72 by ls-remote at the end
(remote-end.log). Nothing was rebased, merged or reverted.
Incidents: the first agent died by a runtime restart
(restart drain) during verify395.sh, after build, cargo
test, fixtures, labels and both assembler gates had
completed and been logged; it died in the coverage-after
run, leaving four truncated after-shards (1,633-1,787
lines). A continuation agent re-verified the tree and the
move independently (inverse and exact reconstruction
against before-tree), preserved the truncated shards in
~/workspace/hr-gate395/truncated-restart1/ with no figure
taken from them, re-ran coverage-after from zero with the
same 4-shard layout, and ran both manifests complete.
No piece was closed on the dead agent's word alone: every
logged piece was read back from disk.

## Census and choice

Re-measured on that tree (hbc.rs 9,230
lines; census395.log in
~/workspace/hr-gate395/): below the
pending giants emit_asm_inner 3,379,
check_stmts 970 and real_main 628,
compute_int_only stands alone at 27,
cg_dyn_string_unary alone at 14,
trace_location alone at 13, above two
bodies at 12. fd1_note_store goes next
as the smaller blast radius of the 12
tie: no asm emitted, no labels minted,
two production callers, and its only
effects are the take of FD2_CUR_DEPS,
the FD2_DEPS push for a Dyn arithmetic
store and the FD1_OPEN insert for a
non-integer typed store. The other 12,
cg_aview_cell, emits asm (index
evaluation, stack spill, hbc_aview_get)
for four callers in dispatch modules
and allocates scratch through
aview_scratch; trace_location (13)
emits asm, writes TRACE_LINE, reads
four more thread-locals and has seven
callers; cg_dyn_string_unary (14)
emits asm with fresh labels;
compute_int_only (27) writes four
thread-locals the checker reads
program-wide and dereferences raw
store pointers under unsafe.

What it does: notes one typed store
into DATA member lname (already
lowercased by both callers) for the
FD1 covered-LIMIT rule. It first takes
FD2_CUR_DEPS, which fd2_set_deps set
just before the call (Some(members
read) exactly for a +,-,* tree over
integer leaves and DATA reads, None
otherwise, and cleared on the
check_data_value error path of the
send-set caller, so deps never leak
into the next store). An INT_ONLY_DATA
member returns at once, deps
discarded. A Dyn typed store with deps
pushes (lname, deps) to FD2_DEPS and
returns: the member is open only if a
member it reads is (fd1_final_check
propagates). Any other store whose
type is not I64 or Bool and whose
expression is not literal NIL inserts
lname into FD1_OPEN. Measured bounds,
kept as they are: integer, negative
integer, I64 variable, I64 arithmetic,
I64 parameter, Bool literal/variable/
parameter and literal NIL stores (self
and send, case-variant, inherited, in
if and in loop, two classes sharing the
name) stay closed and run under a
pending Dyn consumer; Dyn +,-,* stores
over one, two, chained, nested,
self-cycle and cross-class DATA reads
stay closed while every member read is
closed, even never-called or textually
after the use; float, float variable,
division, string, date, Dyn parameter,
Dyn NIL variable, Dyn call result and
Dyn arithmetic with a Dyn, float, call,
division, modulo or string leaf open
the member and reject under the
pending consumer, as do deps over a
float-INIT, string-stored or
Dyn-stored member, one open of two
reads, an open store in a sibling
class sharing the name, a method name
colliding with the DATA name, and deps
left by an int-only, I64-arithmetic or
dep store never saving the next Dyn
store; openness is sticky in either
store order and after Bool or NIL; an
open member never pending (printed, or
under %) runs, as do string and date
members printed; an object store
bypasses this note entirely (the slot
is fixed in data_store_check) and
runs, while array and codeblock stores
reject in check_data_value before the
note; a closed NIL member, a closed
Bool member under arithmetic and a
NIL store after an integer store fail
at run time; windows and macho give
the same closed/open verdicts.

AUDIT: two return statements (the
int-only guard and the dep push), no
break, no continue, no unsafe and no
recursion; four closures (the four
thread-local .with calls) move
verbatim with their captures. One
comment line and no blank lines in the
body. FD2_CUR_DEPS is taken once,
INT_ONLY_DATA read once, FD2_DEPS
pushed once, FD1_OPEN inserted into
once, in that order; no other
thread-local or static is touched.

DESIGN (whole body as one helper): the
deps take, the int-only return, the
dep push and the open insert are one
decision over the same store; splitting
them would let a store be noted open
while its deps were still pending, or
deps be pushed for a member already
known int-only. The whole-body input
is already exactly the callers': the
lowercased name, the stored type and
the stored expression in, the
thread-local note out.

EQUIVALENCE: the same deps are taken,
the same guard returns, the same dep
pair is pushed and the same name is
inserted, in the same order, exactly
as before.

## Move

Span 12 lines, body 10, moved verbatim modulo a uniform
four-space dedent to src/fd1_note_store_dispatch.rs (185
lines with header), 0 lines exempt (no blank lines, no
string literal; the one comment line moves verbatim).
Inverse check 0/10 lines different, run before writing
hbc.rs (move395.py) and re-run independently by the
continuation agent, which also reconstructed the
before-tree hbc.rs exactly by removing the mod line and
restoring the span over the wrapper. hbc.rs keeps the
3-line wrapper with signature intact plus one mod line:
9,230 -> 9,222 lines. Batch total so far: 9,299 -> 9,222
lines. Accumulated against ff8a6203: +18/-95 tracked, 19
git status entries with this note (M src/hbc.rs + 9
dispatch modules + 9 notes).

## Verification

Evidence in ~/workspace/hr-gate395/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, after); labels395.py multiset
  identical before/after (554 templates, 1,592
  occurrences by its own pattern).
- Coverage: 6,571 probes (79 new p395: 34 run, 3
  runfail, 36 reject, 2 winplain, 2 machoplain, 1
  winreject, 1 machoreject) PASS before/after in both
  modes, logs 21,431 lines each (4 parallel shards
  merged to the exact sequential log), byte-identical
  (the known p323-memvarnum-dbf stdout flake did not
  appear this round; both logs PROBE395 OK).
- Assembler-identity gate: 7,469 programs, 0
  differences in both modes, 5,038 .s instrument /
  5,200 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  instrument true), normal 2009/2010 (header instrument
  false, only t230_registry_guard, the instrument-only
  guard).

## Batch state and next candidates

Batch 387-396 is at 9 of 10: concat_operand_vars,
fd1_data_read, fd1_final_check, first_nested_counter,
cg_dyn_substr, string_iterator_observer,
fd1_collect_stores, bare_local_is_fresh_array and
fd1_note_store, whole-body dispatch splits fully verified
in their rounds, accumulated uncommitted on ff8a6203.
No commit, no push, no round 396 started here; the
coordinator chains the last round, and push preparation
comes at batch close.

Re-measured after this round (census395-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above trace_location alone at 13, then one
at 12 (cg_aview_cell), then six at 11 (trace_link,
emit_f64_consts, data_obj_key, class_is_a, cg_dyn_abs,
aview_mentions); giants emit_asm_inner 3,379, check_stmts
970, real_main 628. The chain chooses; nothing is queued.
