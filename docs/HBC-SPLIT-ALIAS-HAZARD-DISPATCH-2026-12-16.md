# HBC split round 338: alias_hazard whole body (2026-12-16)

Local only, on e2cfbbc9 plus the
round-337 patch (push-prep11;
rounds 327-336 confirmed pushed as
remote main cb68eac, tree identical
to e2cfbbc9). No commit, no push, no
rebase/merge. This is the SECOND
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
round-337 patch (hbc.rs 10,032
lines; census338.log in
~/workspace/hr-gate338/): the
pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
628 (grown from 447 upstream). Below
them compute_int_only stands alone
at 27, expr_mentions at 26,
data_store_check and alias_prepare
tie at 25, and four whole bodies tie
at 24: finalize_threads,
finalize_threads_windows,
cg_strformat and alias_hazard.
alias_hazard goes next as the
smaller blast radius:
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
programs; cg_strformat emits
assembly. This check only reads
ALIAS_INFO once and has exactly two
call sites, both in check_stmts (a
LOCAL initializer from a fixed-size
array variable, and a whole-array
assignment).

What it does: decide whether the
whole-array copy `dst := src` at the
given line is a hazard for this
increment, which copies the array
where Harbour shares it. It reads
the per-function AliasInfo
alias_prepare (which stays in
hbc.rs) recorded: bare-variable
copies, element writes with their
lines (expression-level compound
writes at line MAX, counting for the
whole function), and loop spans. The
name set starts as dst and src,
lowercased, and grows transitively
over the recorded copies in both
directions until it stops growing.
It answers Some(message) naming the
first recorded element write to any
of those names that sits after the
copy line or inside a loop span
that also contains the copy line,
and None otherwise -- including
when no AliasInfo is prepared.
Read-only use of the copy compiles.
Measured quirks, kept as they are:
the check is purely syntactic per
function, so a write in a dead
branch, a later whole-array
reassignment of dst, or a compound
write before the copy (line MAX)
still hazards; and the call sites
only ask when the copy is
fixed-size-array typed, so
nested-array and dynamic-array
copies are never asked about here
(ArrSet2/AAddSub/ASizeSub writes
and `b[1]++` after such a copy
compile; ArrSet3/4 and
AAddSub2/3/ASizeSub2/3 shapes
reject later for other reasons).

## Move

Whole body (span 24, body 22) to
src/alias_hazard_dispatch.rs
(167 lines with header), verbatim
modulo a uniform four-space dedent;
inverse check in move338.py
re-indents and compares 0/22 lines
different, 0 exempt, before writing
hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact
plus one `mod` line: 10,032 ->
10,012 lines. Call sites untouched
(the two callers in check_stmts,
which already call the hbc.rs
wrapper by name).

Audit: return type Option<String>;
the single tail expression (one
ALIAS_INFO.with call) moves whole
with the body, so the wrapper tail
call returns exactly what the
original returned on every path.
The `?` on the prepared info and
the `return Some(...)` sit inside
the closure handed to `with`, so
they return from that closure, not
from the function, exactly as
before; the loop, break and
continue are likewise inside the
closure. The closure captures line,
dst and src and nothing else. The
ALIAS_INFO declaration stays in
hbc.rs; the body reads it via
super:: exactly once, in the same
order, borrowing it for the same
span. No other thread-local or
static is read or written and no
declaration moves. Free names via
super::: ALIAS_INFO only.

## Verification (~/workspace/hr-gate338/)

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
  occurrences by the labels338.py
  count).
- Coverage: 3,670 probes (63 new
  p338: 22 run ok - readonly,
  assign and chain copies, writes
  before the copy or to unrelated
  names, write-in-loop copy-after,
  scalar/string/hash/dynamic
  copies, whole-reassign read, a
  helper writing its own local,
  empty and nested readonly copies,
  foreach readonly, literal write,
  plus the measured quirks above
  (ArrSet2/AAddSub/ASizeSub writes
  and `b[1]++` after a nested copy
  compile; markers exact:
  hbc_fn_main definition, stdout/rc
  exact); 5 winplain windows
  readonly/write-before/chain/
  unrelated/assign; 36 reject exact
  in both modes - the hazard
  message with exact line, dst,
  src and first offending write for
  both call sites, transitive
  chains both directions, case
  names, dead-branch/try/switch/
  nested-if writes, conservative
  reassign, a hazard in a second
  function, the recorded write
  forms AAdd/ASize/AIns/ADel/
  AFill/IdxCompound (`+=`), and
  loop-span writes before the copy
  in while/for/foreach/
  foreach-multi, plus quirks
  (IdxCompound before the copy
  still hazards; ArrSet3/4 and
  AAddSub2/3/ASizeSub2/3 reject
  later for other reasons, hazard
  not fired)) PASS before/after in
  both modes, logs 12,249
  lines each, byte-identical
  (the documented p323-memvarnum-dbf
  flake did not trigger this round).
- Assembler-identity gate: 4,612
  programs (round-337 list 4,549 +
  63 p338 probes, all by absolute
  path, none missing; remote
  unmoved, no new upstream .prg),
  0 differences in both modes;
  3,085 (3,058 + 27) with .s
  instrument and 3,148 (3,121 + 27)
  normal - the 36 rejects emit no
  .s in either mode.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015
  lines, header instrument true,
  2,010 data rows, 0 false);
  normal 2009/2010 (header false,
  2,015 lines, 2,010 data rows,
  only t230_registry_guard false,
  known).

Remote HEAD cb68eac at start and
cb68eac at end (git ls-remote
origin HEAD).

Accumulated patch on e2cfbbc9,
batch 337-346 round 2 of 10: 5 git
status entries (M src/hbc.rs
+4/-44, 10,012 lines; new modules
stmts_use_dbf_dispatch and
alias_hazard_dispatch; the two
round notes).

Next re-measured
(census338-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
data_store_check and alias_prepare
at 25, then finalize_threads,
finalize_threads_windows and
cg_strformat at 24; giants
emit_asm_inner 3,379, check_stmts
970 (enum-observe), real_main 628.
