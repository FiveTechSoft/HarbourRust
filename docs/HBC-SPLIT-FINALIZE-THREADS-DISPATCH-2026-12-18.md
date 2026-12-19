# HBC split round 372: finalize_threads whole body (2026-12-18)

Local only, on ac29ab17 plus the round-367/368/369/370/371 patch
(push of batch 357-366 confirmed in remote main as e825730
over 09467ea). No commit, no push, no rebase/merge. This is
the SIXTH round of the 367-376 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification, then push in chunks), per Antonio's standing
instruction of 2026-12-14 to push everything pending without
waiting to be told.

Remote HEAD e825730 by ls-remote at the start and f5b9cdf
by ls-remote at the end: the remote moved during this round
(first seen after the restart noted below). Nothing was
rebased, merged or reverted; the batch-close transplant
onto the then-current remote HEAD is where that movement is
taken in, with full re-verification.

## Census and choice

Re-measured on the round-371 tree (hbc.rs 9,491 lines;
census372.log in ~/workspace/hr-gate372/): the pending giants
are emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands alone at 27,
data_store_check and alias_prepare tie at 25, and
finalize_threads and finalize_threads_windows tie at 24, the
smallest remaining span in this sweep. finalize_threads goes
now as that smallest span, ahead of its Windows sibling at the
same span: the Linux leg is exercisable end to end in this VM
(workers really run, join, print and panic), while
finalize_threads_windows is only reached on the Windows
target, where its emission can be measured but not run;
moving the dispatcher first also leaves the Windows leg
callable exactly as before through super::. The spans above
write program-wide thread-locals (data_store_check writes
DATA_OBJ, alias_prepare writes ALIAS_INFO, compute_int_only
writes four of them plus unsafe raw pointers). Every call
site (2: the emit_asm_inner Windows early return and the
Linux tail, both gated on THREADS) keeps calling the hbc.rs
wrapper with name and signature exact, so no caller changes,
and a program with no thread builtin never reaches this code.

What it does: on the Windows target it delegates whole to
finalize_threads_windows, which stays in hbc.rs this round.
On Linux it rewrites the emitted assembly for the
clone(2)+futex thread runtime: the mutable codegen globals
hbc_trace_top, hbc_pending and hbc_console_mode are
retargeted from (%rip) to the %fs TLS block at offsets 0, 8
and 16, and every lea hbc_str_cache(%rip) into %r10, %r11 or
%r13 becomes mov %fs:48; call hbc_tls_init is inserted at
_start so the main thread's TLS is seeded; the first
exit(60) site, Main's, becomes exit_group(231) while the
worker boot's exit stays 60, with an assertion that exactly
two such sites exist; the panic tail becomes
end-only-this-worker (result NIL for the joiner, wake it,
flush the string cache, munmap the worker stack and TLS,
exit(1)) with .Lthr_panic_main taking exit_group(1) when the
panicking thread is Main; and hbc_print_dyn gains a tag-14
branch to hbc_thr_print so PTR handles render as hex, with
hbc_eprint_dyn gaining the hbc_thr_eprint branch only when
that helper is present. Every replace is shape-asserted
before it is applied. Measured bounds, kept as they are: a
program with no thread builtin never reaches this code and
keeps the (%rip) globals, no hbc_tls_init call and no
exit_group; a mutex-only program does reach it (the mutex
family sets THREADS) and rewrites like a thread program,
with one exit(60) site left instead of two; the tag-14 print
branch appears only when hbc_print_dyn is present (a join
with no dynamic print has neither branch), and the
hbc_eprint_dyn branch appears in none of the measured
programs, that helper being absent from all of them; a
worker that dies on the panic route (unlocking a mutex it
does not own) ends only itself, the join returns .T. with
the result NIL, Main stays alive and a later worker still
runs, and a try/catch inside the worker does not catch that
panic; a second join on a consumed handle returns .F. and
leaves the result NIL; on the Windows target the delegation
leaves no %fs at all, the TLS living in %gs slots, and
--instrument with threads is the named rejection on every
target; the Mach-O emission carries the %gs form with
hbc_tls_init present but not immediately after _start.

## Move

Whole body (span 24, body 22) to
src/finalize_threads_dispatch.rs (194 lines with header),
verbatim modulo a uniform four-space dedent; inverse check
in move372.py re-indents and compares 0/22 lines different,
0 exempt, before writing hbc.rs. hbc.rs keeps a 3-line
wrapper with the signature intact plus one `mod` line:
9,491 -> 9,471 lines. No blank lines in the body; its one
comment line (the FIRST exit(60) is Main's) moves with it,
and the seven-line Threads F1 comment above the signature
stays in hbc.rs with the wrapper.

Audit: the return type is String; the one early return (the
Windows delegation) returns from this dispatch exactly as it
returned from finalize_threads, since the wrapper is a
single tail call. There is no break or continue; the loops
(globals, cache registers) and the conditional eprint
rewrite move whole. No recursion: finalize_threads_windows
is called once, in the same position, and only on the
Windows target. No thread-local or static is read or
written by this body itself and no declaration moves; the
THREADS gate stays at the call sites. Free names via
super:: Target and finalize_threads_windows.

## Verification (~/workspace/hr-gate372/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs). - cargo
  test --release 142/142. - Fixtures hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B byte-exact in both modes (before vs
  after binary). - Labels: audit 553 templates, 1,645
  occurrences, 0 brute-force and 0 syntactic collisions;
  template multiset identical before/after (554 distinct,
  1,592 occurrences by the labels372.py count). - Coverage:
  5,352 probes (45 new p372: 32 threadrun, each running in
  normal mode and rejecting --instrument with threads - join
  and result shapes (basic, no-result, two, sequential and
  loop workers, string and string-cache, logical, NIL,
  codeblock, name-string, multiarg, missing and extra arg,
  nested start, worker prints, handle ValType and equality,
  second join, IsMain, wait, waitall, detach, mutex-only,
  mutex-notify worker, worker panic by unlocking a mutex it
  does not own with join .T. NIL, Main alive, try not
  catching and a later worker running, dyn arg, object arg,
  string loop); 2 run no-thread controls where finalize
  never runs and the (%rip) globals stay; 2 rejects exact in
  both modes, float and array thread arguments; 4 winthread
  and 2 machothread compiling in normal mode with the
  Windows-delegation and Mach-O %gs shapes and rejecting
  instrument; 1 winplain and 1 machoplain no-thread
  controls, 1 machoreject) with rewritten-shape markers
  (hbc_tls_init at _start, %fs and %gs offsets, exit_group
  231 vs exit 60 counts, .Lthr_panic_main, the tag-14 print
  branch, absence of the (%rip) globals and of the
  str_cache lea) and exact stdout/stderr, PASS before/after
  in both modes, logs 17,669 lines each, byte-identical
  (the p323 flake did not appear this round). Coverage ran
  in 4 parallel shards (PROBE_SHARD in probe372.py,
  runprobe372.sh) merged back into the exact sequential log
  by mergeprobe372.py, same sharding before and after. One
  restart killed the first verification run during the
  normal-mode gate; the tree was verified intact (hbc.rs
  9,471, 12 git status entries), the truncated verify log
  was preserved in truncated-restart1/, and the remaining
  pieces (normal gate, after coverage, both manifests) were
  re-executed from scratch; no figure comes from the
  truncated run. - Assembler-identity gate: 6,250 programs
  (round-371 list 6,205 + 45 p372 .prg, all by absolute
  path, none missing, no duplicates), 0 differences in both
  modes; 4,229 (4,225 + 4) with .s instrument and 4,356
  (4,314 + 42) normal - in instrument mode only the 2 run
  and the winplain and machoplain no-thread inputs emit .s,
  every thread input rejecting --instrument, while in
  normal mode the 32 threadrun, 2 run, 4 winthread,
  2 machothread, winplain and machoplain inputs emit .s and
  the 3 reject inputs emit none. - Manifest instrument
  2010/2010, row-counted (results.tsv 2,015 lines, header
  instrument true, 2,010 data rows, 0 false); normal
  2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD e825730 at start and f5b9cdf at end (git
ls-remote origin HEAD): the remote moved during this round
(first seen after the restart above). Nothing was rebased,
merged or reverted; the batch-close transplant onto the
then-current remote HEAD is where that movement is taken
in, with full re-verification.

Accumulated patch on ac29ab17, batch 367-376 round 6 of 10:
13 git status entries (M src/hbc.rs +12/-119, 9,471 lines;
new modules method_lookup_dispatch,
cg_f64_operand_dispatch, cg_num_dispatch, main_dispatch,
receiver_pin_class_dispatch and finalize_threads_dispatch;
the six round notes). No commit, no push. The chain
continues with round 373 in this batch; no push preparation
until batch close.

Next re-measured (census372-after.log):
finalize_threads_windows alone at 24, then data_store_check
and alias_prepare tie at 25, then compute_int_only alone at
27; giants emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 628.
