# HBC split round 345: str_array_locals whole body (2026-12-16)

Local only, on e2cfbbc9 plus the rounds 337-344 patch (push-prep11;
rounds 327-336 confirmed pushed as remote main cb68eac, tree identical
to e2cfbbc9). No commit, no push, no rebase/merge. This is the NINTH
round of the 337-346 batch: rounds accumulate uncommitted in local; push
preparation comes at batch close (transplant onto the then-current
remote HEAD plus full re-verification), per Antonio's standing
instruction of 2026-12-14 to push everything pending without waiting to
be told.

Remote HEAD cb68eac by ls-remote at the start and cb68eac by ls-remote
at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on e2cfbbc9 plus the rounds 337-344 patch (hbc.rs 9,902
lines; census345.log in ~/workspace/hr-gate345/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below them
compute_int_only stands alone at 27, expr_mentions at 26,
data_store_check and alias_prepare tie at 25, finalize_threads and
finalize_threads_windows tie at 24, receiver_pin_class stands alone at
23, method_lookup, main, free_vars, cg_num and cg_f64_operand tie at
21, and unify_ret, str_array_locals, expr_uses_dbf, dyn_for_reads_only
and cg_dyn_minmax tie at 20. str_array_locals goes next as the smaller
blast radius: compute_int_only writes four thread-locals the checker
reads program-wide and dereferences raw pointers under unsafe;
expr_mentions is called from all over the checker and codegen;
data_store_check writes the DATA_OBJ thread-local and alias_prepare
writes ALIAS_INFO; the finalize_threads pair rewrites the whole emitted
assembly for threaded programs, and its Windows leg is only reached on
the Windows target; receiver_pin_class reads the CLASSES table and is
called from the checker, the pin pass and method-results; method_lookup
also reads CLASSES and is called from checker, codegen and method-
results; main is the process entry point with the borrow-retry child-
process dance; free_vars is called from the checker and block-body
analysis; cg_num, cg_f64_operand and cg_dyn_minmax emit assembly (fresh
labels, numeric-local lowering) from codegen call sites; unify_ret reads
three thread-locals and the method-results state; expr_uses_dbf is the
DBF-detection predicate behind stmts_use_dbf, whose answer gates the
DBF runtime for the whole program; dyn_for_reads_only calls
expr_mentions and stmt_mentions inside the checker's dynamic-for
lowering. This pass has one external call site (parse_units_dispatch,
once per program) and only ever rewrites the call name of a top-level
one-argument Array local decl in the funcs vector the caller hands it.

What it does: for each function, collect the names whose ArrSet value is
stringish - a string literal, a '+' with a stringish side, or a call to
one of 17 string builtins (replicate, hb_ntos, space, chr, upper, lower,
left, right, substr, padl, padr, padc, alltrim, trim, ltrim, rtrim,
str) - walking statements with visit_stmts_ref; then, for each collected
name declared at top level as LOCAL name := Array(n) with exactly one
argument and not already the internal decl-array, rewrite the call name
to the internal str-array so the local types as DArrS instead of DArr. A
function with no stringish ArrSet is left untouched.

## Move

Whole body (span 20, body 18) to src/str_array_locals_dispatch.rs (177
lines with header), verbatim modulo a uniform four-space dedent; inverse
check in move345.py re-indents and compares 0/18 lines different, 0
exempt, before writing hbc.rs. hbc.rs keeps a 3-line wrapper with the
signature intact plus one `mod` line: 9,902 -> 9,886 lines. Call site
untouched (parse_units_dispatch already calls the hbc.rs wrapper by
name).

Audit: the return type is unit and there is no return or break in the
body; the one continue is local to the per-function for loop and moves
with it, so the wrapper tail call is exact on every path. The nested fn
stringish moves inside the body, recursive exactly as before, and the two
closures passed to visit_stmts_ref move with it: the first captures the
names set mutably and calls stringish, the second captures nothing. No
recursion into str_array_locals itself. No thread-local or static is
read or written and no declaration moves. Free names via super::: the
types Expr, Stmt and Func, the fns visit_stmts_ref and is_builtin, and
the constants INTERNAL_DECL_ARRAY and INTERNAL_STR_ARRAY. funcs is
mutated in place through the same rewrites in the same order.

## Verification (~/workspace/hr-gate345/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs). - cargo test --release
  142/142. - Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary). - Labels: audit 553
  templates, 1,645 occurrences, 0 brute-force and 0 syntactic collisions
  before/after; template multiset identical (554 distinct, 1,592
  occurrences by the labels345.py count). - Coverage: 4,100 probes (49
  new p345: 36 run ok - string-literal, plus-left/call-right/nested/
  var-left and all 17 stringish builtins ArrSet values, ArrSet nested in
  if/while/for/try, helper function, two arrays mixed, uppercase ARRAY,
  expr size, scope-separate, int/int-call/int-bin and plain controls,
  with hbc_fn_main / hbc_sfree / hbc_vfree markers and exact stdout; 9
  reject exact in both modes - str/builtin/plus then int, int then str,
  str then logical, helper str-then-int (all "the elements of `a` are
  strings"), var-string store, multidim string, decl-then-assign; 4
  winplain windows compiles) PASS before/after in both modes, logs
  13,655 lines each, identical except the known p323-memvarnum-dbf flake
  stdout (A before, N after; not exact-checked since round 324); the
  first probe-before run was truncated at 13,552 lines by a
  runtime restart, the truncated log is preserved as
  probe345-before-truncated.log and probe-before was re-run from zero).
  - Assembler-identity gate: 5,042 programs (round-344 list 4,993 + 49
  p345 probes, all by absolute path, none missing, no duplicates; remote
  unmoved, no new upstream .prg), 0 differences in both modes; 3,374
  (3,334 + 40) with .s instrument and 3,437 (3,397 + 40) normal - the 9
  rejects emit no .s in either mode, the 36 run and 4 winplain probes
  do. - Manifest instrument 2010/2010, row-counted (results.tsv 2,015
  lines, header instrument true, 2,010 true rows, 0 false); normal
  2009/2010 (header false, 2,015 lines, only t230_registry_guard false,
  known).

Remote HEAD cb68eac at start and cb68eac at end (git ls-remote origin
HEAD).

Accumulated patch on e2cfbbc9, batch 337-346 round 9 of 10: 19 git
status entries (M src/hbc.rs +18/-184, 9,886 lines; new modules
stmts_use_dbf_dispatch, alias_hazard_dispatch, cg_strformat_dispatch,
cg_default_setter_dispatch, retain_readonly_argv_dispatch,
collect_dyn_index_roots_dispatch, collect_blocks_expr_dispatch,
collect_declared_dispatch and str_array_locals_dispatch; the nine round
notes).

Next re-measured (census345-after.log): compute_int_only alone at 27,
then expr_mentions at 26, then data_store_check and alias_prepare at 25,
then finalize_threads and finalize_threads_windows at 24, then
receiver_pin_class alone at 23, then method_lookup, main, free_vars,
cg_num and cg_f64_operand at 21, then unify_ret, expr_uses_dbf,
dyn_for_reads_only and cg_dyn_minmax at 20; giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe), real_main 628.
