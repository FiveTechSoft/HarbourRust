# HBC split round 367: method_lookup whole body (2026-12-18)

Local only, on ac29ab17 (batch 357-366; push confirmed in
remote main as e825730 over 09467ea). No commit, no push,
no rebase/merge. This is the FIRST round of the 367-376
batch: rounds accumulate uncommitted in local; push
preparation comes at batch close (transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to
be told.

Remote HEAD e825730 by ls-remote at the start and
e825730 by ls-remote at the end. Nothing was rebased
or reverted.

## Census and choice

Re-measured on the ac29ab17 tree (hbc.rs 9,578 lines;
census367.log in ~/workspace/hr-gate367/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, and method_lookup,
main, cg_num and cg_f64_operand tie at 21, the smallest
remaining span in this sweep. method_lookup goes first
of the 21 tie as the smallest radius: it only reads the
CLASSES table and returns a slot and a name, while main
is the process entry point with its borrow-retry
child-process dance and cg_num and cg_f64_operand emit
assembly from codegen call sites over more operand
shapes. The larger spans above write program-wide
thread-locals (compute_int_only with four of them plus
unsafe raw pointers, data_store_check writes DATA_OBJ,
alias_prepare writes ALIAS_INFO), rewrite the whole
emitted assembly (finalize_threads pair, whose Windows
leg is only reached on the Windows target), or read
CLASSES with a wider judgement (receiver_pin_class also
builds the ambiguity error). Every call site keeps
calling the hbc.rs wrapper with name and signature
exact, so no caller changes.

What it does: resolves a member name in a class to its
dispatch slot and mangled function name. A plain name
searches the class's own slot table (inherited and
overridden entries already flattened there). The
parser-only "@super/<m>" prefix starts at the lexical
owner's parent, not the instance class, and a root class
has no parent, so it resolves to None. The
"@cls/<Base>/<m>" prefix (a `::Base:Method()` call)
starts at the named ancestor: the class name is matched
case-insensitively, the parent chain is walked to prove
Base is a strict ancestor, and a non-ancestor, the class
itself, an unknown class or a missing member all resolve
to None, which callers turn into their measured
rejections. Measured bounds, kept as they are: a DATA
name called with parens and a method name read without
parens both run through the accessor routes, an array of
objects is rejected by the checker, and ValType over a
method result is not measured in this PoC.

## Move

Whole body (span 21, body 19) to
src/method_lookup_dispatch.rs (158 lines with header),
verbatim modulo a uniform four-space dedent; inverse
check in move367.py re-indents and compares 0/19 lines
different, 0 exempt, before writing hbc.rs. hbc.rs keeps
a 3-line wrapper with the signature intact plus one `mod`
line: 9,578 -> 9,561 lines. All call sites untouched
(they already call the hbc.rs wrapper by name, in hbc.rs
and through super:: in the dispatch modules). No blank
lines in the body; its three comment lines move with it.

Audit: the return type is Option<(u32, String)>; the
body is one CLASSES.with closure and moves whole, so the
`?` early exits and the one `return None` inside it keep
returning from that same closure, and the while loop
over the parent chain with its break moves whole too.
No break or continue outside that loop, no recursion.
The CLASSES thread-local declaration stays in hbc.rs,
shared; it is read once here, borrowed once, never
written, in the same order and number of times. Free
names via super:: CLASSES only.

## Verification (~/workspace/hr-gate367/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions; template
  multiset identical before/after (554 distinct, 1,592
  occurrences by the labels367.py count).
- Coverage: 5,107 probes (46 new p367: 30 run in both
  modes - own/inherited/override/case-insensitive/
  direct-instance/many-methods/same-name-two-classes/
  method-args/self-send/chain-return-obj/param-receiver/
  loop-if/assign-arith/two-fns plain lookup, super one
  and two levels, super inherited member, super with
  args and case, ::Base: parent/grandparent-skip/
  val-ancestor/case/data-read, Dyn receiver and Dyn
  param, TRY no-throw and method-throws, DATA-as-method
  and method-as-data accessor bounds; 8 rejects exact in
  both modes - missing method on base and leaf, super
  missing, super at root, ::Base: missing, ::Other:
  non-ancestor, ::SelfClass: self, array of objects;
  2 winplain and 2 machoplain compile in both modes
  (override/super/cls, own) and 2 winreject and
  2 machoreject (missing, super/cls missing)) with direct
  call hbc_fn_<owner>__<method> and .quad slot-table
  markers for the probe method names (the owner in the
  target is the resolution result), PASS before/after in
  both modes, logs 16,971 lines each, byte-identical
  (the known p323-memvarnum-dbf flake did not trigger
  this round). Coverage ran in 4 parallel shards (PROBE_SHARD
  in probe367.py, runprobe367.sh) merged back into the
  exact sequential log by mergeprobe367.py, same sharding
  before and after; a first probe-after run was killed by
  a runtime restart, its truncated shard logs preserved
  as probe367-after-shard*.truncated-restart.log, and the
  sharded run re-ran from zero.
- Assembler-identity gate: 6,049 programs (round-366
  list 6,003 + 46 p367 probes, all by absolute path, none
  missing, no duplicates; remote unmoved, no new upstream
  .prg), 0 differences in both modes; 4,120 (4,086 + 34)
  with .s instrument and 4,209 (4,175 + 34) normal - the
  30 run, 2 winplain and 2 machoplain probes emit .s in
  both modes on Linux, the 8 rejects and the 2 winreject
  and 2 machoreject probes emit none.
- Manifest instrument 2010/2010, row-counted
  (results.tsv 2,015 lines, header instrument true,
  2,010 data rows, 0 false); normal 2009/2010 (header
  false, 2,015 lines, only t230_registry_guard
  false, known instrument-only guard).

Remote HEAD e825730 at start and e825730 at end (git
ls-remote origin HEAD).

Accumulated patch on ac29ab17, batch 367-376 round 1 of
10: 3 git status entries (M src/hbc.rs +2/-19, 9,561
lines; new module method_lookup_dispatch; this note).
No commit, no push. The chain continues with round 368
in this batch; no push preparation until batch close.

Next re-measured (census367-after.log): main, cg_num and
cg_f64_operand tie at 21, then receiver_pin_class alone
at 23, then finalize_threads and
finalize_threads_windows at 24, then data_store_check
and alias_prepare at 25, then compute_int_only alone at
27; giants emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 628.
