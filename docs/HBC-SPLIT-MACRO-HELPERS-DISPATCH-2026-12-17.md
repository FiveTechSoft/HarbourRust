# HBC split round 358: macro_helpers whole body (2026-12-17)

Local only, on 5b6e6748 plus the round-357 patch (batch
347-356; push confirmed in remote main as 09467ea over
ed1a43c). No commit, no push, no rebase/merge. This is the
SECOND round of the 357-366 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 09467ea by ls-remote at the start and 09467ea by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 + round-357 tree (hbc.rs 9,705
lines; census358.log in ~/workspace/hr-gate358/): the pending
giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone at
27, data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, method_lookup, main,
cg_num and cg_f64_operand tie at 21, unify_ret and
cg_dyn_minmax tie at 20, main_params_as_nil_locals and
cg_val_discard_arg tie at 19, macro_helpers and
aview_candidates tie at 18, check_iif_out_rawdyn stands
alone at 17, and cg_dyn_string_slice and cg_div_operand tie
at 16. macro_helpers goes next as the smaller blast radius:
compute_int_only writes four thread-locals the checker reads
program-wide and dereferences raw pointers under unsafe;
data_store_check writes the DATA_OBJ thread-local and
alias_prepare writes ALIAS_INFO; the finalize_threads pair
rewrites the whole emitted assembly for threaded programs,
and its Windows leg is only reached on the Windows target;
receiver_pin_class and method_lookup read the CLASSES table
(the former also builds the ambiguity error); main is the
process entry point with the borrow-retry child-process
dance; cg_num and cg_f64_operand emit assembly from codegen
call sites; unify_ret reads three thread-locals and the
method-results state; cg_dyn_minmax and cg_val_discard_arg
emit assembly from codegen modules;
main_params_as_nil_locals rewrites the main AST and writes
two thread-locals; aview_candidates runs the
greatest-fixed-point iteration over every signature,
mutating its table; check_iif_out_rawdyn calls type_expr
three times over mutable checker state (env and sigs) and
builds its own rejection; and cg_dyn_string_slice and
cg_div_operand emit assembly with label allocation. This
assembly is pure: it reads only its two arguments, writes no
shared state, allocates no labels and calls nothing; the
lf_str! include paths resolve identically because the new
module also lives in src/ and the macro is defined before
the mod declarations (finalize_trace precedent). Its single
call site (finalize_trace, only when MACRO_CONTEXT is set)
keeps calling the hbc.rs wrapper with name and signature
exact, so no caller changes.

What it does: assemble the macro runtime helper text
appended to a macro-context program: MACRO_SHIMS, then
memvar_shims.s, then memvar_field_shims.s only when the
program uses DBF (field-first bare-name resolution; those
shims reference DBF runtime symbols), then
macro_call_shims.s, then the target's MACRO_FAIL text, then
generated/hrmacro.s with its @HRM_RODATA@ placeholder
replaced by the target rodata section (.section .rdata,"r"
on Windows, .section .rodata otherwise, which also covers
the Mach-O legs that reach here). Measured quirks, kept as
they are: a DBF-plain program still gets MACRO_FAIL_LINUX
from the finalize_trace surroundings but none of this text,
and an assign-only macro program carries the whole helper
text while hbc_macro_eval itself is absent from the emitted
assembly.

## Move

Whole body (span 18, body 16) to
src/macro_helpers_dispatch.rs (178 lines with header),
verbatim modulo a uniform four-space dedent; inverse check
in move358.py re-indents and compares 0/16 lines different,
0 exempt, before writing hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact plus one `mod` line:
9,705 -> 9,691 lines. The single call site untouched (it
already calls the hbc.rs wrapper by name).

Audit: no early return, break or continue; the tail
expression moves whole. The if on dbf_used and the match on
target move whole. No closure, no recursion. No
thread-local or static is read or written and no declaration
moves; dbf_used arrives as an argument, read by the caller
from DBF_USED exactly as before. Free names via super:: the
Target type and the MACRO_SHIMS, MACRO_FAIL_LINUX and
MACRO_FAIL_WINDOWS constants only, plus the lf_str! macro in
textual scope.

## Verification (~/workspace/hr-gate358/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels358.py count).
- Coverage: 4,653 probes (42 new p358: 34 run macro/memvar
  shapes in both modes - private/public assign/read,
  dyn/concat name, macro expr arith/cmp, string/float/
  logical, helper read/write, two helpers,
  loop/while/foreach/if/nested-if/switch/try, memvar
  bare/assign, reassign type, neg, plain controls,
  dbf+macro, dbf plain, dbf macro field; 2 rejects exact in
  both modes - macro numeric name, macro array memvar; 6
  winplain windows normal and instrument compiles, including
  windows dbf+macro) with hbc_macro_eval, hrm_raw_alloc,
  hrm_field_get, hrm_call, hrm_fail, hrm_local_value_copy
  and hrmacro_start markers, PASS before/after in both
  modes, logs 15,449 lines each, byte-identical except the
  known p323-memvarnum-dbf flake line (ValType(MEMVAR)
  stdout N/A nondeterministic on the before binary too,
  since round 324 not exact-checked; markers and gate
  exact).
- Assembler-identity gate: 5,595 programs (round-357 list
  5,553 + 42 p358 probes, all by absolute path, none missing,
  no duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 3,757 (3,717 + 40) with .s
  instrument and 3,846 (3,806 + 40) normal - the 34 run and
  6 winplain probes emit .s in both modes, the 2 rejects
  emit none.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).
- Two runtime restarts interrupted verification (once during
  gate normal, once during probe after); the tree was
  verified intact each time, the truncated logs preserved
  (verify358-truncated-restart.log,
  probe358-after-truncated-restart.log), and the interrupted
  pieces re-run exactly to completion. No truncated figure
  is cited.

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin HEAD).

Accumulated patch on 5b6e6748, batch 357-366 round 2 of 10:
5 git status entries (M src/hbc.rs +4/-30, 9,691 lines; new
modules max_line_dispatch and macro_helpers_dispatch; the
round-357 and round-358 notes). No commit, no push.

Next re-measured (census358-after.log): compute_int_only
alone at 27, then data_store_check and alias_prepare at 25,
then finalize_threads and finalize_threads_windows at 24,
then receiver_pin_class alone at 23, then method_lookup,
main, cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg at 19, then aview_candidates alone at 18,
then check_iif_out_rawdyn alone at 17, then
cg_dyn_string_slice and cg_div_operand at 16; giants
emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
