# HBC split round 340: cg_default_setter whole body (2026-12-16)

Local only, on e2cfbbc9 plus the
rounds 337-339 patch (push-prep11;
rounds 327-336 confirmed pushed as
remote main cb68eac, tree identical
to e2cfbbc9). No commit, no push, no
rebase/merge. This is the FOURTH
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
rounds 337-339 patch (hbc.rs 9,992
lines; census340.log in
~/workspace/hr-gate340/): the
pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
628. Below them compute_int_only
stands alone at 27, expr_mentions
at 26, data_store_check and
alias_prepare tie at 25,
finalize_threads and
finalize_threads_windows tie at 24,
and receiver_pin_class and
cg_default_setter tie at 23.
cg_default_setter goes next as the
smaller blast radius:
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
method-results. This emitter has
exactly one call site (the setter
arm in cg_default_builtins) and
runs only for a checked
__defaultNIL / hb_default on
ordinary Linux.

What it does: emit the assembly
for the scalar default setters. It
evaluates and owns the fallback
first (cg_data_value), snapshots
the current Dyn slot, validates
both tags (scalar only, else the
.Lds_limit panic), then stores the
fallback only when __defaultNIL
sees a NIL slot or hb_default sees
a different kind -- I64/F64
normalize to number, Str/StrOwn to
character -- releasing the losing
snapshot, and leaves NIL as the
expression result, not the
selected value.

Measured quirks kept: an index
fallback a[2] and a parameter slot
are admitted (typed scalar /
ordinary Dyn), while a hash, date
or block value cannot be assigned
to a Dyn local at all, so the
.Lds_limit path is reached through
an array tag in the slot or in a
Dyn fallback; hb_defaultValue
with differing kinds returns its
own fallback before the setter
ever sees it.

## Move

Whole body (span 23, body 21) to
src/cg_default_setter_dispatch.rs
(151 lines with header), verbatim
modulo a uniform four-space dedent;
inverse check in move340.py
re-indents and compares 0/21 lines
different, 0 exempt, before writing
hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact
plus one `mod` line: 9,992 -> 9,973
lines. Call site untouched
(cg_default_builtins, which already
calls the hbc.rs wrapper by name).

Audit: the return type is unit and
the body has no return, break or
continue, so the wrapper tail call
is exact on every path. No closure
and no nested fn moves; the only
loops are the two fixed tag/kind
scans over [0, 16]. No recursion.
No thread-local or static is read
or written directly and no
declaration moves; fresh_lbl is
called exactly once, in the same
place, so the .Lds_* label numbers
are unchanged, and the limit
message is pushed onto strs exactly
once, in the same place. Free names
via super::: the module
cg_dyn_stack_release, the fns
cg_data_value, fresh_lbl and
is_builtin, and the types Expr,
CgLocal, Sig and Target. strs and
out are mutated through the same
calls in the same order.

## Verification (~/workspace/hr-gate340/)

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
  occurrences by the labels340.py
  count).
- Coverage: 3,811 probes (73 new
  p340: 56 run ok - __defaultNIL
  store into a NIL slot across
  int/str/float/bool/NIL/empty/
  StrOwn/typed/Dyn/nested
  hb_defaultValue fallbacks and
  keep of int/str/float/.F./empty/
  StrOwn slots with StrOwn fallback
  release, hb_default same-kind keep
  with numeric and character
  normalization and kind-change
  store across int/str/bool/NIL/
  float, result NIL, self fallback,
  two sites, loop, branches, case
  names, helper, BEGIN SEQUENCE,
  memcheck, admitted index fallback
  and parameter slot; 4 limit exact
  - array tag in slot or Dyn
  fallback on both legs hits
  .Lds_limit, rc 1, stdout exact
  including the callstack path;
  markers are the .Lds_* label
  references per site - valid0/16,
  store/keep/done/limit/end, and
  num/kind only on the hb_default
  leg; 13 reject exact in both
  modes at the checker boundary -
  no @, typed str/int slots, arg
  counts, array/hash/date/block/
  byref fallbacks, unknown and
  static slots; the setters are
  ordinary-Linux only, so no
  winplain probes) PASS
  before/after in both modes, logs
  12,751 lines each,
  byte-identical (the documented
  p323-memvarnum-dbf flake did not
  trigger this round).
- Assembler-identity gate: 4,753
  programs (round-339 list 4,680 +
  73 p340 probes, all by absolute
  path, none missing, no duplicates;
  remote unmoved, no new upstream
  .prg), 0 differences in both
  modes; 3,195 (3,135 + 60) with .s
  instrument and 3,258 (3,198 + 60)
  normal - the 13 rejects emit no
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
batch 337-346 round 4 of 10: 9 git
status entries (M src/hbc.rs
+8/-87, 9,973 lines; new modules
stmts_use_dbf_dispatch,
alias_hazard_dispatch,
cg_strformat_dispatch and
cg_default_setter_dispatch; the
four round notes).

Next re-measured
(census340-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
data_store_check and alias_prepare
at 25, then finalize_threads and
finalize_threads_windows at 24,
then receiver_pin_class alone at
23, then retain_readonly_argv,
collect_dyn_index_roots and
collect_blocks_expr at 22; giants
emit_asm_inner 3,379, check_stmts
970 (enum-observe), real_main 628.
