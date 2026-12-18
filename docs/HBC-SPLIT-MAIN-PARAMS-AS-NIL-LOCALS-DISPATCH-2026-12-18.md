# HBC split round 364: main_params_as_nil_locals whole body (2026-12-18)

Local only, on 5b6e6748 plus the round-357/358/359/360/361/362/363
patch (batch 347-356; push confirmed in remote main as
09467ea over ed1a43c). No commit, no push, no rebase/merge.
This is the EIGHTH round of the 357-366 batch: rounds
accumulate uncommitted in local; push preparation comes at
batch close (transplant onto the then-current remote HEAD
plus full re-verification), per Antonio's standing
instruction of 2026-12-14 to push everything pending without
waiting to be told.

Remote HEAD 09467ea by ls-remote at the start and 09467ea
by ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 + round-357/358/359/360/361/362/363
tree (hbc.rs 9,625 lines; census364.log in
~/workspace/hr-gate364/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands alone at 27,
data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, method_lookup, main,
cg_num and cg_f64_operand tie at 21, unify_ret and
cg_dyn_minmax tie at 20, and main_params_as_nil_locals stands
alone at 19, the smallest remaining span in this sweep.
main_params_as_nil_locals goes next as that smallest span,
deferred in earlier rounds only while an equal span with a
smaller blast radius existed: compute_int_only writes four
thread-locals the checker reads program-wide and dereferences
raw pointers under unsafe; data_store_check writes the
DATA_OBJ thread-local and alias_prepare writes ALIAS_INFO;
the finalize_threads pair rewrites the whole emitted assembly
for threaded programs, and its Windows leg is only reached
on the Windows target; receiver_pin_class and method_lookup
read the CLASSES table (the former also builds the
ambiguity error); main is the process entry point with the
borrow-retry child-process dance; cg_num and cg_f64_operand
emit assembly from codegen call sites and dispatch on more
operand shapes; unify_ret reads three thread-locals and the
method-results state; cg_dyn_minmax emits assembly with
sequence catch frames. This body is one whole-program entry
decision with a single call site in real_main_prepare, which
keeps calling the hbc.rs wrapper with name and signature
exact, so no caller changes.

What it does: unless the program itself calls main (any case,
anywhere in any function body), it records
MAIN_DELIVERS = deliver and rewrites main's parameters as
leading locals, in order, at the line of main's first
statement (1 when there is none): initialized by
hbc_main_arg(i+1), an owned copy of command-line argument
i+1 or NIL past the last one, when deliver (also setting
MAIN_ARGS_USED), and by NIL when not (Mach-O and LLVM targets
do not deliver arguments yet; there the local starts NIL, the
value of a run without arguments). When the program calls
main, it returns early: the parameters stay real and neither
thread-local is written by this body. Measured bounds, kept
as they are: a program that calls main at all panics in the
checker on the before binary too (rc 101, expr_ty checked,
with or without parameters, measured in trial364; that path
is not probed, its stderr carries a varying thread id), Date
and hash stores into a parameter local are type mismatches,
PCount and Empty on a parameter local are rejected on Mach-O
where the NIL initializer carries no argv proof, and the LLVM
leg rejects the NIL initializer as an unsupported Nil
expression.

## Move

Whole body (span 19, body 17) to
src/main_params_as_nil_locals_dispatch.rs (179 lines with
header), verbatim modulo a uniform four-space dedent;
inverse check in move364.py re-indents and compares 0/17
lines different, 0 exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the signature intact plus one
`mod` line: 9,625 -> 9,610 lines. The single external call
site untouched (it already calls the hbc.rs wrapper by
name). The seven-line comment block above the function stays
in hbc.rs with the wrapper.

Audit: the return type is (); one early return, when the
program calls main, before any write; no break or continue.
Closures: the two visit_stmts_ref callbacks (a no-op
statement walk and the expression walk that sets called) and
the iter_mut filter predicate, all moved with the body and
capturing the same locals. No recursion and no self-call.
The only other calls are visit_stmts_ref once per function
in order and stmt_line once per rewritten main, in the same
order and number as before. Thread-locals MAIN_DELIVERS and
MAIN_ARGS_USED stay declared in hbc.rs and are written
through super:: in the same order and number (MAIN_DELIVERS
once after the early-return check, MAIN_ARGS_USED once per
parameter when deliver); no other static is read or written
and no declaration moves. No fresh_lbl call, so no label
order or number changes. Free names via super:: stmt_line,
visit_stmts_ref, MAIN_ARGS_USED, MAIN_DELIVERS and the Expr,
Func and Stmt types only.

## Verification (~/workspace/hr-gate364/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels364.py count).
- Coverage: 4,944 probes (53 new p364: 31 run in both modes
  without arguments - delivered main params read NIL (one,
  three and six params, name case, uppercase MAIN,
  retag/Empty, assign string, number, bool, array, owned and
  NIL-again, param exprs, loop, if-chain and pass-to-helper,
  local, static and block beside, early and value return,
  PCount with and without params and in helpers, helper-param,
  no-param and implicit-main controls); 10 rejects exact in
  both modes - unknown, PCount with args, duplicate param and
  main, implicit-plus-main, byref and computed Empty limits,
  Date and hash assignment to a param local, param capture; 4
  winplain windows compile in both modes and 2 winreject,
  duplicate main and PCount args on windows; 4 machoplain
  macho compile in both modes (deliver=false NIL locals, no
  hbc_main_arg) and 2 machoreject, PCount and Empty on a macho
  param local; the machoplain/machoreject kinds are new this
  round, mirroring winplain/winreject with --target=macho)
  with hbc_main_arg, hbc_main_argcount, hbc_main_argc and
  hbc_freestr markers, PASS before/after in both modes, logs
  16,443 lines each, byte-identical (the known
  p323-memvarnum-dbf flake did not trigger this round). One runtime restart truncated the first verify run during the probe-after step; the truncated logs are preserved (verify364-truncated.log, probe364-after-truncated.log), the tree was intact, and the remaining steps (probe after, both manifests) were re-executed exactly; no truncated figure is cited.
- Assembler-identity gate: 5,886 programs (round-363 list
  5,833 + 53 p364 probes, all by absolute path, none
  missing, no duplicates; remote unmoved, no new upstream
  .prg), 0 differences in both modes; 3,997 (3,956 + 41)
  with .s instrument and 4,086 (4,045 + 41) normal - the 31
  run, 4 winplain, 4 machoplain and 2 machoreject probes emit
  .s in both modes on Linux, the 10 rejects and 2 winreject
  probes emit none.
- Manifest instrument 2010/2010, row-counted
  (results.tsv 2,015 lines, header instrument true,
  2,010 data rows, 0 false); normal 2009/2010 (header
  false, 2,015 lines, only t230_registry_guard
  false, known instrument-only guard).

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin main).

Accumulated patch on 5b6e6748, batch 357-366 round 8 of
10: 17 git status entries (M src/hbc.rs +16/-123, 9,610
lines; new modules max_line_dispatch, macro_helpers_dispatch,
cg_div_operand_dispatch, cg_dyn_string_slice_dispatch,
check_iif_out_rawdyn_dispatch, aview_candidates_dispatch,
cg_val_discard_arg_dispatch and
main_params_as_nil_locals_dispatch; the round-357, round-358,
round-359, round-360, round-361, round-362, round-363 and
round-364 notes). No commit, no push.

Next re-measured (census364-after.log): compute_int_only
alone at 27, then data_store_check and alias_prepare at
25, then finalize_threads and finalize_threads_windows at
24, then receiver_pin_class alone at 23, then
method_lookup, main, cg_num and cg_f64_operand at 21, then
unify_ret and cg_dyn_minmax at 20; giants
emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
