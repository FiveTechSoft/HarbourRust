# HBC split round 390: first_nested_counter whole body (2026-12-20)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f) plus the uncommitted
round-387, round-388 and round-389 splits. No commit, no
push, no rebase/merge. This is the FOURTH round of the
387-396 batch (4 of 10): the batch accumulates uncommitted
in local, and push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification, then push in chunks), per Antonio's
standing instruction of 2026-12-14 to push everything
pending without waiting to be told. Round 391 is not
started by this round; the coordinator chains it.

Remote HEAD dc08a72 by ls-remote at the start and dc08a72
by ls-remote at the end. Nothing was rebased, merged or
reverted. One incident: the verify run was killed by a
runtime restart during the coverage-after shards (cargo
test, bytecheck, labels and both assembler gates had
already completed and are recorded in verify390.log); the
truncated shard logs are preserved in
~/workspace/hr-gate390/truncated-restart1/, no figure was
taken from them, the tree was verified intact (hbc.rs
9,263 lines, 8 git status entries before this note) and
the coverage-after run was repeated from scratch, then
the two manifests were run. A second, earlier incident in
the trial phase: a probe with a nested end mentioning the
counter (1 TO i + 2) loops forever because the end is
re-evaluated; the trial run was killed, the probe gained
an EXIT guard at i >= 3, and the trial was repeated clean.

## Census and choice

Re-measured on the round-389 tree (hbc.rs 9,272 lines;
census390.log in ~/workspace/hr-gate390/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, above three
bodies at 13. first_nested_counter goes next as the
smallest blast radius of the 13 tie: a pure predicate
over the statement slice, no asm emitted, no labels
minted, no thread-locals or statics read or written, one
production caller (in bare_local_is_for_counter_dispatch,
via super::). compute_int_only writes four thread-locals
the checker reads program-wide (FD1_OPEN, FD1_PENDING,
FD2_DEPS, INT_ONLY_DATA) and dereferences raw store
pointers under unsafe; cg_dyn_string_unary, trace_location
and cg_dyn_substr emit asm with fresh labels
(trace_location also writes TRACE_LINE, reads three more
thread-locals and has seven production callers). The
one-space indent, deferred in earlier rounds because the
uniform four-space dedent does not apply, is handled by a
uniform ONE-space dedent: every body line starts with at
least one space (the match arms with two), so removing
exactly one space from every line re-indents nothing
relative to anything else, and the inverse check is exact
with 0 exempt lines.

What it does: answers whether a bare LOCAL is the counter
of a FOR nested as the first relevant statement of an
outer literal-bounds FOR body, under the shared-local
profile (the only caller, bare_local_is_for_counter,
gates on shared_local::active(), the outer bounds being
nonempty integer literals and the body mentioning the
name). It scans the outer body: a FOR with the name as
loop variable answers whether start, end and step all
fail to mention the name; before it, only
LOCAL/assignment statements that do not mention the name
and whose right side is a leaf (Int/Str/Log/Nil/Var or
the empty-array constructor, via counter_prefix_pure) are
admitted; any other statement, or no such FOR, is false.
True types the bare local's slot I64 from declaration;
false leaves it Dyn/NIL. Measured bounds, kept as they
are: leaf prefixes of every admitted kind run (int,
string, logical, NIL, bare, variable and empty-array
LOCALs, int/string/variable assignments, two and three
in a row); nested step, downward, empty,
variable/expression/call bounds and a variable step run,
as does accumulation over the nested counter; refused
prefixes still run with the slot Dyn (print,
binary/call/array-literal/float right sides, prefixes
mentioning the name, an assignment to the name itself,
IF, an intervening FOR or WHILE, an AAdd); assigning the
empty-array constructor to an existing variable rejects
on type mismatch before the gate matters; a nested start
or step mentioning the name rejects (bounds must be
integers / dynamic STEP must be a typed integer), as
does a string start, while an end mentioning the name
compiles and runs (the end is re-evaluated each
iteration, so without an EXIT it does not terminate); no
nested FOR, or a nested FOR over another variable,
leaves the name NIL; downward, step-2, empty and
variable-bound outer loops and the no-shared nested
shape run; on windows/macho the shared profile does not
activate, so the shared nested shape rejects there (loop
variable reuses a non-integer slot) while a direct
counter compiles.

## Audit

No closures (the one `|` is the Local/Assign or-pattern),
two returns (the nested-FOR verdict and the
refused-prefix false; the trailing false is the tail
expression), no break, no continue, no unsafe and no
recursion; Stmt is used three times (For/Local/Assign),
expr_mentions three times, stmt_mentions and
counter_prefix_pure once each, all via the same
use super:: line, in the same order and number of uses.
Nothing is read from or written to any thread-local or
static by the body itself. No blank lines and no
literals at all, so no string-content line is exempt
from the dedent (the round-379 lesson checked before
moving); the four comment lines move with the body.

DESIGN (whole body as one helper): the prefix admission
and the nested-FOR verdict are one decision over the
same scan; splitting them would publish a prefix gate
whose caller could no longer tell an admitted prefix
from a refused one. The whole-body input is already
exactly the caller's: the statements and the name in,
the answer out.

EQUIVALENCE: the same prefixes are admitted, the same
nested FOR answers the same verdict, and the same slots
type I64 or stay Dyn, exactly as before.

## Move

Span 13 lines, body 11, moved verbatim modulo a uniform
one-space dedent to src/first_nested_counter_dispatch.rs
(168 lines with header), 0 lines exempt. Inverse check
0/11 lines different, run before writing hbc.rs
(move390.py). hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line: 9,272 -> 9,263
lines. Batch total so far: 9,299 -> 9,263 lines.
Accumulated against ff8a6203: +8/-44 tracked, 8 git
status entries before this note (M src/hbc.rs + 4
dispatch modules + 3 notes; this note makes 9: M
src/hbc.rs + 4 modules + 4 notes).

## Verification

Evidence in ~/workspace/hr-gate390/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, after); labels390.py multiset
  identical before/after (554 templates, 1,592
  occurrences by its own pattern).
- Coverage: 6,219 probes (57 new p390: 45 run, 5
  reject, 1 winplain, 1 machoplain, 3 winreject, 2
  machoreject) PASS before/after in both modes, logs
  20,329 lines each (4 parallel shards merged to the
  exact sequential log), byte-identical (the known
  p323-memvarnum-dbf stdout flake did not appear this
  round; both logs PROBE390 OK). The first after run
  was killed by a runtime restart and repeated from
  scratch (see above).
- Assembler-identity gate: 7,117 programs, 0
  differences in both modes, 4,818 .s instrument /
  4,980 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Batch state and next candidates

Batch 387-396 is at 4 of 10: concat_operand_vars,
fd1_data_read, fd1_final_check and first_nested_counter,
whole-body dispatch splits fully verified in their
rounds, accumulated uncommitted on ff8a6203. No commit,
no push, no round 391 started here; the coordinator
chains the next round, and push preparation comes at
batch close.

Re-measured after this round (census390-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above two at 13 (trace_location,
cg_dyn_substr); giants emit_asm_inner 3,379, check_stmts
970, real_main 628. The chain chooses; nothing is queued.
