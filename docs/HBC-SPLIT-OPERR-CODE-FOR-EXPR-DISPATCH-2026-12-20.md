# HBC split round 381: operr_code_for_expr whole body (2026-12-20)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the FIFTH round of the 377-386 batch:
rounds accumulate uncommitted in local; push preparation
comes at batch close, after round 386 (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted. No incidents this round.

## Census and choice

Re-measured on the round-380 tree (hbc.rs 9,355 lines;
census381.log in ~/workspace/hr-gate381/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, above three bodies at 14 (operr_code_for_expr,
dbf_result, cg_dyn_string_unary).
operr_code_for_expr goes next as the smallest blast
radius of the 14 tie: it only reads, emits no asm, mints
no labels and mutates nothing; two call sites
(cg_expr_dispatch and cg_f64_load in hbc.rs), both
keeping the wrapper with name and signature exact, so no
caller changes. compute_int_only writes four
thread-locals the checker reads program-wide (FD1_OPEN,
FD1_PENDING, FD2_DEPS, INT_ONLY_DATA) and dereferences
raw store pointers under unsafe; dbf_result reads
EXTERNS, calls is_builtin and hb_rdd and is called from
many modules; cg_dyn_string_unary emits asm with fresh
labels and calls cg_data_value, is_builtin and
operr_enabled.

What it does: the operator-error code for a Bin
expression, asked after codegen when both operands are
operr_simple; the code feeds operr_rewrite, which stamps
it into hbc_err_op before the type-error jumps (Linux
only). Var +/- Int "1" on a line the parser recorded in
INCDEC_LINES (the standalone ++/-- desugaring) is
1086/1087; Bin('-', Int "0", _), the parser's unary
minus, is 1080; any other Bin defers to
operr_code_for_bin (+1081 -1082 *1083 /1084 %1085
^1088); a non-Bin is None, unreachable from the two
callers, which both guard on Bin. Measured bounds, kept
as they are: plain n + 1, n - 1 and n += 1 are
1081/1082, not 1086/1087 (their line has no
INCDEC_LINES entry), even on the line after an m++;
0 - n is 1080 like -n; n - 0 is 1082; nested
(n * 2) + 1 stamps both codes and the outer + is the
one reported; the f64 path ((n + 1) * 1.5,
(-n) * 1.5) stamps the same codes; windows and macho
stamp none.

## Audit

One early `return Some(..)` moves whole with the body
(same function); no break, continue, recursion, closure
or unsafe. The thread-locals CUR_STMT_LINE and
INCDEC_LINES stay declared in hbc.rs and are read in
the module via super::, once each, in the same order;
Expr and operr_code_for_bin likewise. Nothing is
written anywhere. One comment line moves with the body
and there are no multi-line string literals (only "1"
and "0"), so no line is exempt from the dedent (the
round-379 lesson checked before moving).

DESIGN (whole body as one helper): the inc/dec line
test, the unary-minus arm and the deferral to the
per-operator table are one verdict over one expression;
splitting any arm out would publish a partial code
choice whose callers could no longer tell an increment
from a plain add. The whole-body input is already
exactly the callers': the expression in, the Option
code out.

EQUIVALENCE: the same expression yields the same code
by the same tests in the same order, so the same movq
stamp is written before the same error jumps and the
same BASE error is reported, exactly as before.

## Move

Span 14 lines, body 12, moved verbatim modulo a uniform
four-space dedent to
src/operr_code_for_expr_dispatch.rs (129 lines with
header), 0 lines exempt. Inverse check 0/12 lines
different, run before writing hbc.rs (move381.py).
hbc.rs keeps the 3-line wrapper with signature intact
plus one mod line: 9,355 -> 9,345 lines. Accumulated
against c3b9df8e: +10/-63 tracked, 10 git status
entries (M src/hbc.rs + 5 dispatch modules + 4 notes;
this note makes 11).

## Verification

Evidence in ~/workspace/hr-gate381/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py, before and after); labels381.py
  multiset identical before/after (554 templates,
  1,592 occurrences by its own pattern).
- Coverage: 5,785 probes (46 new p381: 28 runfail,
  14 run, 2 winplain, 2 machoplain) PASS before/after
  in both modes, logs 18,881 lines each (4 parallel
  shards merged to the exact sequential log),
  byte-identical; the p323-memvarnum-dbf flake did
  not fire.
- Assembler-identity gate: 6,683 programs, 0
  differences in both modes, 4,484 .s instrument /
  4,646 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

## Next candidates

Re-measured after this round (census381-after.log):
compute_int_only alone at 27, then two bodies at 14
(dbf_result, cg_dyn_string_unary), above ten at 13;
giants emit_asm_inner 3,379, check_stmts 970,
real_main 628. The chain chooses; nothing is queued.
