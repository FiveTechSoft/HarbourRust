# HBC split round 393: fd1_collect_stores whole body (2026-12-20)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f) plus the uncommitted
round-387, round-388, round-389, round-390, round-391 and
round-392 splits. No commit, no push, no rebase/merge.
This is the SEVENTH round of the 387-396 batch (7 of 10):
the batch accumulates uncommitted in local, and push
preparation comes at batch close (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to
be told. Round 394 is not started by this round; the
coordinator chains it.

Remote HEAD dc08a72 by ls-remote at the start and
dc08a72 by ls-remote at the end. Nothing was rebased,
merged or reverted. No incidents: no restart truncated
any run. The trial phase (timeout-guarded) corrected
three initial probe expectations before fixing them: a
for-each over a literal collection rejects (variable or
function result only), and call and parameter stores
still run (typed integer, the pending entry closes).

## Census and choice

Re-measured on the round-392 tree (hbc.rs 9,246 lines;
census393.log in ~/workspace/hr-gate393/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, trace_location
alone at 13, above four bodies at 12.
fd1_collect_stores goes next as the smaller blast radius
of the 12 tie: a pure statement walk, no asm, no
thread-local or static read or written, no mutation
beyond pushing into the caller's out vector, two
production callers in one function (compute_int_only,
funcs then methods). Of the other 12s, fd1_note_store
writes three thread-locals (and takes a fourth),
cg_aview_cell emits asm for four callers, and
bare_local_is_fresh_array reads three thread-locals plus
shared_local for three callers; trace_location (13)
emits asm, writes TRACE_LINE, reads four more
thread-locals and has seven callers; cg_dyn_string_unary
(14) emits asm with fresh labels; compute_int_only (27)
writes four thread-locals the checker reads program-wide
and dereferences raw store pointers under unsafe.

What it does: walks a statement list and pushes
(lowercased name, *const Expr) for every SelfSet
(::n := e) and SendSet (o:n := e), recursing into If
(both arms), While, For, ForEach, ForEachMulti, Switch
(case arms and otherwise) and Try (body, catch,
finally); every other statement kind is skipped.
compute_int_only collects from all funcs then all
methods, and a DATA name stays in INT_ONLY_DATA only if
every collected store is integer by syntax
(fd1_int_expr), judged to a fixpoint. Measured bounds,
kept as they are: integer stores at top level, via send,
and inside if-then, if-else, while, for, for-each,
for-each-multi, switch case, switch otherwise, begin
sequence, recover (with and without variable),
try-catch, try-finally, do-case and nested loops all
run, as do arithmetic, negative, NIL-then-int, modulo,
compound-int and increment stores, a self-read
dependency, a float store to another member, two
integer stores, an integer store in a called function,
a float store with print-only or modulo consumers, no
store, no class and NIL INIT with an integer store; a
float store in any of those containers (dead if and
never-called method included), via send, alias, another
class's same-named member, a subclass method or a
never-called function rejects, as do compound-float,
division and string stores, a dependency on an open
member, one bad store of two and a case-lowered store
name; call and parameter stores still run (typed
integer, the pending entry closes); a logical store and
NIL with no store fail at run time; WITH OBJECT, a
codeblock store, an array-element receiver and a
call-result receiver reject at parse; integer
for-each-multi and if stores compile on windows, a
float switch store rejects on windows, an integer
try-finally store compiles on macho, float recover and
for-each stores reject on macho.

## Audit

Eight recursive calls, all through the super:: wrapper,
no closure, no return, no break, no continue and no
unsafe in the body (the raw *const Expr is only formed,
never dereferenced here; compute_int_only dereferences
under unsafe as before); fd1_collect_stores itself plus
the types Expr and Stmt arrive via the same use super::
line, in the same order and number of uses. Nothing is
read from or written to any thread-local or static. No
blank lines, no comment lines and no string-literal
continuation lines, so no line is exempt from the dedent
(the round-379 lesson checked before moving); there is
no comment above the function, and the FD1 comment below
it stays in hbc.rs over compute_int_only.

DESIGN (whole body as one helper): the container
whitelist is one fail-closed walk; splitting an arm away
would let a store hide from compute_int_only and leave a
name wrongly integer-only. The whole-body input is
already exactly the caller's: the statement list and the
out vector in, nothing out.

EQUIVALENCE: the same stores are collected, in the same
order, with the same lowercased names and the same raw
pointers, exactly as before.

## Move

Span 12 lines, body 10, moved verbatim modulo a uniform
four-space dedent to
src/fd1_collect_stores_dispatch.rs (164 lines with
header), 0 lines exempt. Inverse check 0/10 lines
different, run before writing hbc.rs (move393.py).
hbc.rs keeps the 3-line wrapper with signature intact
plus one mod line: 9,246 -> 9,238 lines. Batch total so
far: 9,299 -> 9,238 lines. Accumulated against ff8a6203:
+14/-75 tracked, 14 git status entries before this note
(M src/hbc.rs + 7 dispatch modules + 6 notes; this note
makes 15: M src/hbc.rs + 7 modules + 7 notes).

## Verification

Evidence in ~/workspace/hr-gate393/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, after); labels393.py multiset
  identical before/after (554 templates, 1,592
  occurrences by its own pattern).
- Coverage: 6,418 probes (73 new p393: 35 run, 2
  runfail, 30 reject, 2 winplain, 1 machoplain, 1
  winreject, 2 machoreject) PASS before/after in both
  modes, logs 20,973 lines each (4 parallel shards
  merged to the exact sequential log), byte-identical
  (the known p323-memvarnum-dbf stdout flake did not
  appear this round; both logs PROBE393 OK).
- Assembler-identity gate: 7,316 programs, 0
  differences in both modes, 4,954 .s instrument /
  5,116 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  instrument true), normal 2009/2010 (header instrument
  false, only t230_registry_guard, the instrument-only
  guard).

## Batch state and next candidates

Batch 387-396 is at 7 of 10: concat_operand_vars,
fd1_data_read, fd1_final_check, first_nested_counter,
cg_dyn_substr, string_iterator_observer and
fd1_collect_stores, whole-body dispatch splits fully
verified in their rounds, accumulated uncommitted on
ff8a6203. No commit, no push, no round 394 started
here; the coordinator chains the next round, and push
preparation comes at batch close.

Re-measured after this round (census393-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above trace_location alone at 13, then
three at 12 (fd1_note_store, cg_aview_cell,
bare_local_is_fresh_array); giants emit_asm_inner 3,379,
check_stmts 970, real_main 628. The chain chooses;
nothing is queued.
