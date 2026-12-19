# HBC split round 373: finalize_threads_windows whole body (2026-12-18)

Local only, on ac29ab17 plus the round-367/368/369/370/371/372 patch
(push of batch 357-366 confirmed in remote main as e825730
over 09467ea). No commit, no push, no rebase/merge. This is
the SEVENTH round of the 367-376 batch: rounds accumulate
uncommitted in local; push preparation comes at batch close
(transplant onto the then-current remote HEAD plus full
re-verification, then push in chunks), per Antonio's standing
instruction of 2026-12-14 to push everything pending without
waiting to be told.

Remote HEAD f5b9cdf by ls-remote at the start (the remote
moved from e825730 to f5b9cdf during round 372) and f5b9cdf
by ls-remote at the end. Nothing was rebased, merged or
reverted; the batch-close transplant onto the then-current
remote HEAD is where that movement is taken in, with full
re-verification.

## Census and choice

Re-measured on the round-372 tree (hbc.rs 9,471 lines;
census373.log in ~/workspace/hr-gate373/): the pending giants
are emit_asm_inner 3,379, check_stmts 970 and real_main 628.
Below them compute_int_only stands alone at 27,
data_store_check and alias_prepare tie at 25, and
finalize_threads_windows alone at 24 is the smallest
remaining span in this sweep. It goes now as that smallest
span, completing the finalize_threads pair whose dispatcher
moved in round 372: the Linux leg went first as exercisable
end to end in this VM, and this Windows leg is emission-only
here (the emitted .s is measured, never run; that limit is
declared, not hidden). The spans above write program-wide
thread-locals (data_store_check writes DATA_OBJ,
alias_prepare writes ALIAS_INFO, compute_int_only writes
four of them plus unsafe raw pointers); this body touches no
thread-local or static at all, its only free name being the
WTHR_TLS_BASE constant. Its one call site, the Windows
delegation at the head of finalize_threads_dispatch, keeps
calling the hbc.rs wrapper with name and signature exact
through super::, so no caller changes, and a program with no
thread builtin, or on any other target, never reaches this
code.

What it does: the Windows form of the
finalize_threads TLS retargeting. The mutable codegen globals
hbc_trace_top, hbc_pending and hbc_console_mode are
retargeted from (%rip) to %fs:0/8/16 and every
lea hbc_str_cache(%rip) into %r10, %r11 or %r13 becomes
mov %fs:48, exactly as the Linux leg spells it; then every
%fs:120/48/16/8/0 is mapped to %gs:(WTHR_TLS_BASE+off), the
TEB TlsSlots block at gs:0x1600, i.e.
%gs:5752/5680/5648/5640/5632, with an assertion that no %fs:
remains; call hbc_tls_init is inserted at _start so the main
thread's TLS is seeded; the panic tail (print_trace, pflush,
ExitProcess(1)) becomes end-only-this-worker: compare the
current block against hbc_thr_main_block, and for a worker
flush, mark the result NIL for the joiner, wake it, flush
the string cache, unmap stack and TLS with two hbc_wsys_11
calls and leave through hbc_wsys_60(1), while
.Lthr_panic_main keeps pflush plus ExitProcess(1) when the
panicking thread is Main (Main's normal exit is ExitProcess
already, ending every thread, so no exit split is needed
here); and hbc_print_dyn gains a tag-14 branch to
hbc_thr_print so PTR handles render as hex, with
hbc_eprint_dyn gaining the hbc_thr_eprint branch only when
that helper is present. Every replace is shape-asserted
before it is applied. Measured bounds, kept as they are: a
program with no thread builtin never reaches this code and
keeps the (%rip) globals and the str_cache lea, with no
hbc_tls_init call, no %gs slot and no panic label, and an
OutErr of a Dyn there emits hbc_print_dyn/hbc_eprint_dyn
with no tag-14 branch at all; every Windows thread program
measured (32 shapes) leaves no %fs: and none of the (%rip)
globals or the str_cache lea, seeds hbc_tls_init
immediately at _start, carries the .Lthr_panic_main label
and its je exactly once and two ExitProcess calls, and no
exit_group 231; a mutex-only program does reach it (the
mutex family sets THREADS) and rewrites like a thread
program, with the panic tail's own hbc_wsys_11 pair, single
hbc_wsys_60 and single wake where a worker program adds the
worker runtime's; the tag-14 print branch appears only when
hbc_print_dyn is present (8 measured shapes have neither),
and the hbc_eprint_dyn branch appears exactly when an
OutErr of a Dyn or of the thread handle makes that helper
present (two tag-14 compares, one je hbc_thr_print and one
je hbc_thr_eprint); --instrument with threads is the named
rejection on the Windows target as on every target, and the
Linux and Mach-O legs keep their own %fs / %gs forms
untouched.

## Move

Whole body (span 24, body 22) to
src/finalize_threads_windows_dispatch.rs (190 lines
with header), verbatim modulo a uniform four-space dedent;
inverse check in move373.py re-indents and compares 0/22
lines different, 0 exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the signature intact plus one
`mod` line: 9,471 -> 9,451 lines. No blank or comment lines
in the body; the four-line Windows-leg comment above the
signature stays in hbc.rs with the wrapper.

Audit: the return type is String and the body ends in the
tail expression r; there is no early return, no break or
continue, and the three loops (globals, cache registers,
%fs-to-%gs offsets) and the conditional eprint rewrite move
whole. No recursion and no call to any hbc.rs function: the
only free name is WTHR_TLS_BASE, read twice via super::, its
declaration staying in hbc.rs. No thread-local or static is
read or written by this body itself and no declaration
moves; the THREADS and Windows gates stay at the call sites.

## Verification (~/workspace/hr-gate373/)

- Build release before/after OK, 9 warnings each, warning
  lists identical (full rebuild via touch src/*.rs; a first
  after build failed on a missing // in the module header's
  measured-bounds paragraph, log kept as
  build373-after-failed1.log, fixed in header and module
  and rebuilt clean). - cargo
  test --release 142/142. - Fixtures hello 50 B, t1711 41 B,
  t1523 73 B, t1534 26 B byte-exact in both modes (before vs
  after binary). - Labels: audit 553 templates, 1,645
  occurrences, 0 brute-force and 0 syntactic collisions;
  template multiset identical before/after (554 distinct,
  1,592 occurrences by the labels373.py count). - Coverage:
  5,396 probes (44 new p373: 32 winthread windows-compile
  with instrument rejection - join and result shapes (basic,
  no-result, two, sequential, loop and nested workers,
  string and string-cache, logical, NIL, codeblock,
  name-string, multiarg, missing and extra arg, worker
  prints, handle print, handle and Dyn OutErr, no-dyn-print,
  second join, IsMain, wait, waitall, detach, mutex-only,
  mutex worker, worker error and try, Dyn arg, object,
  string loop); 3 winplain no-thread controls compiling in
  both modes where the Windows leg never runs and the (%rip)
  globals stay; 2 winreject exact in both modes, float and
  array thread arguments; 2 threadrun, 1 run and 1 reject
  Linux sibling controls; 1 machothread, 1 machoplain and
  1 machoreject) with Windows-rewritten-shape markers (%gs
  TEB slots 5632/5640/5648/5680/5752, absence of %fs: and
  of the (%rip) globals and str_cache lea, hbc_tls_init at
  _start, .Lthr_panic_main, hbc_wsys_11/60, tag-14 print
  and eprint branches) and exact stdout/stderr, PASS
  before/after in both modes, logs 17,761 lines each,
  identical except the known p323-memvarnum-dbf stdout
  flake (A in the before log, N in the after log, that
  one stdout not exact-checked since round 324;
  markers and gate exact, both runs PASS). Coverage ran in 4 parallel shards (PROBE_SHARD in
  probe373.py, runprobe373.sh) merged back into the exact
  sequential log by mergeprobe373.py, same sharding before
  and after; the assembler gate and the manifests ran in
  parallel with coverage under shared CPU, same binaries,
  lists and logs. - Assembler-identity gate: 6,294 programs
  (round-372 list 6,250 + 44 p373 .prg, all by absolute
  path, none missing, no duplicates), 0 differences in both
  modes; 4,234 (4,229 + 5) with .s instrument and 4,396
  (4,356 + 40) normal - in instrument mode only the run,
  the 3 winplain and the machoplain inputs emit .s, every
  thread input rejecting --instrument, while in normal
  mode all but the 4 reject inputs emit .s. - Manifest
  instrument 2010/2010, row-counted (results.tsv 2,015
  lines, header instrument true, 2,010 data rows, 0 false);
  normal 2009/2010 (header false, 2,015 lines, only
  t230_registry_guard false, known instrument-only guard).

Remote HEAD f5b9cdf at start and f5b9cdf at end (git
ls-remote origin HEAD). Nothing was rebased, merged or
reverted; the batch-close transplant onto the then-current
remote HEAD is where any movement is taken in, with full
re-verification.

Accumulated patch on ac29ab17, batch 367-376 round 7 of 10:
15 git status entries (M src/hbc.rs +14/-141, 9,451 lines;
new modules method_lookup_dispatch,
cg_f64_operand_dispatch, cg_num_dispatch, main_dispatch,
receiver_pin_class_dispatch, finalize_threads_dispatch and
finalize_threads_windows_dispatch; the seven round notes).
No commit, no push. The chain continues with round 374 in
this batch; no push preparation until batch close.

Next re-measured (census373-after.log): data_store_check
and alias_prepare tie at 25, then compute_int_only alone at
27; giants emit_asm_inner 3,379, check_stmts 970
(enum-observe), real_main 628.
