# HBC split, round 263 (2026-12-12): cg_func_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 262: `cg_func` 357 lines (body
355, two call sites: base body and byref-variant emission
in `real_main`), `real_main` 393, `check_stmts` 935.
Candidates studied: (1) `cg_func` whole body, inputs `f`,
`sigs`, `strs`, `out`, `target`, `byref` -> `()`, emission
through `strs`/`out`, no recursion, no return/break/
continue of its own (two returns inside the arena-routing
closure); (2) `real_main` still needs a
non-self-referential span (`pos` borrows `args`/
`default_output`); (3) `check_stmts` still needs the
enum-observe design for its post-match observe. Chosen:
the whole `cg_func` body, one self-contained emission
unit (variant label, numeric/static setup, parameter and
local layout, prologue, `cg_stmts` walk, owned-slot
epilogue frees, block-literal emission, frame-size
`.set`); splitting prologue/walk/epilogue would scatter
one frame contract (`lenv`, `darr_slots`, pcount/trace/
unwind offsets, arena routing) across two files.

## Move

The 355 body lines moved verbatim modulo a uniform
four-space dedent to new `src/cg_func_dispatch.rs` (449
lines with header): `pub(crate) fn cg_func_dispatch(f:
&Func, sigs: &[Sig], strs: &mut Vec<String>, out: &mut
String, target: Target, byref: Option<&Vec<bool>>)`.
Seven lines exempt from the dedent, byte-exact: three
blank lines and the four continuation lines of the three
multiline string literals in the span (the
`hbc_main_argcount` call, the arena enter call and the
arena leave call), whose leading spaces are string
content, not indentation. No backslash-ending lines; the
six odd-quote lines are exactly the open/close lines of
those three literals. Inverse check in move263.py 0 of
355 different before writing. `hbc.rs` keeps the 3-line
`cg_func` wrapper (signature unchanged) delegating in one
line; `mod cg_func_dispatch;` after `mod
apply_moves_dispatch;`. hbc.rs 13,947 -> 13,594 (-353
net); cg_func 357 -> 3.

Equivalence: every statement runs in original order
exactly once; nothing evaluated in the caller beyond
passing the same references and the Copy `target`. Side
effects (thread-local writes `CUR_FN`, `PROC_NAME`,
`CUR_METHOD_CLASS`, `PCOUNT_FRAME_OFF`, `ARENA_CUR`,
`OVF_STUBS` drain, `fresh_lbl` counter, `strs`/`out`
appends) run exactly once inside the helper. Free names
via `super::`: types CgLocal, Expr, Func, Sig, Stmt,
Target, Ty; fns cg_stmts, collect_blocks_stmts,
emit_block, fresh_lbl, layout_locals, root_param,
set_numeric, size_of, stmt_line, trace_link,
trace_location, trace_unlink; modules byref_names_in,
float_lit, module_static, vas; thread-locals ARENA_ACTIVE,
ARENA_CUR, ARENA_MAP, AVIEW_FRAME_END, BLOCK_CAPTURES,
CG_MEMVAR_NAMES, CHECKED_I64, CLASSES, CUR_FN,
CUR_METHOD_CLASS, FE_FRAME_REFDYN, FRAME_UNWIND,
I64_META_REFS, MACRO_CONTEXT, MAIN_PCOUNT_ARGS,
METHOD_CLASS, OVF_STUBS, PCOUNT_FRAME_OFF,
PCOUNT_FUNCTIONS, PERSISTENT_INTEGER_BLOCKS, PROC_NAME.
Closures capture only span locals. Header carries no
hbc.rs line numbers.

## Verification

- Coverage probes: 1,189 (12 new p263 + 1,177 controls),
  PASS before and after in both modes, logs byte-identical.
  New live both modes: typed params/returns, float
  param/return epilogue, `@s`/`@n` byref variants
  (`__br1` labels), function STATIC counter/string,
  PCount in main (with declared params, `hbc_main_argcount`
  call live) and in a helper, codeblock Eval through a
  block parameter, owned array/hash/string/nested-array
  locals and epilogue frees, Dyn parameter, class method
  plus object parameter, six-parameter and mixed-type
  copy-in, nested calls, main-only. Exact raw stdout with
  Chr(92) escapes. (First before run caught one wrong
  marker count in p263-static, `hbc_chr` 2 not 3; fixed and
  re-run clean before the move.)
- Assembler gate: 1,776 programs (1,764 + 12 new), 0
  differences both modes (1,233 .s instrument, 1,243
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (touch src/hbc.rs and the new module):
  9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after;
  template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (header instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate263/ (before-tree rsync excluding
  target/.git/gen). On bfe6bb1 uncommitted: 7 modified +
  38 modules + 38 notes (83 git status).

Next: real_main 393 non-self-referential span study, or a
whole-body candidate among finalize_trace 291 /
parse_stmts 269 / parse_units 245 / layout_locals 240;
check_stmts 935 still blocked by post-match observe
(enum-observe design).
