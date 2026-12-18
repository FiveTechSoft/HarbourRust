# HBC split round 357: max_line whole body (2026-12-17)

Local only, on 5b6e6748 (batch 347-356; push confirmed in remote
main as 09467ea over ed1a43c). No commit, no push, no
rebase/merge. This is the FIRST round of the 357-366 batch:
rounds accumulate uncommitted in local; push preparation comes
at batch close (transplant onto the then-current remote HEAD
plus full re-verification), per Antonio's standing instruction
of 2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 09467ea by ls-remote at the start and 09467ea by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 tree (hbc.rs 9,717 lines;
census357.log in ~/workspace/hr-gate357/): the pending giants
are emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands alone at 27,
data_store_check and alias_prepare tie at 25, finalize_threads
and finalize_threads_windows tie at 24, receiver_pin_class
stands alone at 23, method_lookup, main, cg_num and
cg_f64_operand tie at 21, unify_ret and cg_dyn_minmax tie at
20, main_params_as_nil_locals and cg_val_discard_arg tie at
19, macro_helpers and aview_candidates tie at 18,
check_iif_out_rawdyn stands alone at 17, and max_line,
cg_dyn_string_slice and cg_div_operand tie at 16. max_line
goes next as the smaller blast radius: compute_int_only writes
four thread-locals the checker reads program-wide and
dereferences raw pointers under unsafe; data_store_check
writes the DATA_OBJ thread-local and alias_prepare writes
ALIAS_INFO; the finalize_threads pair rewrites the whole
emitted assembly for threaded programs, and its Windows leg
is only reached on the Windows target; receiver_pin_class and
method_lookup read the CLASSES table (the former also builds
the ambiguity error); main is the process entry point with
the borrow-retry child-process dance; cg_num and
cg_f64_operand emit assembly from codegen call sites;
unify_ret reads three thread-locals and the method-results
state; cg_dyn_minmax and cg_val_discard_arg emit assembly
from codegen modules; main_params_as_nil_locals rewrites the
main AST and writes two thread-locals; macro_helpers
assembles the macro shim text (target and DBF variants) for
every program that reaches finalize_trace; aview_candidates
runs the greatest-fixed-point iteration over every signature,
mutating its table; check_iif_out_rawdyn calls type_expr
three times over mutable checker state (env and sigs) and
builds its own rejection; and of the same-span three,
cg_dyn_string_slice and cg_div_operand emit assembly with
label allocation. This walk is pure: it reads only the
statement slice, writes no shared state, emits nothing and
calls only stmt_line and itself. Its four call sites
(EligW::walk, one per loop kind) keep calling the hbc.rs
wrapper with name and signature exact, so no caller changes.

What it does: answer the greatest statement line in a
statement list, recursing into If then/else,
While/For/ForEach/ForEachMulti bodies and Switch arms and
otherwise, so the caller can record a loop frame's end line
for arena eligibility (a loop-local used past that line is
not loop-routed). An empty list answers 0. Measured quirks,
kept as they are: every other statement, Try included, counts
only its own line, so a use inside a Try at a loop tail sits
past the computed end line and the loop-local there gets no
arena mark/rewind; and blank or comment lines shift physical
lines without adding a statement, so they never raise the
answer by themselves.

## Move

Whole body (span 16, body 14) to src/max_line_dispatch.rs
(165 lines with header), verbatim modulo a uniform four-space
dedent; inverse check in move357.py re-indents and compares
0/14 lines different, 0 exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the signature intact plus one
`mod` line: 9,717 -> 9,705 lines. The four call sites
untouched (they already call the hbc.rs wrapper by name).

Audit: no early return, break or continue; the tail
expression moves whole. The for loop over the statements and
the inner for over Switch arms move whole. No closure. Direct
recursion keeps the name max_line, imported from super, so
recursive calls go through the hbc.rs wrapper exactly as the
four call sites do, in the same order and number. No
thread-local or static is read or written and no declaration
moves. Free names via super:: max_line (recursion), stmt_line
and the Stmt type only.

## Verification (~/workspace/hr-gate357/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels357.py count).
- Coverage: 4,611 probes (42 new p357: 37 run loop-end-line
  shapes in both modes - for/while/foreach/multi plain, if
  then/else, switch otherwise/no-otherwise, nested
  while/for/foreach/multi, while if-switch, foreach
  nested-for, multi nested-while, deep if-switch-while,
  try/try-local/try-finally in for, assign-outer,
  decl-before-assign-in-while, two sequential loops, nested
  loops both locals, helper, blank/comment lines,
  counter-only, step, exit/loop, switch-in-while,
  if-in-foreach else, local after/used-in nested, foreach
  strings, return-in-loop, reassigned, concat-accum; 1
  reject exact in both modes - use-after-foreach undefined
  variable; 4 winplain windows normal and instrument
  compiles) with hbc_fn_main and hbc_arena_mark/rewind
  markers, PASS before/after in both modes, logs
  15,297 lines each, byte-identical (diff empty; the known
  p323-memvarnum-dbf flake did not differ this round).
- Assembler-identity gate: 5,553 programs (round-356 list
  5,511 + 42 p357 probes, all by absolute path, none missing,
  no duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 3,717 (3,676 + 41) with .s
  instrument and 3,806 (3,765 + 41) normal - the 37 run and
  4 winplain probes emit .s in both modes, the 1 reject
  emits none.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data
  rows, 0 false); normal 2009/2010 (header false,
  2,015 lines, only t230_registry_guard false,
  known instrument-only guard).

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin HEAD).

Accumulated patch on 5b6e6748, batch 357-366 round 1 of 10:
3 git status entries (M src/hbc.rs +2/-14, 9,705 lines; new
module max_line_dispatch; this note). No commit, no push.

Next re-measured (census357-after.log): compute_int_only
alone at 27, then data_store_check and alias_prepare at 25,
then finalize_threads and finalize_threads_windows at 24,
then receiver_pin_class alone at 23, then method_lookup,
main, cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg at 19, then macro_helpers and
aview_candidates at 18, then check_iif_out_rawdyn alone at
17, then cg_dyn_string_slice and cg_div_operand at 16;
giants emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
