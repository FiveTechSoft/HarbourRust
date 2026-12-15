# HBC split round 325: foreach_lv_int_ok whole body (2026-12-15)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1),
with rounds 317-324 accumulated
uncommitted. No commit, no push, no
rebase/merge. This is the ninth round of
the 317-326 batch: it accumulates
uncommitted on 48f759d1, and push
preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end, per
Antonio's standing instruction of
2026-12-14 to push everything pending
without waiting to be told.

## Census and choice

Re-measured on the tree with rounds
317-324 accumulated (hbc.rs 10,124 lines;
census325.log in ~/workspace/hr-gate325/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447.
Below them operr_helper, mark_settime_argv,
foreach_lv_int_ok and borrow_expr_ok tie
at 28 lines as the largest remaining whole
bodies, then win_thread_helpers,
val_quiet_arg, operr_rewrite, fold_case_chr
and compute_int_only at 27.
foreach_lv_int_ok is taken first of the
tie as the smallest blast radius: a pure
structural predicate over the body
statements, two free names, no shared
state.

What it does: a fixed-size integer-array
`for each` variable materializes a plain
i64 copy (tag-0 pair) every iteration, so
reads are ordinary values; the only
forbidden forms are stores THROUGH the
variable name. The nested targets helper
spots an inline assignment, ++/-- or
indexed compound assignment to the name
inside an expression (recursing through
sequences); the statement walk rejects an
assignment, LOCAL or STATIC declaration,
array store/grow/shrink/insert/delete
(plain and sub-array forms) naming the
variable, an IF/WHILE whose condition
targets it or whose branches fail
recursively, a FOR reusing it as loop
variable or targeting it in bounds/step
or body, a nested FOR EACH (single or
multi) reusing it as loop variable or
failing in its body, and a print,
return-value or call statement whose
expression targets it. Everything else is
allowed. A false verdict makes both
callers reject with the named
borrowed-loop-variable limitation; most
direct store forms are in fact rejected
earlier by the read-only-slot checker, and
this predicate is the second gate (reached
e.g. by ASize, AIns, ADel on the variable
and by nested reuse of it).

## Move

Whole body (span 28, body 26) to
src/foreach_lv_int_ok_dispatch.rs (160
lines with header), verbatim modulo a
uniform four-space dedent; inverse check
in move325.py re-indents and compares
0/26 lines different, 0 exempt, before
writing hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact plus one
`mod` line: 10,124 -> 10,100 lines. The
comment above the wrapper stays in hbc.rs.
Call sites untouched (the fixed-array arm
of the FOR EACH check in check_stmts, and
the same arm in
check_stmt_foreach_multi_loop).

Audit: return type bool; the body is one
tail expression (the all() walk) with no
explicit return, break or continue, and
the wrapper is a tail call returning that
bool exact. One nested fn, targets, and
the match closure capturing name by
reference move with the body; the five
self-recursive calls (IF both branches,
WHILE, FOR, FOR EACH and FOR EACH multi
bodies) resolve to the hbc.rs wrapper via
super::, the arrangement of rounds 308 and
321, so each recursion level passes
through the wrapper unchanged. No
thread-local or static is read or written,
directly or through a callee: the body
reads only the statements and the name
passed in, and no declaration moves. Free
names via super::: Expr, Stmt, and
foreach_lv_int_ok itself for the
self-calls.

## Verification (~/workspace/hr-gate325/)

- Build release before/after OK, 9 warnings
  each, warning lists identical (full
  rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523
  73 B, t1534 26 B byte-exact in both modes
  (before vs after binary).
- Labels: audit 553 templates, 1,645
  occurrences, 0 brute-force and 0 syntactic
  collisions before/after; template multiset
  identical (554 distinct, 1,592 occurrences
  by the labels325.py count).
- Coverage: 2,838 probes (58 new p325: 29
  run fixed-int-array FOR EACH with legal
  bodies - sum/print/store-other/compound/
  inc-other, IF/WHILE/FOR/nested FOR EACH/
  multi FOR EACH reading the loop variable,
  call arg and call statement reading it,
  return-read in a helper, AAdd-other,
  LOCAL-other inside, DESCEND, __enumindex,
  EXIT/LOOP, DO CASE read, two loops,
  helper loop, byref-other, BEGIN
  SEQUENCE/RECOVER, PUBLIC/PRIVATE inside,
  upper-case names; markers call hbc_fn_
  counts + exact stdout; 29 reject exact in
  both modes for stores through the loop
  variable - assign/compound/inc/dec, LOCAL
  inside, AAdd/ASize/AIns/ADel/arrset on
  it, assign in IF condition/body/else,
  WHILE condition/body, FOR loop
  variable/init/bound, nested FOR EACH and
  nested multi reusing it, print/return/
  call-statement/sequence assign, multi
  assign first/second, DO CASE assign,
  second-statement assign; the ASize/AIns/
  ADel and nested-reuse rejects carry this
  predicate's borrowed-loop-variable
  message, the other store forms are
  rejected earlier by the read-only-slot
  checker with its own exact messages) PASS
  before/after in both modes, logs 9,581
  lines each and byte-identical except the
  one documented flake line:
  p323-memvarnum-dbf instrument stdout
  (N before, A after; its stdout is not
  exact-checked since round 324 because it
  is nondeterministic on the before binary
  too, and its markers are identical).
- Assembler-identity gate: 3,776 programs
  (round-324 list 3,718 + 58 p325 probes by
  absolute path, none missing), 0
  differences in both modes; 2,546 with .s
  instrument (2,517 + 29 run probes), 2,588
  normal (2,559 + 29).
- Manifest instrument 2010/2010, row-counted
  (results.tsv 2,015 lines, header
  instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false,
  only t230_registry_guard false, known).

Remote HEAD 0d5839d at start and end
(git ls-remote origin HEAD), unmoved.

Accumulated patch on 48f759d1: 19 git
status entries (M src/hbc.rs +18/-252 vs
48f759d1, 10,100 lines; 9 new dispatch
modules bare_block_locals, cg_data_value,
lift_thread_blocks,
discard_unobserved_forward_blocks,
fold_int, ty_name,
finalize_tag_kind_accessors, scope_check,
foreach_lv_int_ok; 9 notes).

Next re-measured (census325-after.log):
operr_helper, mark_settime_argv and
borrow_expr_ok tied at 28, then
win_thread_helpers, val_quiet_arg,
operr_rewrite, fold_case_chr and
compute_int_only at 27; giants
emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 447. Round 326
closes the batch; it is not started here.
