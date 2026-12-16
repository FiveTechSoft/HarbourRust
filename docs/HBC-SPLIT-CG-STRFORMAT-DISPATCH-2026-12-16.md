# HBC split round 339: cg_strformat whole body (2026-12-16)

Local only, on e2cfbbc9 plus the
rounds 337-338 patch (push-prep11;
rounds 327-336 confirmed pushed as
remote main cb68eac, tree identical
to e2cfbbc9). No commit, no push, no
rebase/merge. This is the THIRD
round of the 337-346 batch: rounds
accumulate uncommitted in local;
push preparation comes at batch
close (transplant onto the
then-current remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14
to push everything pending without
waiting to be told.

Continuation after a runtime
restart: the previous agent chose
cg_strformat, created the module,
moved the body and completed the
census (before and after), build
before/after, cargo test, fixtures,
labels, the probe-before run and
the new-probe trial, then died
midway through the instrument
assembler gate (gate log 0 bytes,
output dirs partial: 13,722 before
/ 13,716 after files for 4,680
programs; preserved as
gate339-instrument-truncated.log
/.txt in ~/workspace/hr-gate339/).
The resuming agent re-verified the
move independently against the
before-tree (reverify339.py/.log),
audited every pre-existing log for
a final verdict before trusting it,
kept the complete pieces, and
re-ran from zero the truncated
instrument gate plus the pieces
that had not run yet: normal gate,
probe after, both manifests.

Remote HEAD cb68eac by ls-remote at
the start and cb68eac by
ls-remote at the end. Nothing was
rebased or reverted.

## Census and choice

Re-measured on e2cfbbc9 plus the
rounds 337-338 patch (hbc.rs 10,012
lines; census339.log in
~/workspace/hr-gate339/): the
pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
628. Below them compute_int_only
stands alone at 27, expr_mentions
at 26, data_store_check and
alias_prepare tie at 25, and three
whole bodies tie at 24:
finalize_threads,
finalize_threads_windows and
cg_strformat. cg_strformat goes
next as the smaller blast radius:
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
target. This emitter has exactly
one call site (the hb_strformat arm
in cg_str_builtins) and runs only
for a checked literal hb_StrFormat
on ordinary Linux.

What it does: emit the assembly
for hb_StrFormat with a literal
format of %s and %% parts and one
scalar-leaf or hash __enumKey
argument per %s, the shape the
checker already admitted. It copies
the first literal part as the
accumulator, pushes a sequence
landing pad when the call sits
inside a BEGIN SEQUENCE, then per
argument appends it only when its
type is Str, StrOwn or Dyn -- a Dyn
value only when its runtime tag is
a string tag, so other Dyn values
and the integer, logical and NIL
leaves contribute nothing --
freeing a StrOwn non-variable
temporary (the enumKey getter) and
releasing an owned Dyn slot, and
appends the next literal part after
each argument. Variable inputs are
read-only and borrowed only across
a non-mutating copy; the result is
the owned accumulator left in
rax/rdx, and the catch pad frees it
and unwinds.

## Move

Whole body (span 24, body 22) to
src/cg_strformat_dispatch.rs
(160 lines with header), verbatim
modulo a uniform four-space dedent;
inverse check in move339.py
re-indents and compares 0/22 lines
different, 0 exempt, before writing
hbc.rs, and the resuming agent
re-checked independently
(reverify339.py): module body
0/22 different from the before-tree
body after dedent, header identical
to header339.txt, and rebuilding
hbc.rs (wrapper plus mod line back
to the original body) reproduces
the before-tree hbc.rs exactly.
hbc.rs keeps a 3-line wrapper with
the signature intact plus one `mod`
line: 10,012 -> 9,992 lines. Call
site untouched (cg_str_builtins,
which already calls the hbc.rs
wrapper by name).

Audit: the return type is unit and
the body has no return, break or
continue, so the wrapper tail call
is exact on every path. No closure
and no nested fn moves; the only
loop is the for over args[1..]. No
recursion. No thread-local or
static is read or written directly
and no declaration moves; fresh_lbl
is called exactly once, in the same
place, so the .Lsf_* label numbers
are unchanged. Free names via
super::: the modules expr_shape,
cg_value, expr_ty, dyn_expr_owned
and cg_dyn_stack_release, the fn
fresh_lbl, and the types Expr, Ty,
CgLocal, Sig and Target. strs and
out are mutated through the same
cg_value and push_str calls in the
same order.

## Verification (~/workspace/hr-gate339/)

- Build release before/after OK, 9
  warnings each, warning lists
  identical (full rebuild via touch
  src/*.rs; pre-restart logs audited
  complete, after binary newer than
  every src file at resume).
- cargo test --release 142/142
  (pre-restart log audited complete).
- Fixtures hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B byte-exact
  in both modes (before vs after
  binary; pre-restart log audited
  complete).
- Labels: audit 553 templates,
  1,645 occurrences, 0 brute-force
  and 0 syntactic collisions
  before/after; template multiset
  identical (554 distinct, 1,592
  occurrences by the labels339.py
  count).
- Coverage: 3,738 probes (68 new
  p339: 50 run ok - literal-only,
  empty and percent formats,
  Str/StrOwn/literal string
  arguments, integer/logical/NIL
  leaves contributing nothing, Dyn
  string/int/float/bool/NIL/empty/
  reassigned tag dispatch, result
  assign/concat/Len/helper-return/
  loop/two-sites/branches/case-name/
  BEGIN SEQUENCE, foreach array and
  hash with __enumKey StrOwn
  temporaries and mixed Dyn values;
  markers are the .Lsf_eval/catch/
  done/end label references per call
  site and .Lsf_string/skip per Dyn
  argument, stdout/rc exact; 18
  reject exact in both modes at the
  checker boundary - %d/%5s/trailing
  %, dynamic and computed format,
  missing/extra/no args, call/index/
  byref/mutate/float-literal/array/
  hash/date/block arguments;
  hb_StrFormat is ordinary-Linux
  only, so no winplain probes) PASS
  before/after in both modes, logs
  12,485 lines each,
  byte-identical (the documented
  p323-memvarnum-dbf flake did not
  trigger this round). Probe-before
  log was complete pre-restart
  (PROBE339 OK); probe-after was run
  by the resuming agent.
- Assembler-identity gate: 4,680
  programs (round-338 list 4,612 +
  68 p339 probes, all by absolute
  path, none missing, no duplicates;
  remote unmoved, no new upstream
  .prg), 0 differences in both
  modes; 3,135 (3,085 + 50) with .s
  instrument and 3,198 (3,148 + 50)
  normal
  - the 18 rejects emit no .s in
  either mode. The instrument pass
  was re-run from zero after the
  restart truncation; the normal
  pass had not run before it.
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
batch 337-346 round 3 of 10: 7 git
status entries (M src/hbc.rs
+6/-66, 9,992 lines; new modules
stmts_use_dbf_dispatch,
alias_hazard_dispatch and
cg_strformat_dispatch; the three
round notes).

Next re-measured
(census339-after.log):
compute_int_only alone at 27, then
expr_mentions at 26, then
data_store_check and alias_prepare
at 25, then finalize_threads and
finalize_threads_windows at 24,
then receiver_pin_class and
cg_default_setter at 23; giants
emit_asm_inner 3,379, check_stmts
970 (enum-observe), real_main 628.
