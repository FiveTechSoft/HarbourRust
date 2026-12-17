# HBC split round 347: arg_consumes_var whole body (2026-12-16)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac). No commit, no push, no rebase/merge.
This is the FIRST round of the 347-356 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification), per Antonio's standing instruction of 2026-12-14
to push everything pending without waiting to be told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on 6ce6eb56 (hbc.rs 9,870 lines; census347.log in
~/workspace/hr-gate347/): the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 628. Below them
compute_int_only stands alone at 27, expr_mentions at 26,
data_store_check and alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, free_vars, cg_num and
cg_f64_operand tie at 21, unify_ret, expr_uses_dbf and
cg_dyn_minmax tie at 20, and main_params_as_nil_locals,
foreach_string_asc_evidence, cg_val_discard_arg,
bare_local_is_for_counter and arg_consumes_var tie at 19.
arg_consumes_var goes next as the smaller blast radius:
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
two thread-locals; foreach_string_asc_evidence is called from the
pin pass and hbc.rs and gates string-iterator pinning;
cg_val_discard_arg emits assembly; and bare_local_is_for_counter
reads the shared-local state and the mention predicates. This
predicate has one external call site (the hb_ATokens
borrowed-string gate in type_expr_call_sqrtatokens) and only ever
reads the name and expression it is handed: no thread-locals, no
statics, no assembly, no mutation.

What it does: answer whether evaluating a later hb_ATokens
argument would move, free or rebind a borrowed string variable.
True when the name is assigned (Set), incremented (Inc), borrowed
by reference (ByRef), passed as a direct Var argument to a Call or
Send (a pure observer such as Len(s) trips it too), or nested
inside Seq/ArrLit/HashLit/Bin/Cmp/LAnd/LOr/LNot, or is the root of
an Index/Index2/Index3/Index4/IdxCompound or consumed in their
index/value parts. False otherwise: a bare Var read, a Bin read
such as s+"!", and BlockLit bodies are not scanned (a block is
created, not run, at argument evaluation time). The checker then
rejects a consuming later argument with "may consume or rebind the
borrowed string" (conservative aliasing limit). Some arms are
preempted by earlier checker errors through this sole caller
(ByRef form, Inc on a string, Send of an object argument, Index
root on a string, Index2-Index4 dynamic result); the probes pin
those exact stderrs too. Extras beyond the fourth hb_ATokens
argument are evaluated and ignored, which is how the probes reach
the predicate with arbitrary later-argument shapes; the separator
position (argument 2) is borrowed the same way.

## Move

Whole body (span 19, body 17) to src/arg_consumes_var_dispatch.rs
(192 lines with header), verbatim modulo a uniform four-space
dedent; inverse check in move347.py re-indents and compares 0/17
lines different, 0 exempt, before writing hbc.rs. hbc.rs keeps a
3-line wrapper with the signature intact plus one `mod` line: 9,870
-> 9,855 lines. Call site untouched (the hb_ATokens gate already
calls the hbc.rs wrapper by name).

Audit: the return type is bool and there is no return, break or
continue in the body (one match expression); the wrapper tail call
is exact on every path. Closures only as iterator predicates (any)
with no captured mutation. Recursion is direct self-recursion,
kept verbatim through the hbc.rs wrapper imported as
super::arg_consumes_var, same order and number of calls. No
thread-local or static is read or written and no declaration
moves. Free names via super::: the type Expr and the wrapper
itself.

## Verification (~/workspace/hr-gate347/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs). - cargo test
  --release 142/142. - Fixtures hello 50 B, t1711 41 B, t1523 73 B,
  t1534 26 B byte-exact in both modes (before vs after binary). -
  Labels: audit 553 templates, 1,645 occurrences, 0 brute-force and
  0 syntactic collisions before/after; template multiset identical
  (554 distinct, 1,592 occurrences by the labels347.py count). -
  Coverage: 4,195 probes (48 new p347: 18 run ok - hb_ATokens
  borrowed string with a later argument not consuming it: plain,
  bare Var read, Bin/Cmp/LAnd/LOr/LNot reads, BlockLit shadowing,
  consume/len/set of another var, ArrLit/HashLit reads, index of
  other, separator plain, literal extra, second call; 26 reject
  exact in both modes - Call consume/len/nested, Set plain/nested,
  Bin/Cmp/LAnd/LOr/LNot with call, ArrLit/HashLit key+value call,
  Index/IdxCompound index-expr call, Seq call, separator and
  both-borrowed consume, fourth argument, all "may consume or
  rebind the borrowed string", plus ByRef/Inc/Send/Index-root/
  Index2-Index4 shapes preempted by earlier checker errors with
  exact stderr; 4 winplain windows compiles) PASS before/after in
  both modes, logs 13,925 lines each, byte-identical (no
  p323-memvarnum-dbf flake this round; its stdout remains not
  exact-checked since round 324). - Assembler-identity gate: 5,137
  programs (round-346 list 5,089 + 48 p347 probes, all by absolute
  path, none missing, no duplicates; remote unmoved, no new
  upstream .prg), 0 differences in both modes; 3,422 (3,400 + 22)
  with .s instrument and 3,485 (3,463 + 22) normal - the 26 rejects
  emit no .s in either mode, the 18 run and 4 winplain probes do.
  - Manifest instrument 2010/2010, row-counted (results.tsv 2,015
  lines, header instrument true, 2,010 data rows); normal
  2009/2010 (header false, 2,015 lines, only t230_registry_guard
  FAIL, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 1 of 10: 3 git
status entries (M src/hbc.rs +2/-17, 9,855 lines; new module
arg_consumes_var_dispatch; this round note). No commit, no push.

Next re-measured (census347-after.log): compute_int_only alone at
27, then expr_mentions at 26, then data_store_check and
alias_prepare at 25, then finalize_threads and
finalize_threads_windows at 24, then receiver_pin_class alone at
23, then method_lookup, main, free_vars, cg_num and cg_f64_operand
at 21, then unify_ret, expr_uses_dbf and cg_dyn_minmax at 20, then
main_params_as_nil_locals, foreach_string_asc_evidence,
cg_val_discard_arg and bare_local_is_for_counter at 19; giants
emit_asm_inner 3,379, check_stmts 970 (enum-observe), real_main
628.
