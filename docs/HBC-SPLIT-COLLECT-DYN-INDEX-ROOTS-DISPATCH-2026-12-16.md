# HBC split round 342: collect_dyn_index_roots whole body (2026-12-16)

Local only, on e2cfbbc9 plus the
rounds 337-341 patch (push-prep11;
rounds 327-336 confirmed pushed as
remote main cb68eac, tree identical
to e2cfbbc9). No commit, no push, no
rebase/merge. This is the SIXTH
round of the 337-346 batch: rounds
accumulate uncommitted in local;
push preparation comes at batch
close (transplant onto the
then-current remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14
to push everything pending without
waiting to be told.

Remote HEAD cb68eac by ls-remote at
the start and cb68eac by
ls-remote at the end. Nothing was
rebased or reverted.

## Census and choice

Re-measured on e2cfbbc9 plus the
rounds 337-341 patch (hbc.rs 9,955
lines; census342.log in
~/workspace/hr-gate342/): the
pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
628. Below them compute_int_only
stands alone at 27, expr_mentions
at 26, data_store_check and
alias_prepare tie at 25,
finalize_threads and
finalize_threads_windows tie at 24,
receiver_pin_class stands alone at
23, and collect_dyn_index_roots and
collect_blocks_expr tie at 22.
collect_dyn_index_roots goes next as
the smaller blast radius:
compute_int_only writes four
thread-locals the checker reads
program-wide and dereferences raw
pointers under unsafe;
expr_mentions is called from all
over the checker and codegen;
data_store_check writes the
DATA_OBJ thread-local and
alias_prepare writes ALIAS_INFO;
the finalize_threads pair rewrites
the whole emitted assembly for
threaded programs, and its Windows
leg is only reached on the Windows
target; receiver_pin_class reads
the CLASSES table and is called
from the checker, the pin pass and
method-results;
collect_blocks_expr is called from
all over the block collector. This
collector has exactly one call site
outside itself, the Print-statement
borrow check in check_stmts, and
only ever appends Dyn root names to
the vector that check hands it.

What it does: collect the Dyn roots
whose cells an output expression
reads, so the caller can reject an
assignment to any of them inside
the same output statement (a
borrowed {tag, payload} pair is
pushed for the render; a Set frees
the owner under it). A name is
added only for Expr::Index(id, ie)
where env holds id with Ty::Dyn,
deduped against out, and the index
expression is then walked;
Seq/ArrLit elements, Bin/Cmp/
LAnd/LOr sides, LNot, Call
arguments, the IdxCompound index
and right-hand side, the Set
right-hand side and the
Index2/3/4 index expressions are
walked recursively. Every other
shape collects nothing, and the
Index2/3/4 and IdxCompound roots
themselves are never added.

Measured quirks kept: a plain Var
mention collects nothing, so
printing ValType(x) beside
(x := 1) runs; the check is
Print-statement only, so the same
borrow-plus-assign in an assignment
statement runs; an arrlit borrow
inside a call is collected and
rejected before the arrlit element
type check, while the run form of
that arrlit is itself rejected;
nested and Index2 root assignment
beside the borrow is a type
mismatch, not the borrow error.

## Move

Whole body (span 22, body 20) to
src/collect_dyn_index_roots_dispatch.rs
(159 lines with header), verbatim
modulo a uniform four-space dedent;
inverse check in move342.py
re-indents and compares 0/20 lines
different, 0 exempt, before writing
hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact
plus one `mod` line: 9,955 -> 9,937
lines. Call site untouched (the
Print arm of check_stmts, which
already calls the hbc.rs wrapper by
name).

Audit: the return type is unit and
the body has no return, break or
continue, so the wrapper tail call
is exact on every path. One closure
moves with the body, the env scan
capturing id by reference exactly
as before; no nested fn moves.
Recursion goes through
super::collect_dyn_index_roots, the
hbc.rs wrapper, in the same order
and number of calls as before. No
thread-local or static is read or
written directly and no declaration
moves. Free names via super::: the
fn collect_dyn_index_roots itself
and the types Expr, Local and Ty.
out is appended to in place through
the same pushes in the same order.

## Verification (~/workspace/hr-gate342/)

- Build release before/after OK, 9
  warnings each, warning lists
  identical (full rebuild via touch
  src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B byte-exact
  in both modes (before vs after
  binary).
- Labels: audit 553 templates,
  1,645 occurrences, 0 brute-force
  and 0 syntactic collisions
  before/after; template multiset
  identical (554 distinct, 1,592
  occurrences by the labels342.py
  count).
- Coverage: 3,944 probes (67 new
  p342: 30 run ok - Dyn cell borrow
  only, set other / both roots set a
  third name, set before/after the
  print statement, string and
  nested/Index2 cells,
  bin/cmp/land/lor/lnot borrows,
  seq/call/arrlit neighbours,
  set-rhs other, loop/if/while,
  helper local, qq/QOut, var-only
  set (no borrow collected),
  assignment statement (non-print),
  two roots, index-expression
  borrow, uppercase, hash/block
  neighbours, cell assign
  statement, inc other, BEGIN
  SEQUENCE, second print, plain and
  typed controls, with hbc_fn_main /
  hbc_print_dyn / hbc_dfree /
  hbc_print_i64 markers and exact
  stdout; 33 reject exact in both
  modes - collected root assigned in
  the same output statement through
  every recursion arm (basic, set
  first item, dedup cells, two
  roots x/y, bin/cmp/land/lor/lnot/
  seq/call/arrlit-in-call/set-rhs/
  idxcompound rhs+index/
  index-expression/Index2/Index3/
  Index4 index borrows, qq/QOut,
  uppercase/case-mix, helper local,
  IIf, string cell, loop print)
  plus 4 neighbouring quirks
  (nested and Index2 root set type
  mismatch, arrlit item parse,
  block capture); 4 winplain
  windows compiles) PASS
  before/after in both modes, logs
  13,153 lines each, byte-identical
  (no p323-memvarnum-dbf flake this
  round).
- Assembler-identity gate: 4,886
  programs (round-341 list 4,819 +
  67 p342 probes, all by absolute
  path, none missing, no duplicates;
  remote unmoved, no new upstream
  .prg), 0 differences in both
  modes; 3,267 (3,233 + 34) with .s
  instrument and 3,330 (3,296 + 34)
  normal - the 33 rejects emit no
  .s in either mode, the 30 run and
  4 winplain probes do.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015
  lines, header instrument true,
  2,010 true rows, 0 false);
  normal 2009/2010 (header false,
  2,015 lines, only
  t230_registry_guard false, known).

Remote HEAD cb68eac at start and
cb68eac at end (git ls-remote
origin HEAD).

Accumulated patch on e2cfbbc9,
batch 337-346 round 6 of 10: 13 git
status entries (M src/hbc.rs
+12/-127, 9,937 lines; new modules
stmts_use_dbf_dispatch,
alias_hazard_dispatch,
cg_strformat_dispatch,
cg_default_setter_dispatch,
retain_readonly_argv_dispatch and
collect_dyn_index_roots_dispatch;
the six round notes).

Next re-measured
(census342-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
data_store_check and alias_prepare
at 25, then finalize_threads and
finalize_threads_windows at 24,
then receiver_pin_class alone at
23, then collect_blocks_expr alone
at 22, then method_lookup, main,
free_vars, collect_declared, cg_num
and cg_f64_operand at 21; giants
emit_asm_inner 3,379, check_stmts
970 (enum-observe), real_main 628.
