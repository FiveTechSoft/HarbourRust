# HBC split round 360: cg_dyn_string_slice whole body (2026-12-18)

Local only, on 5b6e6748 plus the round-357/358/359 patch (batch
347-356; push confirmed in remote main as 09467ea over
ed1a43c). No commit, no push, no rebase/merge. This is the
FOURTH round of the 357-366 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 09467ea by ls-remote at the start and 09467ea by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 + round-357/358/359 tree (hbc.rs
9,679 lines; census360.log in ~/workspace/hr-gate360/): the
pending giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone at
27, data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, method_lookup, main,
cg_num and cg_f64_operand tie at 21, unify_ret and
cg_dyn_minmax tie at 20, main_params_as_nil_locals and
cg_val_discard_arg tie at 19, aview_candidates stands alone
at 18, check_iif_out_rawdyn stands alone at 17, and
cg_dyn_string_slice stands alone at 16.
cg_dyn_string_slice goes next as the smallest remaining span
and the smaller blast radius: compute_int_only writes four
thread-locals the checker reads program-wide and dereferences
raw pointers under unsafe; data_store_check writes the
DATA_OBJ thread-local and alias_prepare writes ALIAS_INFO;
the finalize_threads pair rewrites the whole emitted assembly
for threaded programs, and its Windows leg is only reached on
the Windows target; receiver_pin_class and method_lookup read
the CLASSES table (the former also builds the ambiguity
error); main is the process entry point with the borrow-retry
child-process dance; cg_num and cg_f64_operand emit assembly
from codegen call sites and dispatch on more operand shapes;
unify_ret reads three thread-locals and the method-results
state; cg_dyn_minmax emits assembly with sequence catch
frames; cg_val_discard_arg recurses over literal arguments
from codegen modules; main_params_as_nil_locals rewrites the
main AST and writes two thread-locals; aview_candidates runs
the greatest-fixed-point iteration over every signature,
mutating its table; and check_iif_out_rawdyn calls type_expr
three times over mutable checker state (env and sigs) and
builds its own rejection. This slice lowering is bounded: one
Dyn source, one typed-integer count, one fresh label, no
shared state read or written directly. Its one call site (the
Left/Right Dyn arm in cg_str_transform_builtins) keeps calling
the hbc.rs wrapper with name and signature exact, so no caller
changes.

What it does: lower Left/Right with a Dyn source. One fresh
label is allocated first, the source is snapshotted with
cg_data_value and retained on the stack, a sequence catch
frame is pushed when inside a sequence, the count is
evaluated with cg_expr, the frame is popped, and the retained
kind is checked: a string source goes to hbc_left or
hbc_right, any other kind takes the limit path. The owned
source is released on every path, including the catch pad
when count evaluation throws. The left/right asymmetry is
kept as measured: Left of a non-string Dyn source pushes the
limit message into strs at compile time and throws or panics
at run time, while Right of a non-string Dyn source returns
an empty string (oracle parity). Measured bounds, kept as
they are: the checker only admits this lowering on ordinary
Linux without threads or macros (Windows rejects it in both
modes), the count must be a typed integer (a Dyn count is
rejected), and a helper-return or memvar source does not
reach it, nor do array-element or helper-parameter sources
(no .Ldsl site), while a hash element does.

## Move

Whole body (span 16, body 14) to
src/cg_dyn_string_slice_dispatch.rs (181 lines with header),
verbatim modulo a uniform four-space dedent; inverse check
in move360.py re-indents and compares 0/14 lines different,
0 exempt, before writing hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact plus one `mod` line:
9,679 -> 9,667 lines. The one call site untouched (it already
calls the hbc.rs wrapper by name). The two-line comment above
the function stays in hbc.rs above the wrapper; the one
comment line inside the body moves with it.

Audit: the return type is (); no return, break or continue;
the if/else shape moves whole. No closure, no recursion. No
thread-local or static is read or written directly and no
declaration moves; the one fresh_lbl call, at the top before
cg_data_value, keeps its order and number, and the strs push
in the Left limit branch keeps its compile-time position.
Free names via super:: cg_data_value, cg_dyn_stack_release,
cg_expr, fresh_lbl, is_builtin and the CgLocal, Expr, Sig and
Target types only.

## Verification (~/workspace/hr-gate360/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels360.py count).
- Coverage: 4,746 probes (48 new p360: 36 run Dyn-source
  Left/Right shapes in both modes - string counts
  zero/negative/over/empty, count var/expr/helper, hash-element
  source, reassign, loop/if/concat/nested/Upper, array-elem
  and helper-param and plain and SubStr controls, Left
  non-string int/NIL/logical/array/float caught, Right
  non-string empty, count array-index throw caught both sides;
  6 rejects exact in both modes - Dyn count, Dyn float count,
  helper-return source, memvar source, Left one/three args; 5
  winreject windows normal and instrument exact rejection, 1
  winplain windows compile) with .Ldsl_eval, .Ldsl_check,
  .Ldsl_limit, .Ldsl_catch, .Ldsl_end, hbc_left, hbc_right,
  hbc_seq_push and hbc_seq_pop markers, PASS before/after in
  both modes, logs 15,781 lines each, byte-identical
  (no p323 flake line this round).
- Assembler-identity gate: 5,688 programs (round-359 list
  5,640 + 48 p360 probes, all by absolute path, none missing,
  no duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 3,842 (3,800 + 42) with .s
  instrument and 3,931 (3,889 + 42) normal - the 36 run, 5
  winreject and 1 winplain probes emit .s in both modes on
  Linux, the 6 rejects emit none.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).
- One runtime restart interrupted the before build; the tree
  was verified intact, the truncated logs preserved
  (before360-truncated-restart.log,
  build360-before-truncated-restart.log), and the before step
  re-run exactly to completion. No truncated figure is cited.

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin main).

Accumulated patch on 5b6e6748, batch 357-366 round 4 of 10:
9 git status entries (M src/hbc.rs +8/-58, 9,667 lines; new
modules max_line_dispatch, macro_helpers_dispatch,
cg_div_operand_dispatch and cg_dyn_string_slice_dispatch; the
round-357, round-358, round-359 and round-360 notes). No
commit, no push.

Next re-measured (census360-after.log): compute_int_only
alone at 27, then data_store_check and alias_prepare at 25,
then finalize_threads and finalize_threads_windows at 24,
then receiver_pin_class alone at 23, then method_lookup,
main, cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg at 19, then aview_candidates alone at 18,
then check_iif_out_rawdyn alone at 17; giants emit_asm_inner
3,379, check_stmts 970 (enum-observe), real_main 628.
