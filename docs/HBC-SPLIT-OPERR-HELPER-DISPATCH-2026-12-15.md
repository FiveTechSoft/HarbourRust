# HBC split round 328: operr_helper whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578) plus round 327 accumulated
uncommitted. No commit, no push, no
rebase/merge. This is the SECOND round
of the 327-336 batch: it accumulates
uncommitted, and the chain continues
with round 329. Push preparation comes
at batch close (transplant onto the
then-current remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

## Census and choice

Re-measured on b6d86578 plus round 327
(hbc.rs 10,052 lines; census328.log in
~/workspace/hr-gate328/): the pending
giants are emit_asm_inner 3,379,
check_stmts 970 and real_main 447.
Below them operr_helper alone at 28
lines is the largest remaining whole
body, then win_thread_helpers,
val_quiet_arg, operr_rewrite,
fold_case_chr and compute_int_only at
27. operr_helper was deferred in round
327 behind mark_settime_argv as the
larger blast radius (it reads the
SYNTH_MAIN thread-local and the
macro-fail statics and its text is
embedded in emitted programs
generally); now it is the sole largest
body and its turn.

What it does: it builds the BASE
argument-error dispatch text embedded
in emitted programs. It relabels the
macro-fail writer (MACRO_FAIL_LINUX or
MACRO_FAIL_WINDOWS by target): the
contract exit is cut out and replaced
by a tail that empties the trace and
ends through the panic path (print
trace, exit 1; on Windows also flush
and ExitProcess), the .globl hrm_fail
line is dropped, hrm_fail becomes
hbc_opf_fail, .Lhrmf_ becomes .Lopf_
and hrm_contract_ becomes hbc_opf_,
the line-parse splice OPERR_LINE_PARSE
replaces the frame load, and the
outermost frame is suppressed when the
program has a synthesized Main. Ahead
of the writer it emits
hbc_opf_dispatch, a compare chain over
the 23 OPERR_TABLE entries: each code
loads its "Error BASE/<code>  Argument
error: <name>" message and jumps to
hbc_opf_fail, uppercase names first
pushing a trace frame naming the
builtin; an unmatched code falls
through to hbc_type_error_plain.
Between dispatch and writer sit the
message data in .rodata (or .rdata on
Windows) and the hbc_synth_main quad,
1 when SYNTH_MAIN is set, else 0.

## Move

Whole body (span 28, body 26) to
src/operr_helper_dispatch.rs (176
lines with header), verbatim modulo a
uniform four-space dedent; inverse
check in move328.py re-indents and
compares 0/26 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
10,052 -> 10,028 lines. Call site
untouched (the one in
finalize_trace_dispatch, gated by
operr_enabled and the presence of
hbc_err_op markers, which already
calls the hbc.rs wrapper by name).

Audit: return type String, produced by
the tail format! expression; no
return, break or continue anywhere in
the body, so the wrapper tail call
returns exactly what the original
returned on every path. The two
expect() calls on the macro-fail text
move with the body and panic
identically. No thread-local or static
declaration moves: SYNTH_MAIN stays
declared in hbc.rs and is read exactly
once, at the same point as before
(after the dispatch and data are
built), through super::. The constants
MACRO_FAIL_WINDOWS, MACRO_FAIL_LINUX,
OPERR_LINE_PARSE and OPERR_TABLE are
read through super:: exactly as before
(pub(crate) re-exports in hbc.rs), in
the same order and number of times;
nothing is written to shared state.
Free names via super::: Target,
SYNTH_MAIN, MACRO_FAIL_WINDOWS,
MACRO_FAIL_LINUX, OPERR_LINE_PARSE and
OPERR_TABLE. The Windows arm of the
body is preserved verbatim even though
the call-site gate admits only Linux
today.

## Verification (~/workspace/hr-gate328/)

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
  labels328.py count).
- Coverage: 3,032 probes (53 new p328:
  9 run ok controls - plain/arith/
  builtins/cmp/cond/eq-nil/helper/
  incdec with helper data embedded and
  dispatch stripped, synth-main ok with
  quad 1; 4 reject exact in both modes
  - str-minus, str-plus-int, Len(int),
  FOR NIL bound; 40 runfail rc 1 exact
  BASE text and Called-from trace -
  binary ops 1081-1085/1088 both
  orders, unary 1080, inc/dec/preinc
  1086/1087, ordering 1073-1076 incl
  Dyn-Dyn, .NOT. 1077, conditional
  IF/WHILE 1066, builtins ABS/INT/MAX/
  ROUND/VAL/LEN/UPPER/SUBSTR with
  builtin trace frames, helper/two-
  helper/method/return traces, stdout-
  before, loop-second, if-branch, BEGIN
  SEQUENCE not catching, synth-main
  add/len/helper/cond with quad 1 and
  no MAIN frame, Str(NIL) sibling-helper
  contrast; markers hbc_opf_dispatch/
  hbc_opf_fail labels, hbc_synth_main
  quad 0/1, message/frame label counts,
  synth cmpq, trace-top clear, jmp
  plain, hrm_ absence, Error BASE
  count) PASS before/after in both
  modes, logs 10,191 lines each and
  byte-identical (the documented
  p323-memvarnum-dbf flake line also
  matched this round; its stdout is
  still not exact-checked since round
  324).
- Assembler-identity gate: 3,970
  programs (round-327 list 3,917 + 53
  p328 probes by absolute path, none
  missing), 0 differences in both
  modes; 2,657 with .s instrument
  (2,608 + 49) with .s instrument,
  2,699 normal
  (2,650 + 49) normal.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015
  lines, header instrument true, 2,010
  data rows, 0 false); normal
  2009/2010 (header false, 2,010 data
  rows, only t230_registry_guard false,
  known).

Remote HEAD 07d8b75 at start and end
(git ls-remote origin HEAD), unmoved.

Accumulated patch on b6d86578, batch
327-336 round 2 of 10: 5 git
status entries (M src/hbc.rs +4/-52,
10,028 lines; new modules
mark_settime_argv_dispatch and
operr_helper_dispatch; notes for rounds
327 and 328). The chain continues with
round 329; push preparation at batch
close.

Next re-measured (census328-after.log):
win_thread_helpers,
val_quiet_arg, operr_rewrite,
fold_case_chr and compute_int_only
tied at 27; giants emit_asm_inner
3,379, check_stmts 970 (enum-observe),
real_main 447.
