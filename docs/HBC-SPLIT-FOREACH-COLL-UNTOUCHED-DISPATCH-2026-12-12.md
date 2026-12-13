# HBC split, round 282 (2026-12-12): foreach_coll_untouched_dispatch

Local only, uncommitted on `push-prep4` / `38da628` (rounds
226-277 pushed; the rounds 278-281 patch was already
accumulated uncommitted on top). Remote verified by
ls-remote at start of the round: `d5615b5` (it had moved
during round 281 from `d30a3bb`). Remote verified again at
the end: `35607da` — it moved again during this round.
No rebase, merge, commit or push; nothing of the remote
reverted. The local patch stays on `38da628`; the rebase
over the then-current remote main (now `35607da` or later)
and full re-verification belong to the push, when Antonio
asks directly in chat. README and
docs/BASELINE-2026-11-13.md untouched.

## Choice / design study

Back to splits after the round-281 arena fix. Re-measured
on the current tree (hbc.rs 11,414 lines): `real_main` 393,
`check_stmts` 935, `emit_asm_inner` 3,357 — the known big
spans, still needing a non-self-referential span, the
enum-observe design, and a separable sub-span study
respectively. Whole-body candidates in the 40-60 line
range included `object_dyn_slots` 57,
`discover_root_params` 57 (thread-local side effects),
`foreach_coll_untouched` 55, `borrow_readonly_args` 54,
`narrow_bare_date_locals` 54, `propagate_switch_local` 51,
`rewrite_field_stmts` 51, `mark_dynplus_rec` 50,
`prepare_variadic_headers` 50, `foreach_barr_lv_ok` 49.
Chosen: the whole `foreach_coll_untouched` body — the
single "collection untouched" predicate for FOR EACH
admission, pure, with two call sites (the single FOR EACH
arm in hbc.rs and the multi-collection arm in
`check_stmt_foreach_multi_loop`) and seven recursive call
lines. The loop borrows the collection's (pointer, count)
pair, so any body statement that reassigns it, sets its
elements, compounds through an index, grows it through
the mutating array/hash builtins (statement or expression
form), hands an element to a user function, passes it by
reference, or captures it in a block literal makes the
predicate false at any nesting depth (if / while / for /
nested for each / switch recurse); reads, len/ValType on
an element, and mutations of OTHER collections pass. The
rejection text stays with the callers; this span only
classifies. Splitting any arm out would thread the
collection name through a new signature for no gain; the
whole-body inputs are already exactly the callers'.

## Move

The 53 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/foreach_coll_untouched_dispatch.rs` (133 lines with
header): `pub(crate) fn foreach_coll_untouched_dispatch(...)`
with the original one-line signature. Zero exempt lines:
no blank lines, no column-0 lines, no backslash-ending
lines, no odd-quote lines, no raw or multiline string
literals. Inverse check 0 of 53 different, in move282.py
before writing hbc.rs. `hbc.rs` keeps the
`foreach_coll_untouched` wrapper (signature intact, one
delegating line, 3 lines total) under its original doc
comment, so both call sites resolve exactly as before.
`mod foreach_coll_untouched_dispatch;` after
`mod round_lowering_gap_dispatch;`. hbc.rs 11,414 ->
11,363 (-51 net: -52 for the span, +1 for the mod line);
foreach_coll_untouched 55 -> 3. Module and fn share the
name, so the caller qualifies to the module path
(round-200 precedent). Header carries no hbc.rs line
numbers.

Equivalence: every arm runs in the original order exactly
once; nothing is evaluated in the caller beyond passing
the same slice and name. The two early returns sit inside
the nested `expr_ok` fn and return from it exactly as
before; there is no break or continue and no return from
the outer predicate. The seven recursive calls resolve to
the wrapper in hbc.rs via `super::`, which forwards with
the same arguments, so recursion depth and evaluation
order are unchanged. The closures in the body capture only
the parameters. No thread-locals or statics are touched:
the predicate is pure. Free names via `super::`: types
`Expr` and `Stmt`, helpers `expr_mentions` and
`is_builtin`, and the wrapper `foreach_coll_untouched`.

## Verification

Evidence in `~/workspace/hr-gate282/` (before-tree,
hbc-before, move282.py, probe282.py, gate282.sh,
bytecheck282.sh, labels282.py, logs). One runtime restart
killed the first after-build and the first before-probe
rerun mid-flight; the tree was verified intact and both
were re-run from zero.

- Build release OK, full rebuild via `touch src/*.rs`
  before and after: 9 warnings both, warning lists
  identical.
- `cargo test --release` 142/142.
- Coverage: 1,488 probes (23 new p282 + 1,465 controls
  from round 281, including the p281 multi-class probes
  at their deterministic after-fix output), PASS before
  and after in both modes, logs byte-identical; output
  trees 4,266 files per side excluding
  `.bin`/`.exe`/`.stdout`, 0 differences. The new probes
  exercise the moved predicate: 8 run probes (read-only
  body with len/ValType, mutating another array, nested
  if/while/for, switch, nested for each, multi-collection
  for each, mutating another hash, inline assign to
  another local) with `chr(92)` markers and exact stdout,
  and 15 reject probes (assign, element set, AAdd, ASize,
  index compound, if/while/for/switch/nested-foreach
  nesting, user call passing an element, hb_HSet,
  hb_HClear, inline hb_HSetDef in a condition, and the
  multi-collection caller), each pinning the specific
  "cannot be modified, moved or grown inside its own
  loop" text, not the shared exit path.
- Assembler-identity gate: 2,075 programs (round-281 list
  of 2,052 + 23 p282), 0 differences in both modes;
  1,446 with `.s` instrument, 1,456 normal. Output trees
  compared file by file excluding `.bin`/`.exe`/`.stdout`:
  5,596 files per side instrument, 5,606 normal, 0
  differences.
- Byte-exact fixtures both modes: hello 50 B, t1711
  41 B, t1523 73 B, t1534 26 B, identical before/after.
- Label audit: 539 templates, 1,600 occurrences, 0
  brute-force and 0 syntactic collisions, before and
  after; template multiset identical (539 / 1,547).
- Manifests: instrument 2010/2010 (header instrument
  true, results.tsv 2,015 lines, all 2,010 rows true);
  normal 2009/2010 (header false, 2,015 lines, only FAIL
  t230_registry_guard, the known instrument-only guard).
- Remote `d5615b5` at start, `35607da` at end (moved
  during the round), both by ls-remote. No commit, push,
  rebase or merge.

## Next

Round 283 candidate: `foreach_barr_lv_ok` whole body
(49 lines, the borrowed-array loop-variable validator
next to this round's span; one call site, three recursive
call lines, nested `mentions`/`print_ok` helpers, no
return/break/continue at the outer level), then
`object_dyn_slots` 57 / `discover_root_params` 57.
Pending big spans: `real_main` 393 (non-self-referential
span), `check_stmts` 935 (enum-observe), `emit_asm_inner`
3,357 (separable sub-span study).
