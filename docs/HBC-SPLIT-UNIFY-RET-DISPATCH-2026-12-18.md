# HBC split round 365: unify_ret whole body (2026-12-18)

Local only, on 5b6e6748 plus the round-357/358/359/360/361/362/363/364
patch (batch 347-356; push confirmed in remote main as
09467ea over ed1a43c). No commit, no push, no rebase/merge.
This is the NINTH round of the 357-366 batch: rounds
accumulate uncommitted in local; push preparation comes at
batch close (transplant onto the then-current remote HEAD
plus full re-verification), per Antonio's standing
instruction of 2026-12-14 to push everything pending without
waiting to be told.

Remote HEAD 09467ea by ls-remote at the start and 09467ea
by ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 + round-357/358/359/360/361/362/363/364
tree (hbc.rs 9,610 lines; census365.log in
~/workspace/hr-gate365/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands alone at 27,
data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, method_lookup, main,
cg_num and cg_f64_operand tie at 21, and unify_ret and
cg_dyn_minmax tie at 20, the smallest remaining span in
this sweep. unify_ret goes next as the smaller blast
radius of that tie, deferred in earlier rounds only while
a smaller span existed: compute_int_only writes four
thread-locals the checker reads program-wide and
dereferences raw pointers under unsafe; data_store_check
writes the DATA_OBJ thread-local and alias_prepare writes
ALIAS_INFO; the finalize_threads pair rewrites the whole
emitted assembly for threaded programs, and its Windows
leg is only reached on the Windows target;
receiver_pin_class and method_lookup read the CLASSES
table (the former also builds the ambiguity error); main
is the process entry point with the borrow-retry
child-process dance; cg_num and cg_f64_operand emit
assembly from codegen call sites and dispatch on more
operand shapes; and cg_dyn_minmax, its tie partner, emits
assembly with fresh_lbl labels, sequence catch frames and
snapshot calls. This body is one checker decision over two
types, with four call sites in check_stmt_ret_for, which
keeps calling the hbc.rs wrapper with name and signature
exact, so no caller changes.

What it does: unifies the return type seen so far with a
new return type. None takes the new type; equal types
agree; I64/F64 with Dyn unify to Dyn in either order;
Str/StrOwn/Bool with Dyn unify to Dyn only under
DECIMAL_LOCAL_PROFILE without MACRO_CONTEXT (ordinary
Linux, no threads or PRIVATE/PUBLIC/macro context), else
the named rejection, and a mixed return from CATCH with
FINALLY is rejected there too; Str with StrOwn unifies to
StrOwn; anything else is the return-type-mismatch
rejection. Under method_results (B1) inside a method
(CUR_METHOD_CLASS >= 0), differing scalar kinds (I64,
Bool, Date, Str, StrOwn, F64, Dyn, Obj) unify to Dyn,
with the B1 mixed CATCH+FINALLY rejection. Measured
bounds, kept as they are: Date with Dyn mismatches
outside B1, I64 with F64 mismatches, a function without a
closing return is rejected by the caller, and the numeric
CATCH+FINALLY return still passes (the FINALLY omission
is only rejected on the string/logical and B1 arms).

## Move

Whole body (span 20, body 18) to
src/unify_ret_dispatch.rs (172 lines with header),
verbatim modulo a uniform four-space dedent; inverse
check in move365.py re-indents and compares 0/18 lines
different, 0 exempt, before writing hbc.rs. hbc.rs keeps
a 3-line wrapper with the signature intact plus one `mod`
line: 9,610 -> 9,594 lines. The four external call sites
untouched (they already call the hbc.rs wrapper by name
through super::). The two-line comment inside the body
moves with it.

Audit: the return type is Result<Ty, String>; the match
is the tail expression, with early returns only inside
the B1 arm (the CATCH+FINALLY error and the Dyn result)
and the string/logical arm (its two errors); no break or
continue. Closures: the scalar predicate and the three
thread-local .with readers, all moved with the body and
capturing the same locals. No recursion and no self-call.
The only other call is method_results::active() once,
first, in the same order as before. Thread-locals
CUR_METHOD_CLASS, DECIMAL_LOCAL_PROFILE and MACRO_CONTEXT
stay declared in hbc.rs and are read through super:: in
the same order and number (CUR_METHOD_CLASS only when B1
is active, the other two only on the string/logical Dyn
arm, short-circuit preserved); no static is written and
no declaration moves. No fresh_lbl call, so no label
order or number changes. Free names via super::
method_results, CUR_METHOD_CLASS, DECIMAL_LOCAL_PROFILE,
MACRO_CONTEXT and the Ty type only.

## Verification (~/workspace/hr-gate365/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels365.py count).
- Coverage: 5,013 probes (69 new p365: 37 run in both
  modes - single/same-type returns (int/str/nil/bare, same
  int/str/own/bool/float/date, three ints), I64/F64 with
  Dyn both orders incl. bare return and ValType shapes,
  Str/StrOwn/Bool with Dyn both orders incl. bare,
  ValType and owned-local shapes, Str with StrOwn both
  orders, wrap/two-function callers, CATCH str-nil and
  numeric CATCH+FINALLY int-nil, B1 method differing
  scalar kinds C/N/D/L; 18 rejects exact in both modes -
  int/str, int/float, bool/int, str/bool, date/str and
  date/nil mismatches both orders, third-return mismatch,
  own/int, no closing return, CATCH+FINALLY str-nil,
  PRIVATE str-nil, B1 mixed CATCH+FINALLY; 4 winplain
  windows compile in both modes (same-str, int-nil,
  str-own, single-int) and 3 winreject (str-nil and
  bool-nil decimal-profile gate, int-str mismatch); 4
  machoplain macho compile in both modes and 3
  machoreject, same shapes) with hbc_freestr,
  hbc_print_dyn, hbc_alloc, hbc_release and hbc_float_new
  markers, PASS before/after in both modes, logs 16,655
  lines each, byte-identical (the known
  p323-memvarnum-dbf flake did not trigger this round).
- Assembler-identity gate: 5,955 programs (round-364 list
  5,886 + 69 p365 probes, all by absolute path, none
  missing, no duplicates; remote unmoved, no new upstream
  .prg), 0 differences in both modes; 4,046 (3,997 + 49)
  with .s instrument and 4,135 (4,086 + 49) normal - the
  37 run probes, the 4 winplain and 4 machoplain probes,
  and the 2+2 str-nil/bool-nil winreject/machoreject
  probes (which compile on Linux, where the decimal
  profile is on) emit .s in both modes on Linux, the 18
  rejects and the 2 int-str winreject/machoreject probes
  emit none.
- Manifest instrument 2010/2010, row-counted
  (results.tsv 2,015 lines, header instrument true,
  2,010 data rows, 0 false); normal 2009/2010 (header
  false, 2,015 lines, only t230_registry_guard
  false, known instrument-only guard).

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin main).

Accumulated patch on 5b6e6748, batch 357-366 round 9 of
10: 19 git status entries (M src/hbc.rs +18/-141, 9,594
lines; new modules max_line_dispatch, macro_helpers_dispatch,
cg_div_operand_dispatch, cg_dyn_string_slice_dispatch,
check_iif_out_rawdyn_dispatch, aview_candidates_dispatch,
cg_val_discard_arg_dispatch,
main_params_as_nil_locals_dispatch and
unify_ret_dispatch; the round-357, round-358, round-359,
round-360, round-361, round-362, round-363, round-364 and
round-365 notes). No commit, no push.

Next re-measured (census365-after.log): cg_dyn_minmax
alone at 20, then method_lookup, main, cg_num and
cg_f64_operand at 21, then receiver_pin_class alone at
23, then finalize_threads and finalize_threads_windows
at 24, then data_store_check and alias_prepare at 25,
then compute_int_only alone at 27; giants
emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
