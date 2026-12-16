# HBC split round 343: collect_blocks_expr whole body (2026-12-16)

Local only, on e2cfbbc9 plus the
rounds 337-342 patch (push-prep11;
rounds 327-336 confirmed pushed as
remote main cb68eac, tree identical
to e2cfbbc9). No commit, no push, no
rebase/merge. This is the SEVENTH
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
rounds 337-342 patch (hbc.rs 9,937
lines; census343.log in
~/workspace/hr-gate343/): the
pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
628. Below them compute_int_only
stands alone at 27, expr_mentions
at 26, data_store_check and
alias_prepare tie at 25,
finalize_threads and
finalize_threads_windows tie at 24,
receiver_pin_class stands alone at
23, and collect_blocks_expr stands
alone at 22. collect_blocks_expr
goes next as the smaller blast
radius: compute_int_only writes four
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
method-results. This collector is
called only from the
already-extracted
collect_blocks_stmts_dispatch, for
each statement expression, and only
ever appends block literals to the
vector that caller hands it.

What it does: collect every block
literal in an expression tree in
deterministic order, so each
collected block is emitted once as
an hbc_blk_N function. A Send walks
its receiver and arguments and
returns; SelfObj and SelfGet return
at once; Seq elements, Bin/Cmp
sides, Call arguments, ArrLit
elements, Index/Index2 index
expressions and the Set right-hand
side are walked recursively; a
BlockLit is pushed (id, params, body
cloned) and its body then walked, so
nested blocks are collected after
their owner. Every other shape
walks nothing.

Measured quirks kept: a block
literal under LNot, LAnd, LOr, an
Index3/Index4 index or an
IdxCompound right-hand side is
never collected, so the emitted
assembly references an undefined
hbc_blk_N and the link fails
(linkfail probes, pre-existing, not
fixed here); an AEval block is
collected but inlined by codegen,
emitting no hbc_blk_N label; block
literals as array or hash elements
are rejected by the checker before
collection matters.

## Move

Whole body (span 22, body 20) to
src/collect_blocks_expr_dispatch.rs
(165 lines with header), verbatim
modulo a uniform four-space dedent;
inverse check in move343.py
re-indents and compares 0/20 lines
different, 0 exempt, before writing
hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact
plus one `mod` line: 9,937 -> 9,919
lines. Call sites untouched (all in
collect_blocks_stmts_dispatch, which
already calls the hbc.rs wrapper by
name).

Audit: the return type is unit and
the two early returns (Send and
SelfObj/SelfGet) return unit exactly
as the wrapper tail call does, so
every path is exact; no break or
continue. No closure and no nested
fn moves. Recursion goes through
super::collect_blocks_expr, the
hbc.rs wrapper, in the same order
and number of calls as before. No
thread-local or static is read or
written and no declaration moves.
Free names via super::: the fn
collect_blocks_expr itself and the
type Expr. out is appended to in
place through the same push in the
same order.

## Verification (~/workspace/hr-gate343/)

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
  occurrences by the labels343.py
  count).
- Coverage: 4,001 probes (57 new
  p343: 35 run ok - Eval
  basic/no-param/two-param, assign
  and eval, eval twice, unused
  block, nested block, block body
  seq, multi-expr body, two blocks
  bin/cmp, seq blocks/assign,
  bin/cmp/neg, Index/Index2 index
  blocks, set rhs, set index block,
  IIf call arg, ASort/AEval blocks,
  Send arg block, helper block,
  returned block, loop/if blocks,
  qq/QOut, uppercase, ValType dyn,
  hash neighbour, plain and
  no-block controls, with
  hbc_fn_main / hbc_blk_N label /
  hbc_blk_N reference /
  hbc_print_i64 markers and exact
  stdout; 10 reject exact in both
  modes - block syntax, Eval
  non-block, arity, capture, string
  body, arrlit block/eval element,
  hash block/eval, AScan block; 8
  linkfail quirks - block under
  LNot/LAnd/LOr, Index3/Index4
  index or IdxCompound rhs never
  collected, undefined hbc_blk_0
  at link; 4 winplain windows
  compiles) PASS before/after in
  both modes, logs 13,353 lines
  each, byte-identical (no
  p323-memvarnum-dbf flake this
  round). A runtime restart killed
  the first probe-after run at
  7,185 log lines; the truncated
  log is preserved
  (probe343-after-truncated.log),
  the tree was verified intact and
  probe-after was re-run from zero
  (verify343-resume.sh); no figure
  comes from the truncated run.
- Assembler-identity gate: 4,943
  programs (round-342 list 4,886 +
  57 p343 probes, all by absolute
  path, none missing, no duplicates;
  remote unmoved, no new upstream
  .prg), 0 differences in both
  modes; 3,314 (3,267 + 47) with .s
  instrument and 3,377 (3,330 + 47)
  normal - the 10 rejects emit no
  .s in either mode, the 35 run, 8
  linkfail and 4 winplain probes do.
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
batch 337-346 round 7 of 10: 15 git
status entries (M src/hbc.rs
+14/-147, 9,919 lines; new modules
stmts_use_dbf_dispatch,
alias_hazard_dispatch,
cg_strformat_dispatch,
cg_default_setter_dispatch,
retain_readonly_argv_dispatch,
collect_dyn_index_roots_dispatch
and collect_blocks_expr_dispatch;
the seven round notes).

Next re-measured
(census343-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
data_store_check and alias_prepare
at 25, then finalize_threads and
finalize_threads_windows at 24,
then receiver_pin_class alone at
23, then method_lookup, main,
free_vars, collect_declared, cg_num
and cg_f64_operand at 21; giants
emit_asm_inner 3,379, check_stmts
970 (enum-observe), real_main 628.
