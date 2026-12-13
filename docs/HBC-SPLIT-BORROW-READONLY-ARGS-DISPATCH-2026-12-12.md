# HBC split round 286: borrow_readonly_args whole body (2026-12-12)

Local only, on 38da628 (push-prep4). No commit, no push, no rebase/merge.

## Study and choice

Re-measured on the current tree: borrow_readonly_args 54,
narrow_bare_date_locals 54, propagate_switch_local 51,
rewrite_field_stmts 51, mark_dynplus_rec 50,
prepare_variadic_headers 50, real_main 393, check_stmts 935,
emit_asm_inner 3,357.

Chose borrow_readonly_args over the same-sized
narrow_bare_date_locals: no return/break, one continue internal to
its own rewrite loop (skips INIT callers), no thread-locals or
statics (the read-only map, duplicate set and per-caller declaration
sets are body locals), closures capture only body locals/params.
narrow_bare_date_locals carries an early return, two thread-local
profile gates and nested helpers, so it goes later. One production
call site (real_main_prepare via super::, gated on the BORROW-1
retry mark); no unit test calls it directly.

## Move

Whole body (52 lines; span 54) to new
src/borrow_readonly_args_dispatch.rs (129 lines incl. header);
hbc.rs keeps the 3-line wrapper with signature intact plus one mod
line. hbc.rs 11,212 -> 11,162 (-50 net); borrow_readonly_args
54 -> 3. Verbatim modulo uniform 4-space dedent, 0 exempt lines
(no blank/col0/backslash-end/odd-quote/raw), inverse check
0/52 different before writing hbc.rs (move286.py).

## Verification (all measured, gate in ~/workspace/hr-gate286/)

- Build release OK (touch src/*.rs full rebuild), 9 warnings
  before and after, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B byte-exact
  in both modes.
- Label audit 539 templates / 1,600 occurrences / 0 collisions
  before and after; multiset 539/1,547 identical.
- Coverage 1,582 probes (22 new p286 BORROW-1 retry probes,
  14 run + 8 reject, + 1,560 controls) PASS before/after in both
  modes, logs byte-identical.
- Assembler gate 2,169 programs (2,147 + 22 p286) 0 differences
  in both modes (1,493 with .s instrument, 1,503 normal; output
  trees 8,000/8,010 files per side excl. .stdout, 0 diffs).
- Manifest instrument 2010/2010 (header instrument true,
  results.tsv 2,015 lines, 2,010 rows true); normal 2009/2010
  (header false, 2,015 lines, only t230_registry_guard false).

Note: the first verify run was interrupted mid-gate (concurrent
rerun killed, tree verified intact at 11,162); gate, probe-after
and both manifests were re-executed cleanly from scratch.

## Remote

Moved again during the round: 40b5e37 at start (ls-remote),
bcf16f5 mid-round, f1ca89e at end (ls-remote). No rebase, merge,
commit or push; the local patch stays on 38da628. The rebase over
the then-current remote main belongs to the push, when Antonio
asks directly in chat.

## State and next

On 38da628 uncommitted: 1 modified (src/hbc.rs) + 8 modules +
9 notes (18 git status entries, incl. this note).
Next candidate: narrow_bare_date_locals 54 whole-body (early
return + thread-local gates to audit), then
propagate_switch_local/rewrite_field_stmts 51,
mark_dynplus_rec/prepare_variadic_headers 50; real_main 393,
check_stmts 935 (enum-observe), emit_asm_inner 3,357 pending.
