# HBC split round 346: dyn_for_reads_only whole body (2026-12-16)

Local only, on e2cfbbc9 plus the rounds 337-345 patch (push-prep11;
rounds 327-336 confirmed pushed as remote main cb68eac, tree identical
to e2cfbbc9). No commit, no push, no rebase/merge. This is the TENTH
and LAST round of the 337-346 batch: rounds accumulate uncommitted in
local; push preparation comes at batch close (transplant onto the
then-current remote HEAD plus full re-verification), per Antonio's
standing instruction of 2026-12-14 to push everything pending without
waiting to be told. The chain stops after this round.

Remote HEAD cb68eac by ls-remote at the start and cb68eac by ls-remote
at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on e2cfbbc9 plus the rounds 337-345 patch (hbc.rs 9,886
lines; census346.log in ~/workspace/hr-gate346/): the pending giants
are emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, expr_mentions at 26,
data_store_check and alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands alone
at 23, method_lookup, main, free_vars, cg_num and cg_f64_operand tie
at 21, and unify_ret, expr_uses_dbf, dyn_for_reads_only and
cg_dyn_minmax tie at 20. dyn_for_reads_only goes next as the smaller
blast radius: compute_int_only writes four thread-locals the checker
reads program-wide and dereferences raw pointers under unsafe;
expr_mentions is called from all over the checker and codegen;
data_store_check writes the DATA_OBJ thread-local and alias_prepare
writes ALIAS_INFO; the finalize_threads pair rewrites the whole
emitted assembly for threaded programs, and its Windows leg is only
reached on the Windows target; receiver_pin_class reads the CLASSES
table and is called from the checker, the pin pass and
method-results; method_lookup also reads CLASSES and is called from
checker, codegen and method-results; main is the process entry point
with the borrow-retry child-process dance; free_vars is called from
the checker and block-body analysis; cg_num, cg_f64_operand and
cg_dyn_minmax emit assembly (fresh labels, numeric-local lowering)
from codegen call sites; unify_ret reads three thread-locals and the
method-results state from four checker return sites; expr_uses_dbf
is the DBF-detection predicate behind stmts_use_dbf, whose answer
gates the DBF runtime for the whole program. This predicate has one
external call site (check_stmt_ret_for, the Dyn FOR counter reuse
gate) plus the two dyn_for_context_tests unit asserts in hbc.rs, and
only ever reads the body and TO expression it is handed.

What it does: answer whether a Dyn local reused as a FOR counter is
only read, never written, by the loop body and the TO expression.
The expr pass clears ok on a Set, Inc or ByRef of the name, or a
block literal mentioning it; the stmt pass clears targets when an
Assign, Local, Static, For, ForEach, ForEachMulti or ArrSet targets
the name, exempts Print, Ret, If, While, Exit, Loop and CallStmt
(their nested statements and expressions are still visited), and
clears targets on any other statement kind that mentions the name at
all - so a Try, Switch, AAdd or ArrSet2 that merely reads the
counter also answers false, and the checker then rejects the reuse
with "reuses a non-integer or read-only slot". A ValType(n) print
before the FOR pins the local as a Dyn slot in the probes (the
dyn-for-counter fixtures do the same); without it prescan retypes
the local I64 and this predicate is never consulted. The Dyn counter
itself is a Linux-only increment, so the winplain probes compile
int-counter shapes on the Windows target.

## Move

Whole body (span 20, body 18) to src/dyn_for_reads_only_dispatch.rs
(174 lines with header), verbatim modulo a uniform four-space
dedent; inverse check in move346.py re-indents and compares 0/18
lines different, 0 exempt, before writing hbc.rs. hbc.rs keeps a
3-line wrapper with the signature intact plus one `mod` line: 9,886
-> 9,870 lines. Call sites untouched (check_stmt_ret_for and the
unit tests already call the hbc.rs wrapper by name).

Audit: the return type is bool and there is no return, break or
continue in the body; the final ok&&targets is the tail value, so
the wrapper tail call is exact on every path. The expr closure
captures ok mutably and name by reference and moves with the body,
as do the stmt closure (capturing targets mutably and name) and the
two empty closures handed to visit_stmts_ref. No nested fn and no
recursion into dyn_for_reads_only itself. No thread-local or static
is read or written and no declaration moves. Free names via super:::
the types Expr and Stmt and the fns expr_mentions, stmt_mentions,
visit_expr_ref and visit_stmts_ref, each called in the same order
and number of times as before.

## Verification (~/workspace/hr-gate346/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs). - cargo test --release
  142/142. - Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary). - Labels: audit
  553 templates, 1,645 occurrences, 0 brute-force and 0 syntactic
  collisions before/after; template multiset identical (554 distinct,
  1,592 occurrences by the labels346.py count). - Coverage: 4,147
  probes (47 new p346: 22 run ok - Dyn counter reads-only bodies:
  sum, print/if, while, call arg/callstmt, ArrSet index read,
  assign/local other read, nested Dyn FOR, ForEach/ForEachMulti
  other, exit/loop, negative step, zero trip, end var/call, helper,
  return read, try/switch without mention, int and plain controls;
  21 reject exact in both modes - assign/compound/nested assign,
  inline set, inc/dec, byref, blocklit capture, end set, local/static
  same (the static shape is rejected earlier, at parse: "STATIC
  declarations inside a control-flow block"), nested
  FOR/ForEach/ForEachMulti same, ArrSet same, try/switch/ArrSet2/
  AAdd mention-read quirks, helper assign, all others "reuses a
  non-integer or read-only slot"; 4 winplain windows int-for
  compiles) PASS before/after in both modes, logs 13,793 lines each,
  byte-identical (no p323-memvarnum-dbf flake this round). -
  Assembler-identity gate: 5,089 programs (round-345 list 5,042 + 47
  p346 probes, all by absolute path, none missing, no duplicates;
  remote unmoved, no new upstream .prg), 0 differences in both
  modes; 3,400 (3,374 + 26) with .s instrument and 3,463 (3,437 +
  26) normal - the 21 rejects emit no .s in either mode, the 22 run
  and 4 winplain probes do. - Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015 lines, header instrument true, 2,010
  true rows, 0 false); normal 2009/2010 (header false, 2,015 lines,
  only t230_registry_guard false, known).

Remote HEAD cb68eac at start and cb68eac at end (git ls-remote origin
HEAD).

Accumulated patch on e2cfbbc9, batch 337-346 round 10 of 10 (batch
complete, chain stopped): 21 git status entries (M src/hbc.rs
+20/-202, 9,870 lines; new modules stmts_use_dbf_dispatch,
alias_hazard_dispatch, cg_strformat_dispatch,
cg_default_setter_dispatch, retain_readonly_argv_dispatch,
collect_dyn_index_roots_dispatch, collect_blocks_expr_dispatch,
collect_declared_dispatch, str_array_locals_dispatch and
dyn_for_reads_only_dispatch; the ten round notes). Push preparation
(transplant onto the then-current remote plus full re-verification)
is the next step, coordinated outside this round.

Next re-measured (census346-after.log): compute_int_only alone at
27, then expr_mentions at 26, then data_store_check and
alias_prepare at 25, then finalize_threads and
finalize_threads_windows at 24, then receiver_pin_class alone at 23,
then method_lookup, main, free_vars, cg_num and cg_f64_operand at
21, then unify_ret, expr_uses_dbf and cg_dyn_minmax at 20, then
main_params_as_nil_locals, foreach_string_asc_evidence,
cg_val_discard_arg, bare_local_is_for_counter and arg_consumes_var
at 19; giants emit_asm_inner 3,379, check_stmts 970 (enum-observe),
real_main 628.
