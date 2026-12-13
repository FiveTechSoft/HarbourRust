# HBC split round 289: rewrite_field_stmts whole body (2026-12-12)

Local only, on 38da628 (push-prep4). No commit, no push, no rebase/merge.

## Study and choice

Re-measured on the current tree: rewrite_field_stmts 51,
mark_dynplus_rec 50, prepare_variadic_headers 50, real_main 393,
check_stmts 935, emit_asm_inner 3,357.

Took rewrite_field_stmts whole-body (the round-288 candidate).
Audit: no return, no break; the two continues are internal to
the body's own statement loop (skip the generic dispatch after
a field-store rewrite). No closures defined; the FIELD_MAP
closure captures only the body local id. The body recurses on
nested statement lists (IF/WHILE/FOR/FOR EACH/FOR EACH multi/
SWITCH/TRY arms); those calls resolve to the hbc.rs wrapper via
super::, exactly as the production caller does. One production
call site (real_main_prepare via super::, gated on FIELD
declarations or DBF use in the program); no unit test calls it
directly.

Thread-local audit: FIELD_MAP is only read here (one .with
lookup per assignment statement); its declaration stays in
hbc.rs because rewrite_field_expr also reads it and
real_main_prepare writes it per function before the call, so
the users do not all move together (lessons 30/285/287). It is
read via super:: in the same order, once per assignment,
exactly as before. hb_rdd() is likewise read via super:: (a
Cell get on HB_RDD), once per statement not already rewritten
as a field store, as before. Free names via super::: types
Expr and Stmt, fns hb_rdd, rewrite_field_expr and
rewrite_field_stmts (the recursion, via the wrapper), and
thread-local FIELD_MAP.

The --harbour-rdd bare-assignment branch (dbffieldput with the
bare marker) needs --harbour-rdd (Windows + Harbour 3.2) and is
not exercisable on Linux (round-80 lesson); the probes cover
the Linux-reachable paths and this note records the rest.

## Move

Whole body (49 lines; span 51) to new
src/rewrite_field_stmts_dispatch.rs (155 lines incl. header);
hbc.rs keeps the 3-line wrapper with signature intact plus one
mod line. hbc.rs 11,065 -> 11,018 (-47 net);
rewrite_field_stmts 51 -> 3. Verbatim modulo uniform 4-space
dedent, 0 exempt lines (no blank/col0/backslash-end/odd-quote/
raw), inverse check 0/49 different before writing hbc.rs
(move289.py).

## Verification (all measured, gate in ~/workspace/hr-gate289/)

- Build release OK (touch src/*.rs full rebuild), 9 warnings
  before and after, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B byte-exact
  in both modes.
- Label audit 539 templates / 1,600 occurrences / 0 collisions
  before and after; multiset 539/1,547 identical.
- Coverage 1,653 probes (24 new p289 FIELD/DBF statement-
  rewrite probes, 18 run + 6 reject, + 1,629 controls) PASS
  before/after in both modes, logs byte-identical, output
  trees identical (4,637 files per side excl.
  .bin/.exe/.stdout/.dbf). New probes create their own DBF at
  run time and cover FIELD assignment/read (plain and IN
  alias), assignment inside IF/ELSE, WHILE, FOR, FOR EACH,
  SWITCH arms/OTHERWISE and BEGIN SEQUENCE/RECOVER recursion,
  print/call-arg/PRIVATE/array/hash expression positions,
  declared-local and codeblock-parameter shadowing (no
  rewrite), bare undeclared field read under DBF use without
  FIELD, a second function with its own FIELD read in RETURN,
  and nested RHS field reads; rejects for FIELD/LOCAL
  conflict, duplicate FIELD, bare undeclared assignment under
  DBF use, FIELD after executable statement, nested FIELD and
  undefined variable without DBF use. Markers are
  hrdbf_app_fieldput/hrdbf_app_get call counts (the
  dbffieldput/dbffieldref lowerings), not shared with sibling
  rewrites.
- Assembler-identity gate 2,240 programs (2,216 + 24 p289
  absolute paths), 0 differences in both modes (1,543 .s
  instrument, 1,553 normal, each +18 exactly = the run
  probes; gate trees 6,023/6,033 files per side excl.
  .stdout, 0 diffs).
- Manifest instrument 2010/2010 (header instrument true,
  results.tsv 2,015 lines, 2,010 rows counted true); normal
  2009/2010 (header false, 2,015 lines, only
  t230_registry_guard).

## Remote

Remote HEAD moved again during the round: c4cb3e2 (start) ->
a50c726 (end), both ls-remote. No rebase/merge/commit/push;
the local patch stays on 38da628. On 38da628 uncommitted:
1 modified + 11 modules + 12 notes (24 git status entries
including this note).

## Next candidate

mark_dynplus_rec / prepare_variadic_headers 50 whole-body
(re-measure); real_main 393, check_stmts 935 (enum-observe),
emit_asm_inner 3,357 pending.
