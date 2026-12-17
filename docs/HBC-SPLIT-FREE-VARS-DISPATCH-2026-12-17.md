# HBC split round 353: free_vars whole body (2026-12-17)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac) plus rounds 347-352 accumulated
uncommitted. No commit, no push, no rebase/merge. This is the
SEVENTH round of the 347-356 batch: rounds accumulate uncommitted
in local; push preparation comes at batch close (transplant onto
the then-current remote HEAD plus full re-verification), per
Antonio's standing instruction of 2026-12-14 to push everything
pending without waiting to be told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-352 tree (hbc.rs 9,773 lines;
census353.log in ~/workspace/hr-gate353/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, data_store_check and
alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, free_vars, cg_num and
cg_f64_operand tie at 21, unify_ret and cg_dyn_minmax tie at 20,
main_params_as_nil_locals and cg_val_discard_arg tie at 19, and
macro_helpers, expr_has_call and aview_candidates tie at 18.
free_vars goes next as the smaller blast radius:
compute_int_only writes four thread-locals the checker reads
program-wide and dereferences raw pointers under unsafe;
data_store_check writes the DATA_OBJ thread-local and
alias_prepare writes ALIAS_INFO; the finalize_threads pair
rewrites the whole emitted assembly for threaded programs, and
its Windows leg is only reached on the Windows target;
receiver_pin_class and method_lookup read the CLASSES table (the
former also builds the ambiguity error); main is the process
entry point with the borrow-retry child-process dance; cg_num
and cg_f64_operand emit assembly from codegen call sites. This
collector is pure apart from its out vector -- it reads only the
expression tree, writes no shared state, emits nothing and calls
nothing but itself; its call sites (concat_operand_vars
fallback, meta_walk block-capture marking, note_expr mentions,
and the closed-block test in check_stmt_ret_for) keep calling
the hbc.rs wrapper with name and signature exact, so no caller
changes. unify_ret reads three thread-locals and the
method-results state; main_params_as_nil_locals rewrites the
main AST and writes two thread-locals; cg_val_discard_arg emits
assembly from three codegen modules; macro_helpers assembles
the macro shim text (target and DBF variants) for every program
that reaches finalize_trace; expr_has_call is called from six
codegen modules plus module_static; and aview_candidates runs
the greatest-fixed-point iteration over every signature,
mutating its table.

What it does: collect the deduplicated variable names an
expression touches, in first-seen order -- Seq elements; Var and
Inc name; Set target then RHS; SelfObj and SelfGet collect
nothing; Send receiver then arguments (the message name is
ignored); Bin, Cmp, LAnd and LOr sides; the LNot operand; Call
arguments (the callee name is ignored); ArrLit elements; Index,
Index2, Index3 and Index4 subscripts only; IdxCompound
subscript then RHS; HashLit keys and values; BlockLit collects
nothing; and leaf forms collect nothing. Measured quirks, kept
as they are: the array base name is not collected by the Index
family or IdxCompound (only subscripts and RHS), and a nested
BlockLit contributes no names at all -- nested blocks are
rejected by the integer-body rule, as the moved comment says.

## Move

Whole body (span 21, body 19) to src/free_vars_dispatch.rs
(182 lines with header), verbatim modulo a uniform four-space
dedent; inverse check in move353.py re-indents and compares 0/19
lines different, 0 exempt, before writing hbc.rs. hbc.rs keeps a
3-line wrapper with the signature intact plus one `mod` line:
9,773 -> 9,756 lines. All call sites untouched (they already call
the hbc.rs wrapper by name).

Audit: no return, break or continue; the single tail match and
its for loops move whole. Closures capture nothing beyond their
parameters and the compared name. Direct recursion keeps the name
free_vars and resolves via super:: to the hbc.rs wrapper, same
order and number of calls. No thread-local or static is read or
written and no declaration moves. Free names via super:: the
free_vars wrapper and the Expr type.

## Verification (~/workspace/hr-gate353/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0 brute-force and
  0 syntactic collisions before/after; template multiset identical
  (554 distinct, 1,592 occurrences by the labels353.py count).
- Coverage: 4,429 probes (42 new p353: 32 run ok - var-dedup/
  bin-nested/cmp/land-lor/lnot/seq, inc/set, call-arg/arrlit/
  hashlit/hash-key, index/index2/index3/idxcompound,
  block-param/block-arg/block-closed, send/selfget,
  leaves/float-var, strcat self/mention/other/hash/arr,
  helper/while/if/for; 6 reject exact in both modes -
  block-capture, index4, unknown-var, call-arity, index-literal,
  assign-literal; 4 winplain windows compiles) PASS before/after
  in both modes, logs 14,725 lines each, byte-identical (no
  p323-memvarnum-dbf flake this round; that stdout is not
  exact-checked since round 324, markers and assembler gate
  still exact). A runtime restart truncated the first
  probe-before run; the truncated log is preserved
  (probe353-before-truncated.log) and the run was re-executed
  exact after verifying the tree was still pre-move. Old rounds'
  gate output dirs were cleaned to avoid the disk-quota stop
  seen in round 352 (probes and logs kept).
- Assembler-identity gate: 5,371 programs (round-352 list 5,329 +
  42 p353 probes, all by absolute path, none missing, no
  duplicates; remote unmoved, no new upstream .prg), 0 differences
  in both modes; 3,612 (3,576 + 36) with .s instrument and 3,675
  (3,639 + 36) normal - the 6 rejects emit no .s in either mode,
  the 32 run and 4 winplain probes do.
- Manifest instrument 2010/2010, row-counted (results.tsv 2,015
  lines, header instrument true, 2,010 data rows); normal
  2009/2010 (header false, 2,015 lines, only t230_registry_guard
  FAIL, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 7 of 10: 15 git
status entries (M src/hbc.rs +14/-128, 9,756 lines; new modules
arg_consumes_var_dispatch, foreach_string_asc_evidence_dispatch,
bare_local_is_for_counter_dispatch, expr_uses_dbf_dispatch,
aview_array_evidence_dispatch, expr_mentions_dispatch and
free_vars_dispatch; round notes 347, 348, 349, 350, 351, 352 and
this one). No commit, no push.

Next re-measured (census353-after.log): compute_int_only alone at
27, then data_store_check and alias_prepare at 25, then
finalize_threads and finalize_threads_windows at 24, then
receiver_pin_class alone at 23, then method_lookup, main, cg_num
and cg_f64_operand at 21, then unify_ret and cg_dyn_minmax at 20,
then main_params_as_nil_locals and cg_val_discard_arg at 19, then
macro_helpers, expr_has_call and aview_candidates at 18, then
expr_names and check_iif_out_rawdyn at 17; giants emit_asm_inner
3,379, check_stmts 970 (enum-observe), real_main 628.
