# HBC split round 379: cg_sarr_root whole body (2026-12-19)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the THIRD round of the 377-386 batch:
rounds accumulate uncommitted in local; push preparation
comes at batch close, after round 386 (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted.

Two incidents, both preserved in ~/workspace/hr-gate379/
and neither contributing a figure. First attempt: the
uniform dedent also stripped the leading four spaces of
the body's multi-line string-content lines, which are asm
text; the instrument gate diffed on exactly those lines
(shared-cell-iif branches/repeat, verify379-attempt1-
gatediff.log). The tree was restored from the before-tree
and the move redone with those lines exempt. Second: a
runtime restart killed the verification during the
after-coverage run; the tree was verified intact at the
post-move state, the truncated shard logs preserved
(*.attempt2-truncated.log), and the after coverage plus
both manifests re-run from zero. Every figure below comes
from a complete run.

## Census and choice

Re-measured on the round-378 tree (hbc.rs 9,376 lines;
census379.log in ~/workspace/hr-gate379/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27 and cg_sarr_root alone at 15, above four bodies at
14 (operr_code_for_expr, dbf_windows_literal_path,
dbf_result, cg_dyn_string_unary). cg_sarr_root goes next
as the largest separable body below compute_int_only,
which writes four thread-locals the checker reads
program-wide (FD1_OPEN, FD1_PENDING, FD2_DEPS,
INT_ONLY_DATA) and dereferences raw store pointers under
unsafe. Its 15 call sites in 11 modules keep the hbc.rs
wrapper with name and signature exact, so no caller
changes.

What it does: the S4 shared-array root load with the
tag-16 guard. A module static's canonical casilla is its
shared .data label -- cmpq $16, label(%rip); jne
hbc_type_error; mov label+8(%rip), reg -- with the owner
read from CUR_FN, so a callee's rebuild is visible in
every later load. A local alias holds its own copy of
the reference: mov -(off-8)(%rbp), reg; cmpq $16,
-off(%rbp); jne hbc_type_error (Harbour rebind
semantics: b := a then a := {..} keeps b on the old
array). Callers pass %r11 (12 sites) or %rdi (3: clone,
aadd, asize). Measured bounds, kept as they are: local
roots (index, nested, store, len/valtype, aadd, afill,
ains/adel, asize, clone, cell inc, alias share and
rebind, parameter, two roots, string cells, atail) and
module roots (index/len, store, writer and reader across
procedures, callee rebuild, aadd, asize, alias then
rebuild, nested, two statics, cell inc, empty, mixed)
all run; a local root rebound to a scalar, NIL or a
string compiles and the guard type-errors at runtime; a
module static assigned a scalar or NIL, afill/ains on
it, aclone of it and passing it as a call argument are
named checker rejections, as is aclone of a scalar
literal; on the windows target aclone of a literal local
is rejected too, so the local arm is linux-only as
measured while the module arm compiles there.

## Audit

No return, break, continue or recursion; the one
closure, |c| c.borrow().clone() on CUR_FN, moves whole
with the body. The CUR_FN thread-local declaration stays
in hbc.rs and is read via super::, once, in the module
arm only, exactly as before; module_static is reached
via super:: as well (two calls, same order). No
declaration moves. No comment lines inside the body; the
five-line comment above the signature stays with the
wrapper in hbc.rs. The asm text, its @HBC_TAG_KIND@
markers and the emission order are byte-exact as before,
so every caller's .s is unchanged.

DESIGN (whole body as one helper): the two arms are one
root load over one binding kind sharing the guard and
the destination register; splitting either arm out
would publish a root load whose caller could no longer
tell a canonical casilla from an alias copy. The
whole-body input is already exactly the caller's: the
id, the slot, the register and the output in, the
guarded root pointer in reg out.

EQUIVALENCE: the same binding emits the same guard and
the same load in the same order, the same rebuild is
seen through the label, and the same alias keeps its
copy, exactly as before.

## Move

Span 15 lines, body 13, moved verbatim modulo a uniform
four-space dedent to src/cg_sarr_root_dispatch.rs
(148 lines with header). Six lines are exempt from the
dedent and move byte-identical, counted: two format!
closing lines at column 0 and four multi-line
string-content lines whose leading four spaces are asm
text. Inverse check 0/13 lines different, 6 exempt, run
before writing hbc.rs (move379.py). hbc.rs keeps the
3-line wrapper with signature intact plus one mod line:
9,376 -> 9,365 lines. Accumulated against c3b9df8e:
+6/-39 tracked, 6 git status entries (M src/hbc.rs + 3
dispatch modules + 2 notes; this note makes 7).

## Verification

Evidence in ~/workspace/hr-gate379/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py); labels379.py multiset identical
  before/after (554 templates, 1,592 occurrences by its
  own pattern).
- Coverage: 5,691 probes (44 new p379: 28 run, 3
  runfail, 7 rejects, 5 winplain, 1 winreject) PASS
  before/after in both modes, logs 18,609 lines each
  (4 parallel shards merged to the exact sequential
  log), identical except one line: the known
  p323-memvarnum-dbf flake stdout (N before, A after, in
  instrument; nondeterministic on the before binary too
  since round 324, markers and assembler gate exact).
- Assembler-identity gate: 6,589 programs, 0
  differences in both modes, 4,390 .s instrument /
  4,552 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Next candidates

Re-measured after this round (census379-after.log):
compute_int_only alone at 27, then four bodies at 14
(operr_code_for_expr, dbf_windows_literal_path,
dbf_result, cg_dyn_string_unary); giants emit_asm_inner
3,379, check_stmts 970, real_main 628. The chain
chooses; nothing is queued.
