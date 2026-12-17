# HBC split round 350: expr_uses_dbf whole body (2026-12-17)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac) plus rounds 347-349 accumulated
uncommitted. No commit, no push, no rebase/merge. This is the
FOURTH round of the 347-356 batch: rounds accumulate uncommitted
in local; push preparation comes at batch close (transplant onto
the then-current remote HEAD plus full re-verification), per
Antonio's standing instruction of 2026-12-14 to push everything
pending without waiting to be told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-349 tree (hbc.rs 9,825 lines;
census350.log in ~/workspace/hr-gate350/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, expr_mentions at 26,
data_store_check and alias_prepare tie at 25, finalize_threads
and finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, free_vars, cg_num and
cg_f64_operand tie at 21, unify_ret, expr_uses_dbf and
cg_dyn_minmax tie at 20, and main_params_as_nil_locals and
cg_val_discard_arg tie at 19.
expr_uses_dbf goes next as the smaller blast radius:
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
return sites; main_params_as_nil_locals rewrites the main AST and
writes two thread-locals; and cg_val_discard_arg emits assembly
from three codegen modules. This predicate has exactly one caller,
the stmts_use_dbf dispatch module (round 337), reads and writes no
shared state of its own, and emits nothing.

What it does: decide whether an expression uses DBF, by answering
true when a dbf_result call (RecNo, EOF, LastRec and kin) appears
in a scanned position -- the call itself or its arguments,
Seq/ArrLit elements, Bin/Cmp/LAnd/LOr sides, the LNot operand,
Index/Index2/Index3/Index4 subscripts, IdxCompound subscript or
right-hand side, the Set right-hand side, HashLit keys and values,
BlockLit bodies, and Send object and arguments. Leaf forms
(FloatV, Float, Int, Str, Var, Inc, ByRef, RefEval, FuncRef,
DArrNew, SelfObj, SelfGet, Nil, Log) answer false. The caller,
stmts_use_dbf, feeds the program-wide decision in
real_main_prepare to rewrite bare undeclared identifiers to DBF
field references, so a bare field read compiles exactly when a DBF
call sits in a scanned position somewhere in the program (or a
FIELD declaration exists), which the probes pin through a bare
fld350 in a dead IF in Main plus a never-called helper H.
Measured quirks, kept as they are: the scan is purely syntactic,
so a DBF call in a never-called helper or a dead branch still
turns the field rewrite on program-wide, and a DBF name inside a
string literal does not.

## Move

Whole body (span 20, body 18) to
src/expr_uses_dbf_dispatch.rs (170 lines with header),
verbatim modulo a uniform four-space dedent; inverse check in
move350.py re-indents and compares 0/18 lines different, 0 exempt,
before writing hbc.rs. hbc.rs keeps a 3-line wrapper with the
signature intact plus one `mod` line: 9,825 -> 9,809 lines. Call
site untouched (stmts_use_dbf_dispatch already calls the hbc.rs
wrapper by name).

Audit: no return, break or continue; the single tail match moves
whole. Closures only as iterator predicates (any() over args,
elements, hash pairs and send args) capturing nothing beyond their
parameters. Direct recursion keeps the name expr_uses_dbf and
resolves via super:: to the hbc.rs wrapper, same order and number
of calls, short-circuiting identically. No thread-local or static
is read or written by the body itself and no declaration moves;
dbf_result is the one helper called, kept verbatim through
super::, same order and number of calls (its own EXTERNS and
hb_rdd reads are untouched). Free names via super::: Expr,
dbf_result and the expr_uses_dbf wrapper.

## Verification (~/workspace/hr-gate350/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0 brute-force and
  0 syntactic collisions before/after; template multiset identical
  (554 distinct, 1,592 occurrences by the labels350.py count).
- Coverage: 4,302 probes (36 new p350: 27 run ok - call
  direct/arg/second-arg/bool/other-name, seq, arrlit/nested, bin
  left/right, cmp, land, lor, lnot, index/index2/index3/index4,
  idxcompound rhs/subscript, set, hash value, blocklit, send arg,
  deep, in-main dead, field-decl; 5 reject exact in both modes -
  no-dbf, nondbf call, leaf var, string name, hash key; 4 winplain
  windows compiles) PASS before/after in both modes, logs 14,281
  lines each, identical except the one known p323-memvarnum-dbf
  flake line (stdout N before, A after; that stdout is not
  exact-checked since round 324, markers and assembler gate still
  exact).
- Assembler-identity gate: 5,244 programs (round-349 list 5,208 +
  36 p350 probes, all by absolute path, none missing, no
  duplicates; remote unmoved, no new upstream .prg), 0 differences
  in both modes; 3,505 (3,474 + 31) with .s instrument and 3,568
  (3,537 + 31) normal - the 5 rejects emit no .s in either mode,
  the 27 run and 4 winplain probes do.
- Manifest instrument 2010/2010, row-counted (results.tsv 2,015
  lines, header instrument true, 2,010 data rows); normal
  2009/2010 (header false, 2,015 lines, only t230_registry_guard
  FAIL, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 4 of 10: 9 git
status entries (M src/hbc.rs +8/-69, 9,809 lines; new modules
arg_consumes_var_dispatch, foreach_string_asc_evidence_dispatch,
bare_local_is_for_counter_dispatch and expr_uses_dbf_dispatch;
round notes 347, 348, 349 and this one). No commit, no push.

Next re-measured (census350-after.log): compute_int_only alone at
27, then expr_mentions at 26, then data_store_check and
alias_prepare at 25, then finalize_threads and
finalize_threads_windows at 24, then receiver_pin_class alone at
23, then method_lookup, main, free_vars, cg_num and cg_f64_operand
at 21, then unify_ret and cg_dyn_minmax at 20, then
main_params_as_nil_locals and cg_val_discard_arg at 19, then
macro_helpers, expr_has_call, aview_candidates and
aview_array_evidence at 18; giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe), real_main 628.
