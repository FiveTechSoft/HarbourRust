# HBC split round 359: cg_div_operand whole body (2026-12-17)

Local only, on 5b6e6748 plus the round-357/358 patch (batch
347-356; push confirmed in remote main as 09467ea over
ed1a43c). No commit, no push, no rebase/merge. This is the
THIRD round of the 357-366 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 09467ea by ls-remote at the start and 09467ea by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 + round-357/358 tree (hbc.rs
9,691 lines; census359.log in ~/workspace/hr-gate359/): the
pending giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone at
27, data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, method_lookup, main,
cg_num and cg_f64_operand tie at 21, unify_ret and
cg_dyn_minmax tie at 20, main_params_as_nil_locals and
cg_val_discard_arg tie at 19, aview_candidates stands alone
at 18, check_iif_out_rawdyn stands alone at 17, and
cg_dyn_string_slice and cg_div_operand tie at 16.
cg_div_operand goes next as the smaller blast radius:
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
call sites and dispatch on more operand shapes; unify_ret
reads three thread-locals and the method-results state;
cg_dyn_minmax emits assembly with sequence catch frames and
cg_val_discard_arg recurses over literal arguments from
codegen modules; main_params_as_nil_locals rewrites the main
AST and writes two thread-locals; aview_candidates runs the
greatest-fixed-point iteration over every signature, mutating
its table; check_iif_out_rawdyn calls type_expr three times
over mutable checker state (env and sigs) and builds its own
rejection; and of the same-span two, cg_dyn_string_slice
emits assembly with sequence catch frames, a strs-pushed
limit message and the left/right asymmetry. This operand
lowering is bounded: one operand in, one kind dispatch, at
most one fresh label, no shared state read or written
directly and no error text of its own. Its five call sites
(cg_dyn_f64 in hbc.rs, both operands in cg_f64_bin, the Mod
and Round arms in cg_mod_chr_round) keep calling the hbc.rs
wrapper with name and signature exact, so no caller changes.

What it does: lower one operand of a division, %, Mod, Round
or numeric-builtin expression to a double. A non-Dyn operand
goes through cg_f64_operand and the invalid-kind flag in %rax
is cleared. A Dyn operand is evaluated with cg_expr, then
dispatched by kind under one fresh label: a float payload
through hbc_float_unpack, integer tags converted with
cvtsi2sd, and any other kind (NIL/string/logical/array)
zeroing %xmm0 with the invalid flag set; an owned temporary
is released via cg_dyn_owned_release32, and the flag, the
value in %xmm0 and dec 2 in %ecx are returned to the caller,
which reports the argument error only after both operands
have been evaluated. Measured quirks, kept as they are: Abs
of a Dyn local and an array-element division do not reach
this lowering at all (no .Ldivfloat site), while a hash
element, a helper return and a memvar do.

## Move

Whole body (span 16, body 14) to
src/cg_div_operand_dispatch.rs (181 lines with header),
verbatim modulo a uniform four-space dedent; inverse check
in move359.py re-indents and compares 0/14 lines different,
0 exempt, before writing hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact plus one `mod` line:
9,691 -> 9,679 lines. The five call sites untouched (they
already call the hbc.rs wrapper by name).

Audit: the return type is (); the one early return is in the
non-Dyn branch and moves whole with the body, so the wrapper
tail call returns exactly when the original returned. No
break or continue; the if/else shape moves whole. No
closure, no recursion. No thread-local or static is read or
written directly and no declaration moves; the one fresh_lbl
call in the Dyn branch (none in the non-Dyn branch) keeps its
order and number relative to cg_expr and
cg_dyn_owned_release32. Free names via super::
cg_dyn_owned_release32, cg_expr, cg_f64_operand,
dyn_expr_owned, expr_ty, fresh_lbl and the CgLocal, Expr,
Sig, Target and Ty types only.

## Verification (~/workspace/hr-gate359/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels359.py count).
- Coverage: 4,698 probes (45 new p359: 37 run Dyn-operand
  shapes in both modes - Dyn int/float lhs/rhs/both for /,
  %, Mod, Round, ^, Sqrt, Abs and array-elem controls,
  helper/hash/memvar Dyn, reassign, loop/if/neg, invalid
  string/NIL/logical/array kinds caught, Mod/Round invalid
  caught, Dyn zero divisor caught, both-operands-evaluated
  order, owned-string temporary release, plain controls; 2
  rejects exact in both modes - literal string/logical
  division; 6 winplain windows normal and instrument
  compiles) with .Ldivfloat, .Ldivint, .Ldivsave,
  hbc_float_unpack, .Ldivargok, hbc_math_mod and
  hbc_divarg_error markers, PASS before/after in both modes,
  logs 15,613 lines each, byte-identical (no p323 flake line
  this round).
- Assembler-identity gate: 5,640 programs (round-358 list
  5,595 + 45 p359 probes, all by absolute path, none missing,
  no duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 3,800 (3,757 + 43) with .s
  instrument and 3,889 (3,846 + 43) normal - the 37 run and
  6 winplain probes emit .s in both modes, the 2 rejects
  emit none.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).
- Two runtime restarts interrupted verification (both during
  probe after; the first also cut the verify script); the
  tree was verified intact each time, the truncated logs
  preserved (verify359-truncated-restart.log,
  probe359-after-truncated-restart.log,
  probe359-after-truncated-restart2.log), and the interrupted
  pieces re-run exactly to completion. No truncated figure
  is cited.

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin HEAD).

Accumulated patch on 5b6e6748, batch 357-366 round 3 of 10:
7 git status entries (M src/hbc.rs +6/-44, 9,679 lines; new
modules max_line_dispatch, macro_helpers_dispatch and
cg_div_operand_dispatch; the round-357, round-358 and
round-359 notes). No commit, no push.

Next re-measured (census359-after.log): compute_int_only
alone at 27, then data_store_check and alias_prepare at 25,
then finalize_threads and finalize_threads_windows at 24,
then receiver_pin_class alone at 23, then method_lookup,
main, cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg at 19, then aview_candidates alone at 18,
then check_iif_out_rawdyn alone at 17, then
cg_dyn_string_slice alone at 16; giants emit_asm_inner
3,379, check_stmts 970 (enum-observe), real_main 628.
