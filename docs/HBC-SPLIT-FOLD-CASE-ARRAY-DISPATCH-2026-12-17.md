# HBC split round 356: fold_case_array whole body (2026-12-17)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac) plus rounds 347-355 accumulated
uncommitted. No commit, no push, no rebase/merge. This is the
TENTH and LAST round of the 347-356 batch: rounds accumulate
uncommitted in local; push preparation comes now at batch close
(transplant onto the then-current remote HEAD plus full
re-verification), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-355 tree (hbc.rs 9,729 lines;
census356.log in ~/workspace/hr-gate356/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, data_store_check and
alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, cg_num and cg_f64_operand tie
at 21, unify_ret and cg_dyn_minmax tie at 20,
main_params_as_nil_locals and cg_val_discard_arg tie at 19,
macro_helpers and aview_candidates tie at 18,
check_iif_out_rawdyn stands alone at 17, and max_line,
fold_case_array, cg_dyn_string_slice and cg_div_operand tie at
16. fold_case_array goes next as the smaller blast radius:
compute_int_only writes four thread-locals the checker reads
program-wide and dereferences raw pointers under unsafe;
data_store_check writes the DATA_OBJ thread-local and
alias_prepare writes ALIAS_INFO; the finalize_threads pair
rewrites the whole emitted assembly for threaded programs, and
its Windows leg is only reached on the Windows target;
receiver_pin_class and method_lookup read the CLASSES table (the
former also builds the ambiguity error); main is the process
entry point with the borrow-retry child-process dance; cg_num
and cg_f64_operand emit assembly from codegen call sites;
unify_ret reads three thread-locals and the method-results
state; cg_dyn_minmax and cg_val_discard_arg emit assembly from
codegen modules; main_params_as_nil_locals rewrites the main AST
and writes two thread-locals; macro_helpers assembles the macro
shim text (target and DBF variants) for every program that
reaches finalize_trace; aview_candidates runs the
greatest-fixed-point iteration over every signature, mutating
its table; check_iif_out_rawdyn calls type_expr three times
over mutable checker state (env and sigs) and builds its own
rejection; and of the same-span four, cg_dyn_string_slice and
cg_div_operand emit assembly with label allocation, while
max_line recurses over the whole statement tree for the
try/finally line accounting. This fold is pure: it reads only
the case-label token slice and the line number, writes no
shared state, emits nothing and calls nothing. Its one call
site (the SWITCH case parser, after fold_case_integer declines)
keeps calling the hbc.rs wrapper with name and signature exact,
so no caller changes.

What it does: recognize exactly {int, int, ...}[int] as a case
label and answer the selected cell as a decimal string, so the
caller can register it as an integer case literal. Any other
token shape, any cell that is not a single integer token, and
any i64 parse failure in a cell or in the subscript answers
Ok(None) and the caller rejects the label as not one literal
constant (E0055). A subscript that parses but is zero or past
the last cell is this function's own error: literal `case`
array index out of bounds (E0041), with the label's line.
Measured quirks, kept as they are: every cell is parsed,
selected or not, so an overflowing, string, expression or call
cell poisons the whole fold; a negative cell or subscript is
Minus plus Int tokens and never matches the pattern, so it
falls to E0055 and never reaches E0041; an overflowing
subscript likewise answers None, not E0041; and leading zeros
in a cell or the subscript normalize through the i64 round
trip, so a folded 007 duplicates a plain CASE 7 in the caller's
check.

## Move

Whole body (span 16, body 14) to src/fold_case_array_dispatch.rs
(192 lines with header), verbatim modulo a uniform four-space
dedent; inverse check in move356.py re-indents and compares
0/14 lines different, 0 exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the signature intact plus one `mod`
line: 9,729 -> 9,717 lines. The one call site untouched (it
already calls the hbc.rs wrapper by name).

Audit: early returns move whole with the body, error string
included; no break or continue; the one for loop over the
comma-split cells moves whole. The split closure is a plain
matches! test capturing nothing. No recursion and no other
call: pattern matching, i64 parsing and string formatting
only. No thread-local or static is read or written and no
declaration moves; the explanatory comment above the wrapper
stays in hbc.rs. Free names via super:: the Tok type only.

## Verification (~/workspace/hr-gate356/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0 brute-force
  and 0 syntactic collisions before/after; template multiset
  identical (554 distinct, 1,592 occurrences by the
  labels356.py count).
- Coverage: 4,569 probes (48 new p356: 18 run folded case
  labels in both modes - mid/first/last/single/miss/
  leading-zero cell and subscript/zero/i64-max/many-cells/
  nospace/spaces/duplicate-cells/two-arms/mixed-plain/helper/
  nested-switch/in-loop; 26 reject exact in both modes - E0041
  out-of-bounds high/zero/huge-subscript, E0055 subscript
  overflow, cell overflow selected and unselected, string/
  ident/negative/expression/float/nested/call cells, empty,
  trailing and double comma, no subscript, ident/expression/
  negative/float subscript, double subscript, extra tokens
  after, E0070 duplicate plain/folded/leading-zero; 4 winplain
  windows normal and instrument compiles) PASS before/after in
  both modes, logs 15,139 lines each, identical except the
  known p323-memvarnum-dbf flake (stdout N before, A after, the
  one stdout not exact-checked since round 324; markers and
  assembler gate still exact). Old rounds' gate output dirs, before-trees and
  manifest outputs were cleaned to avoid the disk-quota stop
  seen in round 352 (probes and logs kept).
- Assembler-identity gate: 5,511 programs (round-355 list 5,463
  + 48 p356 probes, all by absolute path, none missing, no
  duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 3,676 (3,654 + 22) with .s
  instrument and 3,765 (3,743 + 22) normal - the 18 run and 4
  winplain probes emit .s in both modes, the 26 rejects emit
  none.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 10 of 10,
BATCH COMPLETE: 21 git status entries (M src/hbc.rs +20/-173,
9,717 lines; new modules arg_consumes_var_dispatch,
foreach_string_asc_evidence_dispatch,
bare_local_is_for_counter_dispatch, expr_uses_dbf_dispatch,
aview_array_evidence_dispatch, expr_mentions_dispatch,
free_vars_dispatch, expr_has_call_dispatch,
expr_names_dispatch and fold_case_array_dispatch; round notes
347, 348, 349, 350, 351, 352, 353, 354, 355 and this one). No
commit, no push. Ready for push preparation: transplant onto
the then-current remote HEAD plus full re-verification.

Next re-measured (census356-after.log): compute_int_only alone
at 27, then data_store_check and alias_prepare at 25, then
finalize_threads and finalize_threads_windows at 24, then
receiver_pin_class alone at 23, then method_lookup, main,
cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg at 19, then macro_helpers and
aview_candidates at 18, then check_iif_out_rawdyn alone at 17,
then max_line, cg_dyn_string_slice and cg_div_operand at 16;
giants emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
