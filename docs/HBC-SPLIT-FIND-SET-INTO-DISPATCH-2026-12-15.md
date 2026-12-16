# HBC split round 336: find_set_into whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578) plus rounds 327-335
accumulated uncommitted. No commit, no
push, no rebase/merge. This is the
TENTH and LAST round of the 327-336
batch: the batch is complete and
accumulates uncommitted; push
preparation comes now at batch close
(transplant onto the then-current
remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told. Round 337 is not
started here.

Remote HEAD moved during this round:
07d8b75 by ls-remote at the start,
36ab8b97 by ls-remote at the end.
Nothing was rebased or reverted; the
batch push preparation must transplant
onto 36ab8b97 (or the then-current
HEAD) and re-verify in full, as usual.

## Census and choice

Re-measured on b6d86578 plus rounds
327-335 (hbc.rs 9,871 lines;
census336.log in ~/workspace/hr-gate336/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
447. Below them compute_int_only
stands alone at 27, expr_mentions at
26, data_store_check and alias_prepare
tie at 25, and six whole bodies tie
at 24: stmts_use_dbf, find_set_into,
finalize_threads,
finalize_threads_windows, cg_strformat
and alias_hazard. find_set_into goes
first as the smaller blast radius:
compute_int_only writes four
thread-locals the checker reads
program-wide and dereferences raw
pointers under unsafe; expr_mentions
is called from all over the checker
and codegen; data_store_check writes
the DATA_OBJ thread-local and
alias_prepare writes ALIAS_INFO;
stmts_use_dbf feeds the DBF field
rewrite decision for the whole
program; the finalize_threads pair
rewrites the whole emitted assembly
for threaded programs; cg_strformat
emits assembly; alias_hazard reads
ALIAS_INFO. This scan is pure, with
exactly one caller (the Print arm of
check_stmts), and reads and writes no
shared state.

What it does: scan one output item for
an assignment or ++/-- to a Dyn root
borrowed by a cell read in the same
output statement (the roots are
collected by collect_dyn_index_roots,
which stays in hbc.rs). Expr::Set to a
root and Expr::Inc on a root return
the root name; a Set to any other name
recurses into its right-hand side. Seq
and ArrLit elements, Bin/Cmp/LAnd/LOr
operands, LNot, Call arguments,
Index/Index2/Index3/Index4 index
expressions and the IdxCompound index
and right-hand side are traversed in
written order, so the first root found
is the one the caller names in its
"borrowed by a cell read" rejection.
Everything else -- HashLit, BlockLit,
Send, ByRef and the leaf forms --
returns None. Measured quirks, kept as
they are: a cell compound assign
(x[2] += e) is not a Set to the root
and is not caught here (it is rejected
later for Dyn roots on other grounds);
computed array-literal items, a hash
literal indexed in place, a codeblock
capturing the root and an assignment
inside message-send arguments do not
parse or check in this increment, so
those non-traversed shapes are
unreachable from source today.

## Move

Whole body (span 24, body 22) to
src/find_set_into_dispatch.rs
(160 lines with header), verbatim
modulo a uniform four-space dedent;
inverse check in move336.py re-indents
and compares 0/22 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
9,871 -> 9,851 lines. Call site
untouched (the one caller in the Print
arm of check_stmts, which already
calls the hbc.rs wrapper by name).

Audit: return type Option<String>;
the two early returns (Set to a root,
Inc on a root) and every arm value
move whole with the body, so the
wrapper tail call returns exactly what
the original returned on every path.
No break, continue or loop anywhere;
the recursive calls keep the name
find_set_into and resolve via super::
to the hbc.rs wrapper, in the same
order and number of calls as before.
No thread-local or static is read or
written and no declaration moves.
Free names via super::: the
find_set_into wrapper and the Expr
type.

## Verification (~/workspace/hr-gate336/)

- Build release before/after OK, 9
  warnings each, warning lists
  identical (full rebuild via touch
  src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B byte-exact in
  both modes (before vs after binary).
- Labels: audit 553 templates, 1,645
  occurrences, 0 brute-force and 0
  syntactic collisions before/after;
  template multiset identical (554
  distinct, 1,592 occurrences by the
  labels336.py count).
- Coverage: 3,543 probes (65 new p336:
  18 run ok - borrow only, set/inc
  other var, set before/after print,
  set with no borrow, borrow one root
  set the other, two borrows, cell
  assign statement, hash literal, block
  Eval, byref other, nested/string
  cells, loop borrow, helper cell,
  prior-stmt set; markers exact:
  hbc_fn_main definition, call
  hbc_print_dyn, call hbc_dfree, call
  hbc_print_i64; 5 winplain windows
  borrow/set-other/set-after/
  string-cell/two-borrows; 42 reject
  exact in both modes - 36 "borrowed by
  a cell read" (set before/after/
  nested-rhs/rhs-bin/self-rhs, inc/dec,
  seq, bin/cmp/land/lor/lnot, call
  args, index/index2/3/4 exprs,
  idxcompound rhs, two roots order,
  borrow in bin/cmp/seq/index-expr,
  array/string values, upper name,
  compound assign, string cell, helper
  root) + 6 measured quirks (computed
  arrlit items, block capture, cell
  compound, hash indexed in place,
  send-arg assign)) PASS before/after
  in both modes, logs 11,853 lines
  each, byte-identical (the documented
  p323-memvarnum-dbf flake did not
  trigger this round).
- Assembler-identity gate: 4,481
  programs (round-335 list 4,416 + 65
  p336 probes by absolute path, none
  missing), 0 differences in both
  modes; 3,000 (2,977 + 23) with .s
  instrument and 3,063 (3,040 + 23)
  normal - the 42 rejects emit no .s
  in either mode.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015
  lines, header instrument true,
  2,010 data rows, 0 false);
  normal 2009/2010 (header false,
  2,015 lines, 2,010 data rows, only
  t230_registry_guard false, known).

Remote HEAD 07d8b75 at start and
36ab8b97 at end (git ls-remote origin
refs/heads/main): the remote moved
during the round; no rebase, nothing
reverted.

Accumulated patch on b6d86578, batch
327-336 COMPLETE (10 of 10): 21 git
status entries (M src/hbc.rs
+20/-245, 9,851 lines; new modules
mark_settime_argv_dispatch,
operr_helper_dispatch,
fold_case_chr_dispatch,
val_quiet_arg_dispatch,
win_thread_helpers_dispatch,
operr_rewrite_dispatch,
cg_default_value_dispatch,
prescan_numeric_dispatch,
memory_builtin_source_dispatch and
find_set_into_dispatch; notes for
rounds 327, 328, 329, 330, 331, 332,
333, 334, 335 and 336). Push
preparation at batch close:
transplant onto the then-current
remote HEAD (36ab8b97 at this round's
end) plus full re-verification.

Next re-measured (census336-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
data_store_check and alias_prepare at
25, then stmts_use_dbf,
finalize_threads,
finalize_threads_windows, cg_strformat
and alias_hazard at 24; giants
emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 447.
