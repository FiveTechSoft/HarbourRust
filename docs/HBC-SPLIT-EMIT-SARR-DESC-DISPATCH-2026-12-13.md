# HBC split round 304: emit_sarr_desc whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e) plus
the uncommitted rounds 297-303 patch. No
commit, no push, no rebase/merge. This
round accumulates uncommitted on 1ae914e.

## Census and choice

Re-measured on the current tree (after
round 303, hbc.rs 10,709 lines): the
pending giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 407. Below
them the largest whole body is
emit_sarr_desc at 40 lines, then
cg_round_discard_arg / cg_hb_at 39 and
fd1_floaty 38 (census304.py /
census304.log in ~/workspace/hr-gate304/;
real_main measured by brace span, the
census script's string handling skips it).

Took emit_sarr_desc whole-body. It is
separable by the whole-body pattern:
hbc.rs keeps a 3-line wrapper with the
signature intact, so the 3 external call
sites (the module-static array init in
hbc.rs, the shared-array rebuild in
cg_stmt_assign, and
shared_local::emit_literal) keep calling
the wrapper unchanged, and the 1
recursive child-array call resolves via
super::emit_sarr_desc to that same
wrapper (precedent aview_expr_safe /
foreach_string_body_safe_m / cg_expr).
The effect is directly probeable: one
.Lsarrd descriptor per array literal
(recursion adds one per nested child,
DArrNew an empty one), cell tags 0 int /
1 nil / 3 logical / 4 string (with a
.Lsarrs length pair) / 16 child / 105
float (.Lsarrf bits+meta) / 106 date
(.Lsarrdate pair), reached via the
module-static init, the rebuild and the
shared-local routes; float/date/
nested-empty module-static cells are
rejected before this fn is reached.

Audit: no return, break or continue, no
nested fn, no closures, no thread-locals
or statics read or written directly
(fresh_lbl keeps its atomic counter in
hbc.rs, called once per descriptor in
the same order). Free names via super:::
type Expr, fns emit_sarr_desc (recursion)
and fresh_lbl, and module float_lit.

The span emits one descriptor tree per
array literal: string cells point at an
emitted {length, bytes} pair, child
arrays recurse, and the private 105/106
leaves become owned float/scalar-date
runtime cells during build; neither
descriptor tag escapes into cells.

## Move

Whole body (38 lines; span 40) to new
src/emit_sarr_desc_dispatch.rs (128 lines
incl. header); hbc.rs keeps the 3-line
wrapper with signature intact plus one
mod line. hbc.rs 10,709 -> 10,673 (-36
net); emit_sarr_desc 40 -> 3. Verbatim
modulo uniform 4-space dedent, 0 exempt
lines (no blank, column-0,
backslash-ending, odd-quote or raw-string
lines), inverse check 0/38 different
before writing hbc.rs (move304.py /
move304.log in ~/workspace/hr-gate304/).

## Verification (all measured, gate in ~/workspace/hr-gate304/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force
  and syntactic) before and after; template
  multiset before/after identical (554
  templates, 1,592 occurrences by the
  labels304.py count; the .Lsarrd/.Lsarrs/
  .Lsarrf/.Lsarrdate templates moved with
  the body, so no count change).
- Coverage PASS before and after in both
  modes, logs byte-identical (6,857 lines):
  2,007 probes = 22 new p304 probes (18 run
  int, negint, str, strempty, log, nil,
  mix, nested, deep, empty, two, rebuild,
  sharedfloat, shareddate, sharedbigfloat,
  sharednested, sharedmix, nostatic; 4
  reject float, date, nestedempty,
  rebuildfloat; markers are the .Lsarrd /
  .Lsarrs / .Lsarrf / .Lsarrdate label
  counts, the .quad cell-tag counts
  0/1/3/4/16/105/106 and the lea .Lsarrd
  count, plus exact stdout and rc) + 1,985
  controls.
- Assembler-identity gate 2,873 programs
  (the round-303 list of 2,851 + 22 p304
  absolute paths), 0 differences in both
  modes (1,970 .s instrument, 1,982 normal,
  +18 / +18 exactly for the new run probes
  over round 303's 1,952 / 1,964; gate trees
  7,716 / 7,728 files per side excluding
  .stdout, diff empty).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  0 rows false); normal 2009/2010 (header
  false, 2,015 lines, only
  t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 8d9efdd at round
start (remote-start.log) and 8d9efdd at
round end (remote-end.log) -- it did not
move during this round (it had moved
during round 301). No rebase/merge in the
round; nothing upstream was reverted. The
next push must rebase over the
then-current remote main and re-verify in
full.

Accumulated patch on 1ae914e after round
304: 17 git status entries = 1 modified
(src/hbc.rs, 10,673 lines; diff 16
insertions, 318 deletions) + 8 new dispatch
modules (src/emit_class_runtime_dispatch.rs,
src/lower_dyn_send_dispatch.rs,
src/bare_local_stores_only_dispatch.rs,
src/foreach_string_body_safe_m_dispatch.rs,
src/gtstd_terminal_boundaries_dispatch.rs,
src/discard_main_return_values_dispatch.rs,
src/cg_expr_dispatch.rs,
src/emit_sarr_desc_dispatch.rs) + 8 notes
(rounds 297, 298, 299, 300, 301, 302, 303
and this one). No commit, no push; the
next push happens when Antonio asks
directly in chat, after rebase over the
then-current remote main and full
re-verification.

## Next

Re-measure first. The pending spans
re-measured after this round: real_main
407, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them are cg_round_discard_arg
/ cg_hb_at at 39 lines each, then
fd1_floaty 38.
