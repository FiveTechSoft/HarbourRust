# HBC split round 326: borrow_expr_ok whole body (2026-12-15)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1),
with rounds 317-325 accumulated
uncommitted. No commit, no push, no
rebase/merge. This is the tenth and LAST
round of the 317-326 batch: it accumulates
uncommitted on 48f759d1, and the chain
stops here for push preparation
(transplant onto the then-current remote
HEAD plus full re-verification), per
Antonio's standing instruction of
2026-12-14 to push everything pending
without waiting to be told. Round 327 is
not started.

## Census and choice

Re-measured on the tree with rounds
317-325 accumulated (hbc.rs 10,100 lines;
census326.log in ~/workspace/hr-gate326/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447.
Below them operr_helper, mark_settime_argv
and borrow_expr_ok tie at 28 lines as the
largest remaining whole bodies, then
win_thread_helpers, val_quiet_arg,
operr_rewrite, fold_case_chr and
compute_int_only at 27.
borrow_expr_ok is taken first of the tie
as the smallest blast radius: a pure
structural predicate over one expression,
three free names, no shared state of its
own (operr_helper reads the SYNTH_MAIN
thread-local and the macro-fail statics;
mark_settime_argv mutates the whole Prog).

What it does: a parameter some call site
feeds as `a[i]` is borrowed -- the callee
holds the child cell's address only for
the call -- so the expression whitelist
rejects every form that would let the
borrow escape or be reseated: a bare Var
naming the parameter, an inline assignment
to it, or any of those nested inside a
sequence, an indexed compound assignment
(index and right side), a binary or
comparison operand, a call argument, an
index expression (the indexed base itself
is the borrow, so p[i]..p[i][j][k][l]
reads are clean) or an array literal. Two
call forms are clean by name: len(p) and
ValType(p) with exactly one argument,
which read only the length or the tag.
Every other expression form is clean. A
false verdict makes the borrowed-parameter
post-pass reject with the named
borrowed-from-its-caller limitation; many
escape forms are in fact rejected earlier
by the type and extraction checkers, and
this predicate is the second gate (reached
e.g. by passing the parameter on to
another function, which the p326 probes
confirm carries its message).

## Move

Whole body (span 28, body 26) to
src/borrow_expr_ok_dispatch.rs (165 lines
with header), verbatim modulo a uniform
four-space dedent; inverse check in
move326.py re-indents and compares 0/26
lines different, 0 exempt, before writing
hbc.rs. hbc.rs keeps a 3-line wrapper with
the signature intact plus one `mod` line:
10,100 -> 10,076 lines. The comment above
the wrapper stays in hbc.rs. Call sites
untouched (all in
borrow_stmts_ok_dispatch, which already
imports the hbc.rs wrapper by name).

Audit: return type bool; the body is one
match tail expression with two explicit
`return true` exits in the Call arm (the
len and ValType one-argument cases), no
break or continue. Those returns exit the
dispatch fn with the same true the
original returned, and the wrapper is a
tail call returning that bool exact, so
both exits are equivalent. The three all()
closures (sequence, call arguments, array
literal) capturing pname by reference move
with the body; the eighteen self-recursive
calls resolve to the hbc.rs wrapper via
super::, the arrangement of rounds 308,
321 and 325, so each recursion level
passes through the wrapper unchanged. No
thread-local or static declaration moves,
and none is read or written directly: the
only shared state touched is inside
is_builtin (the USER_FUNC_NAMES set in
builtin_names), called in the same order
and number of times as before. Free names
via super::: Expr, is_builtin, and
borrow_expr_ok itself for the self-calls.

## Verification (~/workspace/hr-gate326/)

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
  by the labels326.py count).
- Coverage: 2,910 probes (72 new p326: 34
  run borrowed-parameter reads - Len and
  ValType(p), index/index-expr/index-in-
  index/Index2 reads, bin/cmp/neg/not, seq
  and set-other, LOCAL init, idx-compound
  other and index-read, call arg, nested
  Len call, cmp-Len IIf, ArrLit of Len
  reads, write-through, AAdd/ASize in
  place, print p, FOR bound and WHILE/IF
  conditions reading p, return read,
  call-stmt read, upper-case names, block
  literal with Len(p) argument, two
  borrowed parameters; markers call hbc_fn_
  counts + exact stdout; 38 reject exact in
  both modes for escape forms - return/
  assign/LOCAL/call/call-stmt/seq/cmp/
  ArrLit/AAdd/ASize/foreach/for-lv/print-
  cmp/index-index/idx-compound/len-two-
  args/ValType-two-args/len-bin/else-
  branch/nested-if/return-passon/assign-
  passon/AAdd-passon/AIns/ADel on p,
  Index3/Index4 reads and nested ValType;
  the pass-on, call-stmt pass-on, nested-IF,
  reassign, return-passon and assign-passon
  rejects carry this predicate's
  borrowed-from-its-caller message, the
  other forms are rejected earlier by the
  type/extraction checkers with their own
  exact messages) PASS before/after in both
  modes, logs 9,793 lines each and
  byte-identical (the documented
  p323-memvarnum-dbf flake line also
  matched this round; its stdout is still
  not exact-checked since round 324).
- Assembler-identity gate: 3,848 programs
  (round-325 list 3,776 + 72 p326 probes by
  absolute path, none missing), 0
  differences in both modes; 2,580 with .s
  instrument (2,546 + 34 run probes), 2,622
  normal (2,588 + 34).
- Manifest instrument 2010/2010, row-counted
  (results.tsv 2,015 lines, header
  instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false,
  only t230_registry_guard false, known).

Remote HEAD 0d5839d at start and end
(git ls-remote origin HEAD), unmoved for
the whole batch.

Accumulated patch on 48f759d1, batch
317-326 complete: 21 git status entries
(M src/hbc.rs +20/-278 vs 48f759d1,
10,076 lines; 10 new dispatch modules
bare_block_locals, cg_data_value,
lift_thread_blocks,
discard_unobserved_forward_blocks,
fold_int, ty_name,
finalize_tag_kind_accessors, scope_check,
foreach_lv_int_ok, borrow_expr_ok; 10
notes). The chain stops here; push
preparation (transplant over the
then-current remote plus full
re-verification) is next, and the chain
resumes only after push confirmation in
remote.

Next re-measured (census326-after.log):
operr_helper and mark_settime_argv tied at
28, then win_thread_helpers, val_quiet_arg,
operr_rewrite, fold_case_chr and
compute_int_only at 27; giants
emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 447. Round 327
is not started here.
