# HBC split round 327: mark_settime_argv whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578). No commit, no push, no
rebase/merge. This is the FIRST round
of the 327-336 batch: it accumulates
uncommitted on b6d86578, and the chain
continues with round 328. Push
preparation comes at batch close
(transplant onto the then-current
remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

## Census and choice

Re-measured on b6d86578 (hbc.rs 10,076
lines; census327.log in
~/workspace/hr-gate327/): the pending
giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 447.
Below them operr_helper and
mark_settime_argv tie at 28 lines as
the largest remaining whole bodies,
then win_thread_helpers, val_quiet_arg,
operr_rewrite, fold_case_chr and
compute_int_only at 27.
mark_settime_argv is taken first of
the tie as the smaller blast radius:
no shared state of its own, one call
site (real_main_prepare, native Linux
only), and its only mutation is
renaming proven ft_settime calls
inside Main (operr_helper reads the
SYNTH_MAIN thread-local and the
macro-fail statics and its text is
embedded in emitted programs
generally).

What it does: it proves one Main
parameter is entry text without
granting arbitrary Dyn arguments to
ft_SetTime. The proof is withheld
when the program defines or declares
external ft_settime, iif or time, when
any function or method calls or
references Main, when there is no
non-INIT Main, or when Main's first
statement is not exactly
name := IIf(name == NIL, Time(), name)
for a parameter name.
retain_readonly_argv then drops the
name if anything later writes, borrows
or captures it; only then are
ft_settime(name) calls in Main renamed
to the internal entry-text form the
checker accepts for a Dyn variable.
Every other ft_SetTime argument keeps
the ordinary typed path (no argument,
NIL or one string). The native
fallback never changes the clock and
returns .F., which the probes assert
exactly (with Len 8 and ValType C for
the Time() default).

## Move

Whole body (span 28, body 26) to
src/mark_settime_argv_dispatch.rs (166
lines with header), verbatim modulo a
uniform four-space dedent; inverse
check in move327.py re-indents and
compares 0/26 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
10,076 -> 10,052 lines. The comment
above the wrapper stays in hbc.rs.
Call site untouched (the one in
real_main_prepare, which already calls
the hbc.rs wrapper by name).

Audit: return type unit; six early
`return;` exits (shadowed name, Main
called, no Main, no first statement,
first statement not an assignment of a
call, default shape mismatch), no
break or continue. Those returns exit
the dispatch fn with the same unit the
original returned, and the wrapper
tail-calls it, so every exit is
equivalent. The closures (name scans,
the calls_main visitor capturing
calls_main by mutable reference, and
the renaming visitor capturing argv)
and the const NAMES table move with
the body, in the same order. No
thread-local or static declaration
moves, and none is read or written
directly: shared state is touched only
inside the callees (visit_stmts_ref,
retain_readonly_argv, visit_stmts_mut),
called in the same order and number of
times as before, and the
INTERNAL_SETTIME_ARGV constant is read
from builtin_names exactly as before.
Free names via super::: Prog, Expr,
Stmt, CmpOp, visit_stmts_ref,
visit_stmts_mut, retain_readonly_argv
and the builtin_names module.

## Verification (~/workspace/hr-gate327/)

- Build release before/after OK, 9
  warnings each, warning lists
  identical (full rebuild via touch
  src/*.rs).
- cargo test --release 142/142.
- Fixtures hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B byte-exact in
  both modes (before vs after binary).
- Labels: audit 553 templates, 1,645
  occurrences, 0 brute-force and 0
  syntactic collisions before/after;
  template multiset identical (554
  distinct, 1,592 occurrences by the
  labels327.py count).
- Coverage: 2,979 probes (69 new p327:
  27 run entry-text proof - basic/
  twice/assign-bool/IF/IIf/seq/WHILE/
  FOR/else/nested-IF/BEGIN-SEQUENCE
  uses of ft_SetTime(c) after the exact
  default, second/middle parameter,
  upper-case names, parenthesized
  default, helper/method/INIT present,
  helper string argument, other-
  parameter reads, no-arg/NIL/literal/
  local-string/expr arguments,
  block-literal argument, user
  FT_SETTIME shadow; markers call
  hbc_fn_/hbc_time_str/hbc_main_arg
  counts + exact stdout; 41 reject
  exact in both modes - no/second/
  local-first default, default on
  other/local variable, literal/Time
  first assign, cmp !=/reversed/
  right-string/left-other/.AND.
  condition, clock DToC(Date())/
  Time(1)/literal, third other/literal,
  IIf two/four args, branches swapped,
  default-on-a use-c, use other
  parameter, two args, Len argument,
  user TIME/IIF shadow, EXTERNAL
  time/iif, helper/method/self calls
  Main, no-Main helper, helper own
  parameter, INIT Main with parameter,
  reassign/compound/byref/block-
  capture/FOR-lv/FOR-EACH-lv after the
  default; 1 linkfail EXTERNAL
  ft_settime exact in both modes) PASS
  before/after in both modes, logs
  9,987 lines each and byte-identical
  (the documented p323-memvarnum-dbf
  flake line also matched this round;
  its stdout is still not exact-checked
  since round 324).
- Assembler-identity gate: 3,917
  programs (round-326 list 3,848 + 69
  p327 probes by absolute path, none
  missing), 0 differences in both
  modes; 2,608 with .s instrument
  (2,580 + 28), 2,650 normal
  (2,622 + 28).
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015 lines,
  header instrument true, 2,010 data
  rows, 0 false); normal 2009/2010
  (header false, 2,010 data rows, only
  t230_registry_guard false, known).

Remote HEAD 07d8b75 at start and end
(git ls-remote origin HEAD), unmoved.

Accumulated patch on b6d86578, batch
327-336 round 1 of 10: 3 git status
entries (M src/hbc.rs +2/-26,
10,052 lines; new module
mark_settime_argv_dispatch; this
note). The chain continues with round
328; push preparation at batch close.

Next re-measured (census327-after.log):
operr_helper alone at 28, then
win_thread_helpers, val_quiet_arg,
operr_rewrite, fold_case_chr and
compute_int_only at 27; giants
emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 447.
