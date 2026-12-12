# HBC split, round 272 (2026-12-12): emit_block_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 271: `emit_block` 88 lines
(body 86, no call lines in hbc.rs, one call line in
cg_func_dispatch which imports it via `super::`),
`escape_analysis` 85 (body 78 under a six-line signature),
`real_main` 393, `check_stmts` 935, `emit_asm_inner` the
large remaining span. Candidates studied: (1) `emit_block`
whole body, one codeblock emitted as a function;
(2) `escape_analysis`, clean but smaller and saving less
under its multiline signature; (3) `real_main` still needs
a non-self-referential span (`pos` borrows
`args`/`default_output`); (4) `check_stmts` still needs the
enum-observe design for its post-match observe;
(5) `emit_asm_inner` would need a separable contiguous
sub-span study. Chosen: the whole `emit_block` body —
parameter layout from BLOCK_PARAM_TYS with the shared-Dyn
parameter swap, capture slots above the parked owner frame
pointer (module-static integer capture taking its storage
address and continuing the loop), trace link/location,
parameter copies, body evaluation in order (shared-callback
literal tail, for-inline Dyn-to-i64 call, intermediate
discard comment), escaping-capture writeback, trace unlink
and the shared-parameter restore. Splitting
prologue/body/epilogue would scatter one frame contract
(lenv, ctx_off, cap_offs, trace_off, prev_shared restore)
across two files.

## Move

The 86 body lines moved verbatim modulo a uniform
four-space dedent to new `src/emit_block_dispatch.rs`
(177 lines with header):
`pub(crate) fn emit_block_dispatch(...)` with the
original signature. Zero exempt lines: no blank lines,
no column-0 lines, no backslash-ending lines, no
odd-quote lines, no raw or multiline string literals.
Inverse check in move272.py 0 of 86 different before
writing. `hbc.rs` keeps the 3-line `emit_block`
wrapper with its signature intact, delegating in one
line, so the one call line in cg_func_dispatch resolves
exactly as before. No direct recursion: the body
evaluates block expressions through cg_expr, which may
emit nested blocks only through the same wrapper path
as before. `mod emit_block_dispatch;` after
`mod stmt_mentions_dispatch;`. hbc.rs
12,052 -> 11,968 (-84 net); emit_block 88 -> 3.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same references and the Copy target. There
is no return or break in the span; the one continue
stays inside the capture loop it belonged to. Side
effects (thread-local reads/writes BLOCK_PARAM_TYS,
SHARED_BLOCK_PARAMS, MACRO_CONTEXT, PROC_NAME, CUR_FN,
TRACE_BLOCK_LINES, SHARED_CALLBACK_IDS,
FOR_INLINE_BLOCKS, ESCAPE_MUT, and strs/out appends)
run exactly once, inside the helper, on the same
statics via `super::`, as before. Closures capture only
locals of the span. Free names via `super::`: fns
cg_expr, module_scalar_getter, size_of, trace_link,
trace_location, trace_unlink; modules expr_ty,
module_static; types CgLocal, Expr, Sig, Target, Ty;
the nine thread-locals above. Header carries no hbc.rs
line numbers.

## Verification

- Coverage probes: 1,321 (14 new p272 + 1,307 controls),
  PASS before and after in both modes, logs byte-identical
  (probe output trees identical excluding .bin/.exe/.stdout).
  New live both modes, exercising the span's branches:
  basic (two params, discarded intermediate, logical tail),
  AScan (int/str captures, two-param), AEval capture,
  ASort comparators, escaping-capture writeback, module
  static capture, Dyn capture, string parameter, final-NIL
  body, multi-expression body, zero parameters, BEGIN
  SEQUENCE block; rejects: string body, capture assignment.
  Exact raw stdout with Chr(92) escapes, hbc_blk marker
  counts per probe.
- Assembler gate: 1,908 programs (1,894 + 14 new), 0
  differences both modes (1,333 .s instrument, 1,343
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (touch src/hbc.rs and the new module):
  9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after,
  logs identical; template multiset identical
  (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (header instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate272/ (before-tree rsync excluding
  target/.git/gen; splice diff vs before-tree is only
  src/hbc.rs plus the new module). On bfe6bb1
  uncommitted: 7 modified + 47 modules + 47 notes
  (101 git status).

Next: escape_analysis 85 whole-body (body 78) or
emit_strings 83 / foreach_lv_readonly 83, or the
real_main 393 non-self-referential span study;
check_stmts 935 still blocked by post-match observe
(enum-observe design); emit_asm_inner is the large
remaining span.
