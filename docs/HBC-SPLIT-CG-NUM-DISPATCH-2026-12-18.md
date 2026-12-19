# HBC split round 369: cg_num whole body (2026-12-18)

Local only, on ac29ab17 plus the round-367/368 patch (batch 357-366;
push confirmed in remote main as e825730 over 09467ea). No commit,
no push, no rebase/merge. This is the THIRD round of the 367-376
batch: rounds accumulate uncommitted in local; push preparation
comes at batch close (transplant onto the then-current remote HEAD
plus full re-verification, then push in chunks), per Antonio's
standing instruction of 2026-12-14 to push everything pending
without waiting to be told.

Remote HEAD e825730 by ls-remote at the start and e825730 by ls-
remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-368 tree (hbc.rs 9,544 lines; census369.log
in ~/workspace/hr-gate369/): the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 628. Below them
compute_int_only stands alone at 27, data_store_check and
alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands alone
at 23, and main and cg_num tie at 21, the smallest remaining span in
this sweep. cg_num goes next of the 21 tie as the smaller radius: it
is one four-way dispatch on the operand type emitting assembly,
while main is the process entry point with its borrow-retry child
process, environment reads and process exit. The larger spans above
write program-wide thread-locals (compute_int_only with four of them
plus unsafe raw pointers, data_store_check writes DATA_OBJ,
alias_prepare writes ALIAS_INFO), rewrite the whole emitted assembly
(finalize_threads pair, whose Windows leg is only reached on the
Windows target), or read CLASSES with a wider judgement
(receiver_pin_class also builds the ambiguity error). Every call
site (7: one in cg_print_items, two in cg_stmt_assign, one in
cg_stmt_send_local, one in cg_f64_operand_dispatch and the two
recursive ones in num_temps in hbc.rs itself) keeps calling the
hbc.rs wrapper with name and signature exact, so no caller changes.

What it does: returns the payload in %rax and the kind/format word
in %rdx for one numeric operand, dispatching once on expr_ty. An F64
goes through cg_f64_load and moves the bits and the packed dec word
across (movq %xmm0,%rax / mov %rdi,%rdx). A NumLocal variable loads
its two frame slots. A NumLocal binary expression (only +, - and *
reach here) first lowers both operands through num_temps, which
recurses into cg_num, then ORs the two kind words (cmp $1 / ja
.Lnfloat): if either kind is float, or the integer operation
overflows (jo .Lnfloat), the operation is redone as float through
cg_f64_load of a synthetic Bin(Var, Var) over the temp slots;
otherwise the integer result stands with kind word zero (xor %edx /
jmp .Lndone). An I64 goes through cg_expr. Any other type, and any
other NumLocal shape, is unreachable by checker construction.
Measured bounds, kept as they are: a Bin whose operands are both
known-int is I64 and emits no .Lnfloat at all; division of NumLocals
does not reach this lowering; abs, ^, a string operand, a NumLocal
return and assignment of a string, logical, date or sqrt result into
a NumLocal are checker rejections; and an overflowing integer-kind
Bin takes the .Lnfloat leg in the emitted code yet still ends in the
runtime Limit error, not a promoted float.

## Move

Whole body (span 21, body 19) to src/cg_num_dispatch.rs (173 lines
with header), verbatim modulo a uniform four-space dedent; inverse
check in move369.py re-indents and compares 0/19 lines different, 0
exempt, before writing hbc.rs. hbc.rs keeps a 3-line wrapper with
the signature intact plus one `mod` line: 9,544 -> 9,527 lines. All
7 call sites untouched. No blank or comment lines in the body.

Audit: the return type is (); there is no early return, no break or
continue; the one closure (the env lookup in the Var arm) moves
whole with its arm. Recursion is mutual with num_temps, which stays
in hbc.rs and keeps calling the wrapper, while the moved body keeps
calling num_temps, so the cycle is unchanged. No thread-local or
static is read or written directly and no declaration moves
(num_temps keeps its AVIEW_FRAME_END access); the two fresh_lbl
calls in the Bin arm (none in the other arms) keep their order and
number relative to num_temps, and expr_ty is consulted exactly once.
Free names via super:: cg_expr, cg_f64_load, expr_ty, fresh_lbl,
num_temps and the types CgLocal, Expr, Sig, Target, Ty.

## Verification (~/workspace/hr-gate369/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs). - cargo test
  --release 142/142. - Fixtures hello 50 B, t1711 41 B, t1523 73 B,
  t1534 26 B byte-exact in both modes (before vs after binary). -
  Labels: audit 553 templates, 1,645 occurrences, 0 brute-force and
  0 syntactic collisions; template multiset identical before/after
  (554 distinct, 1,592 occurrences by the labels369.py count). -
  Coverage: 5,205 probes (50 new p369: 31 run in both modes -
  NumLocal Var print/dec/copy/f64-operand/decl, Bin int-kind/one-
  float/both-float/nested/lit/I64-
  operand/neg/zero/big/assign/self/decl/loop/while/cmp/if/neg/print-
  many/helper, F64 assign var/bin, I64 assign var/bin/builtin/decl,
  bounds int-only Bin and division with no .Lnfloat; 8 rejects exact
  in both modes - abs, pow, string/logical/date/sqrt assignment into
  NumLocal, string Bin, NumLocal return; 3 runfail integer-kind
  overflow add/mul/sub ending in the runtime Limit error; 2 winplain
  and 2 machoplain compile in both modes (Bin one-float/F64 assign,
  Bin int-kind/Var print) and 2 winreject and 2 machoreject (pow,
  abs, string assignment, string Bin)) with branch markers
  .Lnfloat/.Lndone definitions, or-kind/cmp $1/ja .Lnfloat, jo
  .Lnfloat, xor %edx/jmp .Lndone, movq %xmm0,%rax + mov %rdi,%rdx
  (F64 arm and Bin float leg), PASS before/after in both modes, logs
  17,303 lines each, identical except the one known p323-memvarnum-
  dbf flake line (instrument stdout A before vs N after; that stdout
  is not exact-checked since round 324, its markers identical, both
  runs PROBE369 OK). Coverage ran in 4 parallel shards (PROBE_SHARD
  in probe369.py, runprobe369.sh) merged back into the exact
  sequential log by mergeprobe369.py, same sharding before and
  after. One runtime restart truncated the first trial run (log
  preserved as trial369-truncated.log, tree verified intact, trial
  re-run from scratch exact). - Assembler-identity gate: 6,147
  programs (round-368 list 6,097 + 50 p369 probes, all by absolute
  path, none missing, no duplicates; remote unmoved, no new upstream
  .prg), 0 differences in both modes; 4,196 (4,158 + 38) with .s
  instrument and 4,285 (4,247 + 38) normal - the 31 run, 3 runfail,
  2 winplain and 2 machoplain probes emit .s in both modes on Linux,
  the 8 rejects and the 2 winreject and 2 machoreject probes emit
  none. - Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0 false);
  normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD e825730 at start and e825730 at end (git ls-remote
origin HEAD).

Accumulated patch on ac29ab17, batch 367-376 round 3 of 10: 7 git
status entries (M src/hbc.rs +6/-57, 9,527 lines; new modules
method_lookup_dispatch, cg_f64_operand_dispatch and cg_num_dispatch;
the three round notes). No commit, no push. The chain continues with
round 370 in this batch; no push preparation until batch close.

Next re-measured (census369-after.log): main alone at 21, then
receiver_pin_class alone at 23, then finalize_threads and
finalize_threads_windows at 24, then data_store_check and
alias_prepare at 25, then compute_int_only alone at 27; giants
emit_asm_inner 3,379, check_stmts 970 (enum-observe), real_main 628.
