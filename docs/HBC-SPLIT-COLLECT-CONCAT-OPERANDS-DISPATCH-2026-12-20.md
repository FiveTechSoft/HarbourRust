# HBC split round 386: collect_concat_operands whole body (2026-12-20)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the TENTH and LAST round of the
377-386 batch: the batch is complete (10 of 10), accumulated
uncommitted in local, and the chain stops here until the
batch push is confirmed in remote. Push preparation comes
next (transplant onto the then-current remote HEAD plus
full re-verification, then push in chunks), per Antonio's
standing instruction of 2026-12-14 to push everything
pending without waiting to be told. Round 387 does not
start before that confirmation.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted. One incident: the first coverage-before run was
killed by a runtime restart part-way through its shards;
the truncated shard logs are preserved in
~/workspace/hr-gate386/truncated-restart1/, no figure was
taken from them, the tree was verified intact (hbc.rs
9,308 lines, 19 git status entries) and the run was
repeated from scratch. The trial expectations were
adjusted to measured bounds before the coverage runs (see
below), which is measurement, not an incident.

## Census and choice

Re-measured on the round-385 tree (hbc.rs 9,308 lines;
census386.log in ~/workspace/hr-gate386/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, above seven
bodies at 13. collect_concat_operands goes next as the
smallest blast radius of the 13 tie: a pure expression
traversal with no thread-local, no labels minted, no asm
emitted and no mutation except pushes into the caller's
Vec through concat_operand_vars; its one production
caller (EligW::note_expr, the arena-eligibility walk)
keeps the wrapper with name and signature exact, so no
caller changes. compute_int_only writes four thread-locals
the checker reads program-wide (FD1_OPEN, FD1_PENDING,
FD2_DEPS, INT_ONLY_DATA) and dereferences raw store
pointers under unsafe; cg_dyn_string_unary emits asm with
fresh labels. Of the other 13s: trace_location and
cg_dyn_substr emit asm (trace_location also writes
TRACE_LINE and reads three more thread-locals);
fd1_final_check writes FD1_OPEN and reads
FD2_DEPS/FD1_PENDING; fd1_data_read calls type_expr, which
mutates env/sigs; concat_operand_vars also recurses and
pushes into the caller's Vec but is called from here as
well as recursing, and falls back to free_vars;
first_nested_counter is indented one space, not four, so
the uniform dedent does not apply verbatim.

What it does: the arena-eligibility guard scan. hbc_strcat
frees its owned operands, so a routed (arena) slot may
never be a direct concat operand; this walk finds every
Bin('+') node reachable through Bin/Cmp, LNot/Index,
IdxCompound, LAnd/LOr, Call arguments and Seq, and
gathers the variables of its two operand subtrees via
concat_operand_vars (a Call operand contributes nothing:
its result is a fresh temporary, and its arguments are
scanned on their own '+' nodes). Measured bounds, kept as
they are: a concat inside a Call argument of a numeric
'+' (Len(s + "c")) does not gather s, so s stays
arena-eligible (hbc_arena_ok markers present), while the
same concat under Cmp, LAnd, LOr or LNot gathers s and
the arena stays off (no markers); a concat into a fresh t
gathers s and t becomes eligible instead; string array
literals and string arguments to user functions or
methods are rejected by the checker before this scan
matters; macho emits no arena markers at all, windows
does.

## Audit

No closures (the six '|' are match alternation), no
return, break, continue or unsafe in the body; nothing is
read from or written to any thread-local or static. The
nine recursive calls keep the wrapper name
collect_concat_operands via use super::, so the recursion
goes through the wrapper exactly as before;
concat_operand_vars is called twice, on the '+' arm only,
and Expr is named 14 times, all via the same use super::
line, in the same order and number of uses. No blank
lines, no comment lines, and the only literal is the char
'+', so no string-content line is exempt from the dedent
(the round-379 lesson checked before moving).

DESIGN (whole body as one helper): the reachability arms
and the '+' gathering are one verdict over one expression;
splitting them would publish a partial scan whose caller
could no longer tell a gathered operand from an unscanned
shape. The whole-body input is already exactly the
caller's: expression in, gathered names out through the
Vec.

EQUIVALENCE: the same expression is walked by the same
arms in the same order, gathering the same names, so the
same arena eligibility and the same codegen are taken,
exactly as before.

## Move

Span 13 lines, body 11, moved verbatim modulo a uniform
four-space dedent to
src/collect_concat_operands_dispatch.rs (145 lines with
header), 0 lines exempt. Inverse check 0/11 lines
different, run before writing hbc.rs (move386.py). hbc.rs
keeps the 3-line wrapper with signature intact plus one
mod line: 9,308 -> 9,299 lines. Batch total: 9,398 ->
9,299 lines. Accumulated against c3b9df8e: +20/-119
tracked, 20 git status entries before this note (M
src/hbc.rs + 10 dispatch modules + 9 notes; this note
makes 21: M src/hbc.rs + 10 modules + 10 notes).

## Verification

Evidence in ~/workspace/hr-gate386/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, before and after); labels386.py
  multiset identical before/after (554 templates,
  1,592 occurrences by its own pattern).
- Coverage: 6,011 probes (46 new p386: 32 run,
  8 reject, 3 winplain, 3 machoplain) PASS
  before/after in both modes, logs 19,675 lines each (4
  parallel shards merged to the exact sequential log),
  byte-identical; the p323-memvarnum-dbf flake did not
  fire. The first before run was killed by a runtime
  restart and repeated from scratch (see above).
- Assembler-identity gate: 6,909 programs, 0
  differences in both modes, 4,679 .s instrument /
  4,841 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Batch close and next candidates

Batch 377-386 is complete: aview_stmts_safe,
cg_aview_whole, cg_sarr_root, dbf_windows_literal_path,
operr_code_for_expr, dbf_result, data_lookup,
cg_f64_load_inner, hrobj_blob_object_slots and
collect_concat_operands, each a whole-body dispatch split
fully verified in its round. The chain stops after this
round, ready for push preparation; no round 387 until
the push is confirmed in remote.

Re-measured after this round (census386-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above six at 13; giants emit_asm_inner
3,379, check_stmts 970, real_main 628. The chain
chooses; nothing is queued.
