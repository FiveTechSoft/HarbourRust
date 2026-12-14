# HBC split round 305: cg_hb_at whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e) plus
the uncommitted rounds 297-304 patch. No
commit, no push, no rebase/merge. This
round accumulates uncommitted on 1ae914e.

## Census and choice

Re-measured on the current tree (after
round 304, hbc.rs 10,673 lines): the
pending giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 407. Below
them the largest whole bodies are
cg_round_discard_arg and cg_hb_at at 39
lines each, then fd1_floaty 38
(census305.py / census305.log in
~/workspace/hr-gate305/; real_main
measured by brace span, the census
script's string handling skips it).

Took cg_hb_at whole-body, over the tied
cg_round_discard_arg, because it is the
cleaner separable body: no return, break
or continue (the one "break" in the span
is the break-only-pad comment), no nested
fn, no closures, no recursion and no
thread-locals or statics read or written
directly (fresh_lbl keeps its atomic
counter in hbc.rs, called once for the
guard label and once per dyn-string check
or scan, in the same order), while
cg_round_discard_arg carries three early
returns and two CLASSES thread-local
reads. hbc.rs keeps a 3-line wrapper with
the signature intact, so the 2 external
call sites (the hb_rat and hb_at arms in
cg_num_at_builtins) keep calling the
wrapper unchanged. Free names via super:::
types Expr, CgLocal, Sig, Target and Ty,
fn fresh_lbl, and modules cg_value and
expr_ty.

The effect is directly probeable: HB_AT /
HB_RAT bounded byte search evaluating
left to right, both strings retained as
owned copies before the bounds can call
user code, a sequence catch pad freeing
the copies on unwind (forward chooses the
break-only pad when no error pad is
active, reverse always pushes the error
pad), forward start/end clipping
(.Lhbat_start/end/miss/done) vs reverse
start clamping and last-start capping
(.Lhbrat_start/miss/done), NIL bounds
defaulting to 1 / haystack length, the
dyn readonly-iterator string check
(.Lhbat_string) and owned-temp release
after copying. The checker admits
computed operands only for HB_AT; HB_RAT
requires literal/local strings and plain
bounds, so its computed-operand reject is
pinned too.

## Move

Whole body (37 lines; span 39) to new
src/cg_hb_at_dispatch.rs (131 lines incl.
header); hbc.rs keeps the 3-line wrapper
with signature intact plus one mod line.
hbc.rs 10,673 -> 10,638 (-35 net);
cg_hb_at 39 -> 3. Verbatim modulo uniform
4-space dedent, 1 exempt line (the blank
line closing the body, which dedents to
itself; no column-0, backslash-ending,
odd-quote or raw-string lines), inverse
check 0/37 different before writing
hbc.rs (move305.py / move305.log in
~/workspace/hr-gate305/).

## Verification (all measured, gate in ~/workspace/hr-gate305/)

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
  labels305.py count; the .Lhbat_/.Lhbrat_
  templates moved with the body, so no
  count change).
- Coverage PASS before and after in both
  modes, logs byte-identical (6,949 lines):
  2,033 probes = 26 new p305 probes (20 run
  at-basic, at-start, at-end, at-nil,
  at-var, at-own, at-mut, at-seq,
  at-dyniter, at-two, at-nested-seq,
  at-nul, at-long, at-utf8, rat-basic,
  rat-start, rat-end, rat-nil, rat-var,
  rat-seq; 6 reject at-count, at-type,
  at-bound, rat-count, rat-computed,
  rat-bound; markers are the .Lhbat_eval /
  catch / exit / invoke / errorpad /
  padready / start / end / miss / done,
  .Lhbrat_start / miss / done,
  .Lhbat_skip and .Lhbat_string label
  counts, the call hbc_at / hbc_rat /
  hbc_seq_push_bo counts, plus exact
  stdout and rc) + 2,007 controls.
- Assembler-identity gate 2,899 programs
  (the round-304 list of 2,873 + 26 p305
  absolute paths), 0 differences in both
  modes (1,990 .s instrument, 2,002 normal,
  +20 / +20 exactly for the new run probes
  over round 304's 1,970 / 1,982; gate trees
  7,788 / 7,800 files per side excluding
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
305: 19 git status entries = 1 modified
(src/hbc.rs, 10,638 lines; diff 18
insertions, 355 deletions) + 9 new dispatch
modules (src/emit_class_runtime_dispatch.rs,
src/lower_dyn_send_dispatch.rs,
src/bare_local_stores_only_dispatch.rs,
src/foreach_string_body_safe_m_dispatch.rs,
src/gtstd_terminal_boundaries_dispatch.rs,
src/discard_main_return_values_dispatch.rs,
src/cg_expr_dispatch.rs,
src/emit_sarr_desc_dispatch.rs,
src/cg_hb_at_dispatch.rs) + 9 notes
(rounds 297, 298, 299, 300, 301, 302, 303,
304 and this one). No commit, no push; the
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
at 39 lines, then fd1_floaty 38.
