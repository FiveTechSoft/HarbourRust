# HBC split round 385: hrobj_blob_object_slots whole body (2026-12-20)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the NINTH round of the 377-386 batch:
rounds accumulate uncommitted in local; push preparation
comes at batch close, after round 386 (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted. No incidents: no run was killed or truncated;
the trial expectations were adjusted to measured bounds
before the coverage runs (see below), which is measurement,
not an incident.

## Census and choice

Re-measured on the round-384 tree (hbc.rs 9,317 lines;
census385.log in ~/workspace/hr-gate385/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, above eight bodies
at 13. hrobj_blob_object_slots goes next as the smallest
blast radius of the 13 tie: a pure &str -> String transform
with no super:: items at all, no thread-local, no labels
minted and no asm emitted by itself; its one production
caller (emit_class_runtime) and the blob unit tests keep
the wrapper with name and signature exact, so no caller
changes. compute_int_only writes four thread-locals the
checker reads program-wide (FD1_OPEN, FD1_PENDING,
FD2_DEPS, INT_ONLY_DATA) and dereferences raw store
pointers under unsafe; cg_dyn_string_unary emits asm with
fresh labels. Of the other 13s: trace_location and
cg_dyn_substr emit asm (trace_location also writes
TRACE_LINE and reads three more thread-locals);
fd1_final_check writes FD1_OPEN and reads
FD2_DEPS/FD1_PENDING; fd1_data_read calls type_expr, which
mutates env/sigs; concat_operand_vars and
collect_concat_operands recurse and push into the
caller's Vec; first_nested_counter is indented one space,
not four, so the uniform dedent does not apply verbatim.

What it does: patch the object runtime blob so
hrobj_release also frees tag-13 (object) DATA slots by
recursive release, applied only when some DATA slot holds
a provable object (DATA_OBJ non-empty, via
::name := X():New() stores); every other program keeps the
original blob byte for byte. It CRLF-normalises the
include_str! blob first (a Windows checkout may turn LF
into CRLF), asserts its two anchors occur exactly once,
then inserts the .Lhrobj_objfree path. Measured bounds,
kept as they are: object DATA is stored only through
::name := X():New() inside a method (subclass stores
accepted, NIL allowed, self-store composes); assigning
through a send from outside, a scalar or Dyn parameter
into the slot, objects of unrelated classes, and object
DATA INIT are rejected; a direct a:o:v read composes once
the slot class is known, while comparing the slot with
NIL, ValType over it, an array of such objects and a
conditionally-created holder read as Dyn are rejected.
Scalar-only and class-free controls keep the unpatched
blob (no .Lhrobj_objfree), on linux, windows and macho.

## Audit

No closures, no return, break, continue, recursion or
unsafe in the body; nothing is read from or written to any
thread-local or static, and no super:: item is needed at
all. The two replacen calls and the anchor assert move
whole, in the same order. Five comment lines move with the
body; the string literals are single-line with escaped
tabs/newlines, so no string-content line is exempt from
the dedent (the round-379 lesson checked before moving)
and there are no blank lines.

DESIGN (whole body as one helper): the CRLF
normalisation, the anchor assert and the two insertions
are one patch verdict over one blob; splitting them would
publish a half-patched blob whose caller could no longer
tell which anchors were checked. The whole-body input is
already exactly the caller's: blob text in, patched text
out.

EQUIVALENCE: the same blob is normalised, asserted and
patched by the same anchors in the same order, so the same
runtime text is emitted, exactly as before.

## Move

Span 13 lines, body 11, moved verbatim modulo a uniform
four-space dedent to
src/hrobj_blob_object_slots_dispatch.rs (125 lines with
header), 0 lines exempt. Inverse check 0/11 lines
different, run before writing hbc.rs (move385.py). hbc.rs
keeps the 3-line wrapper with signature intact plus one
mod line: 9,317 -> 9,308 lines. Accumulated against
c3b9df8e: +18/-108 tracked, 18 git status entries before
this note (M src/hbc.rs + 9 dispatch modules + 8 notes;
this note makes 19).

## Verification

Evidence in ~/workspace/hr-gate385/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, before and after); labels385.py
  multiset identical before/after (554 templates,
  1,592 occurrences by its own pattern).
- Coverage: 5,965 probes (45 new p385: 31 run,
  8 reject, 3 winplain, 3 machoplain) PASS
  before/after in both modes, logs 19,519 lines each (4
  parallel shards merged to the exact sequential log),
  byte-identical; the p323-memvarnum-dbf flake did not
  fire.
- Assembler-identity gate: 6,863 programs, 0
  differences in both modes, 4,641 .s instrument /
  4,803 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Next candidates

Re-measured after this round (census385-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above seven at 13; giants emit_asm_inner
3,379, check_stmts 970, real_main 628. The chain
chooses; nothing is queued.
