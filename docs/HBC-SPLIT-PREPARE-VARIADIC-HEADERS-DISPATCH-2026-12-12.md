# HBC split round 290: prepare_variadic_headers whole body (2026-12-12)

Local only, on 38da628 (push-prep4). No commit, no push, no rebase/merge.

## Study and choice

Re-measured on the current tree: prepare_variadic_headers 50,
mark_dynplus_rec 50, real_main 393, check_stmts 935,
emit_asm_inner 3,357.

Took prepare_variadic_headers whole-body (one of the two
round-289 candidates). Chosen over mark_dynplus_rec: one
production call site and one thread-local here, against a
recursive walk with speculative type_expr calls and two
thread-locals (DYNPLUS_NODES, DBF_USED) there; both are
whole-body separable, so the quieter audit goes first.
Audit: five returns, all the function's own early exits
(empty arities, the four named rejections), moving with the
whole body; no break; the one continue is internal to the
nested snapshots helper's own statement loop, and that
helper rides along verbatim. The visit closures capture
only body locals (bad, arities, snapshot). The body does
not recurse. One production call site (real_main_prepare
via super::, passing the ordinary-Linux gate computed
there); no unit test calls it directly.

Thread-local audit: VARIADIC_HEADERS is only read here (one
.with clone at entry); its declaration stays in hbc.rs
because function_body writes it, parse_units_dispatch
clears it, and static_eval, type_expr_call_sigtail and
real_main also read it, so the users do not all move
together (lessons 30/285/287/289). It is read via super::
in the same order, once, exactly as before. Free names via
super::: types Expr, Prog and Stmt, fn visit_stmts_ref,
and thread-local VARIADIC_HEADERS.

The non-Linux and macro gates arrive as the caller's
ordinary_linux flag, so the probes cover the
Linux-reachable rejections (classes, codeblocks, thread
starts, arity over 64, snapshot lowering over user
PCount/hb_PValue overrides, late/assigned hb_AParams) and
this note records the rest.

## Move

Whole body (48 lines; span 50) to new
src/prepare_variadic_headers_dispatch.rs (157 lines incl.
header); hbc.rs keeps the 3-line wrapper with signature
intact plus one mod line. hbc.rs 11,018 -> 10,972 (-46 net);
prepare_variadic_headers 50 -> 3. Verbatim modulo uniform
4-space dedent, 0 exempt lines (no blank/col0/backslash-end/
odd-quote/raw), inverse check 0/48 different before writing
hbc.rs (move290.py).

## Verification (all measured, gate in ~/workspace/hr-gate290/)

- Build release OK (touch src/*.rs full rebuild), 9 warnings
  before and after, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B byte-exact
  in both modes.
- Label audit 539 templates / 1,600 occurrences / 0 collisions
  before and after; multiset 539/1,547 identical.
- Coverage 1,681 probes (28 new p290 variadic-header probes,
  20 run + 8 reject, + 1,653 controls) PASS before/after in
  both modes, logs byte-identical (5,737 lines each). New
  probes cover PCount at 0/1/3 args, named-plus-ellipsis
  headers with hb_PValue past the end, mixed-type extras
  read back by position, hb_AParams snapshot lowering
  (plain, mixed, empty, escaping return, recursive,
  mutation-after-snapshot, after other LOCALs, with a
  STATIC), user hb_AParams override (no lowering), user
  PCount without snapshot, two variadic functions with
  different arities, widest-call slot padding, recursion,
  unused variadic header, uninspected extras, argument
  evaluation order and owned-string extras; rejects for
  65 direct args, codeblock present, hb_threadStart,
  class present, snapshot over overridden PCount and over
  overridden hb_PValue, late LOCAL hb_AParams and assigned
  hb_AParams. Markers are hbc_aadd/hbc_vaadd call counts
  (1 exactly when the snapshot lowering fires, 0 for the
  user override and non-snapshot probes) plus hbc_fn_f290
  call counts, not shared with sibling rewrites.
- Assembler-identity gate 2,268 programs (2,240 + 28 p290
  absolute paths), 0 differences in both modes (1,563 .s
  instrument, 1,573 normal, each +20 exactly = the run
  probes; gate trees 6,099/6,109 files per side excl.
  .bin/.exe/.stdout/.dbf, 0 diffs).
- Manifest instrument 2010/2010 (header instrument true,
  results.tsv 2,015 lines, 2,010 rows counted true); normal
  2009/2010 (header false, 2,015 lines, only
  t230_registry_guard).

## Remote

Remote HEAD moved again during the round: a50c726 (start) ->
0bdf5bc (end), both ls-remote. No rebase/merge/commit/push;
the local patch stays on 38da628. On 38da628 uncommitted:
1 modified + 12 modules + 13 notes (26 git status entries
including this note).

## Next candidate

mark_dynplus_rec 50 whole-body (re-measure); real_main 393,
check_stmts 935 (enum-observe), emit_asm_inner 3,357 pending.
