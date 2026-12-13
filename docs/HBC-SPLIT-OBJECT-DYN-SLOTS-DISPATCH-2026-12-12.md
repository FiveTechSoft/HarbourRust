# HBC split, round 284 (2026-12-12): object_dyn_slots_dispatch

Local only, uncommitted on `push-prep4` / `38da628` (rounds
226-277 pushed; the rounds 278-283 patch was already
accumulated uncommitted on top). Remote verified by
ls-remote at start of the round: `3118f8e`. Remote verified
again at the end: `784e4d7` — it moved again during this
round (fourth move in four rounds). No rebase, merge,
commit or push; nothing of the remote reverted. The local
patch stays on `38da628`; the rebase over the then-current
remote main (now `784e4d7` or later) and full
re-verification belong to the push, when Antonio asks
directly in chat. README and docs/BASELINE-2026-11-13.md
untouched.

## Choice / design study

Re-measured on the current tree (hbc.rs 11,318 lines):
`real_main` 393, `check_stmts` 935, `emit_asm_inner`
3,357 — the known big spans, still needing a
non-self-referential span, the enum-observe design, and
a separable sub-span study respectively. Whole-body
candidates in the 50-57 line range included
`mark_dynplus_rec` 50, `prepare_variadic_headers` 50,
`propagate_switch_local` 51, `rewrite_field_stmts` 51,
`borrow_readonly_args` 54, `narrow_bare_date_locals` 54,
`object_dyn_slots` 57, `discover_root_params` 57
(thread-local side effects). Chosen, per the round-283
note: the whole `object_dyn_slots` body — the DYNSEND2
widening analysis. A bare local assigned fresh objects
of two unrelated classes (direct `X():New(...)` shapes
only, Seq tails included) keeps the Dyn tagged slot
instead of narrowing to the first class; aliases, calls
and field stores do not count. Scope-aware: each
`Stmt::Local` opens a binding, an assignment charges
its class to the innermost binding of that name, and
bindings are keyed by (name, declaration line); a
same-name same-line collision falls back to never
widened. Every body-owning Stmt variant is walked (If,
While, For, ForEach, ForEachMulti, Switch, Try). Two
production call sites (the `OBJ_DYN_SLOTS` publish in
hbc.rs and `method_results::init` via `super::*`) plus
five calls from the `object_dyn_slots_tests` unit tests
in hbc.rs; the wrapper keeps name and signature exact,
so every caller, the tests included, compiles unchanged
and no test moves. Splitting `walk` from the final
filter would scatter the widening rule across files;
the whole-body input is already exactly the caller's.

## Move

The 55 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/object_dyn_slots_dispatch.rs` (135 lines with
header): `pub(crate) fn object_dyn_slots_dispatch(...)`
with the original one-line signature. Zero exempt lines:
no blank lines, no column-0 lines, no backslash-ending
lines, no odd-quote lines, no raw or multiline string
literals. Inverse check 0 of 55 different, in move284.py
before writing hbc.rs. `hbc.rs` keeps the
`object_dyn_slots` wrapper (signature intact, one
delegating line, 3 lines total) under its original doc
comment, so both production call sites and the unit
tests resolve exactly as before.
`mod object_dyn_slots_dispatch;` after
`mod foreach_barr_lv_ok_dispatch;`. hbc.rs 11,318 ->
11,265 (-53 net: -54 for the span, +1 for the mod line);
object_dyn_slots 57 -> 3. Module and fn share the
name, so the caller qualifies to the module path
(round-200 precedent). Header carries no hbc.rs line
numbers.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same slice. There is no return or continue
in the span, and its one `break` exits the body's own
innermost-scope search loop, so it is internal to the
moved body. The three nested helpers (`fresh_obj_class`,
`block`, `walk`) ride along and stay local; walk/block
recursion is between the nested helpers themselves. The
one closure (the declaration counter passed to
`visit_stmts_ref`) captures only the body's own `decls`
map. No thread-locals or statics are touched directly:
`class_find` and `class_is_a` read the class table
exactly as before, in the same order. Free names via
`super::`: types `Expr` and `Stmt`, helpers
`class_find`, `class_is_a` and `visit_stmts_ref`.

## Verification

Evidence in `~/workspace/hr-gate284/` (before-tree,
hbc-before, move284.py, probe284.py, gate284.sh,
bytecheck284.sh, labels284.py, logs).

- Build release OK, full rebuild via `touch src/*.rs`
  before and after: 9 warnings both, warning lists
  identical.
- `cargo test --release` 142/142 (includes the
  `object_dyn_slots_tests` unit tests calling the
  wrapper).
- Coverage: 1,535 probes (19 new p284 + 1,516 controls
  from round 283), PASS before and after in both modes,
  logs byte-identical; output trees 4,346 files per side
  excluding `.bin`/`.exe`/`.stdout`, 0 differences. The
  new probes exercise the moved analysis: 13 run probes
  (widening via local initializer, plain assignment,
  if/else branch, while, for, do-case and begin-sequence
  bodies, nested-block assignment charging the outer
  binding, sibling bindings of one name staying static,
  mixed widened-plus-static bindings, same-class
  reassignment, related-class (inherit) reassignment
  staying static, NIL release and re-widening) with
  `chr(92)` markers and exact stdout, and 6 reject
  probes (alias assignment pinning the type-mismatch
  text, member read on the widened Dyn slot, scalar
  reassignment of an object-typed local, `Dog:New()`
  var-form, and for-each / switch shapes pinning the
  B1 mixed-method limit). The same-name same-line
  collision and every-body-variant walks are covered by
  the unit tests, which have no `.prg` surface.
- Assembler-identity gate: 2,122 programs (round-283 list
  of 2,103 + 19 p284), 0 differences in both modes;
  1,466 with `.s` instrument, 1,476 normal. Output trees
  compared file by file excluding `.bin`/`.exe`/`.stdout`:
  5,710 files per side instrument, 5,720 normal, 0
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
- Remote `3118f8e` at start, `784e4d7` at end (moved
  during the round), both by ls-remote. No commit, push,
  rebase or merge.

## Next

Round 285 candidate: `discover_root_params` whole body
(57 lines, re-measured; thread-local side effects to
audit), then the other 50-54 whole bodies
(`borrow_readonly_args` / `narrow_bare_date_locals` 54,
`propagate_switch_local` / `rewrite_field_stmts` 51,
`mark_dynplus_rec` / `prepare_variadic_headers` 50).
Pending big spans: `real_main` 393 (non-self-referential
span), `check_stmts` 935 (enum-observe), `emit_asm_inner`
3,357 (separable sub-span study).
