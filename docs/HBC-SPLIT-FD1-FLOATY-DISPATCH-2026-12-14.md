# HBC split round 307: fd1_floaty whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be). No
commit, no push, no rebase/merge. This
round accumulates uncommitted on f1f1a1be
and opens the 307-316 batch.

## Census and choice

Re-measured on the current tree (hbc.rs
10,644 lines): the pending giants are
emit_asm_inner 3,379, check_stmts 970 and
real_main 447 (span to its column-0 close,
re-measured; the census script's string
handling skips it, and the figure carried
from earlier rounds was 407). Below them
the largest whole body is fd1_floaty at 38
lines, then rewrite_field_expr and cg_stmts
tied at 37 (census307.py / census307.log
in ~/workspace/hr-gate307/).

Took fd1_floaty whole-body. It is
separable: a pure text scan returning bool,
so its five early returns (slash / caret /
double-star, macro ampersand or alias
arrow, decimal literal, leading-dot
literal, unknown call) return from the
dispatch fn equivalently; the four
continues stay inside their own for loop;
no break, no closure, no nested fn, no
recursion, no thread-local or static
access. The only free name is the
FD1_NONFLOAT_CALLS constant, whose
declaration stays in hbc.rs and is read via
super::, once, in the same position.
hbc.rs keeps a 3-line wrapper with the
signature intact, so the single external
call site (parse_units_dispatch, setting
FD1_FLOATY from the source text) keeps
calling the wrapper unchanged.

The effect is directly probeable: the scan
decides whether the program has a float
source, which downstream gates accept or
reject (a Dyn value as an array index is
FD2c-rejected exactly when the verdict is
true). Each trigger branch and each guard
(defined function / procedure / class
names, the non-float call list, colon
sends, METHOD declarations) flips that
verdict on its own. Edge guards that cannot
be real code ride in string literals,
because the preprocessor strips comments
before the scan sees the source while
string contents reach it (measured this
round: comment-borne triggers do not flip
the verdict).

## Move

Whole body (36 lines; span 38) to new
src/fd1_floaty_dispatch.rs (112 lines
incl. header); hbc.rs keeps the 3-line
wrapper with signature intact plus one mod
line. hbc.rs 10,644 -> 10,610 (-34 net);
fd1_floaty 38 -> 3. Verbatim modulo uniform
4-space dedent, 0 exempt lines (no blank,
column-0, backslash-ending, odd-quote or
raw-string lines), inverse check 0/36
different before writing hbc.rs
(move307.py / move307.log in
~/workspace/hr-gate307/).

## Verification (all measured, gate in ~/workspace/hr-gate307/)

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
  labels307.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (7,135 lines):
  2,090 probes = 31 new p307 probes (14 run
  base-nonfloat, colon-send-string,
  defined-class-string, defined-function,
  defined-procedure, dot5-ident-neg,
  dot5-underscore-neg, dyn-op-nonfloat,
  keyword-if, method-decl-string,
  nonfloat-len, nonfloat-tab-string,
  nonfloat-upper, unknown-noparen; 17 reject
  amp-string, arrow-string, arrset-nonfloat,
  call-space-string, call-tab-string,
  caret, colon-space-string, decimal,
  decimal-string, div, dot5, dot5-paren,
  method-prefix-neg, powstar, sqrt-real,
  underscore-call, unknown-string; markers
  are the call hbc_alloc / hbc_freestr /
  hbc_float_new / hbc_float_release /
  hbc_dfree counts, hbc_dyn and .Ldyn label
  counts, plus exact stdout and rc, and the
  FD2c / integer-index reject text) +
  2,059 controls.
- Assembler-identity gate 3,028 programs
  (the push-prep8 list of 2,997 + 31 p307
  absolute paths; no program missing on
  disk), 0 differences in both modes (2,086
  .s instrument, 2,098 normal, +14 / +14
  exactly for the new run probes over
  push-prep8's 2,072 / 2,084; gate trees
  8,142 / 8,154 files per side excluding
  .stdout, diff empty).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  2,010 rows, 0 rows false); normal
  2009/2010 (header false, 2,015 lines,
  2,010 rows, only t230_registry_guard
  false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 906d01f7 at
round start (remote-start.log) and
906d01f7 at round end (remote-end.log) --
it did not move during this round. No
rebase/merge in the round; nothing upstream
was reverted.

Accumulated patch on f1f1a1be after round
307: 3 git status entries = 1 modified
(src/hbc.rs, 10,610 lines; diff 2
insertions, 36 deletions) + 1 new dispatch
module (src/fd1_floaty_dispatch.rs) + 1
note (this one). No commit, no push in this
round; the batch continues locally and push
preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round: real_main
447, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole bodies
below them are rewrite_field_expr and
cg_stmts tied at 37 lines, then
validate_persistent and str_dyn_fail_helper
at 36.
