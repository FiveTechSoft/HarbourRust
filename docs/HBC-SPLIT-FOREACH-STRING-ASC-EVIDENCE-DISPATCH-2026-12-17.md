# HBC split round 348: foreach_string_asc_evidence whole body (2026-12-17)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac) plus round 347 accumulated
uncommitted. No commit, no push, no rebase/merge. This is the
SECOND round of the 347-356 batch: rounds accumulate uncommitted
in local; push preparation comes at batch close (transplant onto
the then-current remote HEAD plus full re-verification), per
Antonio's standing instruction of 2026-12-14 to push everything
pending without waiting to be told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-347 tree (hbc.rs 9,855 lines;
census348.log in ~/workspace/hr-gate348/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, expr_mentions at 26,
data_store_check and alias_prepare tie at 25, finalize_threads
and finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, free_vars, cg_num and
cg_f64_operand tie at 21, unify_ret, expr_uses_dbf and
cg_dyn_minmax tie at 20, and main_params_as_nil_locals,
foreach_string_asc_evidence, cg_val_discard_arg and
bare_local_is_for_counter tie at 19.
foreach_string_asc_evidence goes next as the smaller blast
radius: compute_int_only writes four thread-locals the checker
reads program-wide and dereferences raw pointers under unsafe;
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
two thread-locals; cg_val_discard_arg emits assembly from three
codegen modules; and bare_local_is_for_counter reads the
shared-local state and the mention predicates from four call
sites. This predicate has two call sites (the pin pass in
pin_params.rs and string_iterator_observer in hbc.rs) and only
ever reads the statements and loop-variable name it is handed: no
thread-locals, no statics, no assembly, no mutation.

What it does: answer whether a FOR EACH body observes
Asc(loopvar), the evidence that the collection is a string of
one-byte characters. True only through Print items or If
condition/branches (recursing), where the inner ex() finds a Call
to the asc builtin with exactly the bare loop variable, or
recurses Call arguments and Bin/Cmp/LAnd/LOr/LNot operands. False
otherwise: Asc of another variable, Asc(loopvar + ""),
Len(loopvar), a bare loop variable, and Asc hidden in an
assignment or a While body (not Print/If). The pin pass then pins
the collection parameter to Str, or StrOwn when
string_iterator_observer also accepts the body, so an incompatible
caller rejects with "must be a string"; without evidence the
checker rejects the foreach itself. The probes pin both exact
stderrs, plus the body-safety rejects that preempt a run
(Int(Asc(x)) is not a pure observation; copying the char out).

## Move

Whole body (span 19, body 17) to
src/foreach_string_asc_evidence_dispatch.rs (185 lines with
header), verbatim modulo a uniform four-space dedent; inverse
check in move348.py re-indents and compares 0/17 lines different,
0 exempt, before writing hbc.rs. hbc.rs keeps a 3-line wrapper
with the signature intact plus one `mod` line: 9,855 -> 9,840
lines. Call sites untouched (both already call the hbc.rs wrapper
by name).

Audit: the return type is bool and there is no return, break or
continue in the body (one iterator expression over a nested fn
ex); the wrapper tail call is exact on every path. Closures only
as iterator predicates (any) with no captured mutation. Recursion
is direct self-recursion on If branches, kept verbatim through
the hbc.rs wrapper imported as
super::foreach_string_asc_evidence, same order and number of
calls. No thread-local or static is read or written and no
declaration moves. Free names via super::: Expr, Stmt, is_builtin
and the wrapper itself.

## Verification (~/workspace/hr-gate348/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs). - cargo test
  --release 142/142. - Fixtures hello 50 B, t1711 41 B, t1523 73 B,
  t1534 26 B byte-exact in both modes (before vs after binary). -
  Labels: audit 553 templates, 1,645 occurrences, 0 brute-force and
  0 syntactic collisions before/after; template multiset identical
  (554 distinct, 1,592 occurrences by the labels348.py count). -
  Coverage: 4,233 probes (38 new p348: 19 run ok - string caller,
  Asc evidence via print/Bin/Cmp/LAnd/LOr/LNot/nested pure calls/
  If cond-then-else-nested/multi-item/upper-mixed case/two loops/
  copied-observer/local-main/empty; 15 reject exact in both modes
  - integer/array caller with evidence pinning Str, integer caller
  without evidence (bare/Len/Asc-other/Asc-concat/assign/While)
  hitting the foreach checker, Int(Asc) body-safety and copy-char
  rejects; 4 winplain windows compiles) PASS before/after in both
  modes, logs 14,039 lines each, byte-identical (no
  p323-memvarnum-dbf flake this round; its stdout remains not
  exact-checked since round 324). - Assembler-identity gate: 5,175
  programs (round-347 list 5,137 + 38 p348 probes, all by absolute
  path, none missing, no duplicates; remote unmoved, no new
  upstream .prg), 0 differences in both modes; 3,445 (3,422 + 23)
  with .s instrument and 3,508 (3,485 + 23) normal - the 15 rejects
  emit no .s in either mode, the 19 run and 4 winplain probes do.
  - Manifest instrument 2010/2010, row-counted (results.tsv 2,015
  lines, header instrument true, 2,010 data rows); normal
  2009/2010 (header false, 2,015 lines, only t230_registry_guard
  FAIL, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 2 of 10: 5 git
status entries (M src/hbc.rs +4/-34, 9,840 lines; new modules
arg_consumes_var_dispatch and foreach_string_asc_evidence_dispatch;
round notes 347 and this one). No commit, no push.

Next re-measured (census348-after.log): compute_int_only alone at
27, then expr_mentions at 26, then data_store_check and
alias_prepare at 25, then finalize_threads and
finalize_threads_windows at 24, then receiver_pin_class alone at
23, then method_lookup, main, free_vars, cg_num and cg_f64_operand
at 21, then unify_ret, expr_uses_dbf and cg_dyn_minmax at 20, then
main_params_as_nil_locals, cg_val_discard_arg and
bare_local_is_for_counter at 19; giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe), real_main 628.
