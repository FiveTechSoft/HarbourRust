# HBC split round 361: check_iif_out_rawdyn whole body (2026-12-18)

Local only, on 5b6e6748 plus the round-357/358/359/360 patch (batch
347-356; push confirmed in remote main as 09467ea over
ed1a43c). No commit, no push, no rebase/merge. This is the
FIFTH round of the 357-366 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 09467ea by ls-remote at the start and 09467ea by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 + round-357/358/359/360 tree (hbc.rs
9,667 lines; census361.log in ~/workspace/hr-gate361/): the
pending giants are emit_asm_inner 3,379, check_stmts 970 and
real_main 628. Below them compute_int_only stands alone at
27, data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, method_lookup, main,
cg_num and cg_f64_operand tie at 21, unify_ret and
cg_dyn_minmax tie at 20, main_params_as_nil_locals and
cg_val_discard_arg tie at 19, aview_candidates stands alone
at 18, and check_iif_out_rawdyn stands alone at 17.
check_iif_out_rawdyn goes next as the smallest remaining span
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
main AST and writes two thread-locals; and aview_candidates
runs the greatest-fixed-point iteration over every signature,
mutating its table. This checker gate is bounded: one output
item, exactly one raw-cell arm, one owned-string arm, one
logical condition, no shared state read or written directly.
Its one call site (the output-item loop in check_stmts) keeps
calling the hbc.rs wrapper with name and signature exact, so
no caller changes.

What it does: decide whether an output item is iif(cond,
ownedStr, rawCell) in either orientation, consumed
immediately by the output verb. Exactly one arm must be an
Index into an AView or DArrDyn local (the borrowed Dyn cell,
never freed); the other arm must not be a plain Var and must
type as StrOwn (the owned string, freed after printing); the
cell must type as Dyn; and the condition must type as Bool,
else this fn's own "`iif` condition must be logical" error.
The three type_expr calls run in cell, owned, condition order
over the caller's mutable env and sigs, exactly as before.
Every other shape returns Ok(false) and falls through to the
generic output-item typing. Measured bounds, kept as they
are: a literal or Var owned arm, two cell arms, a wrong
arity, and store/return positions are not admitted here, and
a local Dyn array root is not a cell root (the generic iif
branch typing rejects those shapes); Windows admits the
accepted shape in both modes.

## Move

Whole body (span 17, body 15) to
src/check_iif_out_rawdyn_dispatch.rs (184 lines with header),
verbatim modulo a uniform four-space dedent; inverse check
in move361.py re-indents and compares 0/15 lines different,
0 exempt, before writing hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact plus one `mod` line:
9,667 -> 9,654 lines. The one call site untouched (it already
calls the hbc.rs wrapper by name). The comment block above
the function stays in hbc.rs above the wrapper; no comment
line inside the body.

Audit: the return type is Result<bool, String>; seven early
returns (the let-else non-call, the non-iif/arity guard, the
orientation else, the Var owned arm, the non-Dyn cell, the
non-StrOwn owned arm, and the non-Bool condition error) plus
the tail Ok(true), all returns of this fn itself, moving
whole. No break or continue. Two closures: cell_arm capturing
only env, and the inner any closure capturing only the index
root name; both move verbatim, and cell_arm's last use
precedes the mutable type_expr calls as before. No recursion.
No thread-local or static is read or written directly and no
declaration moves; no fresh_lbl call, so no label order or
number changes. Free names via super:: is_builtin, type_expr
and the Expr, Local, Sig and Ty types only.

## Verification (~/workspace/hr-gate361/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels361.py count).
- Coverage: 4,794 probes (48 new p361: 32 run iif
  owned-string/raw-cell output shapes in both modes - both
  orientations, cell tags loop, condition
  isnumeric/valtype/len/not-and/helper/bool-var/bool-param,
  owned concat/paren, index expr/helper, multi-item,
  QQ/QOut/OutStd, if/while, lazy unchosen OOB cell, two view
  params, empty/long/NIL/logical cells, lowercase, show-twice,
  plain/typed/ntos controls; 12 rejects exact in both modes -
  non-logical condition int/str/NIL/Dyn/cell, literal/Var
  owned, both cells, arity two, store/return/local-Dyn
  positions; 4 winplain windows compile in both modes) with
  .Lprdraw, .Lprdone, .Lprs, .Lprf, .Lpre, hbc_print_dyncell
  and .Lppev markers, PASS before/after in both modes, logs
  15,941 lines each, identical except the known
  p323-memvarnum-dbf flake stdout line (N before, A after;
  not exact-checked since round 324).
- Assembler-identity gate: 5,736 programs (round-360 list
  5,688 + 48 p361 probes, all by absolute path, none missing,
  no duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 3,878 (3,842 + 36) with .s
  instrument and 3,967 (3,931 + 36) normal - the 32 run and
  4 winplain probes emit .s in both modes on Linux, the 12
  rejects emit none.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin main).

Accumulated patch on 5b6e6748, batch 357-366 round 5 of 10:
11 git status entries (M src/hbc.rs +10/-73, 9,654 lines; new
modules max_line_dispatch, macro_helpers_dispatch,
cg_div_operand_dispatch, cg_dyn_string_slice_dispatch and
check_iif_out_rawdyn_dispatch; the round-357, round-358,
round-359, round-360 and round-361 notes). No commit, no
push.

Next re-measured (census361-after.log): compute_int_only
alone at 27, then data_store_check and alias_prepare at 25,
then finalize_threads and finalize_threads_windows at 24,
then receiver_pin_class alone at 23, then method_lookup,
main, cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg at 19, then aview_candidates alone at 18;
giants emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
