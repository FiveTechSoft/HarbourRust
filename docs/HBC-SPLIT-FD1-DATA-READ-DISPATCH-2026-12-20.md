# HBC split round 388: fd1_data_read whole body (2026-12-20)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f) plus the uncommitted
round-387 split. No commit, no push, no rebase/merge. This
is the SECOND round of the 387-396 batch (2 of 10): the
batch accumulates uncommitted in local, and push
preparation comes at batch close (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to
be told. Round 389 is not started by this round; the
coordinator chains it.

Remote HEAD dc08a72 by ls-remote at the start and dc08a72
by ls-remote at the end. Nothing was rebased, merged or
reverted. One incident: the verify run was killed by a
runtime restart during the coverage-after shards (cargo
test, bytecheck, labels and both assembler gates had
already completed and are recorded in verify388.log); the
truncated shard logs are preserved in
~/workspace/hr-gate388/truncated-restart1/, no figure was
taken from them, the tree was verified intact (hbc.rs
9,281 lines, 4 git status entries before this note) and
the coverage-after run was repeated from scratch, then
the two manifests were run. The trial expectations were
adjusted to measured bounds before the coverage runs (see
below), which is measurement, not an incident.

## Census and choice

Re-measured on the round-387 tree (hbc.rs 9,290 lines;
census388.log in ~/workspace/hr-gate388/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, above five
bodies at 13. fd1_data_read goes next as the smallest
blast radius of the 13 tie: a match classifier with no
thread-local, no labels minted and no asm emitted of its
own, returning an Option<String>; its only side effect
is the type_expr call on the receiver, over the caller's
env/sigs exactly as before, plus the read-only
data_lookup/method_lookup pair, and its two production
call sites (both in type_expr_bin_cmp, which imports
this name from super::) keep the wrapper with name and
signature exact, so no caller changes. compute_int_only
writes four thread-locals the checker reads program-wide
(FD1_OPEN, FD1_PENDING, FD2_DEPS, INT_ONLY_DATA) and
dereferences raw store pointers under unsafe;
cg_dyn_string_unary emits asm with fresh labels. Of the
other 13s: trace_location and cg_dyn_substr emit asm
(trace_location also writes TRACE_LINE and reads three
more thread-locals, with seven production callers);
fd1_final_check writes FD1_OPEN and reads
FD2_DEPS/FD1_PENDING; first_nested_counter is indented
one space, not four, so the uniform dedent does not
apply verbatim.

What it does: classifies one Dyn side of a +,-,* Bin
for the FD1 covered-LIMIT rule. SelfGet(nm) is
Some(lowercase nm) unconditionally; a no-argument Send
whose name does not start with '@' is Some(lowercase
nm) only when the receiver types as Obj(ci),
data_lookup(ci, nm) hits and method_lookup(ci, nm)
misses; every other shape is None. The caller queues
Some(nm) members that are not INT_ONLY_DATA for
fd1_final_check, and rejects None sides that are a user
Call, a Send or a float Var when the program has a
float source. Measured bounds, kept as they are: the
arithmetic must sit outside a Dyn-aware consumer (a
LOCAL declared with the value, an accumulator) for the
classifier to matter, since print items and RETURN run
a float member by kind; an int-only member runs, an
open member (float INIT, float or division store,
inherited, string INIT, same name open in another
class, or opened by dep propagation) is the FD1
DATA-member rejection with the lowercased name, two
open members on one line reporting the sorted-first; a
method send, a send with arguments and a user call
returning Dyn are the immediate Dyn rejection; a Dyn
local assigned the float member compiles and fails at
run time, since the Var is not a float Var; parameter
and local receivers infer Obj, so the Some arm is taken
there, and the '@' guard is unreachable from source
(the parser rejects o:@v first); %, /, comparisons,
printing and a float consumer never consult it; a NIL
member with no INIT is int-only by syntax and fails at
run time.

## Audit

No closures, no return, break, continue or unsafe in
the body, and no recursion; type_expr, data_lookup and
method_lookup are each called once, on the Send arm
only; Expr is named twice and Ty once, all via the same
use super:: line (data_lookup, method_lookup,
type_expr, Expr, Local, Sig, Ty), in the same order and
number of uses. Nothing is read from or written to any
thread-local or static by the body itself. No blank
lines, no comment lines, and the only literal is the
'@' char in starts_with, on one line, so no
string-content line is exempt from the dedent (the
round-379 lesson checked before moving).

DESIGN (whole body as one helper): the SelfGet arm, the
guarded Send arm and the None fallback are one verdict
over one operand shape; splitting them would publish a
partial classifier whose caller could no longer tell a
DATA read from an unscanned shape. The whole-body input
is already exactly the caller's: operand expression,
env, sigs and line in, member name or None out.

EQUIVALENCE: the same operand shape is matched by the
same arms in the same order, calling type_expr and the
two lookups under the same guard, so the same
Some/None verdict and the same FD1 queueing or
rejection are taken, exactly as before.

## Move

Span 13 lines, body 11, moved verbatim modulo a uniform
four-space dedent to src/fd1_data_read_dispatch.rs (163
lines with header), 0 lines exempt. Inverse check 0/11
lines different, run before writing hbc.rs
(move388.py). hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line: 9,290 -> 9,281
lines. Batch total so far: 9,299 -> 9,281 lines.
Accumulated against ff8a6203: +4/-22 tracked, 4 git
status entries before this note (M src/hbc.rs + 2
dispatch modules + 1 note; this note makes 5: M
src/hbc.rs + 2 modules + 2 notes).

## Verification

Evidence in ~/workspace/hr-gate388/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, after); labels388.py multiset
  identical before/after (554 templates, 1,592
  occurrences by its own pattern).
- Coverage: 6,110 probes (54 new p388: 28 run, 18
  reject, 2 runfail, 2 winplain, 2 machoplain, 1
  winreject, 1 machoreject) PASS before/after in both
  modes, logs 19,993 lines each (4 parallel shards
  merged to the exact sequential log), byte-identical
  except the known p323-memvarnum-dbf stdout flake
  (N vs A, instrument mode, markers identical, both
  logs PROBE388 OK). The first after run was killed by
  a runtime restart and repeated from scratch (see
  above).
- Assembler-identity gate: 7,008 programs, 0
  differences in both modes, 4,749 .s instrument /
  4,911 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Batch state and next candidates

Batch 387-396 is at 2 of 10: concat_operand_vars and
fd1_data_read, whole-body dispatch splits fully
verified in their rounds, accumulated uncommitted on
ff8a6203. No commit, no push, no round 389 started
here; the coordinator chains the next round, and push
preparation comes at batch close.

Re-measured after this round (census388-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above four at 13 (trace_location,
first_nested_counter, fd1_final_check, cg_dyn_substr);
giants emit_asm_inner 3,379, check_stmts 970, real_main
628. The chain chooses; nothing is queued.
