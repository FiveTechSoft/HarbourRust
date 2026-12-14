# HBC split round 310: str_dyn_fail_helper whole body (2026-12-14)

Local only, on f1f1a1be (push-prep8; rounds
297-306 confirmed pushed as remote main
906d01f7, tree identical to f1f1a1be), with
rounds 307 (fd1_floaty), 308
(rewrite_field_expr) and 309 (cg_stmts)
accumulated uncommitted. No commit, no push,
no rebase/merge. This round accumulates
uncommitted on f1f1a1be in the 307-316 batch.

## Census and choice

Re-measured on the tree after round 309
(hbc.rs 10,544 lines; census310.py /
census310.log in ~/workspace/hr-gate310/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main 447
(span to its column-0 close). Below them
validate_persistent and str_dyn_fail_helper
are tied at 36 lines, then cg_sarr_index
at 35.

Tie choice (round-308 precedent: defer the
larger blast radius): validate_persistent
is the persistent-root escape validator run
over every function, with two nested
recursive fns and eleven free names;
str_dyn_fail_helper is a pure leaf -- one
Copy parameter (Target), a String out, no
side effects, no thread-locals, no
closures, no return/break/continue, no
recursion, three free names (Target,
MACRO_FAIL_WINDOWS, MACRO_FAIL_LINUX, the
constants read once each) -- called from
exactly one site (finalize_trace_dispatch,
when the emitted text contains a call to
the fail writer). It is taken;
validate_persistent is deferred.

What it does: builds the Str(Dyn)
argument-error writer (Harbour BASE/1099
text, then the language frames) as a
relabelled copy of the macro fail writer
for the target, with its exit emptying the
trace and ending through the ordinary
panic tail. The Windows/Linux choice is
the match on target at the top and the
rodata section line; both move verbatim.

Exempt lines: the body ends in a
multi-line format string. Its opening line
is code and dedents; the 23 lines after it
(the assembly text, the two interpolated
slots and the closing line) are string
content and stay byte-identical at their
original columns -- dedenting them would
change the emitted assembly. Four of them
sit at column 0 and two carry an odd quote
count for the same reason (the opening
line is odd-quoted too). No blank,
backslash-ending or raw-string lines
anywhere in the body. hbc.rs keeps a
3-line wrapper with the signature intact,
so the one call site and its import are
untouched; the descriptive comment above
the wrapper stays in hbc.rs.

## Move

Whole body (34 lines; span 36) to new
src/str_dyn_fail_helper_dispatch.rs (146
lines incl. header); hbc.rs 10,544 ->
10,512 (-32 net); str_dyn_fail_helper
36 -> 3. Verbatim modulo uniform 4-space
dedent on the 11 non-exempt lines, 23
exempt string-content lines byte-identical,
inverse check 0/34 different before writing
hbc.rs (move310.py / move310.log in
~/workspace/hr-gate310/).

## Verification (all measured, gate in ~/workspace/hr-gate310/)

- Build release OK before and after (full
  rebuild via touch src/*.rs), 9 warnings
  each, warning lists identical.
- cargo test --release 142/142.
- hello 50 B / t1711 41 B / t1523 73 B /
  t1534 26 B byte-exact in both modes
  (instrument and normal).
- Label audit 553 templates, 1,645
  occurrences, 0 collisions (brute-force
  and syntactic) before and after;
  template multiset before/after
  identical (554 templates, 1,592
  occurrences by the labels310.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (7,450
  lines): 2,174 probes = 25 new p310
  probes (14 run, 5 run-fail, 5 reject,
  1 threadrun; Dyn int/float/width/dec/
  neg/zero/owned/func-result render, two
  sites and reassign call the writer
  twice with the helper emitted once,
  second function, bad string/logical/
  nil/second-fn/reassign run-fail rc 1
  with the BASE/1099 stderr, TRY catches
  instead, typed int/float and no-Str
  emit no helper, typed array/hash/date/
  string and StrZero Dyn reject, threaded
  Str(Dyn) worker. Markers are the
  writer call and definition counts, the
  relabelled fail definition, the sdf
  label-prefix count (29 with the helper,
  0 without), the BASE/1099 ascii line
  and the message label definition, plus
  exact stdout, rc and run-fail stderr;
  all markers mode-invariant, measured
  with the before binary in both modes)
  + 2,149 controls.
- Assembler-identity gate 3,112 programs
  (the round-309 list of 3,087 + 25 p310
  absolute paths; no program missing on
  disk), 0 differences in both modes
  (2,159 .s instrument, 2,172 .s normal;
  +19 / +20 over round 309's 2,140 /
  2,152: the 5 rejects produce no .s, and
  the threadrun probe produces none under
  --instrument).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015
  lines, 2,010 data rows, 0 rows false);
  normal 2009/2010 (header false, 2,015
  lines, 2,010 rows, only
  t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 906d01f7 at
round start (remote-start.log) and
906d01f7 at round end (remote-end.log)
-- it did not move during this round.
No rebase/merge in the round; nothing
upstream was reverted.

Accumulated patch on f1f1a1be after
round 310: 9 git status entries = 1
modified (src/hbc.rs, 10,512 lines;
diff 8 insertions, 140 deletions) + 4
new dispatch modules
(src/fd1_floaty_dispatch.rs,
src/rewrite_field_expr_dispatch.rs,
src/cg_stmts_dispatch.rs,
src/str_dyn_fail_helper_dispatch.rs) + 4
notes (rounds 307, 308, 309 and this
one). No commit, no push in this round;
the batch continues locally and push
preparation (transplant onto the
then-current remote HEAD plus full
re-verification) happens at batch end.

## Next

Re-measure first. The pending spans
re-measured after this round
(census310-after.log): real_main 447,
check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
body below them is validate_persistent
at 36 lines (now without the tie), then
cg_sarr_index at 35.
