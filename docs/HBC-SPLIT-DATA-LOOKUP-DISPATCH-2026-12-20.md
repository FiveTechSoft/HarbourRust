# HBC split round 383: data_lookup whole body (2026-12-20)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the SEVENTH round of the 377-386 batch:
rounds accumulate uncommitted in local; push preparation
comes at batch close, after round 386 (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted. No incidents.

## Census and choice

Re-measured on the round-382 tree (hbc.rs 9,335 lines;
census383.log in ~/workspace/hr-gate383/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, above ten bodies
at 13. data_lookup goes next as the smallest blast radius
of the 13 tie: it only reads the CLASSES table, emits no
asm, mints no labels and mutates nothing; its callers keep
the wrapper with name and signature exact, so no caller
changes. compute_int_only writes four thread-locals the
checker reads program-wide (FD1_OPEN, FD1_PENDING,
FD2_DEPS, INT_ONLY_DATA) and dereferences raw store
pointers under unsafe; cg_dyn_string_unary emits asm with
fresh labels. Of the other 13s: trace_location,
cg_f64_load_inner and cg_dyn_substr emit asm;
fd1_final_check writes FD1_OPEN; fd1_data_read calls
type_expr and mutates env/sigs; concat_operand_vars and
collect_concat_operands recurse and push into the
caller's Vec; hrobj_blob_object_slots rewrites the object
runtime blob text; first_nested_counter is indented one
space, not four, so the uniform dedent does not apply
verbatim.

What it does: the flat DATA offset of a member name in a
class or any ancestor (the parent chain is walked in
order, first match wins), or None when no ancestor
declares it. Callers use is_some/is_none as the
DATA-vs-method/ClassName verdict and expect() the offset
for slot read/write codegen. Measured bounds, kept as
they are: a child redeclaring the same DATA name shadows
the parent's slot (the child's INIT is read); a DATA
named classname wins over the ClassName() verdict for a
plain read, while assigning o:ClassName with no such
DATA is rejected; a member declared only in a child or a
sibling is rejected on the parent/sibling; ValType(o:v)
and Len(o:s) over a DATA read are rejected in this
increment; reading a NIL DATA in arithmetic fails at run
time with a type error.

## Audit

One closure (the CLASSES.with borrow) and one early
`return Some` inside it move whole with the body (same
closure, same function); no break, continue, recursion or
unsafe. The thread-local CLASSES stays declared in hbc.rs
and is read in the module via super::, once. Nothing is
written anywhere. No comment lines move with the body and
there are no string literals at all, so no line is exempt
from the dedent (the round-379 lesson checked before
moving).

DESIGN (whole body as one helper): the ancestor walk and
the first-match rule are one verdict over one name;
splitting the walk from the match would publish a partial
lookup whose callers could no longer tell an inherited
slot from a shadowed one. The whole-body input is already
exactly the callers': the class and the name in, the
optional offset out.

EQUIVALENCE: the same class and name yield the same
offset by the same walk in the same order, so the same
checker verdicts and the same slot codegen are taken,
exactly as before.

## Move

Span 13 lines, body 11, moved verbatim modulo a uniform
four-space dedent to src/data_lookup_dispatch.rs (128
lines with header), 0 lines exempt. Inverse check 0/11
lines different, run before writing hbc.rs (move383.py).
hbc.rs keeps the 3-line wrapper with signature intact
plus one mod line: 9,335 -> 9,326 lines. Accumulated
against c3b9df8e: +14/-86 tracked, 14 git status entries
(M src/hbc.rs + 7 dispatch modules + 6 notes; this note
makes 15).

## Verification

Evidence in ~/workspace/hr-gate383/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, before and after); labels383.py
  multiset identical before/after (554 templates,
  1,592 occurrences by its own pattern).
- Coverage: 5,875 probes (39 new p383: 27 run, 7 reject,
  1 runfail, 2 winplain, 2 machoplain) PASS before/after
  in both modes, logs 19,205 lines each (4 parallel
  shards merged to the exact sequential log),
  byte-identical; the p323-memvarnum-dbf flake did not
  fire.
- Assembler-identity gate: 6,773 programs, 0
  differences in both modes, 4,564 .s instrument /
  4,726 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Next candidates

Re-measured after this round (census383-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above nine at 13; giants emit_asm_inner
3,379, check_stmts 970, real_main 628. The chain
chooses; nothing is queued.
