# HBC split round 341: retain_readonly_argv whole body (2026-12-16)

Local only, on e2cfbbc9 plus the
rounds 337-340 patch (push-prep11;
rounds 327-336 confirmed pushed as
remote main cb68eac, tree identical
to e2cfbbc9). No commit, no push, no
rebase/merge. This is the FIFTH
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
rounds 337-340 patch (hbc.rs 9,973
lines; census341.log in
~/workspace/hr-gate341/): the
pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
628. Below them compute_int_only
stands alone at 27, expr_mentions
at 26, data_store_check and
alias_prepare tie at 25,
finalize_threads and
finalize_threads_windows tie at 24,
receiver_pin_class stands alone at
23, and retain_readonly_argv,
collect_dyn_index_roots and
collect_blocks_expr tie at 22.
retain_readonly_argv goes next as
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
collect_dyn_index_roots is
recursive inside the print borrow
check and collect_blocks_expr is
called from all over the block
collector. This proof has exactly
two call sites, the hb_SToD and
ft_SetTime argv marking passes,
and only ever shrinks the argv set
they hand it.

What it does: keep only the argv
parameters nothing in Main can
write, borrow or capture. It walks
every statement and expression
once (visit_stmts_ref) collecting
blocked names in a RefCell set:
statement write targets
(stmt_write_targets) except the
exact initial-default statement,
Expr::Set/Inc/ByRef names, and any
argv name mentioned inside a block
literal, a send or an @byref call,
whose dynamic address could reach
it; an ordinary call mention does
not block. Survivors stay in argv,
and the callers rename only their
hb_SToD / ft_SetTime calls.

Measured quirks kept: an ordinary
call or call statement mentioning
the parameter does not block it
(only block literal, send and
@byref dynamic addresses do); a
write anywhere in Main blocks,
before or after the use; the
initial default is exempt only by
pointer identity, so a second
write after it blocks; a user
ft_SetTime shadows the builtin and
the marking pass bails entirely.

## Move

Whole body (span 22, body 20) to
src/retain_readonly_argv_dispatch.rs
(159 lines with header), verbatim
modulo a uniform four-space dedent;
inverse check in move341.py
re-indents and compares 0/20 lines
different, 0 exempt, before writing
hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact
plus one `mod` line: 9,973 -> 9,955
lines. Call sites untouched (the
mark_stod_argv and mark_settime_argv
dispatch modules, which already call
the hbc.rs wrapper by name).

Audit: the return type is unit and
the body has no return, break or
continue, so the wrapper tail call
is exact on every path. Two closures
move with the body, capturing the
blocked RefCell, initial_default and
argv by reference exactly as before;
no nested fn moves. No recursion.
No thread-local or static is read
or written directly and no
declaration moves; shared state is
touched only inside the callees.
Free names via super::: the fns
visit_stmts_ref, stmt_write_targets
and expr_mentions, and the types
Func, Stmt and Expr. argv is
retained in place through the same
calls in the same order.

## Verification (~/workspace/hr-gate341/)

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
  occurrences by the labels341.py
  count).
- Coverage: 3,877 probes (66 new
  p341: 38 run ok - hb_SToD argv
  retained (basic, two params,
  second only, date default, SET
  DATE prefix default, reads,
  ordinary call and callstmt
  mentions do not block, if/while,
  twice, Year, other param written,
  local/for/blocklit-clean
  neighbours, uppercase, default
  reads, BEGIN SEQUENCE, IIf use,
  literal and typed plain controls,
  helper present) with
  .Largv_stod_empty/end and call
  hbc_stod markers per renamed
  site, ft_SetTime argv retained
  (basic, twice, call mention,
  other param written,
  local/blocklit-clean, for, BEGIN
  SEQUENCE, uppercase, second
  param, IIf use, literal and
  noarg plain controls, if branch,
  helper present, user ft_SetTime
  shadow) with call hbc_time_str
  marker; 28 reject exact in both
  modes - blocked argv on both
  legs (write before/after, inc,
  compound, byref, hb_default
  byref, blocklit capture and
  blocklit arg, for/foreach loop
  variable, branch and while
  assigns, two params one blocked,
  default then write, set
  expression, default capture,
  local shadow, default second
  statement and helper-calls-Main
  boundaries); no winplain probes,
  the argv proof is
  target-independent and both legs
  are ordinary-Linux admissions)
  PASS before/after in both modes,
  logs 12,959 lines each, identical
  except the documented
  p323-memvarnum-dbf flake stdout
  (A before, N after; that one
  stdout is not exact-checked since
  round 324, markers and assembler
  gate still exact). A runtime
  restart killed the first
  probe-before run mid-way; the
  truncated log is preserved as
  probe341-before-truncated.log and
  the run was repeated from zero;
  no figure comes from the
  truncated run.
- Assembler-identity gate: 4,819
  programs (round-340 list 4,753 +
  66 p341 probes, all by absolute
  path, none missing, no duplicates;
  remote unmoved, no new upstream
  .prg), 0 differences in both
  modes; 3,233 (3,195 + 38) with .s
  instrument and 3,296 (3,258 + 38)
  normal - the 28 rejects emit no
  .s in either mode.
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
batch 337-346 round 5 of 10: 11 git
status entries (M src/hbc.rs
+10/-107, 9,955 lines; new modules
stmts_use_dbf_dispatch,
alias_hazard_dispatch,
cg_strformat_dispatch,
cg_default_setter_dispatch and
retain_readonly_argv_dispatch; the
five round notes).

Next re-measured
(census341-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
data_store_check and alias_prepare
at 25, then finalize_threads and
finalize_threads_windows at 24,
then receiver_pin_class alone at
23, then collect_dyn_index_roots
and collect_blocks_expr at 22;
giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe),
real_main 628.
