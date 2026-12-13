# HBC split, round 283 (2026-12-12): foreach_barr_lv_ok_dispatch

Local only, uncommitted on `push-prep4` / `38da628` (rounds
226-277 pushed; the rounds 278-282 patch was already
accumulated uncommitted on top). Remote verified by
ls-remote at start of the round: `35607da` (it had moved
during rounds 281-282 from `d30a3bb`). Remote verified
again at the end: `3118f8e` — it moved again during this
round. No rebase, merge, commit or push; nothing of the
remote reverted. The local patch stays on `38da628`; the
rebase over the then-current remote main (now `3118f8e`
or later) and full re-verification belong to the push,
when Antonio asks directly in chat. README and
docs/BASELINE-2026-11-13.md untouched.

## Choice / design study

Re-measured on the current tree (hbc.rs 11,363 lines):
`real_main` 393, `check_stmts` 935, `emit_asm_inner`
3,357 — the known big spans, still needing a
non-self-referential span, the enum-observe design, and
a separable sub-span study respectively. Whole-body
candidates in the 49-57 line range included
`foreach_barr_lv_ok` 49, `mark_dynplus_rec` 50,
`prepare_variadic_headers` 50, `propagate_switch_local`
51, `rewrite_field_stmts` 51, `borrow_readonly_args` 54,
`narrow_bare_date_locals` 54, `object_dyn_slots` 57,
`discover_root_params` 57 (thread-local side effects).
Chosen, per the round-282 note: the whole
`foreach_barr_lv_ok` body — the validator for the
borrowed-ARRAY `for each` loop variable (the middle
collection of a four-level root, hk118/hk119), pure,
with one call site (the `sub_mid` arm of the FOR EACH
check in hbc.rs) and three recursive call lines
(If, While, and the shared For / ForEach /
ForEachMulti arm). The variable is a view of an element
array owned by the collection, so it may be indexed and
read (`x[j]` in a print item), written through
(`x[j] := v`; the ArrSet arms check only index and
value), and measured (`len(x)`, `ValType(x)` as print
items); it may not be mentioned by an assignment,
return, call statement, array write to another
collection, mutating builtin (AAdd/ASize/AIns/ADel/
AFill and the sub forms, on itself or with itself as
the value), or a local/static initializer, at any
nesting depth (if / while / for / nested for each /
for-each-multi recurse). The rejection text stays with
the caller; this span only classifies. Splitting
`print_ok` from the statement match would scatter the
borrowed-array rules across files; the whole-body
inputs are already exactly the caller's.

## Move

The 47 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/foreach_barr_lv_ok_dispatch.rs` (130 lines with
header): `pub(crate) fn foreach_barr_lv_ok_dispatch(...)`
with the original one-line signature. Zero exempt lines:
no blank lines, no column-0 lines, no backslash-ending
lines, no odd-quote lines, no raw or multiline string
literals. Inverse check 0 of 47 different, in move283.py
before writing hbc.rs. `hbc.rs` keeps the
`foreach_barr_lv_ok` wrapper (signature intact, one
delegating line, 3 lines total) under its original doc
comment, so the call site resolves exactly as before.
`mod foreach_barr_lv_ok_dispatch;` after
`mod foreach_coll_untouched_dispatch;`. hbc.rs 11,363 ->
11,318 (-45 net: -46 for the span, +1 for the mod line);
foreach_barr_lv_ok 49 -> 3. Module and fn share the
name, so the caller qualifies to the module path
(round-200 precedent). Header carries no hbc.rs line
numbers.

Equivalence: every arm runs in the original order exactly
once; nothing is evaluated in the caller beyond passing
the same slice and name. There is no return, break or
continue anywhere in the span; the two nested helpers
(`mentions`, `print_ok`) ride along and stay local. The
three recursive calls resolve to the wrapper in hbc.rs
via `super::`, which forwards with the same arguments,
so recursion depth and evaluation order are unchanged.
The closures in the body capture only the parameters.
No thread-locals or statics are touched: the predicate
is pure. Free names via `super::`: types `Expr` and
`Stmt`, helper `is_builtin`, and the wrapper
`foreach_barr_lv_ok`.

## Verification

Evidence in `~/workspace/hr-gate283/` (before-tree,
hbc-before, move283.py, probe283.py, gate283.sh,
bytecheck283.sh, labels283.py, logs).

- Build release OK, full rebuild via `touch src/*.rs`
  before and after: 9 warnings both, warning lists
  identical.
- `cargo test --release` 142/142.
- Coverage: 1,516 probes (28 new p283 + 1,488 controls
  from round 282), PASS before and after in both modes,
  logs byte-identical; output trees 4,294 files per side
  excluding `.bin`/`.exe`/`.stdout`, 0 differences. The
  new probes exercise the moved predicate over
  `a[1, 2]` of a four-level root: 7 run probes (element
  reads with len/ValType, write-through visible in the
  collection afterwards, nested if/while/for, nested
  for each, for-each-multi, AAdd/element-set on another
  array, ASize on another array) with `chr(92)` markers
  and exact stdout, and 21 reject probes (assign element,
  print whole/arithmetic/len-arithmetic/self-index,
  user call in print and as statement, return, AAdd and
  ASize on the variable, AAdd of its element into
  another array, element set of another array from its
  element and indexed by len(x), local initializer,
  comparison via iif, index compound, and if/while/for/
  nested-foreach/for-each-multi nesting), each pinning
  the specific "borrows an element array from the
  collection" text, not the shared exit path. Probe
  shapes the checker rejects before this predicate runs
  (whole-array assignment, AIns/ADel/AFill on the
  variable, seq/set forms) were dropped, not pinned to
  the wrong error.
- Assembler-identity gate: 2,103 programs (round-282 list
  of 2,075 + 28 p283), 0 differences in both modes;
  1,453 with `.s` instrument, 1,463 normal. Output trees
  compared file by file excluding `.bin`/`.exe`/`.stdout`:
  5,659 files per side instrument, 5,669 normal, 0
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
- Remote `35607da` at start, `3118f8e` at end (moved
  during the round), both by ls-remote. No commit, push,
  rebase or merge.

## Next

Round 284 candidate: `object_dyn_slots` whole body
(57 lines, re-measured; one production call site plus
unit tests in hbc.rs), then `discover_root_params` 57
(thread-local side effects to audit). Pending big spans:
`real_main` 393 (non-self-referential span),
`check_stmts` 935 (enum-observe), `emit_asm_inner`
3,357 (separable sub-span study).
