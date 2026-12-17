# HBC split round 352: expr_mentions whole body (2026-12-17)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac) plus rounds 347-351 accumulated
uncommitted. No commit, no push, no rebase/merge. This is the
SIXTH round of the 347-356 batch: rounds accumulate uncommitted
in local; push preparation comes at batch close (transplant onto
the then-current remote HEAD plus full re-verification), per
Antonio's standing instruction of 2026-12-14 to push everything
pending without waiting to be told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-351 tree (hbc.rs 9,795 lines;
census352.log in ~/workspace/hr-gate352/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, expr_mentions at 26,
data_store_check and alias_prepare tie at 25, finalize_threads
and finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, free_vars, cg_num and
cg_f64_operand tie at 21, unify_ret and cg_dyn_minmax tie at 20,
main_params_as_nil_locals and cg_val_discard_arg tie at 19, and
macro_helpers, expr_has_call and aview_candidates tie at 18.
expr_mentions goes next as the smaller blast radius:
compute_int_only writes four thread-locals the checker reads
program-wide and dereferences raw pointers under unsafe, while
this predicate is pure -- it reads only the expression tree and
the name, writes no shared state, emits nothing and calls nothing
but itself; its many call sites across checker and codegen keep
calling the hbc.rs wrapper with name and signature exact, so no
caller changes. data_store_check writes the DATA_OBJ thread-local
and alias_prepare writes ALIAS_INFO; the finalize_threads pair
rewrites the whole emitted assembly for threaded programs, and
its Windows leg is only reached on the Windows target;
receiver_pin_class reads the CLASSES table and is called from the
checker, the pin pass and method-results; method_lookup also
reads CLASSES; main is the process entry point with the
borrow-retry child-process dance; free_vars is called from the
checker and block-body analysis; cg_num, cg_f64_operand and
cg_dyn_minmax emit assembly from codegen call sites; unify_ret
reads three thread-locals and the method-results state;
main_params_as_nil_locals rewrites the main AST and writes two
thread-locals; cg_val_discard_arg emits assembly from three
codegen modules; macro_helpers assembles the macro shim text
(target and DBF variants) for every program that reaches
finalize_trace; expr_has_call is called from six codegen modules
plus module_static; and aview_candidates runs the
greatest-fixed-point iteration over every signature, mutating its
table.

What it does: answer whether an expression mentions a variable
name anywhere -- Seq elements; Var, Inc, ByRef and RefEval name
equality; Bin, Cmp, LAnd and LOr sides; the LNot operand; Call
arguments (the callee name is ignored); Index, Index2, Index3 and
Index4 base-name equality or subscript recursion; IdxCompound
base, subscript or RHS; Set target equality or RHS; ArrLit
elements; HashLit keys and values; BlockLit body expressions;
Send receiver or arguments (the message name is ignored); and the
leaf forms FloatV, Float, Int, Str, DArrNew, SelfObj, SelfGet,
Nil, Log and FuncRef answer false. Measured quirk, kept as it is:
block parameter shadowing is deliberately ignored, so a block
parameter with the same name still counts as a mention -- a
spurious mention is conservative, a missed one is unsound, as the
moved comment says.

## Move

Whole body (span 26, body 24) to src/expr_mentions_dispatch.rs
(170 lines with header), verbatim modulo a uniform four-space
dedent; inverse check in move352.py re-indents and compares 0/24
lines different, 0 exempt, before writing hbc.rs. hbc.rs keeps a
3-line wrapper with the signature intact plus one `mod` line:
9,795 -> 9,773 lines. All call sites untouched (they already call
the hbc.rs wrapper by name).

Audit: no return, break or continue; the single tail match moves
whole. Closures capture nothing beyond their parameters and the
shared name reference. Direct recursion keeps the name
expr_mentions and resolves via super:: to the hbc.rs wrapper,
same order and number of calls, short-circuiting identically
(any() and || unchanged). No thread-local or static is read or
written and no declaration moves. Free names via super:: the
expr_mentions wrapper and the Expr type.

## Verification (~/workspace/hr-gate352/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0 brute-force and
  0 syntactic collisions before/after; template multiset identical
  (554 distinct, 1,592 occurrences by the labels352.py count).
- Coverage: 4,387 probes (42 new p352: 32 run ok - var/bin-nested/
  cmp/land-lor/lnot/seq, inc/set, call-arg/arrlit/hashlit/
  hash-key, index/index2/index3/idxcompound, block-param/
  block-arg/byref, send/selfget, leaves/float-var, for plain/
  start-var/step, strcat self/mention/other, helper/while/
  if-mention; 6 reject exact in both modes - block-capture,
  index4, unknown-var, call-arity, index-literal, assign-literal;
  4 winplain windows compiles) PASS before/after in both modes,
  logs 14,577 lines each, byte-identical (no p323-memvarnum-dbf
  flake this round; that stdout is not exact-checked since round
  324, markers and assembler gate still exact). A runtime restart
  truncated the first probe-before run and a disk-quota stop
  truncated the first verify run at gate normal; both truncated
  logs are preserved (probe352-before-truncated.log,
  verify352-quota-truncated.log) and the affected pieces were
  re-run exact after cleaning old rounds' gate output dirs
  (probes and logs kept).
- Assembler-identity gate: 5,329 programs (round-351 list 5,287 +
  42 p352 probes, all by absolute path, none missing, no
  duplicates; remote unmoved, no new upstream .prg), 0 differences
  in both modes; 3,576 (3,540 + 36) with .s instrument and 3,639
  (3,603 + 36) normal - the 6 rejects emit no .s in either mode,
  the 32 run and 4 winplain probes do.
- Manifest instrument 2010/2010, row-counted (results.tsv 2,015
  lines, header instrument true, 2,010 data rows); normal
  2009/2010 (header false, 2,015 lines, only t230_registry_guard
  FAIL, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 6 of 10: 13 git
status entries (M src/hbc.rs +12/-109, 9,773 lines; new modules
arg_consumes_var_dispatch, foreach_string_asc_evidence_dispatch,
bare_local_is_for_counter_dispatch, expr_uses_dbf_dispatch,
aview_array_evidence_dispatch and expr_mentions_dispatch; round
notes 347, 348, 349, 350, 351 and this one). No commit, no push.

Next re-measured (census352-after.log): compute_int_only alone at
27, then data_store_check and alias_prepare at 25, then
finalize_threads and finalize_threads_windows at 24, then
receiver_pin_class alone at 23, then method_lookup, main,
free_vars, cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg at 19, then macro_helpers, expr_has_call and
aview_candidates at 18, then expr_names and check_iif_out_rawdyn
at 17; giants emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 628.
