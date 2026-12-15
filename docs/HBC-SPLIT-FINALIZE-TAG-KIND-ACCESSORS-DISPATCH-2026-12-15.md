# HBC split round 323: finalize_tag_kind_accessors whole body (2026-12-15)

Local only, on 48f759d1 (push-prep9;
rounds 307-316 confirmed pushed as remote
main 0d5839d, tree identical to 48f759d1),
with rounds 317-322 accumulated
uncommitted. No commit, no push, no
rebase/merge. This is the seventh round of
the 317-326 batch: it accumulates
uncommitted on 48f759d1, and push
preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end, per
Antonio's standing instruction of
2026-12-14 to push everything pending
without waiting to be told.

## Census and choice

Re-measured on the tree with rounds
317-322 accumulated (hbc.rs 10,174 lines;
census323.log in ~/workspace/hr-gate323/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447.
Below them scope_check and
finalize_tag_kind_accessors tie at 29
lines as the largest remaining whole
bodies, then operr_helper,
mark_settime_argv, foreach_lv_int_ok and
borrow_expr_ok at 28.
finalize_tag_kind_accessors is taken
first as the smaller blast radius of the
tie: a pure string transform with no free
names at all, against scope_check's
thread-local class tables (CLASSES,
SCOPES, CUR_METHOD_CLASS) and its
class_name callee.

What it does: scalar kind reads are
annotated at their codegen source sites
with @HBC_TAG_KIND@...@HBC_TAG_END@
markers around a cmp/cmpq/test on a
tagged value. This pass strips every
marker pair. With dbf false the annotated
instruction is copied through unchanged,
keeping non-DBF assembly byte-identical.
With dbf true (a DBF work-area call set
DBF_USED, so field tags 11/12 can appear
in the low byte) the instruction is
narrowed to its low byte: cmpq/cmp become
cmpb, test becomes testb, and standalone
register operands are renamed to their
byte forms (%rax to %al, %rcx to %cl,
%rdx to %dl, %rsi to %sil, %rdi to %dil,
%r8-%r11 to %r8b-%r11b), while registers
inside (...) addressing stay 64-bit. An
unclosed marker or an unrecognized
annotated instruction panics, and a final
assert proves no marker survives.

Audit: the return type is String and the
body ends in the tail expression
`result`; the wrapper is a tail call
returning the dispatch result unchanged.
No explicit return, no break or continue
(the while-let scan and the rename for
loop move whole), no closures, no nested
fns and no recursion. No direct
thread-local or static access and no
callees outside std: the pass reads only
the String and bool passed in, so no
shared state is touched and no
declaration moves. There are no free
names, so the module needs no super::
import. The call sites (the Windows and
Linux finalize tails of emit_asm_inner,
plus the dbf_tag_accessor_tests unit
test, which pins five wrapped forms in
both dbf modes) keep calling the hbc.rs
wrapper with name and signature exact.

## Move

Whole body (span 29, body 27) to
src/finalize_tag_kind_accessors_dispatch.rs
(142 lines), verbatim modulo a uniform
four-space dedent; inverse check 0/27
lines different, 0 exempt, before writing
hbc.rs (move323.py / move323.log).
hbc.rs 10,174 -> 10,149 lines, keeping a
3-line wrapper with the signature intact
plus one
`mod finalize_tag_kind_accessors_dispatch;`
line.

## Verification (all measured, evidence in ~/workspace/hr-gate323/)

- Build release OK before/after (full
  rebuild via touch src/*.rs), 9 warnings,
  warning lists identical.
- cargo test --release 142/142.
- Fixtures hello 50 B / t1711 41 B /
  t1523 73 B / t1534 26 B byte-exact in
  both modes.
- Label audit 553 templates, 1,645
  occurrences, 0 brute-force and 0
  syntactic collisions before/after;
  template multiset 554/1,592 identical.
- Coverage: 55 new p323 probes (plain/DBF
  pairs over hash-dyn ValType, Len,
  arithmetic, concat, hb_IsString, Abs,
  Min, Max, Str, Int, comparisons,
  reassign, MEMVAR, hb_ATokens, FOR EACH,
  dyn LOCAL, param ValType / hb_IsString /
  hb_IsNumeric / hb_IsArray, Eval and
  object DATA; the DBF variant adds
  RecCount() so DBF_USED narrows the
  annotated cmp/cmpq/test to cmpb/testb
  byte forms while the plain variant
  keeps them wide; markers count both
  forms plus @HBC_TAG_ = 0; 2 DBF
  runfail probes: LastRec with no
  workarea open, dyn string+string
  arithmetic) + 2,673 controls = 2,728
  probes, PASS before/after in both
  modes, logs byte-identical (9,263
  lines).
- Assembler-identity gate: 3,666 programs
  (round-322 list 3,611 + 55 p323, none
  missing), 0 differences in both modes
  (2,497 .s instrument, 2,539 normal).
- Manifest instrument 2010/2010
  row-counted (results.tsv 2,015 lines,
  header instrument true, 2,010 data rows,
  0 false); normal 2009/2010 (header
  false, only t230_registry_guard).

Remote HEAD (git ls-remote origin HEAD):
0d5839d at start and at end, unmoved.

Accumulated patch on 48f759d1 after this
round: 15 git status entries (M
src/hbc.rs +14/-199 vs 48f759d1, 10,149
lines; 7 new dispatch modules
bare_block_locals, cg_data_value,
lift_thread_blocks,
discard_unobserved_forward_blocks,
fold_int, ty_name,
finalize_tag_kind_accessors; 7 notes).

Next candidate re-measured on the
after tree (census323-after.log):
scope_check 29, then operr_helper /
mark_settime_argv / foreach_lv_int_ok /
borrow_expr_ok at 28; giants
emit_asm_inner 3,379, check_stmts 970,
real_main 447.
