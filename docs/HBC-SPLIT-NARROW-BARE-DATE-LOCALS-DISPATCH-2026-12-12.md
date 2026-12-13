# HBC split round 287: narrow_bare_date_locals whole body (2026-12-12)

Local only, on 38da628 (push-prep4). No commit, no push, no rebase/merge.

## Study and choice

Re-measured on the current tree: narrow_bare_date_locals 54,
propagate_switch_local 51, rewrite_field_stmts 51,
mark_dynplus_rec 50, prepare_variadic_headers 50,
real_main 393, check_stmts 935, emit_asm_inner 3,357.

Took the round-286 candidate narrow_bare_date_locals whole-body.
Audit: the early return is the function's own (the whole body
moves, so it returns from the same logical function); the other
two returns are inside the nested date_producer/first_store
helpers, which ride along; no break; three continues internal
to the body's own loops (print-item scan, local scan, date-input
arm); closures capture only body locals (byrefs, name,
date_input). Thread-locals: the body only reads the
DECIMAL_LOCAL_PROFILE and MACRO_CONTEXT profile gates in the
early return; both declarations stay in hbc.rs (many users do
not move together, lessons 30/285) and are read via super:: in
the same order, exactly once. One production call site
(real_main_prepare via super::); no unit test calls it directly.

## Move

Whole body (52 lines; span 54) to new
src/narrow_bare_date_locals_dispatch.rs (143 lines incl. header);
hbc.rs keeps the 3-line wrapper with signature intact plus one
mod line. hbc.rs 11,162 -> 11,112 (-50 net);
narrow_bare_date_locals 54 -> 3. Verbatim modulo uniform
4-space dedent, 0 exempt lines (no blank/col0/backslash-end/
odd-quote/raw), inverse check 0/52 different before writing
hbc.rs (move287.py).

## Verification (all measured, gate in ~/workspace/hr-gate287/)

- Build release OK (touch src/*.rs full rebuild), 9 warnings
  before and after, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B byte-exact
  in both modes.
- Label audit 539 templates / 1,600 occurrences / 0 collisions
  before and after; multiset 539/1,547 identical.
- Coverage 1,605 probes (23 new p287 bare-date narrowing probes,
  16 run + 7 reject, + 1,582 controls) PASS before/after in both
  modes, logs byte-identical, output trees identical. New probes
  cover SToD/CToD/hb_SToD/Date() first stores, date +/- integer,
  known-local chains, print-item assignment, date-input string
  narrowing (CToD argument, SET DATE FORMAT, Set(4, ..)),
  explicit NIL, a second function, and rejects for later
  non-Date store, read-before-store, conditional first store,
  self-mention, byref, date-input type change and reverse chain;
  marker call hbc_stod counts the SToD("") initializer the
  narrowing inserts.
- Assembler gate 2,192 programs (2,169 + 23 p287) 0 differences
  in both modes (1,509 with .s instrument, 1,519 normal; output
  trees 5,893/5,903 files per side excl. .stdout, 0 diffs).
  Note: the first gate run listed the p287 probes by relative
  path, so they were absent on both sides; the list was fixed to
  absolute paths and the gate re-run cleanly in both modes
  (the .s counts rose by exactly the 16 run probes).
- Manifest instrument 2010/2010 (header instrument true,
  results.tsv 2,015 lines, 2,010 rows true); normal 2009/2010
  (header false, 2,015 lines, only t230_registry_guard false).

## Remote

Moved again during the round: f1ca89e at start (ls-remote),
cc18d52 at end (ls-remote). No rebase, merge, commit or push;
the local patch stays on 38da628. The rebase over the
then-current remote main belongs to the push, when Antonio
asks directly in chat.

## State and next

On 38da628 uncommitted: 1 modified (src/hbc.rs) + 9 modules +
10 notes (20 git status entries, incl. this note).
Next candidate: propagate_switch_local/rewrite_field_stmts 51
whole-body, then mark_dynplus_rec/prepare_variadic_headers 50;
real_main 393, check_stmts 935 (enum-observe),
emit_asm_inner 3,357 pending.
