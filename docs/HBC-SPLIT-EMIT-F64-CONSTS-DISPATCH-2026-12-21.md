# HBC split round 396: emit_f64_consts whole body (2026-12-21)

Local only, on ff8a6203 (push of batch 377-386 confirmed in
remote main as dc08a72 over 6a4e48f) plus the uncommitted
round-387 to round-395 splits. No commit, no push, no
rebase/merge. This is the TENTH and LAST round of the
387-396 batch (10 of 10): the batch is complete and
accumulated uncommitted in local, and push preparation
(transplant onto the then-current remote HEAD plus full
re-verification, then push in chunks) comes now at batch
close, per Antonio's standing instruction of 2026-12-14
to push everything pending without waiting to be told.
Round 397 is not started here; the coordinator stops the
chain and reports the batch ready for push preparation.

Remote HEAD dc08a72 by ls-remote at the start
(remote-start.log) and dc08a72 by ls-remote at the end
(remote-end.log). Nothing was rebased, merged or reverted.
Incidents: the first agent died by a runtime restart
(restart drain) during verify396.sh, after build, cargo
test, fixtures, labels and both assembler gates had
completed and been logged; it died in the coverage-after
run, leaving four truncated after-shards (4,484-4,980
lines, 19,080 total). A continuation agent re-verified
the tree and the move independently (inverse and exact
reconstruction against before-tree), preserved the
truncated shards in
~/workspace/hr-gate396/truncated-restart1/ with no figure
taken from them, re-ran coverage-after from zero with the
same 4-shard layout, and ran both manifests complete.
One labels subtlety, explained not forced: the first
labels/audit run counted one extra template occurrence
('.Lf64c{i}', 555/1,593 and audit 553/1,646) because the
module header comment then mentioned that literal form;
the header was edited to '.Lf64cN' at 01:36 UTC, after
that run and before the assembler gates. The
continuation re-ran build, cargo test, fixtures, labels
and audit on the current tree: labels multiset identical
before/after and audit 553/1,645 on both trees (the
pre-fix logs are preserved in truncated-restart1/). No
piece was closed on the dead agent's word alone: every
logged piece was read back from disk, and the gates,
which postdate the header edit, were confirmed from
their logs.

## Census and choice

Re-measured on that tree (hbc.rs 9,222
lines; census396.log in
~/workspace/hr-gate396/): below the
pending giants emit_asm_inner 3,379,
check_stmts 970 and real_main 628,
compute_int_only stands alone at 27,
cg_dyn_string_unary alone at 14,
trace_location alone at 13 and
cg_aview_cell alone at 12, above six
bodies at 11. emit_f64_consts goes
next as the smallest blast radius of
the 11 tie: it reads one thread-local
once, mints no fresh labels, takes no
expression, environment or target,
and its only effect is appending the
constant table to the output string
for its two callers. The other 11s:
trace_link emits asm, writes
TRACE_OFFSET and reads PROC_NAME and
MACRO_CONTEXT; data_obj_key and
class_is_a walk CLASSES for two and
twelve callers in checker paths;
cg_dyn_abs emits asm with fresh labels
and calls three helpers;
aview_mentions recurses over the
expression tree for nineteen callers.
Above them, cg_aview_cell (12) emits
asm for four callers, trace_location
(13) emits asm, writes TRACE_LINE,
reads four more thread-locals and has
seven callers, cg_dyn_string_unary
(14) emits asm with fresh labels, and
compute_int_only (27) writes four
thread-locals the checker reads
program-wide and dereferences raw
store pointers under unsafe.

What it does: appends the f64 literal
constant table for the current
compilation unit. f64_const pushed
each constant's bit pattern onto
F64_CONSTS during codegen (cleared
per unit where strs is created, never
deduplicated, in registration order);
this body borrows the vector and, iff
it is non-empty, appends one indented
.balign 8 and then, per entry in
order, the .Lf64cN label and its
.quad bit pattern the movsd
references already named. An empty
table appends nothing at all.
Measured bounds, kept as they are: a
program with no float (integer,
float text in a string, VAL of a
string, integer arithmetic) emits no
table, and a local STATIC float emits
none on linux while rejecting on
windows and macho; one literal, the
same literal repeated (duplicated,
one entry per registration), distinct
literals in either order, eight at
once, 0.0 and -0.0 (sign bit kept),
negatives, tiny and tenth, huge
precision and whole floats each
register exactly their bit patterns;
internal constants register too:
mixed arithmetic and division guards,
modulo, pow (1.0, +Inf and NaN among
them), ABS of a Dyn or float (the
narrow-width constant on linux only,
absent on windows and macho), ROUND,
MIN/MAX, INT, SQRT, LOG/EXP and STR
width; Dyn arithmetic, a parameter
and return, two functions, a
never-called function and a dead
branch, class DATA INIT, IIF,
comparison, for and while loops, DO
CASE, compound assignment and
reassigning an integer local to a
float all run with their tables;
exponent literals, a double dot,
string or logical mixed with float
arithmetic, float compared with a
string, and float array element,
array index, hash value and codeblock
body reject with their exact errors
and no table; division by a float
zero and a Dyn float plus a string
fail at run time with the table
present; windows and macho emit the
same table at their own tails,
including the empty and ABS cases.

AUDIT: no return, break or continue
statement, no unsafe and no
recursion; one closure (the
thread-local .with call) moves
verbatim with its capture of out, and
the enumerate loop is a plain for.
No comment lines and no blank lines
in the body. F64_CONSTS is read once;
no other thread-local or static is
touched, and out is only appended to.

DESIGN (whole body as one helper):
the empty check, the alignment and
the per-entry label/quad pairs are
one table emission over the same
borrowed vector; splitting them would
let the alignment be emitted for an
empty table or entries be written
without it. The whole-body input is
already exactly the callers': the
output string in, the table appended.

EQUIVALENCE: the same vector is
borrowed, the same emptiness decides,
and the same alignment, labels and
quads are appended in the same order,
exactly as before.

## Move

Span 11 lines, body 9, moved verbatim modulo a uniform
four-space dedent to src/emit_f64_consts_dispatch.rs (181
lines with header), 0 lines exempt (no blank lines, no
comment lines; the two string literals carry their asm
indentation inside the quotes, untouched by the dedent).
Inverse check 0/9 lines different, run before writing
hbc.rs (move396.py) and re-run independently by the
continuation agent, which also reconstructed the
before-tree hbc.rs exactly by removing the mod line and
restoring the span over the wrapper. hbc.rs keeps the
3-line wrapper with signature intact plus one mod line:
9,222 -> 9,215 lines. Batch total: 9,299 -> 9,215 lines.
Accumulated against ff8a6203: +20/-104 tracked, 21 git
status entries with this note (M src/hbc.rs + 10 dispatch
modules + 10 notes).

## Verification

Evidence in ~/workspace/hr-gate396/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, before and after); labels396.py
  multiset identical before/after (554 templates, 1,592
  occurrences by its own pattern). The earlier +1
  '.Lf64c{i}' count was the header comment mention,
  since edited to '.Lf64cN' (see Incidents above).
- Coverage: 6,638 probes (67 new p396: 43 run, 2
  runfail, 10 reject, 4 winplain, 4 machoplain, 2
  winreject, 2 machoreject) PASS before/after in both
  modes, logs 21,655 lines each (4 parallel shards
  merged to the exact sequential log), byte-identical
  (the known p323-memvarnum-dbf stdout flake did not
  appear this round; both logs PROBE396 OK).
- Assembler-identity gate: 7,536 programs, 0
  differences in both modes, 5,093 .s instrument /
  5,255 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  instrument true), normal 2009/2010 (header instrument
  false, only t230_registry_guard, the instrument-only
  guard).

## Batch state and next candidates

Batch 387-396 is COMPLETE (10 of 10): concat_operand_vars,
fd1_data_read, fd1_final_check, first_nested_counter,
cg_dyn_substr, string_iterator_observer,
fd1_collect_stores, bare_local_is_fresh_array,
fd1_note_store and emit_f64_consts, whole-body dispatch
splits fully verified in their rounds, accumulated
uncommitted on ff8a6203 (hbc.rs 9,299 -> 9,215). No
commit, no push, no round 397 started here; the
coordinator stops the chain and push preparation
(transplant onto the then-current remote HEAD, full
re-verification, push in chunks) comes at batch close.

Re-measured after this round (census396-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above trace_location alone at 13, then
cg_aview_cell alone at 12, then five at 11 (trace_link,
data_obj_key, class_is_a, cg_dyn_abs, aview_mentions);
giants emit_asm_inner 3,379, check_stmts 970, real_main
628. Candidates are re-measured after the push; the
chain chooses, nothing is queued.
