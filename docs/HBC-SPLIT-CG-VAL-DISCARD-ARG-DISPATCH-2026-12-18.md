# HBC split round 363: cg_val_discard_arg whole body (2026-12-18)

Local only, on 5b6e6748 plus the round-357/358/359/360/361/362
patch (batch 347-356; push confirmed in remote main as
09467ea over ed1a43c). No commit, no push, no rebase/merge.
This is the SEVENTH round of the 357-366 batch: rounds
accumulate uncommitted in local; push preparation comes at
batch close (transplant onto the then-current remote HEAD
plus full re-verification), per Antonio's standing
instruction of 2026-12-14 to push everything pending without
waiting to be told.

Remote HEAD 09467ea by ls-remote at the start and 09467ea
by ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 + round-357/358/359/360/361/362
tree (hbc.rs 9,640 lines; census363.log in
~/workspace/hr-gate363/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands alone at 27,
data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, method_lookup, main,
cg_num and cg_f64_operand tie at 21, unify_ret and
cg_dyn_minmax tie at 20, and main_params_as_nil_locals and
cg_val_discard_arg tie at 19, the smallest remaining span
in this sweep. cg_val_discard_arg goes next as the smaller
blast radius of the tie: main_params_as_nil_locals rewrites
the main AST in place and writes the MAIN_DELIVERS and
MAIN_ARGS_USED thread-locals, a whole-program entry
decision; compute_int_only writes four thread-locals the
checker reads program-wide and dereferences raw pointers
under unsafe; data_store_check writes the DATA_OBJ
thread-local and alias_prepare writes ALIAS_INFO; the
finalize_threads pair rewrites the whole emitted assembly
for threaded programs, and its Windows leg is only reached
on the Windows target; receiver_pin_class and method_lookup
read the CLASSES table (the former also builds the
ambiguity error); main is the process entry point with the
borrow-retry child-process dance; cg_num and cg_f64_operand
emit assembly from codegen call sites and dispatch on more
operand shapes; unify_ret reads three thread-locals and the
method-results state; cg_dyn_minmax emits assembly with
sequence catch frames. This body is a pure structural walk:
array and hash literals are opened element-wise, everything
else delegates to cg_round_discard_arg with the expr_ty
type; no shared state is read or written directly. Its
eight external call sites (Val invalid and extra arguments
in cg_pad_val_builtins, hb_ATokens invalid first,
separator, flags and extras in cg_hb_atokens, ASort invalid
first and shared fourth non-block argument in
cg_array_builtins) keep calling the hbc.rs wrapper with
name and signature exact, so no caller changes.

What it does: evaluate one Val-style argument for its
effects and release any owned temporary, exactly like
cg_round_discard_arg, except that array/hash literals
(which have no expression lowering of their own) are
evaluated ELEMENT-WISE, recursing at every depth - array
elements in order, hash key then value per pair - so
Val({}) and Val({{1}}) still raise the caller's runtime
Argument error after the elements' effects happen, and a
nested aggregate never falls into cg_round_discard_arg,
whose cg_expr has no array-literal lowering. Measured
bounds, kept as they are: a whole static-array Val argument
is rejected by the checker, ASort with a literal or hash
first argument or a nonarray aggregate extra is rejected,
and on Windows a scalar ASort first argument is rejected
too, while Linux discards it and returns NIL.

## Move

Whole body (span 19, body 17) to
src/cg_val_discard_arg_dispatch.rs (169 lines with header),
verbatim modulo a uniform four-space dedent; inverse check
in move363.py re-indents and compares 0/17 lines different,
0 exempt, before writing hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact plus one `mod` line:
9,640 -> 9,625 lines. The eight external call sites
untouched (they already call the hbc.rs wrapper by name).
The nine-line comment block above the function stays in
hbc.rs with the wrapper.

Audit: the return type is (); no return, break or continue
anywhere, the match is the only exit. No closures.
Recursion: three self-calls (array element, hash key, hash
value) in the same order and number as before, resolved
through super::cg_val_discard_arg, the hbc.rs wrapper, so
each level re-enters exactly as before. The only other
calls are expr_ty::expr_ty and cg_round_discard_arg, once
each, in the non-literal arm, in the same order. No
thread-local or static is read or written directly and no
declaration moves; no fresh_lbl call, so no label order or
number changes (labels inside cg_round_discard_arg are
minted by that callee, unchanged). Free names via super::
cg_val_discard_arg, cg_round_discard_arg, the expr_ty
module, and the CgLocal, Expr, Sig and Target types only.

## Verification (~/workspace/hr-gate363/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels363.py count).
- Coverage: 4,891 probes (48 new p363: 38 run in both
  modes - Val invalid first argument discarded element-wise
  (empty, nested and deep array literals, hash key-then-
  value, hash-in-array, array-in-hash, scalar, NIL, bool,
  date, block and no-arg, owned-string and float/string
  elements, var hash), Val valid with extra array, hash,
  owned and scalar arguments discarded, hb_ATokens invalid
  first, separator, flags and extras discarded, ASort
  invalid scalar/NIL first and valid sort controls; 6
  rejects exact in both modes - Val static-array and
  unknown, hb_ATokens unknown, ASort literal and hash first
  and nonarray aggregate extra; 3 winplain windows compile
  in both modes and 1 winreject, ASort scalar first on
  windows) with hbc_fn_trk, hbc_val_arg_error,
  hbc_atokens_arg_error, hbc_freestr and .Lrdisc markers,
  PASS before/after in both modes, logs 16,275 lines each,
  byte-identical (the known p323-memvarnum-dbf flake did
  not trigger this round). One runtime restart truncated
  the first verify run at the cargo-test step; the
  truncated log is preserved (verify363-truncated.log), the
  tree was intact, and the run was re-executed exactly; no
  truncated figure is cited.
- Assembler-identity gate: 5,833 programs (round-362 list
  5,785 + 48 p363 probes, all by absolute path, none
  missing, no duplicates; remote unmoved, no new upstream
  .prg), 0 differences in both modes; 3,956 (3,914 + 42)
  with .s instrument and 4,045 (4,003 + 42) normal - the
  38 run, 3 winplain and 1 winreject probes emit .s in both
  modes on Linux, the 6 rejects emit none.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin main).

Accumulated patch on 5b6e6748, batch 357-366 round 7 of
10: 15 git status entries (M src/hbc.rs +14/-106, 9,625
lines; new modules max_line_dispatch, macro_helpers_dispatch,
cg_div_operand_dispatch, cg_dyn_string_slice_dispatch,
check_iif_out_rawdyn_dispatch, aview_candidates_dispatch
and cg_val_discard_arg_dispatch; the round-357, round-358,
round-359, round-360, round-361, round-362 and round-363
notes). No commit, no push.

Next re-measured (census363-after.log): compute_int_only
alone at 27, then data_store_check and alias_prepare at
25, then finalize_threads and finalize_threads_windows at
24, then receiver_pin_class alone at 23, then
method_lookup, main, cg_num and cg_f64_operand at 21, then
unify_ret and cg_dyn_minmax at 20, then
main_params_as_nil_locals alone at 19; giants
emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
