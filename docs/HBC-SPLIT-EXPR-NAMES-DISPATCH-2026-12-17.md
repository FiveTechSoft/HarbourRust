# HBC split round 355: expr_names whole body (2026-12-17)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac) plus rounds 347-354 accumulated
uncommitted. No commit, no push, no rebase/merge. This is the
NINTH round of the 347-356 batch: rounds accumulate uncommitted
in local; push preparation comes at batch close (transplant onto
the then-current remote HEAD plus full re-verification), per
Antonio's standing instruction of 2026-12-14 to push everything
pending without waiting to be told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-354 tree (hbc.rs 9,742 lines;
census355.log in ~/workspace/hr-gate355/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, data_store_check and
alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, cg_num and cg_f64_operand tie
at 21, unify_ret and cg_dyn_minmax tie at 20,
main_params_as_nil_locals and cg_val_discard_arg tie at 19,
macro_helpers and aview_candidates tie at 18, and expr_names and
check_iif_out_rawdyn tie at 17. expr_names goes next as the
smaller blast radius: compute_int_only writes four thread-locals
the checker reads program-wide and dereferences raw pointers
under unsafe; data_store_check writes the DATA_OBJ thread-local
and alias_prepare writes ALIAS_INFO; the finalize_threads pair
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
its table; and check_iif_out_rawdyn, the same span, calls
type_expr three times over mutable checker state (env and sigs)
and builds its own rejection. This collector is pure apart from
its output vector -- it reads only the expression tree, writes
no shared state, emits nothing and calls nothing but itself; its
two call sites (compute_param_mut scanning codeblock bodies for
parameter names, lift_thread_blocks deciding whether an
hb_threadStart block captures only its parameters) keep calling
the hbc.rs wrapper with name and signature exact, so no caller
changes.

What it does: collect every variable name an expression touches
-- reads, writes, array roots and by-reference -- deduplicated
into the output vector in first-touch order, answering false
when the expression needs an enclosing context it cannot carry
to another function (a nested codeblock, Self or a Self data
read). Var, Inc and ByRef push their name; Set and Index push
then recurse into the value or subscript; Index2 and
IdxCompound, Index3 and Index4 push then recurse into every
subscript and the compound RHS; Seq, ArrLit and Call recurse
into every element or argument; Bin, Cmp, LAnd and LOr into
both sides; LNot into its operand; Send into receiver and
arguments; HashLit into keys and values; and every other shape
(literals and leaves) collects nothing and answers true.
Measured quirks, kept as they are: the short-circuit operators
stop collecting at the first false arm, so names after a nested
block or Self read are never pushed; the Call callee name is
not collected, only its arguments; and the push closure
deduplicates by exact string, so differently-cased spellings of
one name both land in the vector (callers compare
case-insensitively).

## Move

Whole body (span 17, body 15) to src/expr_names_dispatch.rs
(193 lines with header), verbatim modulo a uniform four-space
dedent; inverse check in move355.py re-indents and compares
0/15 lines different, 0 exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the signature intact plus one `mod`
line: 9,742 -> 9,729 lines. All call sites untouched (they
already call the hbc.rs wrapper by name).

Audit: no return, break or continue; the single tail match
moves whole. The one closure, the deduplicating push helper,
moves whole and captures nothing. Direct recursion keeps the
name expr_names and resolves via super:: to the hbc.rs wrapper,
same order and number of calls, short-circuit operators and
iterator all() included. No thread-local or static is read or
written and no declaration moves. Free names via super:: the
expr_names wrapper and the Expr type.

## Verification (~/workspace/hr-gate355/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0 brute-force
  and 0 syntactic collisions before/after; template multiset
  identical (554 distinct, 1,592 occurrences by the
  labels355.py count).
- Coverage: 4,521 probes (46 new p355: 22 threadrun lifted
  param-only arms - var/inc/set/seq/strcat/Abs/bin-cmp/
  lor-lnot/send/byref/leaves/dedup/case/two-params/unused/
  prefix-call/helper/two-sites/zero-param/neg-div/iif-call,
  instrument rejecting threads exactly; 2 run plain codeblock
  Eval; 18 reject exact in both modes - captures
  var/set/inc/index-base/subscript/call/arrlit/hash/byref/send,
  nested block, lifted-then-rejected
  index/index2/arrlit/hash/idxcompound, block-capture-helper,
  param-mut-block; 4 win windows normal compiles with windows
  instrument rejecting threads) PASS before/after in both
  modes, logs 15,007 lines each, byte-identical (no
  p323-memvarnum-dbf flake this round; that stdout is not
  exact-checked since round 324, markers and assembler gate
  still exact). Old rounds' gate output dirs and before-trees
  were cleaned to avoid the disk-quota stop seen in round 352
  (probes and logs kept).
- Assembler-identity gate: 5,463 programs (round-354 list 5,417
  + 46 p355 probes, all by absolute path, none missing, no
  duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 3,654 (3,652 + 2) with .s
  instrument and 3,743 (3,715 + 28) normal - in instrument mode
  only the 2 plain-run probes emit .s (thread probes reject
  --instrument, rejects emit none); in normal mode the 22
  threadrun, 2 run and 4 win probes emit, the 18 rejects do
  not.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 9 of 10: 19
git status entries (M src/hbc.rs +18/-159, 9,729 lines; new
modules arg_consumes_var_dispatch,
foreach_string_asc_evidence_dispatch,
bare_local_is_for_counter_dispatch, expr_uses_dbf_dispatch,
aview_array_evidence_dispatch, expr_mentions_dispatch,
free_vars_dispatch, expr_has_call_dispatch and
expr_names_dispatch; round notes 347, 348, 349, 350, 351, 352,
353, 354 and this one). No commit, no push.

Next re-measured (census355-after.log): compute_int_only alone
at 27, then data_store_check and alias_prepare at 25, then
finalize_threads and finalize_threads_windows at 24, then
receiver_pin_class alone at 23, then method_lookup, main,
cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg at 19, then macro_helpers and
aview_candidates at 18, then check_iif_out_rawdyn alone at 17,
then max_line, fold_case_array, cg_dyn_string_slice and
cg_div_operand at 16; giants emit_asm_inner 3,379, check_stmts
970 (enum-observe), real_main 628.
