# HBC split round 301: gtstd_terminal_boundaries whole body (2026-12-13)

Local only, on 1ae914e (push-prep6; rounds
292-296 already in remote as 184447a over
4fd2940, tree identical to 1ae914e) plus
the uncommitted rounds 297-300 patch. No
commit, no push, no rebase/merge. This
round accumulates uncommitted on 1ae914e.

## Census and choice

Re-measured on the current tree (after
round 300, hbc.rs 10,820 lines): the
pending giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 407. Below
them the largest whole bodies are
gtstd_terminal_boundaries,
discard_main_return_values and cg_expr at
41 lines each, then emit_sarr_desc 40,
cg_round_discard_arg 39, cg_hb_at 39 and
fd1_floaty 38 (census301.py /
census301.log in ~/workspace/hr-gate301/).

Took gtstd_terminal_boundaries whole-body,
chosen among the three 41-line bodies: it
is a pure String -> String transform with
no free names at all (no imports, no
thread-locals or statics, no recursion, no
nested fn), while discard_main_return_
values carries three nested recursive fns
plus is_builtin and the Expr/Stmt/Func
types, and cg_expr is the 319-call-site
dispatcher with two recursive calls, two
early returns and many free helpers. One
call site: real_main_emit, after every
runtime producer (trace, macro, Str(Dyn),
DBF, VAS) and before pruning, only on
native Linux without threads; it keeps
calling the hbc.rs wrapper, so the caller
is unchanged. The effect is directly
probeable in the emitted asm: the boundary
calls this pass inserts before fatal
writes, fatal labels, direct exit syscalls
and DBF syscalls, and their absence in a
threaded program (the pass is skipped
there).

Audit: no return or break in the body; the
single continue sits inside the line loop
(the hrm_fail / hbc_sdf_fail / hbc_opf_fail
label arm) and moves with it. The map
closure captures nothing (its write pattern
is a closure local). No shared state is
read or written; free names via super::
none.

The span is the terminal-boundary pass over
the finished asm text: in each hbc_ block
that reaches the panic exit or a direct
exit syscall it guards the fixed-message
write with the fatal-line / fatal boundary
call, then line by line it inserts the
fatal boundary after the hrm_fail /
hbc_sdf_fail / hbc_opf_fail labels and
before every direct exit(60), and the
DBF-system boundary before every syscall
owned by an hrdbf_ helper, so a pending
gtstd line is closed in the right order
before any fatal message or exit.

## Move

Whole body (39 lines; span 41) to new
src/gtstd_terminal_boundaries_dispatch.rs
(125 lines incl. header); hbc.rs keeps the
3-line wrapper with signature intact plus
one mod line. hbc.rs 10,820 -> 10,783 (-37
net); gtstd_terminal_boundaries 41 -> 3.
Verbatim modulo uniform 4-space dedent, 0
exempt lines (no blank, column-0,
backslash-ending, odd-quote or raw-string
lines), inverse check 0/39 different before
writing hbc.rs (move301.py / move301.log
in ~/workspace/hr-gate301/).

## Verification (all measured, gate in ~/workspace/hr-gate301/)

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
  labels301.py count).
- Coverage PASS before and after in both
  modes, logs byte-identical (6,597 lines):
  1,937 probes = 18 new p301
  gtstd_terminal_boundaries probes (16 run:
  plain, qq, quit, errorlevel (rc 3),
  exithook, dbf, dbf-open-fail (rc 1),
  macro, memvar, dynop-fail (rc 1),
  dynupper-fail (rc 1), strdyn, strdyn-fail
  (rc 1), oob-fail (rc 1), hash, fileio;
  2 threadrun: thread, thread-strdyn;
  markers are the inserted boundary-call
  counts plus adjacency patterns pinning the
  hrm_fail / hbc_sdf_fail / hbc_opf_fail
  label arm, the mov-$60 arm and the
  hrdbf_-syscall arm (84 DBF-system calls,
  each immediately before a tab-indented
  syscall), the duplicated fatal-line guard
  on the fixed-message writes, and zero
  boundary calls in the threaded programs
  even though hbc_sdf_fail is present there)
  + 1,919 controls. A nineteenth probe
  (curdir) was dropped from coverage after
  the first before/after pair: its stdout
  echoes the run directory, so the two logs
  differed in exactly those two lines; it
  stays in the gate list. Coverage was then
  re-run before and after from zero.
- Assembler-identity gate 2,803 programs
  (the round-300 list of 2,784 + 19 p301
  absolute paths), 0 differences in both
  modes (1,910 .s instrument, 1,922 normal,
  +17 / +19 exactly for the new probes over
  round 300's 1,893 / 1,903; the two
  threadrun probes have no instrument .s;
  gate trees 7,516 / 7,528 files per side
  excluding .stdout, diff empty).
- Manifest instrument 2010/2010 (header
  instrument true, results.tsv 2,015 lines,
  2,010 rows true); normal 2009/2010
  (header false, 2,015 lines, 2,009 rows
  true, only t230_registry_guard false).

## Remote and accumulated patch

Remote HEAD by ls-remote: 184447a at round
start (remote-start.log), 8d9efdd at round
end (remote-end.log) -- it moved during
the round. No rebase/merge in the round;
nothing upstream was reverted. The next
push must rebase over the then-current
remote main and re-verify in full.

Accumulated patch on 1ae914e after round
301: 11 git status entries = 1 modified
(src/hbc.rs, 10,783 lines; diff 10
insertions, 202 deletions) + 5 new dispatch
modules (src/emit_class_runtime_dispatch.rs,
src/lower_dyn_send_dispatch.rs,
src/bare_local_stores_only_dispatch.rs,
src/foreach_string_body_safe_m_dispatch.rs,
src/gtstd_terminal_boundaries_dispatch.rs)
+ 5 notes (rounds 297, 298, 299, 300 and
this one). No commit, no push; the next
push happens when Antonio asks directly in
chat, after rebase over the then-current
remote main and full re-verification.

## Next

Re-measure first. The pending spans
re-measured after this round: real_main
407, check_stmts 970 (enum-observe) and
emit_asm_inner 3,379. The next whole
bodies below them are
discard_main_return_values and cg_expr at
41 lines each (discard has one call site in
real_main_prepare and three nested
recursive fns; cg_expr is the 319-call-site
dispatcher), then emit_sarr_desc 40,
cg_round_discard_arg / cg_hb_at 39 and
fd1_floaty 38.
