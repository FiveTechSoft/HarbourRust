# HBC split round 337: stmts_use_dbf whole body (2026-12-16)

Local only, on e2cfbbc9 (push-prep11;
rounds 327-336 confirmed pushed as
remote main cb68eac, tree identical to
e2cfbbc9). No commit, no push, no
rebase/merge. This is the FIRST round
of the 337-346 batch: rounds
accumulate uncommitted in local;
push preparation comes at batch
close (transplant onto the
then-current remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

Remote HEAD cb68eac by ls-remote at
the start and cb68eac by ls-remote
at the end. Nothing was rebased or
reverted.

## Census and choice

Re-measured on e2cfbbc9 (hbc.rs
10,052 lines; census337.log in
~/workspace/hr-gate337/): the pending
giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 628
(grown from 447 upstream). Below them
compute_int_only stands alone at 27,
expr_mentions at 26, data_store_check
and alias_prepare tie at 25, and five
whole bodies tie at 24: stmts_use_dbf,
finalize_threads,
finalize_threads_windows, cg_strformat
and alias_hazard. stmts_use_dbf goes
first as the smaller blast radius:
compute_int_only writes four
thread-locals the checker reads
program-wide and dereferences raw
pointers under unsafe; expr_mentions
is called from all over the checker
and codegen; data_store_check writes
the DATA_OBJ thread-local and
alias_prepare writes ALIAS_INFO; the
finalize_threads pair rewrites the
whole emitted assembly for threaded
programs; cg_strformat emits assembly;
alias_hazard reads ALIAS_INFO and has
two call sites in check_stmts. This
scan is pure, with exactly one caller
(the DBF field-rewrite decision in
real_main_prepare), and reads and
writes no shared state.

What it does: decide whether a
statement list uses DBF, by running
expr_uses_dbf (which stays in hbc.rs)
over the expression each statement
form carries -- local/static
initializers, assignments, memvar
sets, call and send statements,
break, the hash and array mutation
statements, self sets, return and
print expressions, and the paired and
indexed set forms -- and by recursing
into the nested lists of If, While,
For, ForEach, ForEachMulti, Switch
and Try (conditions, bounds,
collections and selectors included).
HMerge, HClear, MemvarDecl,
MemvarUse, Exit, Loop and CatchBind
carry no scanned expression and
answer false. The caller rewrites
bare undeclared identifiers to DBF
field references in every function
when field declarations exist or any
function answers true here, so a bare
field read compiles exactly when a
DBF call sits in a scanned position
somewhere in the program. Measured
quirks, kept as they are: a STATIC
initializer cannot hold a DBF call
(constant initializers only), so that
arm's DBF shape is unreachable from
source today; the scan is purely
syntactic, so a DBF call in a
never-called helper or a dead branch
still turns the field rewrite on
program-wide.

## Move

Whole body (span 24, body 22) to
src/stmts_use_dbf_dispatch.rs
(164 lines with header), verbatim
modulo a uniform four-space dedent;
inverse check in move337.py re-indents
and compares 0/22 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
10,052 -> 10,032 lines. Call site
untouched (the one caller in
real_main_prepare, which already
calls the hbc.rs wrapper by name).

Audit: return type bool; the single
tail expression (an any() over the
statements with a match per
statement) moves whole with the body,
so the wrapper tail call returns
exactly what the original returned on
every path. No return, break,
continue or loop statement anywhere
(the Stmt::Break and Stmt::Loop arms
are patterns, not control flow); the
recursive calls keep the name
stmts_use_dbf and resolve via super::
to the hbc.rs wrapper, in the same
order and number of calls as before,
short-circuiting identically. The
closures capture nothing beyond their
parameters. No thread-local or static
is read or written and no declaration
moves. Free names via super::: the
stmts_use_dbf wrapper, the
expr_uses_dbf helper and the Stmt
type.

## Verification (~/workspace/hr-gate337/)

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
  labels337.py count).
- Coverage: 3,607 probes (64 new p337:
  49 run ok - a DBF call in a scanned
  statement position of a never-called
  helper (local init, assign, call
  statement, print item, return, hash
  del/fill/delat/setcasematch/copy/set,
  array add/size/ins/del/set/set2/
  set3/set4/addsub/sizesub, memvar
  set, send statement, send set, self
  set, break expr), in recursive arms
  (if cond/then/else, while cond/body,
  for from/to/step/body, foreach body,
  foreach-multi body, switch
  sel/arm/otherwise, try
  body/catch/finally, nested deep), in
  a second function, in a dead branch
  of Main, via a FIELD declaration, or
  another DBF name (LastRec, EOF) -
  each turning the bare-field rewrite
  on in Main; markers exact:
  hbc_fn_main definition, call
  hrdbf_app_fieldpos, call
  hrdbf_app_recno, call hrdbf_app_get;
  5 winplain windows local-init/
  if-then/arrset/switch-arm/
  field-decl; 10 reject exact in both
  modes - 7 with no scanned DBF call
  (none, DBF name in a string, DBF
  name as a local, HMerge/HClear only,
  Exit/Loop only, MemvarDecl only;
  bare field rejected as undefined
  variable) + 3 measured quirks
  (STATIC initializer, ForEach literal
  collection, AAddSub2 shape)) PASS
  before/after in both modes, logs
  12,079 lines each,
  byte-identical (the documented
  p323-memvarnum-dbf flake did not
  trigger this round).
- Assembler-identity gate: 4,549
  programs (round-336 list 4,481 + 64
  p337 probes + 4 upstream .prg added
  since the round-336 base, all by
  absolute path, none missing), 0
  differences in both modes; 3,058
  (3,000 + 54 + 4) with .s instrument
  and 3,121 (3,063 + 54 + 4) normal -
  the 10 rejects emit no .s in either
  mode.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015
  lines, header instrument true,
  2,010 data rows, 0 false);
  normal 2009/2010 (header false,
  2,015 lines, 2,010 data rows, only
  t230_registry_guard false, known).

Remote HEAD cb68eac at start and
cb68eac at end (git ls-remote
origin HEAD).

Accumulated patch on e2cfbbc9, batch
337-346 round 1 of 10: 3 git status
entries (M src/hbc.rs +2/-22, 10,032
lines; new module
stmts_use_dbf_dispatch; this note).

Next re-measured (census337-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
data_store_check and alias_prepare at
25, then finalize_threads,
finalize_threads_windows, cg_strformat
and alias_hazard at 24; giants
emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 628.
