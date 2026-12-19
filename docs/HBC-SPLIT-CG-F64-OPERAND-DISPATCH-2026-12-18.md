# HBC split round 368: cg_f64_operand whole body (2026-12-18)

Local only, on ac29ab17 plus the round-367 patch (batch
357-366; push confirmed in remote main as e825730 over
09467ea). No commit, no push, no rebase/merge. This is
the SECOND round of the 367-376 batch: rounds accumulate
uncommitted in local; push preparation comes at batch
close (transplant onto the then-current remote HEAD plus
full re-verification, then push in chunks), per Antonio's
standing instruction of 2026-12-14 to push everything
pending without waiting to be told.

Remote HEAD e825730 by ls-remote at the start and
e825730 by ls-remote at the end. Nothing was rebased
or reverted.

## Census and choice

Re-measured on the round-367 tree (hbc.rs 9,561 lines;
census368.log in ~/workspace/hr-gate368/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone
at 27, data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, and main, cg_num
and cg_f64_operand tie at 21, the smallest remaining
span in this sweep. cg_f64_operand goes next of the 21
tie as the smaller radius: it is one four-way dispatch
on the operand type with no recursion, while cg_num is
mutually recursive with num_temps (each calls the other)
over more shapes and main is the process entry point
with its borrow-retry child-process dance. The larger
spans above write program-wide thread-locals
(compute_int_only with four of them plus unsafe raw
pointers, data_store_check writes DATA_OBJ,
alias_prepare writes ALIAS_INFO), rewrite the whole
emitted assembly (finalize_threads pair, whose Windows
leg is only reached on the Windows target), or read
CLASSES with a wider judgement (receiver_pin_class also
builds the ambiguity error). Every call site (16, in
seven codegen modules, none in hbc.rs itself) keeps
calling the hbc.rs wrapper with name and signature
exact, so no caller changes.

What it does: lowers one float operand to the double in
%xmm0 and its dec metadata in %ecx, dispatching on
expr_ty. A NumLocal goes through cg_num (payload in
%rax, kind/format in %rdx) and then splits on that kind
under .Lnopfloat/.Lnopdone: integer kinds convert with
cvtsi2sd and dec 0, float kinds move the payload bits
to %xmm0 and take dec from %dx. An F64 goes through
cg_f64_load and takes dec from the packed word in %rdi
(movzwl %cx). A Dyn goes through cg_dyn_f64, which
unpacks by kind and raises the clean type error on a
NIL or other non-numeric payload. Any other type (the
checked I64 case) goes through cg_expr and converts
with cvtsi2sd, dec 0; its five comment lines (the D5
payload note) move with the body. Measured bounds, kept
as they are: a NumLocal cannot reach Abs or ^ (checker
rejections), Dyn comparisons and Dyn + float do not
reach this lowering at all (no branch marker), while
Dyn sqrt/exp/log do, and sqrt of a NIL or string Dyn
is the runtime type error, not a rejection.

## Move

Whole body (span 21, body 19) to
src/cg_f64_operand_dispatch.rs (163 lines with header),
verbatim modulo a uniform four-space dedent; inverse
check in move368.py re-indents and compares 0/19 lines
different, 0 exempt, before writing hbc.rs. hbc.rs keeps
a 3-line wrapper with the signature intact plus one `mod`
line: 9,561 -> 9,544 lines. All 16 call sites untouched
(they already call the hbc.rs wrapper by name through
super:: in the codegen modules). No blank lines in the
body; its five comment lines move with it.

Audit: the return type is (); there is no early return,
no break or continue, no closure and no recursion; the
if/else chain moves whole. No thread-local or static is
read or written directly and no declaration moves; the
two fresh_lbl calls in the NumLocal branch (none in the
other three) keep their order and number relative to
cg_num, and expr_ty is consulted in the same order and
number of times per branch. Free names via super::
cg_dyn_f64, cg_expr, cg_f64_load, cg_num, expr_ty,
fresh_lbl and the types CgLocal, Expr, Sig, Target, Ty.

## Verification (~/workspace/hr-gate368/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions; template
  multiset identical before/after (554 distinct, 1,592
  occurrences by the labels368.py count).
- Coverage: 5,155 probes (48 new p368: 32 run in both
  modes - NumLocal binops/int-first/both/cmp/loop/
  assign/helper/dec/big/while/cmp-vs-F64, F64 binops/
  builtins/sqrt-exp-log/dec/neg-zero/big/param/space/
  val/iif/if, I64 builtins/neg/cmp/pow/round-mod, Dyn
  sqrt/exp-log/sqrt-call/div/try; 6 rejects exact in
  both modes - string/logical/date + float, NumLocal
  abs and pow, Dyn sqrt of array element; 2 runfail
  Dyn sqrt of NIL/string; 2 winplain and 2 machoplain
  compile in both modes (NumLocal/Dyn, F64/NumLocal)
  and 2 winreject and 2 machoreject (NumLocal abs,
  string/logical + float, NumLocal pow)) with branch
  markers .Lnopfloat/.Lnopdone definitions and movzwl
  %dx (NumLocal), mov %rdi,%rcx + movzwl %cx (F64 dec),
  cvtsi2sd + xor %ecx (I64 and NumLocal-int), test/jne
  hbc_type_error/xor %ecx (Dyn via cg_dyn_f64), PASS
  before/after in both modes, logs 17,135 lines each,
  byte-identical (the known p323-memvarnum-dbf flake
  did not trigger this round). Coverage ran in 4
  parallel shards (PROBE_SHARD in probe368.py,
  runprobe368.sh) merged back into the exact sequential
  log by mergeprobe368.py, same sharding before and
  after.
- Assembler-identity gate: 6,097 programs (round-367
  list 6,049 + 48 p368 probes, all by absolute path,
  none missing, no duplicates; remote unmoved, no new
  upstream .prg), 0 differences in both modes; 4,158
  (4,120 + 38) with .s instrument and 4,247
  (4,209 + 38) normal - the 32 run, 2 runfail, 2
  winplain and 2 machoplain probes emit .s in both
  modes on Linux, the 6 rejects and the 2 winreject
  and 2 machoreject probes emit none.
- Manifest instrument 2010/2010, row-counted
  (results.tsv 2,015 lines, header instrument true,
  2,010 data rows, 0 false); normal 2009/2010 (header
  false, 2,015 lines, only t230_registry_guard
  false, known instrument-only guard).

Remote HEAD e825730 at start and e825730 at end (git
ls-remote origin HEAD).

Accumulated patch on ac29ab17, batch 367-376 round 2 of
10: 5 git status entries (M src/hbc.rs +4/-38, 9,544
lines; new modules method_lookup_dispatch and
cg_f64_operand_dispatch; the two round notes). No
commit, no push. The chain continues with round 369
in this batch; no push preparation until batch close.

Next re-measured (census368-after.log): main and cg_num
tie at 21, then receiver_pin_class alone at 23, then
finalize_threads and finalize_threads_windows at 24,
then data_store_check and alias_prepare at 25, then
compute_int_only alone at 27; giants emit_asm_inner
3,379, check_stmts 970 (enum-observe), real_main 628.
