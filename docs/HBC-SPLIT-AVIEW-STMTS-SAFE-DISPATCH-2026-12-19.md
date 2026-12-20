# HBC split round 377: aview_stmts_safe whole body (2026-12-19)

Local only, on c3b9df8e (push of batch 367-376 confirmed in
remote main as 6a4e48f over f5b9cdf). No commit, no push, no
rebase/merge. This is the FIRST round of the 377-386 batch:
rounds accumulate uncommitted in local; push preparation
comes at batch close, after round 386 (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 6a4e48f by ls-remote at the start and 6a4e48f
by ls-remote at the end. Nothing was rebased, merged or
reverted.

## Census and choice

Re-measured on the c3b9df8e tree (hbc.rs 9,398 lines;
census377.log in ~/workspace/hr-gate377/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands at 27
and three bodies tie at 15: cg_sarr_root, cg_aview_whole
and aview_stmts_safe. aview_stmts_safe goes next as the
smallest blast radius of the tie: a pure whitelist over
one statement list, no thread-local or static, no asm
emission and no callee beyond aview_expr_safe and itself,
where cg_sarr_root emits asm and reads CUR_FN through
module_static, cg_aview_whole emits asm with an
unreachable! arm, and compute_int_only writes four
thread-locals the checker reads program-wide (FD1_OPEN,
FD1_PENDING, FD2_DEPS, INT_ONLY_DATA) and dereferences
raw store pointers under unsafe. Its one call site,
aview_candidates_dispatch, keeps importing the hbc.rs
wrapper through super:: with name and signature exact,
so no caller changes; hbc.rs itself has no direct call
site beyond the recursion, which resolves through the
wrapper via super::.

What it does: decide whether every statement in a
candidate read-only array-view parameter's body is safe
for the view contract. Local, Static and Assign to
another name, Print in cell context, a value Return and
a CallStmt are safe when their expressions are
aview_expr_safe; a bare Return, Exit and Loop are safe
outright; If, While and For recurse into their
conditions, bounds, step and bodies (the For variable
must not be the parameter); every other statement kind
rejects conservatively. Measured bounds, kept as they
are: with cell evidence a safe body pins the view and
runs (local/static/assign to another name, cell
classification prints, value and bare returns, exit/loop,
forwarding whole or by cell to a safe leaf, if/while/for
and their nesting, two view parameters), while evidence
plus an intent-unsafe body is the named array-view
rejection (assigning or shadowing the parameter, using
it as the For variable, ForEach and multi-ForEach,
Switch, Try, element set, AAdd/ASize/AIns/ADel/AFill, an
unrelated memvar or hash statement, an unsafe branch or
loop body at any depth, returning or printing the whole
parameter, storing its cell or whole value, and
forwarding to a mutating or escaping leaf); a direct
print of a view cell and a whole-parameter ValType read
are named rejections of their own.

## Audit

The return type is bool, and the all() over the
statement list is the whole body: no return, break or
continue. The one closure, the match over each
statement, moves whole with its captures. The four
recursive calls in the If, While and For arms keep the
name aview_stmts_safe and resolve via super:: to the
hbc.rs wrapper, and the nine aview_expr_safe calls keep
their order and number, short-circuiting identically
(all() and && unchanged, For checking step, start, end,
body in that order). No thread-local or static is read
or written and no declaration moves; the free names are
the Stmt and Sig types and the aview_expr_safe and
aview_stmts_safe wrappers via super::. The read-only-view
comment above the signature stays in hbc.rs with the
wrapper; the body's two comment lines move with it.

DESIGN (whole body as one helper): the arms are one
whitelist over one statement list sharing the parameter,
the signature table and the strict flag; splitting any
arm out would publish a partial verdict whose caller
could no longer pin the view. The whole-body input is
already exactly the caller's: the statements, parameter,
signatures and strict flag in, the safety verdict out.

EQUIVALENCE: the same statements yield the same verdict
in the same short-circuit order, the same aview bits are
cleared by the fixed point, and the same view is pinned
or the same named rejection fires, exactly as before.

## Move

Span 15 lines, body 13, moved verbatim modulo a uniform
four-space dedent to src/aview_stmts_safe_dispatch.rs
(157 lines with header). Inverse check 0/13 lines
different, 0 exempt, run before writing hbc.rs
(move377.py). hbc.rs keeps the 3-line wrapper with
signature intact plus one mod line: 9,398 -> 9,387
lines. Accumulated against c3b9df8e: +2/-13 tracked,
3 git status entries (M src/hbc.rs + 1 dispatch module
+ this note).

## Verification

Evidence in ~/workspace/hr-gate377/.

- Build release before/after OK, 9 warnings, lists
  identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes.
- Labels: 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions
  (audit_labels.py); labels377.py multiset identical
  before/after (554 templates, 1,592 occurrences by its
  own pattern).
- Coverage: 5,608 probes (53 new p377: 20 run, 29
  rejects, 4 winplain) PASS before/after in both modes,
  logs 18,331 lines each, byte-identical (4 parallel
  shards merged to the exact sequential log).
- Assembler-identity gate: 6,506 programs, 0
  differences in both modes, 4,323 .s instrument /
  4,485 normal.
- Manifests row-counted: instrument 2010/2010
  (results.tsv 2,015 lines, 2,010 data rows, header
  true), normal 2009/2010 (header false, only
  t230_registry_guard, the instrument-only guard).

A runtime restart truncated the first probe-before run
(before any move; tree verified intact, 0 git status
entries, hbc.rs 9,398): truncated shards and log
preserved as *.truncated-restart and the probe-before
run re-run from zero; no figure comes from a truncated
run.

## Next candidates

Re-measured after this round (census377-after.log):
compute_int_only alone at 27, then cg_sarr_root and
cg_aview_whole tied at 15, then four bodies at 14
(operr_code_for_expr, dbf_windows_literal_path,
dbf_result, cg_dyn_string_unary); giants emit_asm_inner
3,379, check_stmts 970, real_main 628. The chain
chooses; nothing is queued.
