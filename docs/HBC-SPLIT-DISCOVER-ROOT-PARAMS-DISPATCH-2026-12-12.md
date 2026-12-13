# HBC split, round 285 (2026-12-12): discover_root_params_dispatch

Local only, uncommitted on `push-prep4` / `38da628` (rounds
226-277 pushed; the rounds 278-284 patch was already
accumulated uncommitted on top). Remote verified by
ls-remote at start of the round: `784e4d7`. Remote verified
again at the end: `40b5e37` — it moved again during this
round (fifth move in five rounds). No rebase, merge,
commit or push; nothing of the remote reverted. The local
patch stays on `38da628`; the rebase over the then-current
remote main (now `40b5e37` or later) and full
re-verification belong to the push, when Antonio asks
directly in chat. README and docs/BASELINE-2026-11-13.md
untouched.

## Choice / design study

Re-measured on the current tree (hbc.rs 11,265 lines):
`real_main` 393, `check_stmts` 935, `emit_asm_inner`
3,357 — the known big spans, still needing a
non-self-referential span, the enum-observe design, and
a separable sub-span study respectively. Whole-body
candidates in the 50-57 line range included
`mark_dynplus_rec` 50, `prepare_variadic_headers` 50,
`propagate_switch_local` 51, `rewrite_field_stmts` 51,
`borrow_readonly_args` 54, `narrow_bare_date_locals` 54,
`discover_root_params` 57. Chosen, per the round-284
note: the whole `discover_root_params` body — the
stable-root propagation. Only NIL-initialized STATIC
storage seeds the category; explicit `@root` arguments
to known functions propagate it to the callee parameter
at that position, to a fixpoint over the call edges the
nested `ex`/`st` walkers collect (every expression and
statement shape they enumerate, including Seq/Bin/Print
nesting and If/While/For/Switch bodies). It publishes
three thread-locals at the end, in order: `ROOT_PARAMS`
(function -> root parameter names), `ROOT_POSITION`
(function -> root argument positions) and
`ROOT_VARIANTS` (the set of (callee, by-ref mask)
variants seen). One production call site
(`real_main_prepare` via `super::`); the wrapper keeps
name and signature exact, so the caller compiles
unchanged. Thread-local audit: the three declarations
stay in hbc.rs — `root_param`/`root_position` and other
modules (`collect_byref_variants`,
`type_expr_call_mutex2`) also read them, so the users
do not all move together (round-30 lesson). The moved
body touches them exactly as before through the
`super::` imports: three whole-map assignments via
`.with`, no reads, same order, same values. Splitting
edge collection or the fixpoint from the publication
would scatter the root category across files; the
whole-body input is already exactly the caller's.

## Move

The 55 body lines moved verbatim modulo a uniform
four-space dedent to new
`src/discover_root_params_dispatch.rs` (141 lines with
header): `pub(crate) fn discover_root_params_dispatch(...)`
with the original one-line signature. Zero exempt lines:
no blank lines, no column-0 lines, no backslash-ending
lines, no odd-quote lines, no raw or multiline string
literals. Inverse check 0 of 55 different, in move285.py
before writing hbc.rs. `hbc.rs` keeps the
`discover_root_params` wrapper (signature intact, one
delegating line, 3 lines total) under its original doc
comment, so the call site resolves exactly as before.
`mod discover_root_params_dispatch;` after
`mod object_dyn_slots_dispatch;`. hbc.rs 11,265 ->
11,212 (-53 net: -54 for the span, +1 for the mod line);
discover_root_params 57 -> 3. Module and fn share the
name, so the caller qualifies to the module path
(round-200 precedent). Header carries no hbc.rs line
numbers.

Equivalence: every statement runs in the original order
exactly once; nothing is evaluated in the caller beyond
passing the same slice. There is no return or continue
in the span, and its one `break` exits the body's own
fixpoint loop when nothing changed, so it is internal
to the moved body. The two nested helpers (`ex`, `st`)
ride along and stay local; their recursion is between
the nested helpers themselves. The closures capture
only the body's own locals (the filter_map/map over
statements and parameters, the find over `fs`, and the
three `.with` setters). The three thread-locals are
written exactly as before via `super::` imports; their
declarations do not move. Free names via `super::`:
types `Expr`, `Func` and `Stmt`, thread-locals
`ROOT_PARAMS`, `ROOT_POSITION` and `ROOT_VARIANTS`.

## Verification

Evidence in `~/workspace/hr-gate285/` (before-tree,
hbc-before, move285.py, probe285.py, gate285.sh,
bytecheck285.sh, labels285.py, logs).

- Build release OK, full rebuild via `touch src/*.rs`
  before and after: 9 warnings both, warning lists
  identical.
- `cargo test --release` 142/142.
- Coverage: 1,560 probes (25 new p285 + 1,535 controls
  from round 284), PASS before and after in both modes,
  logs byte-identical; output trees 4,398 files per side
  excluding `.bin`/`.exe`/`.stdout`, 0 differences. The
  new probes exercise the moved propagation: 13 run
  probes (direct `@root` at position 0 with persistence
  across calls, position 1, transitive chain through a
  middle function, two roots in both orders, calls in
  if/for/while/do-case bodies, Seq, Print, Bin, nested
  call, while/if/switch conditions, Len/ValType on the
  root parameter) with `chr(92)` markers and exact
  stdout, and 12 reject probes (alias, whole-root
  argument, returning the root parameter, comparing it
  to NIL, `@root` inside for-each / begin-sequence /
  array-store value, unknown callee, root past the
  parameter list, one callee discovered at two
  positions pinning the `@persistent-root` requirement,
  `@` on a local array, `@` on a non-NIL static).
- Assembler-identity gate: 2,147 programs (round-284 list
  of 2,122 + 25 p285), 0 differences in both modes;
  1,479 with `.s` instrument, 1,489 normal. Output trees
  compared file by file excluding `.bin`/`.exe`/`.stdout`:
  5,773 files per side instrument, 5,783 normal, 0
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
- Remote `784e4d7` at start, `40b5e37` at end (moved
  during the round), both by ls-remote. No commit, push,
  rebase or merge.

## Next

Round 286 candidate: `borrow_readonly_args` or
`narrow_bare_date_locals` whole body (54 lines each,
re-measured), then `propagate_switch_local` /
`rewrite_field_stmts` 51, `mark_dynplus_rec` /
`prepare_variadic_headers` 50. Pending big spans:
`real_main` 393 (non-self-referential span),
`check_stmts` 935 (enum-observe), `emit_asm_inner`
3,357 (separable sub-span study).
