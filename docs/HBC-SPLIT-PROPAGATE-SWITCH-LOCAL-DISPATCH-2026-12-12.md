# HBC split round 288: propagate_switch_local whole body (2026-12-12)

Local only, on 38da628 (push-prep4). No commit, no push, no rebase/merge.

## Study and choice

Re-measured on the current tree: propagate_switch_local 51,
rewrite_field_stmts 51, mark_dynplus_rec 50,
prepare_variadic_headers 50, real_main 393, check_stmts 935,
emit_asm_inner 3,357.

Took propagate_switch_local whole-body over the same-sized
rewrite_field_stmts (which reads the FIELD_MAP thread-local and
hb_rdd() and recurses). Audit: no return; the single break ends
the body's own scan loop after the first propagation; the four
continues are internal to that loop (the two let-else pattern
guards, the name/'&' guard and the read-only audit guard); the
nested scalar/read_only helpers ride along; the closure passed
to visit_stmts_mut captures only the body locals name and value.
No thread-locals or statics touched; free names are only the
Expr/Stmt types and visit_stmts_mut. One production call site
(real_main_prepare via super::); no unit test calls it directly.

## Move

Whole body (49 lines; span 51) to new
src/propagate_switch_local_dispatch.rs (136 lines incl. header);
hbc.rs keeps the 3-line wrapper with signature intact plus one
mod line. hbc.rs 11,112 -> 11,065 (-47 net);
propagate_switch_local 51 -> 3. Verbatim modulo uniform
4-space dedent, 0 exempt lines (no blank/col0/backslash-end/
odd-quote/raw), inverse check 0/49 different before writing
hbc.rs (move288.py).

## Verification (all measured, gate in ~/workspace/hr-gate288/)

- Build release OK (touch src/*.rs full rebuild), 9 warnings
  before and after, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B / t1534 26 B byte-exact
  in both modes.
- Label audit 539 templates / 1,600 occurrences / 0 collisions
  before and after; multiset 539/1,547 identical.
- Coverage 1,629 probes (24 new p288 switch-local propagation
  probes, 16 run + 8 reject, + 1,605 controls) PASS before/after
  in both modes, logs byte-identical, output trees identical
  (6,848 files per side). New probes cover basic/otherwise hits,
  second and repeated stores with the in-force literal, two
  switches, prefix scalar print and prefix switch on the integer
  value, independent PRIVATE prefix setup, nested switch, EXIT
  arm, concatenation of the propagated literal, integer CASE,
  empty-string literal, propagation in a second function, and
  the non-propagating string-local and bare-local controls;
  rejects for '&' in the literal, a call after the switch, a
  call in the prefix, an assignment inside an arm, a WHILE
  after, a later integer store, a prefix integer store and a
  same-name PRIVATE. Markers are hbc_pstrt/hbc_strcat/
  hbc_freestr call counts inside the main (or helper288)
  segment; the run probes only compile because the propagation
  removes the string store to the integer local, which is what
  the reject probes show failing closed.
- Assembler gate 2,216 programs (2,192 + 24 p288, absolute
  paths) 0 differences in both modes (1,525 with .s instrument,
  1,535 normal, each exactly +16 run probes over round 287;
  output trees 5,957/5,967 files per side excl. .stdout,
  0 diffs).
- Manifest instrument 2010/2010 (header instrument true,
  results.tsv 2,015 lines, 2,010 rows true); normal 2009/2010
  (header false, 2,015 lines, only t230_registry_guard false).

## Remote

Moved again during the round: cc18d52 at start (ls-remote),
c4cb3e2 at end (ls-remote). No rebase, merge, commit or push;
the local patch stays on 38da628. The rebase over the
then-current remote main belongs to the push, when Antonio
asks directly in chat.

## State and next

On 38da628 uncommitted: 1 modified (src/hbc.rs) + 10 modules +
11 notes (22 git status entries, incl. this note).
Next candidate: rewrite_field_stmts 51 whole-body, then
mark_dynplus_rec/prepare_variadic_headers 50; real_main 393,
check_stmts 935 (enum-observe), emit_asm_inner 3,357 pending.
