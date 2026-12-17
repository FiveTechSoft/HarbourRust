# HBC split round 351: aview_array_evidence whole body (2026-12-17)

Local only, on 6ce6eb56 (batch 337-346; push confirmed in remote
main as ed1a43c over cb68eac) plus rounds 347-350 accumulated
uncommitted. No commit, no push, no rebase/merge. This is the
FIFTH round of the 347-356 batch: rounds accumulate uncommitted
in local; push preparation comes at batch close (transplant onto
the then-current remote HEAD plus full re-verification), per
Antonio's standing instruction of 2026-12-14 to push everything
pending without waiting to be told.

Remote HEAD ed1a43c by ls-remote at the start and ed1a43c by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the round-350 tree (hbc.rs 9,809 lines;
census351.log in ~/workspace/hr-gate351/): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and real_main 628. Below
them compute_int_only stands alone at 27, expr_mentions at 26,
data_store_check and alias_prepare tie at 25, finalize_threads
and finalize_threads_windows tie at 24, receiver_pin_class stands
alone at 23, method_lookup, main, free_vars, cg_num and
cg_f64_operand tie at 21, unify_ret and cg_dyn_minmax tie at 20,
main_params_as_nil_locals and cg_val_discard_arg tie at 19, and
macro_helpers, expr_has_call, aview_candidates and
aview_array_evidence tie at 18.
aview_array_evidence goes next as the smaller blast radius:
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
writes two thread-locals; cg_val_discard_arg emits assembly from
three codegen modules; macro_helpers assembles the macro shim text
(target and DBF variants) for every program that reaches
finalize_trace; expr_has_call is called from six codegen modules
plus module_static; and aview_candidates runs the
greatest-fixed-point iteration over every signature, mutating its
table. This predicate has exactly one caller, the real_main_pass1
pin loop, reads and writes no shared state of its own, and emits
nothing.

What it does: decide whether a parameter carries array-cell
evidence, by answering true when a ValType, HB_IsNumeric,
HB_IsArray or HB_NToS call takes p[..] as its first argument, or a
cell_len LEN-borrow call takes p[..] at a borrowed position, in a
scanned position -- Local, Static, Assign, CallStmt and Ret
expressions, Print items, If condition and branches, While
condition and body, For bounds and body, recursing into statement
lists. Inside expressions the nested ex() recurses through Index
subscripts (the base name is ignored), Call arguments, Seq and
ArrLit elements, Bin, Cmp, LAnd and LOr sides, and LNot and Set
operands; every other shape answers false. The caller pins the
parameter to the read-only AView contract when evidence meets a
safe or escaping body, so the caller must pass an array variable
or element and the body may not mutate or escape it, which the
probes pin through a helper H(p) called from Main. Measured
quirks, kept as they are: a bare p[1] read is not evidence,
ValType(p) is not, ValType of another array's cell is not, and
evidence inside a hash value or a block body is not scanned.

## Move

Whole body (span 18, body 16) to
src/aview_array_evidence_dispatch.rs (194 lines with header),
verbatim modulo a uniform four-space dedent; inverse check in
move351.py re-indents and compares 0/16 lines different, 0 exempt,
before writing hbc.rs. hbc.rs keeps a 3-line wrapper with the
signature intact plus one `mod` line: 9,809 -> 9,795 lines. Call
site untouched (real_main_pass1 already calls the hbc.rs wrapper
by name).

Audit: no return, break or continue; the single tail any() over
the statement list moves whole, and the nested fn ex() moves whole
inside the body. Closures capture nothing beyond their parameters
and the shared p reference. Direct recursion keeps the name
aview_array_evidence and resolves via super:: to the hbc.rs
wrapper, same order and number of calls, short-circuiting
identically. No thread-local or static is read or written by the
body itself and no declaration moves; is_builtin and
cell_len::evidence are the helpers called, kept verbatim through
super::, same order and number of calls (their own state reads are
untouched). Free names via super::: the aview_array_evidence
wrapper, is_builtin, the cell_len module, and the Expr and Stmt
types.

## Verification (~/workspace/hr-gate351/)

- Build release before/after OK, 9 warnings each, warning lists
  identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0 brute-force and
  0 syntactic collisions before/after; template multiset identical
  (554 distinct, 1,592 occurrences by the labels351.py count).
- Coverage: 4,345 probes (43 new p351: 31 run ok - valtype
  local/assign/print/ret/callstmt, isnumeric/isarray/ntos,
  static-nil, if cond/body/else, while cond/body, for body/bound,
  deep if-while, bin/cmp/land/lor/lnot/seq/set, call-arg-nested,
  cell-len, second-param, noevid index/valtype-other/len/hash; 8
  reject exact in both modes - mutate, literal-arg, escape,
  static-init, index-subscript, arrlit, noevid valtype-var/block;
  4 winplain windows compiles) PASS before/after in both modes,
  logs 14,429 lines each, byte-identical (no p323-memvarnum-dbf
  flake this round; that stdout is not exact-checked since round
  324, markers and assembler gate still exact).
- Assembler-identity gate: 5,287 programs (round-350 list 5,244 +
  43 p351 probes, all by absolute path, none missing, no
  duplicates; remote unmoved, no new upstream .prg), 0 differences
  in both modes; 3,540 (3,505 + 35) with .s instrument and 3,603
  (3,568 + 35) normal - the 8 rejects emit no .s in either mode,
  the 31 run and 4 winplain probes do.
- Manifest instrument 2010/2010, row-counted (results.tsv 2,015
  lines, header instrument true, 2,010 data rows); normal
  2009/2010 (header false, 2,015 lines, only t230_registry_guard
  FAIL, known instrument-only guard).

Remote HEAD ed1a43c at start and ed1a43c at end (git ls-remote
origin HEAD).

Accumulated patch on 6ce6eb56, batch 347-356 round 5 of 10: 11 git
status entries (M src/hbc.rs +10/-85, 9,795 lines; new modules
arg_consumes_var_dispatch, foreach_string_asc_evidence_dispatch,
bare_local_is_for_counter_dispatch, expr_uses_dbf_dispatch and
aview_array_evidence_dispatch; round notes 347, 348, 349, 350 and
this one). No commit, no push.

Next re-measured (census351-after.log): compute_int_only alone at
27, then expr_mentions at 26, then data_store_check and
alias_prepare at 25, then finalize_threads and
finalize_threads_windows at 24, then receiver_pin_class alone at
23, then method_lookup, main, free_vars, cg_num and cg_f64_operand
at 21, then unify_ret and cg_dyn_minmax at 20, then
main_params_as_nil_locals and cg_val_discard_arg at 19, then
macro_helpers, expr_has_call and aview_candidates at 18, then
expr_names and check_iif_out_rawdyn at 17; giants emit_asm_inner
3,379, check_stmts 970 (enum-observe), real_main 628.
