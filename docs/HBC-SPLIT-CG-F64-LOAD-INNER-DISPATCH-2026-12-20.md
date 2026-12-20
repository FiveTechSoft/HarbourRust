# HBC split round 384: cg_f64_load_inner whole body (2026-12-20)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the EIGHTH round of the 377-386 batch:
rounds accumulate uncommitted in local; push preparation
comes at batch close, after round 386 (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted. One incident: the first coverage-before run was
killed (SIGTERM) before finishing; no figure was taken
from it, the tree was verified intact and the run was
repeated from scratch with the before binary, completing
OK. The move script's first audit assertion also tripped
on the match-alternation `|` (Call|Send) before writing
anything; the audit was corrected to count it as
alternation, not a closure, and re-run.

## Census and choice

Re-measured on the round-383 tree (hbc.rs 9,326 lines;
census384.log in ~/workspace/hr-gate384/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, cg_dyn_string_unary alone at 14, above nine bodies
at 13. cg_f64_load_inner goes next as the smallest blast
radius of the 13 tie: it is a pure dispatch match
delegating every arm to the already-extracted
cg_f64_seq_calls, cg_f64_scalars and cg_f64_bin modules,
emits no asm itself, mints no labels, reads no
thread-local and mutates nothing of its own; its single
caller cg_f64_load keeps the wrapper with name and
signature exact, so no caller changes. compute_int_only
writes four thread-locals the checker reads program-wide
(FD1_OPEN, FD1_PENDING, FD2_DEPS, INT_ONLY_DATA) and
dereferences raw store pointers under unsafe;
cg_dyn_string_unary emits asm with fresh labels. Of the
other 13s: trace_location and cg_dyn_substr emit asm
(trace_location also writes TRACE_LINE); fd1_final_check
writes FD1_OPEN; fd1_data_read calls type_expr, which
mutates env/sigs; concat_operand_vars and
collect_concat_operands recurse and push into the
caller's Vec; hrobj_blob_object_slots rewrites the
object runtime blob text and asserts its anchors;
first_nested_counter is indented one space, not four, so
the uniform dedent does not apply verbatim.

What it does: load a float expression into %xmm0 with
its dec metadata, dispatching by shape -- Seq, Float,
FloatV (a negated literal), Var, Bin and Call|Send each
go to their extracted arm module; an inline `:=` (Set)
and any other shape are unreachable, the checker having
restricted float loads to those forms. Measured bounds,
kept as they are: inline `:=` of a float in an expression
is rejected; float mixed with a string or logical is
rejected; a float array literal is rejected; a method
multiplying a float DATA member is rejected (Dyn payload
not unpacked by kind), while a method returning a float
literal composes; NIL plus a float compiles on the Dyn
path and fails at run time; division by 0.0 fails at run
time.

## Audit

No closures (the single `|` is match alternation
Call|Send), no return, break, continue, recursion or
unsafe; the match is the whole body and moves whole, arm
order and guards exact. The delegated modules
(cg_f64_bin, cg_f64_scalars, cg_f64_seq_calls) and the
types Expr, CgLocal, Sig and Target stay declared in
hbc.rs and are read in the module via super::. Nothing
is written anywhere by the dispatch itself. No comment
lines move with the body and the only string literals
are the two single-line unreachable! messages, so no
string-content line is exempt from the dedent (the
round-379 lesson checked before moving); one blank line
in the body is exempt and counted.

DESIGN (whole body as one helper): the shape dispatch is
one verdict over one expression; splitting arms further
would publish partial loads whose caller could no longer
tell which shapes are reachable. The whole-body input is
already exactly the caller's: the expression and codegen
state in, the load emitted to out.

EQUIVALENCE: the same expression takes the same arm by
the same match in the same order, delegating to the same
modules with the same arguments, so the same asm is
emitted, exactly as before.

## Move

Span 13 lines, body 11, moved verbatim modulo a uniform
four-space dedent to src/cg_f64_load_inner_dispatch.rs
(136 lines with header), 1 line exempt (the blank line).
Inverse check 0/11 lines different, run before writing
hbc.rs (move384.py). hbc.rs keeps the 3-line wrapper
with signature intact plus one mod line: 9,326 -> 9,317
lines. Accumulated against c3b9df8e: +16/-97 tracked,
16 git status entries (M src/hbc.rs + 8 dispatch modules
+ 7 notes; this note makes 17).

## Verification

Evidence in ~/workspace/hr-gate384/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, before and after); labels384.py
  multiset identical before/after (554 templates,
  1,592 occurrences by its own pattern).
- Coverage: 5,920 probes (45 new p384: 34 run, 5
  reject, 2 runfail, 2 winplain, 2 machoplain) PASS
  before/after in both modes, logs 19,367 lines each (4
  parallel shards merged to the exact sequential log),
  byte-identical; the p323-memvarnum-dbf flake did not
  fire.
- Assembler-identity gate: 6,818 programs, 0
  differences in both modes, 4,604 .s instrument /
  4,766 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Next candidates

Re-measured after this round (census384-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above eight at 13; giants emit_asm_inner
3,379, check_stmts 970, real_main 628. The chain
chooses; nothing is queued.
