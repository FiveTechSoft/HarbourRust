# HBC split round 354: expr_has_call whole body (2026-12-17)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac) plus rounds 347-353 accumulated
uncommitted. No commit, no push, no rebase/merge. This is the
EIGHTH round of the 347-356 batch: rounds accumulate uncommitted
in local; push preparation comes at batch close (transplant onto
the then-current remote HEAD plus full re-verification), per
Antonio's standing instruction of 2026-12-14 to push everything
pending without waiting to be told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-353 tree (hbc.rs 9,756 lines;
census354.log in ~/workspace/hr-gate354/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, data_store_check and
alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, cg_num and cg_f64_operand tie
at 21, unify_ret and cg_dyn_minmax tie at 20,
main_params_as_nil_locals and cg_val_discard_arg tie at 19, and
macro_helpers, expr_has_call and aview_candidates tie at 18.
expr_has_call goes next as the smaller blast radius:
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
reaches finalize_trace; and aview_candidates runs the
greatest-fixed-point iteration over every signature, mutating
its table. This predicate is pure -- it reads only the
expression tree, writes no shared state, emits nothing and calls
nothing but itself; its call sites (the in-place string-growth
guards in cg_stmt_assign and hbc.rs, the cg_padr width snapshot,
the argument snapshots in cg_str_builtin_helper,
cg_str_transform_builtins and cg_strtran_space_builtins, the
cg_substr no-snapshot scan and the module_static format-concat
guard, including two sites passing it as a function pointer)
keep calling the hbc.rs wrapper with name and signature exact,
so no caller changes.

What it does: answer whether an expression contains a call, or
an effectful or unjustified shape the move-LHS grow guard must
exclude -- Seq, Set and Call are true; Bin and Cmp recurse into
both sides; Var, Str, Int and Log are false; LNot and Index
recurse into the operand or subscript; IdxCompound recurses
into subscript and RHS; LAnd and LOr recurse into both sides;
and every other shape is true. Measured quirks, kept as they
are: the Index base name is never examined (only the
subscript), Seq and Set count as calls even with no call
inside, and shapes like ArrLit, Send, Inc and BlockLit fall
into the catch-all true arm rather than being scanned.

## Move

Whole body (span 18, body 16) to src/expr_has_call_dispatch.rs
(172 lines with header), verbatim modulo a uniform four-space
dedent; inverse check in move354.py re-indents and compares
0/16 lines different, 0 exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the signature intact plus one `mod`
line: 9,756 -> 9,742 lines. All call sites untouched (they
already call the hbc.rs wrapper by name).

Audit: no return, break or continue and no closures; the single
tail match moves whole. Direct recursion keeps the name
expr_has_call and resolves via super:: to the hbc.rs wrapper,
same order and number of calls, short-circuit operators
included. No thread-local or static is read or written and no
declaration moves. Free names via super:: the expr_has_call
wrapper and the Expr type.

## Verification (~/workspace/hr-gate354/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0 brute-force
  and 0 syntactic collisions before/after; template multiset
  identical (554 distinct, 1,592 occurrences by the
  labels354.py count).
- Coverage: 4,475 probes (46 new p354: 36 run ok - concat
  var/str/bin/self, call/call-nested/set/seq/index/index-call/
  send/iif/block-eval/inc/float/hash, PadR int/var/call/set/
  seq/index/index-call/idxcompound, SubStr var/call/set,
  StrTran call/var, Replicate call, iif land/lor-call/lnot/
  cmp-call widths, helper-cat/while-cat; 6 reject exact in both
  modes - unknown-var, cat-int, cat-arrlit, cat-hashlit,
  call-arity, assign-literal; 4 winplain windows compiles) PASS
  before/after in both modes, logs 14,889 lines each,
  byte-identical (no p323-memvarnum-dbf flake this round; that
  stdout is not exact-checked since round 324, markers and
  assembler gate still exact). A runtime restart truncated the
  first probe-before run; the truncated log is preserved
  (probe354-before-truncated.log) and the run was re-executed
  exact after verifying the tree was still pre-move. Old
  rounds' gate output dirs and before-trees were cleaned to
  avoid the disk-quota stop seen in round 352 (probes and logs
  kept).
- Assembler-identity gate: 5,417 programs (round-353 list 5,371
  + 46 p354 probes, all by absolute path, none missing, no
  duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 3,652 (3,612 + 40) with .s
  instrument and 3,715 (3,675 + 40) normal - the 6 rejects emit
  no .s in either mode, the 36 run and 4 winplain probes do.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows); normal
  2009/2010 (header false, 2,015 lines, only t230_registry_guard
  FAIL, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 8 of 10: 17
git status entries (M src/hbc.rs +16/-144, 9,742 lines; new
modules arg_consumes_var_dispatch,
foreach_string_asc_evidence_dispatch,
bare_local_is_for_counter_dispatch, expr_uses_dbf_dispatch,
aview_array_evidence_dispatch, expr_mentions_dispatch,
free_vars_dispatch and expr_has_call_dispatch; round notes 347,
348, 349, 350, 351, 352, 353 and this one). No commit, no push.

Next re-measured (census354-after.log): compute_int_only alone
at 27, then data_store_check and alias_prepare at 25, then
finalize_threads and finalize_threads_windows at 24, then
receiver_pin_class alone at 23, then method_lookup, main,
cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg at 19, then macro_helpers and
aview_candidates at 18, then expr_names and
check_iif_out_rawdyn at 17; giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe), real_main 628.
