# HBC split, round 268 (2026-12-12): build_class_table_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 267: `build_class_table` 156 lines
(body 154, one call line in real_main_prepare, which imports
it via `super::`; no other callers, no recursion of
build_class_table itself — the nested `order` fn recurses
twice inside the span), `cg_expr_inner` 141 (one call line
in hbc.rs plus six in extracted modules),
`check_block_body_inner` 128, `real_main` 393,
`check_stmts` 935. Candidates studied: (1)
`build_class_table` whole body, inputs decls/methods ->
Result<Vec<ClassInfo>, String>, no thread-locals; (2)
`real_main` still needs a non-self-referential span (`pos`
borrows `args`/`default_output`); (3) `check_stmts` still
needs the enum-observe design for its post-match observe;
(4) `cg_expr_inner` is a clean whole-body candidate but
smaller. Chosen: the whole `build_class_table` body, one
self-contained flat-class-table build (stable-DFS
declaration ordering with parent-declared-later, cycle and
unknown-parent errors, duplicate class/DATA rejection,
flat DATA offsets from the parent's ndatas, inherited
slots/virtuals/inline_methods/ctor cloning, scalar-only
DATA INIT validation, declared-vs-defined method
cross-checks, virtual-slot override patching, SETGET
virtual merge with DATA-collision and route validation,
default/synthesized New with the Init-chain rule and ctor
binding); splitting the phases would scatter the flat
layout / slot order / error order contract across files.

## Move

The 154 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/build_class_table_dispatch.rs` (239 lines with
header): `pub(crate) fn build_class_table_dispatch(...)`
with the original signature. Zero exempt lines: no blank
lines, no column-0 lines, no backslash-ending lines, no
odd-quote lines, no raw or multiline string literals.
Inverse check in move268.py 0 of 154 different before
writing. `hbc.rs` keeps the 3-line `build_class_table`
wrapper with its signature and doc comment intact,
delegating in one line, so the real_main_prepare call
line resolves exactly as before; the nested `order` fn
and its two recursive calls moved unchanged.
`mod build_class_table_dispatch;` after
`mod layout_locals_dispatch;`. hbc.rs 12,565 -> 12,413
(-152 net); build_class_table 156 -> 3.

Equivalence: every statement runs in original order
exactly once; nothing evaluated in the caller beyond
passing the same references. The 13 returns keep their
destination (the helper's Result is the wrapper's
Result, returned unchanged); the single break keeps its
target (the ancestor-walk while for the virtual/DATA
clash check); no continue. No thread-locals are read or
written in the span; side effects are only the returned
table or the named error. Free names via `super::`:
types ClassDecl, ClassInfo, Expr, MethodDef; fn
class_init_scalar_ok. Closures capture only span locals.
Header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,261 (18 new p268 + 1,243 controls),
  PASS before and after in both modes, logs
  byte-identical. New live both modes: DATA INIT scalars
  (i64/string/bool/f64) with explicit CONSTRUCTOR and
  method, inheritance declared child-first (reverse DFS,
  flat offsets, virtual override through a parent method),
  default synthesized New (bare and `:New()`, ClassName),
  Init chain (parent Init vs child Init override via
  synthesized New), user New replacing default (Init not
  called), SETGET ACCESS/ASSIGN inherited, SETGET ACCESS
  override keeping inherited ASSIGN, DATA sharing a
  method's name (method wins), inherited named
  CONSTRUCTOR. New rejects both modes, all from the span:
  inheritance cycle, declared-but-undefined method,
  defined-but-undeclared method, duplicate DATA,
  non-scalar DATA INIT, unknown parent, virtual member
  colliding with an inherited DATA, virtual METHOD route
  to an INLINE method, virtual route to an undeclared
  method. Exact raw stdout with Chr(92) escapes.
- Assembler gate: 1,848 programs (1,830 + 18 new), 0
  differences both modes (1,282 .s instrument, 1,292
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
  ~/workspace/hr-gate268/ (before-tree rsync excluding
  target/.git/gen). On bfe6bb1 uncommitted: 7 modified
  + 43 modules + 43 notes (93 git status).

Next: cg_expr_inner 141 whole-body (one call line in
hbc.rs, six in extracted modules) or
check_block_body_inner 128 whole-body, or the real_main
393 non-self-referential span study; check_stmts 935
still blocked by post-match observe (enum-observe
design).
