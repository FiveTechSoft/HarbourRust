# HBC split round 366: cg_dyn_minmax whole body (2026-12-18)

Local only, on 5b6e6748 plus the round-357/358/359/360/361/
362/363/364/365 patch (batch 347-356; push confirmed in
remote main as 09467ea over ed1a43c). No commit, no push,
no rebase/merge. This is the TENTH and LAST round of the
357-366 batch: the batch is complete and accumulated
uncommitted in local; push preparation comes now
(transplant onto the then-current remote HEAD plus full
re-verification, then push in chunks), per Antonio's
standing instruction of 2026-12-14 to push everything
pending without waiting to be told. The chain stops here;
no round 367 starts until the push is confirmed in remote.

Remote HEAD 09467ea by ls-remote at the start and 09467ea
by ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 + round-357-365 patch tree
(hbc.rs 9,594 lines; census366.log in
~/workspace/hr-gate366/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands alone at 27,
data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, method_lookup,
main, cg_num and cg_f64_operand tie at 21, and
cg_dyn_minmax stands alone at 20, the smallest remaining
span in this sweep. cg_dyn_minmax goes next as that
smallest span, deferred in earlier rounds only while a
smaller span existed: compute_int_only writes four
thread-locals the checker reads program-wide and
dereferences raw pointers under unsafe; data_store_check
writes the DATA_OBJ thread-local and alias_prepare writes
ALIAS_INFO; the finalize_threads pair rewrites the whole
emitted assembly for threaded programs, and its Windows
leg is only reached on the Windows target;
receiver_pin_class and method_lookup read the CLASSES
table (the former also builds the ambiguity error); main
is the process entry point with the borrow-retry
child-process dance; and cg_num and cg_f64_operand emit
assembly from codegen call sites over more operand
shapes. This lowering is bounded: two operands, one fresh
label, one snapshot call per operand, no shared state
read or written directly. Its one call site
(cg_minmax_dyn_builtin in cg_minmax_dyn) keeps calling
the hbc.rs wrapper with name and signature exact, so no
caller changes.

What it does: lowers Min/Max when the call types Dyn (a
Dyn operand, or mixed numeric types). The fresh label is
allocated first and the jump pair chosen by is_max; both
operands become owned snapshots left to right via
cg_minmax_snapshot (a static I64 keeps its display
provenance, anything else goes through cg_mul_snapshot),
a sequence catch frame is pushed while the second operand
evaluates inside a TRY so the landing pad releases both
snapshots, integer tags compare as integers and float
tags as doubles (the first item wins a tie, so
Min(2, 2.0) displays 2 and Min(2.0, 2) displays 2.0; the
jp arm sends a NaN comparison to the second operand), the
chosen snapshot is the result and the other is released
with cg_concat_drop, and any other tag takes .Lmm_err,
releasing both, to hbc_type_error. Measured bounds, kept
as they are: mixed typed literals reach this lowering
only on ordinary Linux (Windows and macho reject them in
both modes, while a Dyn-operand Min/Max compiles there),
ValType over the result is rejected by the checker, date
and array PRIVATE operands are rejected before codegen,
a string second operand fails in its snapshot with
BASE/1093 on stderr while a string first operand reaches
the tag check and its NIL-number type error on stdout,
and parameter inference can still route Min(p, q) to the
typed sibling while Max(p, q) in the same program takes
this Dyn site.

## Move

Whole body (span 20, body 18) to
src/cg_dyn_minmax_dispatch.rs (180 lines with header),
verbatim modulo a uniform four-space dedent; inverse
check in move366.py re-indents and compares 0/18 lines
different, 0 exempt, before writing hbc.rs. hbc.rs keeps
a 3-line wrapper with the signature intact plus one `mod`
line: 9,594 -> 9,578 lines. The one external call site
untouched (it already calls the hbc.rs wrapper by name
through super::). No blank or comment lines in the body.

Audit: the return type is (); no return, break or
continue; the for loop over the two operand slots moves
whole. No closure, no recursion. No thread-local or
static is read or written directly (hbc_seq_edepth is an
assembly symbol inside the emitted text) and no
declaration moves; the one fresh_lbl call, first, the two
cg_minmax_snapshot calls in operand order and the six
cg_concat_drop calls (second, first, error pair, catch
pair) keep their order and number. Free names via super::
cg_concat_drop, cg_minmax_snapshot, fresh_lbl and the
CgLocal, Expr, Sig and Target types only; the
cg_concat_drop:: path in the body stays verbatim.

## Verification (~/workspace/hr-gate366/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels366.py count).
- Coverage: 5,061 probes (48 new p366: 28 run in both
  modes - Dyn int/float/mixed Min/Max both orders, mixed
  typed literals and first-wins tie display, negative/
  zero, bigint, static I64 and F64 operand snapshot arms
  in both positions, Val/Sqrt operands, param mixed paths
  (Min(p,q) typed sibling, Max(p,q) Dyn site), nested
  sites, assign/arith/ValType, left-to-right side order,
  two functions, loop/if/while, hash and array elements,
  upper case, TRY no-throw/second-throws/first-throws/
  type-error-caught/nested catch pads, typed int/float/
  bool sibling controls with zero Dyn labels; 6 runfail
  rc 1 in both modes - string first/second, bool, NIL in
  both positions, owned string; 6 rejects exact in both
  modes - one/three/zero args, date and array PRIVATE,
  ValType over the result; 2 winplain and 2 machoplain
  compile in both modes (Dyn int, typed control) and 2
  winreject and 2 machoreject (mixed typed literals off
  ordinary Linux, arity)) with the 13 Dyn-specific .Lmm_
  label-definition markers per site (eval/chk/af/ai/ad/
  bf/bi/bd/dbl/second/err/catch/end; .Lmm_done and
  .Lmm_first, shared with the typed sibling in
  cg_bit_misc_builtins, are not counted), PASS
  before/after in both modes, logs 16,819 lines each,
  byte-identical (the known p323-memvarnum-dbf flake did
  not trigger this round). Coverage ran in 4 parallel
  shards (PROBE_SHARD in probe366.py, runprobe366.sh)
  merged back into the exact sequential log by
  mergeprobe366.py, same sharding before and after; a
  first sequential before run was stopped for speed, its
  partial log preserved as
  probe366-before-partial-sequential.log, and the sharded
  run re-ran from zero.
- Assembler-identity gate: 6,003 programs (round-365
  list 5,955 + 48 p366 probes, all by absolute path, none
  missing, no duplicates; remote unmoved, no new upstream
  .prg), 0 differences in both modes; 4,086 (4,046 + 40)
  with .s instrument and 4,175 (4,135 + 40) normal - the
  28 run, 6 runfail, 2 winplain, 2 machoplain and the
  2 mixed-literal winreject/machoreject probes (which
  compile on Linux) emit .s in both modes on Linux, the
  6 rejects and the 2 arity winreject/machoreject probes
  emit none.
- Manifest instrument 2010/2010, row-counted
  (results.tsv 2,015 lines, header instrument true,
  2,010 data rows, 0 false); normal 2009/2010 (header
  false, 2,015 lines, only t230_registry_guard
  false, known instrument-only guard).

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin main).

Accumulated patch on 5b6e6748, batch 357-366 COMPLETE,
round 10 of 10: 21 git status entries (M src/hbc.rs
+20/-159, 9,578 lines; new modules max_line_dispatch,
macro_helpers_dispatch, cg_div_operand_dispatch,
cg_dyn_string_slice_dispatch, check_iif_out_rawdyn_
dispatch, aview_candidates_dispatch, cg_val_discard_arg_
dispatch, main_params_as_nil_locals_dispatch,
unify_ret_dispatch and cg_dyn_minmax_dispatch; the
round-357 through round-366 notes). No commit, no push.
Ready for push preparation: transplant onto the
then-current remote HEAD plus full re-verification, then
push in chunks with approval cards.

Next re-measured (census366-after.log), for when the
chain resumes after the push is confirmed in remote:
method_lookup, main, cg_num and cg_f64_operand tie at
21, then receiver_pin_class alone at 23, then
finalize_threads and finalize_threads_windows at 24,
then data_store_check and alias_prepare at 25, then
compute_int_only alone at 27; giants emit_asm_inner
3,379, check_stmts 970 (enum-observe), real_main 628.
