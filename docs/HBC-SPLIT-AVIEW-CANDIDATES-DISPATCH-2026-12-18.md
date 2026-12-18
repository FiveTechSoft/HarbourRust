# HBC split round 362: aview_candidates whole body (2026-12-18)

Local only, on 5b6e6748 plus the round-357/358/359/360/361 patch
(batch 347-356; push confirmed in remote main as 09467ea over
ed1a43c). No commit, no push, no rebase/merge. This is the
SIXTH round of the 357-366 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification), per Antonio's standing instruction of
2026-12-14 to push everything pending without waiting to be
told.

Remote HEAD 09467ea by ls-remote at the start and 09467ea by
ls-remote at the end. Nothing was rebased or reverted.

## Census and choice

Re-measured on the 5b6e6748 + round-357/358/359/360/361 tree
(hbc.rs 9,654 lines; census362.log in ~/workspace/hr-gate362/):
the pending giants are emit_asm_inner 3,379, check_stmts 970
and real_main 628. Below them compute_int_only stands alone at
27, data_store_check and alias_prepare tie at 25,
finalize_threads and finalize_threads_windows tie at 24,
receiver_pin_class stands alone at 23, method_lookup, main,
cg_num and cg_f64_operand tie at 21, unify_ret and
cg_dyn_minmax tie at 20, main_params_as_nil_locals and
cg_val_discard_arg tie at 19, and aview_candidates stands
alone at 18. aview_candidates goes next as the smallest
remaining span in this sweep and the smaller blast radius:
compute_int_only writes four thread-locals the checker reads
program-wide and dereferences raw pointers under unsafe;
data_store_check writes the DATA_OBJ thread-local and
alias_prepare writes ALIAS_INFO; the finalize_threads pair
rewrites the whole emitted assembly for threaded programs, and
its Windows leg is only reached on the Windows target;
receiver_pin_class and method_lookup read the CLASSES table
(the former also builds the ambiguity error); main is the
process entry point with the borrow-retry child-process dance;
cg_num and cg_f64_operand emit assembly from codegen call
sites and dispatch on more operand shapes; unify_ret reads
three thread-locals and the method-results state;
cg_dyn_minmax emits assembly with sequence catch frames;
cg_val_discard_arg recurses over literal arguments from
codegen modules; and main_params_as_nil_locals rewrites the
main AST and writes two thread-locals. This fixed point is
bounded: it clones the caller's signature table, sets every
aview bit, and only ever clears bits on that clone; no shared
state is read or written directly. Its two call sites (the
strict and intent tables in real_main_pass1) keep calling the
hbc.rs wrapper with name and signature exact, so no caller
changes.

What it does: compute, for every function and parameter,
whether the parameter may receive the read-only array-view
contract. The table starts optimistic (every aview bit true)
and iterates to the greatest fixed point: a bit is cleared
when aview_stmts_safe rejects that parameter's body under the
current table, so an unsafe leaf clears every forwarder that
passes its own parameter (or a cell of it) into that leaf,
however deep or cyclic the forwarding graph, and definition
order never matters. cell_len parameters are skipped: their
LEN-only borrow is a separate contract and their bit is left
as seeded. The strict flag is passed through unchanged:
strict=true is the implementable-safety table, strict=false
the escape/mutation intent table, and the caller pins a view
only where body array evidence meets one of the two. Measured
bounds, kept as they are: a whole-parameter ValType read is
not strict-safe and the shape is rejected at the call site, a
direct print of a view cell is rejected, and nested array
literals must be homogeneous; Windows admits the accepted
shapes in both modes.

## Move

Whole body (span 18, body 16) to
src/aview_candidates_dispatch.rs (185 lines with header),
verbatim modulo a uniform four-space dedent; inverse check
in move362.py re-indents and compares 0/16 lines different,
0 exempt, before writing hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact plus one `mod` line:
9,654 -> 9,640 lines. The two call sites untouched (they
already call the hbc.rs wrapper by name). The body's three
comment lines move with it; no comment block above the
function in hbc.rs.

Audit: the return type is Vec<Vec<bool>>; no return
statement anywhere, the tail collect() is the only exit. One
break (the fixed-point stability test) and one continue (the
cell_len skip), both inside loops that move whole. Two
closures: the snapshot map and the final map, each capturing
nothing beyond its parameter; both move verbatim. No
recursion: the calls are cell_len::parameter and
aview_stmts_safe, in the same order and number as before,
short-circuiting identically (the && guard unchanged). No
thread-local or static is read or written directly and no
declaration moves; no fresh_lbl call, so no label order or
number changes. Free names via super:: aview_stmts_safe, the
cell_len module, and the Func and Sig types only.

## Verification (~/workspace/hr-gate362/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B, t1523 73 B, t1534 26 B
  byte-exact in both modes (before vs after binary).
- Labels: audit 553 templates, 1,645 occurrences, 0
  brute-force and 0 syntactic collisions before/after;
  template multiset identical (554 distinct, 1,592
  occurrences by the labels362.py count).
- Coverage: 4,843 probes (49 new p362: 32 run array-view
  fixed-point shapes in both modes - direct, forwarding
  chains 2/3/4 in both definition orders, self/mutual/3-cycle
  recursion over child cells, diamond, two params both,
  second-position and swapped forwarding, cell forwarding,
  mixed call sites, evidence variants, branch/while/for
  forwarding, return-len, nested call, len-only and no-view
  controls, cell_len leaf, unused param, string/nested cells,
  forwarding without own evidence, two chains, iif cell, deep
  cell forwarding, sibling functions, len-plus-evidence; 13
  rejects exact in both modes - leaf escape, mutate, capture,
  store, byref and return-whole propagating back through
  forwarders, chain-3 mutate, mutual mutate, one-of-two
  params, cell-forward mutate, direct escape/mutate,
  whole-ValType bound; 4 winplain windows compile in both
  modes) with hbc_aview_get, .Lavframe, .Lavarg and
  .Lcelllenready markers, PASS before/after in both modes,
  logs 16,103 lines each, byte-identical (the known
  p323-memvarnum-dbf flake did not trigger this round). One
  runtime restart truncated the first probe-before run at
  11,293 lines; the truncated log is preserved
  (probe362-before-truncated.log), the tree was intact, and
  the run was re-executed exactly; no truncated figure is
  cited.
- Assembler-identity gate: 5,785 programs (round-361 list
  5,736 + 49 p362 probes, all by absolute path, none missing,
  no duplicates; remote unmoved, no new upstream .prg), 0
  differences in both modes; 3,914 (3,878 + 36) with .s
  instrument and 4,003 (3,967 + 36) normal - the 32 run and
  4 winplain probes emit .s in both modes on Linux, the 13
  rejects emit none.
- Manifest instrument 2010/2010, row-counted (results.tsv
  2,015 lines, header instrument true, 2,010 data rows, 0
  false); normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD 09467ea at start and 09467ea at end (git
ls-remote origin main).

Accumulated patch on 5b6e6748, batch 357-366 round 6 of 10:
13 git status entries (M src/hbc.rs +12/-89, 9,640 lines;
new modules max_line_dispatch, macro_helpers_dispatch,
cg_div_operand_dispatch, cg_dyn_string_slice_dispatch,
check_iif_out_rawdyn_dispatch and aview_candidates_dispatch;
the round-357, round-358, round-359, round-360, round-361
and round-362 notes). No commit, no push.

Next re-measured (census362-after.log): compute_int_only
alone at 27, then data_store_check and alias_prepare at 25,
then finalize_threads and finalize_threads_windows at 24,
then receiver_pin_class alone at 23, then method_lookup,
main, cg_num and cg_f64_operand at 21, then unify_ret and
cg_dyn_minmax at 20, then main_params_as_nil_locals and
cg_val_discard_arg tied at 19; giants emit_asm_inner 3,379,
check_stmts 970 (enum-observe), real_main 628.
