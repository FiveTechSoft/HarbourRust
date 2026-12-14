# HBC split round 297: emit_class_runtime whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e). No
commit, no push, no rebase/merge. The round
chain resumed from 297 after the 292-296
push was confirmed in remote; this round
accumulates uncommitted on 1ae914e.

## Study and choice

Re-measured on the current tree:
emit_class_runtime, lower_dyn_send and
bare_local_stores_only each 43 (one-line
signature, 41-line body, closing brace);
real_main 407, check_stmts 970 and
emit_asm_inner 3,379 remain pending. Took
emit_class_runtime whole-body: it is the
cleanest of the three -- no return, no
break, one production call site, no
recursion, no closures, no nested fn.
lower_dyn_send has several early returns, a
recursive nested const_name fn and its
caller in type_expr_blocklit_hashlit;
bare_local_stores_only has several early
returns and a recursive nested walk.

Audit: the single continue sits inside the
first for loop (classes without DATA INIT
get no init fn) and moves with it. One
production call site, in emit_asm_inner
guarded by nclasses > 0; hbc.rs keeps the
3-line wrapper with signature intact, so the
caller is unchanged. The three thread-local
declarations (CLASSES, THREADS, DATA_OBJ)
stay in hbc.rs; the body reads CLASSES once,
THREADS twice and DATA_OBJ once, in the
original order, via super::.

The span emits the class runtime for every
registered class: one hrobj_init_<i> per
class with DATA INIT values (each value via
cg_data_value, stored at its flat 16-byte
slot), then per class the
.Lclsname/.Lclsupper strings, the .Lclsmt
method table when slots exist, and the
hrobj_desc_<i> descriptor (parent descriptor
or 0, own_start/ndatas, slot count, method
table or 0, init fn or 0, plus a lock quad
under THREADS); finally the object runtime
blob selected by (THREADS, Windows target)
-- method_results::runtime() instead when
that profile is active on Linux -- patched
for object-valued DATA slots when DATA_OBJ
is non-empty, and a closing .text re-entry.
Free names via super::: types Sig and
Target, fns cg_data_value and
hrobj_blob_object_slots, modules
method_results and timestamp, consts
HROBJ_BLOB, HROBJ_BLOB_MT, HROBJ_BLOB_WIN
and HROBJ_BLOB_MT_WIN, and the three
thread-locals above.

## Move

Whole body (41 lines; span 43) to new
src/emit_class_runtime_dispatch.rs (133
lines incl. header); hbc.rs keeps the 3-line
wrapper with signature intact plus one mod
line. hbc.rs 10,975 -> 10,936 (-39 net);
emit_class_runtime 43 -> 3. Verbatim modulo
uniform 4-space dedent, 0 exempt lines (no
blank, column-0, backslash-ending,
odd-quote or raw-string lines), inverse
check 0/41 different before writing hbc.rs
(move297.py/move297.log in
~/workspace/hr-gate297/).

## Verification (all measured, gate in ~/workspace/hr-gate297/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force and
  syntactic) before and after; template
  multiset before/after identical (554
  templates, 1,592 occurrences by the
  labels297.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (6,301 lines):
  1,845 probes = 14 new p297
  emit_class_runtime probes (11 run: init,
  inherit, plain, mix, two, ctor,
  onlymethod, exprinit, override, three,
  noclass; 3 reject: objdata, orphan,
  multi; markers are the hrobj_init_/
  hrobj_desc_ definitions, .Lclsname/
  .Lclsmt templates and the parent/init/
  method-table quads) + 1,831 controls.
- Assembler-identity gate 2,710 programs
  (the round-296 list of 2,696 + 14 p297
  absolute paths), 0 differences in both
  modes (1,854 .s instrument, 1,864 normal,
  each +11 exactly for the new run probes
  over round 296's 1,843 / 1,853; gate trees
  9,984 / 9,994 files per side, 0 diffs
  excluding .stdout).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  2,010 rows true); normal 2009/2010
  (header false, 2,015 lines, 2,009 rows
  true, only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 184447a at round
start (remote-start.log), 184447a at round
end (remote-end.log) -- it did not move
during the round. No rebase/merge in the
round; nothing upstream was reverted.

Accumulated patch on 1ae914e after round
297: 3 git status entries = 1 modified
(src/hbc.rs, 10,936 lines; diff 2
insertions, 41 deletions) + 1 new dispatch
module (src/emit_class_runtime_dispatch.rs)
+ this note. No commit, no push; the next
push happens when Antonio asks directly in
chat, after rebase over the then-current
remote main and full re-verification.

## Next

Re-measure first; the next whole-body
candidates seen this round are lower_dyn_send
and bare_local_stores_only, each 43 (both
with early returns and a recursive nested
fn); real_main 407, check_stmts 970
(enum-observe) and emit_asm_inner 3,379
remain pending.
