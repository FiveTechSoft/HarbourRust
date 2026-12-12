# HBC split, round 267 (2026-12-12): layout_locals_dispatch

Local only, uncommitted on `push-prep3` / `bfe6bb1`; remote
`25a4e22` verified by ls-remote at start and end, unmoved.
No commit, push, rebase or merge.

## Choice / design study

Re-measured after round 266: `layout_locals` 240 lines
(body 238, twelve recursive call lines inside the span
plus one external call line in cg_func_dispatch, which
imports it via `super::`), `real_main` 393,
`check_stmts` 935, `build_class_table` 156,
`cg_expr_inner` 141. Candidates studied: (1)
`layout_locals` whole body, inputs stmts/env/sigs/
frame/darr_slots/dyn_names/byref_names/slot_names ->
unit, thread-local reads CUR_FN, OBJ_DYN_SLOTS,
OBJ_NARROW; the twelve recursive calls keep the bare
name, imported via `super::` in the new module, so
they resolve to the 3-line wrapper in hbc.rs and
re-enter the helper exactly as they re-entered the
original fn; (2) `real_main` still needs a
non-self-referential span (`pos` borrows
`args`/`default_output`); (3) `check_stmts` still
needs the enum-observe design for its post-match
observe; (4) `build_class_table`/`cg_expr_inner` are
clean whole-body candidates but smaller. Chosen: the
whole `layout_locals` body, one self-contained layout
pass (memvar slots, STATIC/module-static binding
widths, LOCAL typing and widenings, darr_slots
free-class registration, AAdd/Assign re-pinning
flips, recursive If/While/For/Switch/Try/ForEach/
ForEachMulti branch walks with hidden slots and env
truncation/restoration); splitting the match would
scatter the lockstep-with-cg_stmts hidden-slot
contract across files.

## Move

The 238 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/layout_locals_dispatch.rs` (345 lines with
header): `pub(crate) fn layout_locals_dispatch(...)`
with the original signature. Zero exempt lines: no
blank lines, no column-0 lines, no backslash-ending
lines, no odd-quote lines, no raw or multiline
string literals. Inverse check in move267.py 0 of
238 different before writing. `hbc.rs` keeps the
3-line `layout_locals` wrapper with its signature
intact, delegating in one line, so the
cg_func_dispatch call line and the twelve recursive
calls resolve exactly as before.
`mod layout_locals_dispatch;` after
`mod parse_units_dispatch;`. hbc.rs 12,801 -> 12,565
(-236 net); layout_locals 240 -> 3.

Equivalence: every statement runs in original order
exactly once; nothing evaluated in the caller beyond
passing the same references. No return and no break
in the span; its 2 continues keep their target (the
for-over-stmts loop: empty-SWITCH no-op and the
object-ForEach arm). Side effects are the same
env/frame/darr_slots/slot_names mutations and the
thread-local reads listed above, each exactly as
before inside the helper. Free names via `super::`:
types CgLocal, Expr, Sig, Stmt, Ty; fns
bare_local_is_for_counter, bare_local_is_fresh_array,
bare_local_is_hkeys, bare_local_is_hvalues,
bare_local_is_nested_i64_array, bare_local_is_tokens,
hkeys_result_ty, layout_locals, mixed_local, size_of,
static_dyn; modules concat_assigned_in, expr_ty,
module_static, optional_empty; thread-locals CUR_FN,
OBJ_DYN_SLOTS, OBJ_NARROW. Closures capture only
span locals. Header carries no hbc.rs line numbers.

## Verification

- Coverage probes: 1,243 (14 new p267 + 1,229
  controls), PASS before and after in both modes,
  logs byte-identical. New live both modes: memvar
  decl/set/use across functions, module STATIC +
  function STATIC (i64/f64/string), Dyn/StrOwn/mixed-
  numeric widenings, bare FOR counter + bare
  hb_HKeys/hb_HValues locals, AAdd re-pinning flips
  (flat/string/nested), Assign re-pinning flip,
  branch locals (If/While/For new and reused counter,
  same name different types per branch), Switch
  (non-variable i64 and string selectors, otherwise,
  empty switch with side-effect selector not
  evaluated), Try/Catch (auto-declared and pre-declared
  catch var)/Finally with branch locals, ForEach over
  array and string, ForEach over call-result and
  hb_HKeys temporaries, ForEachMulti, object ForEach,
  byref string/int params. Exact raw stdout with
  Chr(92) escapes.
- Assembler gate: 1,830 programs (1,816 + 14 new), 0
  differences both modes (1,273 .s instrument, 1,283
  normal; absent both sides = identical,
  .bin/.exe/.stdout excluded).
- Build release (touch src/hbc.rs and the new
  module): 9 warnings before and after.
- cargo test: 142/142.
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B.
- Label audit (tools/audit_labels.py): 539 distinct /
  1,600 occurrences / 0 collisions before and after;
  template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header
  instrument=true, results.tsv 2,015 lines), normal
  2009/2010 (header instrument=false, only t230).
- Remote 25a4e22 at start and end, unmoved. Gate in
  ~/workspace/hr-gate267/ (before-tree rsync excluding
  target/.git/gen). On bfe6bb1 uncommitted: 7 modified
  + 42 modules + 42 notes (91 git status).

Next: build_class_table 156 whole-body (one call line
in real_main_prepare) or cg_expr_inner 141 whole-body,
or the real_main 393 non-self-referential span study;
check_stmts 935 still blocked by post-match observe
(enum-observe design).
