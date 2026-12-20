# HBC split round 382: dbf_result whole body (2026-12-20)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the SIXTH round of the 377-386 batch:
rounds accumulate uncommitted in local; push preparation
comes at batch close, after round 386 (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted. One incident: a runtime restart killed the first
before-probe run mid-flight; its truncated shard logs are
preserved in ~/workspace/hr-gate382/ (*.truncated.log), the
tree was verified intact (hbc.rs 9,345, 11 status entries)
and the run was re-executed from zero. No figure comes
from the truncated run.

## Census and choice

Re-measured on the round-381 tree (hbc.rs 9,345 lines;
census382.log in ~/workspace/hr-gate382/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, above two bodies at 14 (dbf_result,
cg_dyn_string_unary) and ten at 13.
dbf_result goes next as the smaller blast radius of the
14 tie: it only reads, emits no asm, mints no labels and
mutates nothing; its callers in eight modules keep the
wrapper with name and signature exact, so no caller
changes. compute_int_only writes four thread-locals the
checker reads program-wide (FD1_OPEN, FD1_PENDING,
FD2_DEPS, INT_ONLY_DATA) and dereferences raw store
pointers under unsafe; cg_dyn_string_unary emits asm with
fresh labels and calls cg_data_value, is_builtin and
operr_enabled.

What it does: the result type of a DBF work-area call, or
None when the id is not one. IndexKey is StrOwn when it
is the builtin (not shadowed by a user function) and not
declared EXTERNAL; under --harbour-rdd ten ids are Dyn
(every one is also Dyn in the final match, so hb_rdd
changes no outcome); the final match gives Dyn for the
select/alias/close family and the movement family, I64
for Select() and recno/lastrec/reccount/fcount, Bool for
Used() and bof/eof/deleted/dbusearea/ordlistadd/dbseek/
found/dbfindexon/dbfcreatememo/dbfindextag. Select()/
Alias()/Used() reach it as dbselectfn/dbaliasfn/dbusedfn
(the parser rename). Measured bounds, kept as they are:
with no work area open most calls fail at run time
(IndexKey with DBCMD/2001 ORDKEY), while Select/Used/
Alias/DbCloseAll/DbCommit/DbCloseArea and Reccount (0)
run; a user FUNCTION IndexKey shadows the builtin but a
user FUNCTION RecNo does not (the match arm has no
is_builtin guard, the DBF path is still taken); EXTERNAL
INDEXKEY takes the bridge thunk instead (linkfail without
the C object); DbFieldRef is rejected as an unknown
function despite Some(Dyn) here; Used(1) and Len(Alias())
are rejected; IndexKey on windows is rejected (native
Linux DBF adapter).

## Audit

Two early `return Some(..)` move whole with the body
(same function); no break, continue, recursion, closure
or unsafe. The thread-local EXTERNS stays declared in
hbc.rs and is read in the module via super::, once;
is_builtin, hb_rdd and Ty likewise. Nothing is written
anywhere. No comment lines move with the body and there
are no multi-line string literals (every string opens and
closes on its own line), so no line is exempt from the
dedent (the round-379 lesson checked before moving).

DESIGN (whole body as one helper): the indexkey guard,
the hb_rdd arm and the final table are one verdict over
one id; splitting any arm out would publish a partial
type table whose callers could no longer tell a shadowed
or EXTERNAL indexkey from the builtin. The whole-body
input is already exactly the callers': the id in, the
Option type out.

EQUIVALENCE: the same id yields the same type by the same
tests in the same order, so the same checker verdicts and
the same codegen arms are taken, exactly as before.

## Move

Span 14 lines, body 12, moved verbatim modulo a uniform
four-space dedent to src/dbf_result_dispatch.rs (129
lines with header), 0 lines exempt. Inverse check 0/12
lines different, run before writing hbc.rs (move382.py).
hbc.rs keeps the 3-line wrapper with signature intact
plus one mod line: 9,345 -> 9,335 lines. Accumulated
against c3b9df8e: +12/-75 tracked, 12 git status entries
(M src/hbc.rs + 6 dispatch modules + 5 notes; this note
makes 13).

## Verification

Evidence in ~/workspace/hr-gate382/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, before and after); labels382.py
  multiset identical before/after (554 templates,
  1,592 occurrences by its own pattern).
- Coverage: 5,836 probes (51 new p382: 25 runfail,
  18 run, 3 reject, 1 linkfail, 1 winreject, 1 winplain,
  2 machoplain) PASS before/after in both modes, logs
  19,071 lines each (4 parallel shards merged to the
  exact sequential log), byte-identical; the
  p323-memvarnum-dbf flake did not fire.
- Assembler-identity gate: 6,734 programs, 0
  differences in both modes, 4,532 .s instrument /
  4,694 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Next candidates

Re-measured after this round (census382-after.log):
compute_int_only alone at 27, then cg_dyn_string_unary
alone at 14, above ten at 13; giants emit_asm_inner
3,379, check_stmts 970, real_main 628. The chain
chooses; nothing is queued.
