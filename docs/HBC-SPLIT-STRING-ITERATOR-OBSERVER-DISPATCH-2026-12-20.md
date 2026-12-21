# HBC split round 392: string_iterator_observer whole body (2026-12-20)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f) plus the uncommitted
round-387, round-388, round-389, round-390 and round-391
splits. No commit, no push, no rebase/merge. This is the
SIXTH round of the 387-396 batch (6 of 10): the batch
accumulates uncommitted in local, and push preparation
comes at batch close (transplant onto the then-current
remote HEAD plus full re-verification, then push in
chunks), per Antonio's standing instruction of 2026-12-14
to push everything pending without waiting to be told.
Round 393 is not started by this round; the coordinator
chains it.

Remote HEAD dc08a72 by ls-remote at the start and
dc08a72 by ls-remote at the end. Nothing was rebased,
merged or reverted. One incident: a runtime restart
killed the first coverage-after run (truncated shard
logs preserved in ~/workspace/hr-gate392/truncated-
restart/, verify log in verify392-truncated-
restart.log, tree intact); coverage-after was re-run
from zero and no figure is taken from the truncated
run. The trial phase (timeout-guarded)
corrected three initial probe expectations before fixing
them: forwarding through a helper, a hash-element argument
and a function without closing return all reject.

## Census and choice

Re-measured on the round-391 tree (hbc.rs 9,254 lines;
census392.log in ~/workspace/hr-gate392/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, trace_location
alone at 13, above five bodies at 12.
string_iterator_observer goes next as the smaller blast
radius of the 12 tie: a read-only predicate over one
Func, no asm, no thread-local or static read or written,
no mutation beyond its own local seen flag, two
production callers (real_main_pass1 filling
string_iter_copy, pin_params pinning StrOwn vs Str). Of
the other 12s, fd1_note_store writes three thread-locals
(and takes a fourth), fd1_collect_stores recurses
building raw *const Expr stores for compute_int_only,
cg_aview_cell emits asm for four callers, and
bare_local_is_fresh_array reads three thread-locals plus
shared_local for three callers; trace_location (13)
emits asm, writes TRACE_LINE, reads four more
thread-locals and has seven callers; cg_dyn_string_unary
(14) emits asm with fresh labels; compute_int_only (27)
writes four thread-locals the checker reads program-wide
and dereferences raw store pointers under unsafe.

What it does: decides whether a function is a pure
string iterator over its sole parameter p: exactly one
parameter, and every statement a bare LOCAL with NIL
init (id != p), a FOR EACH over Var(p) with loop
variable != p whose body has Asc evidence and is
observation-safe, or a bare/NIL return, with at least
one such FOR EACH (the seen flag; the all() closure sets
it, and short-circuit order is part of the body as
moved). True pins p to StrOwn in pin_params and sets
string_iter_copy in real_main_pass1, so the caller
argument is copied, not moved; false pins Str. Measured
bounds, kept as they are: empty, one-char and long
strings, two FOR EACH over p, bare locals before/after,
explicit NIL local init, bare return, nested IF, Asc in
the IF condition only, EXIT, LOOP and bare return inside
the body, Asc arithmetic/comparison, Chr(Asc), case
aliases, caller reuse and two calls, and
literal/concat/Dyn/STATIC/array-element/helper/SubStr/
Upper call arguments all run; extra print, printing or
measuring p, a second parameter (either position), a
value or loop-variable return, an initialized local, a
second FOR EACH over another collection, a dead IF, a
WHILE or an assignment after the loop still compile on
the Str pin; no Asc evidence, an assignment or user call
or store in the body, a concat/Upper collection, the
loop variable being p, a duplicate LOCAL p, reassigning
p (caller value moved), forwarding through a helper, a
hash-element argument, no closing return and
int/float/array callers reject; NIL and Dyn int callers
fail at run time; the base and extra-print shapes
compile on windows/macho, int caller and assign-body
reject on windows, no-Asc and reassign-p reject on
macho.

## Audit

One closure (the all() predicate, capturing seen by
mutable reference, exactly as before), no return, no
break, no continue, no unsafe and no recursion;
foreach_string_asc_evidence and foreach_string_body_safe
once each, plus the types Expr, Func and Stmt, all via
the same use super:: line, in the same order and number
of uses. Nothing is read from or written to any
thread-local or static. No blank lines, no comment lines
and no string-literal continuation lines, so no line is
exempt from the dedent (the round-379 lesson checked
before moving); the four-line comment above the function
stays in hbc.rs over the wrapper.

DESIGN (whole body as one helper): the parameter count,
the statement whitelist and the seen requirement are one
fail-closed predicate; splitting them would let a caller
pin StrOwn on a partial check. The whole-body input is
already exactly the caller's: the Func and the parameter
name in, a bool out.

EQUIVALENCE: the same statements are admitted, the same
Asc and safety checks run in the same short-circuit
order, and the same seen requirement decides, exactly as
before.

## Move

Span 12 lines, body 10, moved verbatim modulo a uniform
four-space dedent to
src/string_iterator_observer_dispatch.rs (179 lines with
header), 0 lines exempt. Inverse check 0/10 lines
different, run before writing hbc.rs (move392.py).
hbc.rs keeps the 3-line wrapper with signature intact
plus one mod line: 9,254 -> 9,246 lines. Batch total so
far: 9,299 -> 9,246 lines. Accumulated against ff8a6203:
+12/-65 tracked, 12 git status entries before this note
(M src/hbc.rs + 6 dispatch modules + 5 notes; this note
makes 13: M src/hbc.rs + 6 modules + 6 notes).

## Verification

Evidence in ~/workspace/hr-gate392/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, after); labels392.py multiset
  identical before/after (554 templates, 1,592
  occurrences by its own pattern).
- Coverage: 6,345 probes (66 new p392: 41 run, 2
  runfail, 15 reject, 2 winplain, 2 machoplain, 2
  winreject, 2 machoreject) PASS before/after in both
  modes, logs 20,753 lines each (4 parallel shards
  merged to the exact sequential log), identical except
  the known p323-memvarnum-dbf stdout flake (one line,
  normal mode: 'A' before vs 'N' after, the
  nondeterministic stdout known since round 324, not
  exact-checked; markers and the assembler gate exact;
  both logs PROBE392 OK).
- Assembler-identity gate: 7,243 programs, 0
  differences in both modes, 4,914 .s instrument /
  5,076 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  instrument true), normal 2009/2010 (header instrument
  false, only t230_registry_guard, the instrument-only
  guard).

## Batch state and next candidates

Batch 387-396 is at 6 of 10: concat_operand_vars,
fd1_data_read, fd1_final_check, first_nested_counter,
cg_dyn_substr and string_iterator_observer, whole-body
dispatch splits fully verified in their rounds,
accumulated uncommitted on ff8a6203. No commit, no push,
no round 393 started here; the coordinator chains the
next round, and push preparation comes at batch close.

Re-measured after this round (census392-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above trace_location alone at 13, then
four at 12 (fd1_note_store, fd1_collect_stores,
cg_aview_cell, bare_local_is_fresh_array); giants
emit_asm_inner 3,379, check_stmts 970, real_main 628.
The chain chooses; nothing is queued.
