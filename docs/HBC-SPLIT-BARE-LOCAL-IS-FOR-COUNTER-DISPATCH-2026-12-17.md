# HBC split round 349: bare_local_is_for_counter whole body (2026-12-17)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac) plus rounds 347-348 accumulated
uncommitted. No commit, no push, no rebase/merge. This is the
THIRD round of the 347-356 batch: rounds accumulate uncommitted
in local; push preparation comes at batch close (transplant onto
the then-current remote HEAD plus full re-verification), per
Antonio's standing instruction of 2026-12-14 to push everything
pending without waiting to be told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-348 tree (hbc.rs 9,840 lines;
census349.log in ~/workspace/hr-gate349/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, expr_mentions at 26,
data_store_check and alias_prepare tie at 25, finalize_threads
and finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, free_vars, cg_num and
cg_f64_operand tie at 21, unify_ret, expr_uses_dbf and
cg_dyn_minmax tie at 20, and main_params_as_nil_locals,
cg_val_discard_arg and bare_local_is_for_counter tie at 19.
bare_local_is_for_counter goes next as the smaller blast radius:
compute_int_only writes four thread-locals the checker reads
program-wide and dereferences raw pointers under unsafe;
expr_mentions is called from all over the checker and codegen;
data_store_check writes the DATA_OBJ thread-local and alias_prepare
writes ALIAS_INFO; the finalize_threads pair rewrites the whole
emitted assembly for threaded programs, and its Windows leg is only
reached on the Windows target; receiver_pin_class reads the CLASSES
table and is called from the checker, the pin pass and
method-results; method_lookup also reads CLASSES and is called from
checker, codegen and method-results; main is the process entry
point with the borrow-retry child-process dance; free_vars is
called from the checker and block-body analysis; cg_num,
cg_f64_operand and cg_dyn_minmax emit assembly (fresh labels,
numeric-local lowering) from codegen call sites; unify_ret reads
three thread-locals and the method-results state from four checker
return sites; expr_uses_dbf is the DBF-detection predicate behind
stmts_use_dbf, whose answer gates the DBF runtime for the whole
program; main_params_as_nil_locals rewrites the main AST and writes
two thread-locals; and cg_val_discard_arg emits assembly from three
codegen modules. This predicate only ever reads the statements, the
declaration index and the name it is handed: no thread-locals or
statics of its own, no assembly, no mutation. Its five call sites
(the checker in hbc.rs, layout_locals_dispatch, cg_stmt_send_local,
prescan_numeric_dispatch and llvm_scalar) all ask the same question
about a bare Nil local.

What it does: answer whether a bare LOCAL is really a FOR counter,
so the call sites type its slot I64 from declaration instead of
Dyn. It scans the statements after the declaration: true when the
first statement mentioning the name is a FOR with the name as loop
variable whose start and end do not mention the name (the step is
not checked), or, under shared_local::active(), an outer
literal-bounds FOR with a nonempty literal range whose body
mentions the name and first_nested_counter accepts the nested
counter. Any other mentioning statement first, or no mention at
all, is false and the slot stays Dyn/NIL, which the probes pin
through NIL printing and the exact bounds/slot-reuse rejects.

## Move

Whole body (span 19, body 17) to
src/bare_local_is_for_counter_dispatch.rs (182 lines with header),
verbatim modulo a uniform four-space dedent; inverse check in
move349.py re-indents and compares 0/17 lines different, 0 exempt,
before writing hbc.rs. hbc.rs keeps a 3-line wrapper with the
signature intact plus one `mod` line: 9,840 -> 9,825 lines. Call
sites untouched (all five already call the hbc.rs wrapper by name).

Audit: three returns, each answering the predicate, plus the tail
false; no break or continue. Closures only as iterator predicates
(zip/map_or and the step parse) with no captured mutation. No
recursion. No thread-local or static is read or written by the body
itself and no declaration moves; shared_local::active() is the one
shared-state read, kept verbatim through super::shared_local, same
order and number of calls. Free names via super::: Expr, Stmt,
expr_mentions, stmt_mentions, stmts_mention, first_nested_counter
and the shared_local module.

## Verification (~/workspace/hr-gate349/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0 brute-force and
  0 syntactic collisions before/after; template multiset identical
  (554 distinct, 1,592 occurrences by the labels349.py count).
- Coverage: 4,266 probes (33 new p349: 25 run ok - direct counter
  basic/step/down/var-bounds/call-bound/other-stmts-first/
  two-counters/reuse/in-function/empty-range/step-mentions/
  end-mentions-empty, false arms mention-before/assign-before/
  no-loop/outer-mentions-first/if-mention-first, shared_local
  nested/prefix-local/prefix-assign/down/prefix-print/empty-outer/
  var-outer and no-shared nested; 4 reject exact in both modes -
  start/both bounds mentioning the counter, shared nested start
  mentioning, string start; 4 winplain windows compiles) PASS
  before/after in both modes, logs 14,155 lines each,
  byte-identical (no p323-memvarnum-dbf flake this round; its
  stdout remains not exact-checked since round 324).
- Assembler-identity gate: 5,208 programs (round-348 list 5,175 +
  33 p349 probes, all by absolute path, none missing, no
  duplicates; remote unmoved, no new upstream .prg), 0 differences
  in both modes; 3,474 (3,445 + 29) with .s instrument and 3,537
  (3,508 + 29) normal - the 4 rejects emit no .s in either mode,
  the 25 run and 4 winplain probes do.
- Manifest instrument 2010/2010, row-counted (results.tsv 2,015
  lines, header instrument true, 2,010 data rows); normal
  2009/2010 (header false, 2,015 lines, only t230_registry_guard
  FAIL, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 3 of 10: 7 git
status entries (M src/hbc.rs +6/-51, 9,825 lines; new modules
arg_consumes_var_dispatch, foreach_string_asc_evidence_dispatch
and bare_local_is_for_counter_dispatch; round notes 347, 348 and
this one). No commit, no push.

Next re-measured (census349-after.log): compute_int_only alone at
27, then expr_mentions at 26, then data_store_check and
alias_prepare at 25, then finalize_threads and
finalize_threads_windows at 24, then receiver_pin_class alone at
23, then method_lookup, main, free_vars, cg_num and cg_f64_operand
at 21, then unify_ret, expr_uses_dbf and cg_dyn_minmax at 20, then
main_params_as_nil_locals and cg_val_discard_arg at 19; giants
emit_asm_inner 3,379, check_stmts 970 (enum-observe), real_main 628.
