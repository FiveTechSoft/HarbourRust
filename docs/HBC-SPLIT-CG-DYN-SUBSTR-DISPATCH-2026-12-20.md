# HBC split round 391: cg_dyn_substr whole body (2026-12-20)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f) plus the uncommitted
round-387, round-388, round-389 and round-390 splits. No
commit, no push, no rebase/merge. This is the FIFTH round
of the 387-396 batch (5 of 10): the batch accumulates
uncommitted in local, and push preparation comes at batch
close (transplant onto the then-current remote HEAD plus
full re-verification, then push in chunks), per Antonio's
standing instruction of 2026-12-14 to push everything
pending without waiting to be told. Round 392 is not
started by this round; the coordinator chains it.

Remote HEAD dc08a72 by ls-remote at the start and dc08a72
by ls-remote at the end. Nothing was rebased, merged or
reverted. No incidents: no restart, no truncated run. The
trial phase (timeout-guarded) corrected seven initial
probe expectations before fixing them: Dyn SubStr rejects
on windows/macho (ordinary Linux only), a hash-element
source rejects, and an array owner passed to a bound
helper is a moved-value reject, so owner mutation is
probed through a STATIC source instead.

## Census and choice

Re-measured on the round-390 tree (hbc.rs 9,263 lines;
census391.log in ~/workspace/hr-gate391/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, above two bodies
at 13. cg_dyn_substr goes next as the smaller blast
radius of the 13 tie: it emits asm with one fresh label,
but reads and writes no thread-local or static of its own
and has one production caller (cg_substr, when the first
argument types Dyn). trace_location, the other 13, writes
TRACE_LINE, reads four more thread-locals and has seven
production callers; cg_dyn_string_unary (14) is the same
asm shape one line larger; compute_int_only (27) writes
four thread-locals the checker reads program-wide
(FD1_OPEN, FD1_PENDING, FD2_DEPS, INT_ONLY_DATA) and
dereferences raw store pointers under unsafe.

What it does: codegen for SubStr when the source types
Dyn (the checker admits this only on ordinary Linux
without threads or macros; windows and macho reject,
measured). It snapshots the Dyn source via cg_data_value
before the bounds run, evaluates start and count once in
source order (count defaults to i64 max when omitted)
under a sequence landing pad that releases the snapshot
when a bound throws inside BEGIN SEQUENCE, then checks
the tag: a string (tag 4) goes to hbc_substr on the
snapshot and returns the owned piece; anything else
releases the snapshot and takes the limit path (operr
code 1110 type error on Linux, sequence throw when
caught, plain Limit message and panic exit otherwise).
Measured bounds, kept as they are: two and three
arguments; start 1, last, beyond, zero, negative and
negative-over; count zero, negative, over and huge;
empty and one-character sources; bare Dyn local and
STATIC sources enter this path, while array-element,
parameter and nested-SubStr sources type string and take
the typed path (no .Ldss labels), and hash-element,
helper-return and memvar sources reject; variable,
expression and helper bounds run once in source order,
and a bound helper reassigning the STATIC owner does not
change the snapshotted source; start or count throwing
inside a sequence is caught and the snapshot released;
NIL, integer, float, logical and array sources are
caught inside a sequence and exit with the BASE/1110
argument error outside one; one or four arguments, Dyn,
float and string bounds reject in the checker; on
windows/macho the Dyn shape rejects while a typed
literal SubStr compiles.

## Audit

No closures, no return, no break, no continue, no unsafe
and no recursion; fresh_lbl, cg_data_value and
operr_enabled once each, cg_expr twice, the sibling
module cg_dyn_stack_release three times, all via the
same use super:: line, in the same order and number of
uses. Nothing is read from or written to any
thread-local or static by the body itself
(operr_enabled reads its own). No blank lines, no
comment lines and no string-literal continuation lines,
so no line is exempt from the dedent (the round-379
lesson checked before moving); the two-line comment
above the function stays in hbc.rs over the wrapper.

DESIGN (whole body as one helper): the snapshot, the
bound evaluation under the landing pad and the tag check
are one ownership protocol over the same stack slots;
splitting them would publish a half protocol whose caller
could release or check in the wrong order. The whole-body
input is already exactly the caller's: the arguments in,
asm out.

EQUIVALENCE: the same snapshot is taken, the same bounds
run in the same order, the same tag check and limit path
are emitted, exactly as before.

## Move

Span 13 lines, body 11, moved verbatim modulo a uniform
four-space dedent to src/cg_dyn_substr_dispatch.rs (152
lines with header), 0 lines exempt. Inverse check 0/11
lines different, run before writing hbc.rs
(move391.py). hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line: 9,263 -> 9,254
lines. Batch total so far: 9,299 -> 9,254 lines.
Accumulated against ff8a6203: +10/-55 tracked, 10 git
status entries before this note (M src/hbc.rs + 5
dispatch modules + 4 notes; this note makes 11: M
src/hbc.rs + 5 modules + 5 notes).

## Verification

Evidence in ~/workspace/hr-gate391/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, after); labels391.py multiset
  identical before/after (554 templates, 1,592
  occurrences by its own pattern).
- Coverage: 6,279 probes (60 new p391: 41 run, 2
  runfail, 9 reject, 1 winplain, 1 machoplain, 3
  winreject, 3 machoreject) PASS before/after in both
  modes, logs 20,535 lines each (4 parallel shards
  merged to the exact sequential log), byte-identical
  (the known p323-memvarnum-dbf stdout flake did not
  appear this round; both logs PROBE391 OK).
- Assembler-identity gate: 7,177 programs, 0
  differences in both modes, 4,867 .s instrument /
  5,029 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Batch state and next candidates

Batch 387-396 is at 5 of 10: concat_operand_vars,
fd1_data_read, fd1_final_check, first_nested_counter
and cg_dyn_substr, whole-body dispatch splits fully
verified in their rounds, accumulated uncommitted on
ff8a6203. No commit, no push, no round 392 started
here; the coordinator chains the next round, and push
preparation comes at batch close.

Re-measured after this round (census391-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above trace_location alone at 13, then
five at 12 (string_iterator_observer, fd1_note_store,
fd1_collect_stores, cg_aview_cell,
bare_local_is_fresh_array); giants emit_asm_inner
3,379, check_stmts 970, real_main 628. The chain
chooses; nothing is queued.
