# HBC split round 331: win_thread_helpers whole body (2026-12-15)

Local only, on b6d86578 (push-prep10;
rounds 317-326 plus the Blood roadmap
section confirmed pushed as remote
main 07d8b75, tree identical to
b6d86578) plus rounds 327-330
accumulated uncommitted. No commit, no
push, no rebase/merge. This is the
FIFTH round of the 327-336 batch: it
accumulates uncommitted, and the chain
continues with round 332. Push
preparation comes at batch close
(transplant onto the then-current
remote HEAD plus full
re-verification), per Antonio's
standing instruction of 2026-12-14 to
push everything pending without
waiting to be told.

## Census and choice

Re-measured on b6d86578 plus rounds
327-330 (hbc.rs 9,982 lines;
census331.log in ~/workspace/hr-gate331/):
the pending giants are emit_asm_inner
3,379, check_stmts 970 and real_main
447. Below them three whole bodies tie
at 27 lines: win_thread_helpers,
operr_rewrite and compute_int_only.
win_thread_helpers goes first as the
smallest blast radius of the three: a
pure text rewrite with no shared state,
no free names at all and two call
sites, where operr_rewrite mutates the
emitted output and mints labels and
compute_int_only touches thread-locals
and unsafe.

What it does: it renders the Windows
text of the Linux thread/mutex
runtime. Each `syscall` line becomes a
call to the kernel32 shim named after
the syscall number loaded into eax
just before it in the same helper
(only 1, 9, 11, 56, 60, 158, 186 and
202 admitted, asserted), each
`call hbc_alloc` becomes
`call hbc_wthr_zalloc` (the zero-filled
Windows allocation), `.section .rodata`
becomes `.section .rdata,"r"`, and
`call hbc_pflush` is inserted after the
worker-boot sequence when present
(asserted at most once), so the worker
writes its held console spaces before
it reports done. The two callers, in
emit_asm_inner, pass
THREAD_HELPERS_LINUX when threads are
used and MUTEX_HELPERS_LINUX when
mutexes are used, both only on the
Windows target; the Linux target emits
the texts as-is. Measured on the way:
mutex/once-only programs rewrite only
the mutex text (no worker boot, no
clone rewrite), thread programs the
thread text, both together both.

## Move

Whole body (span 27, body 25) to
src/win_thread_helpers_dispatch.rs (138
lines with header), verbatim modulo a
uniform four-space dedent; inverse
check in move331.py re-indents and
compares 0/25 lines different, 0
exempt, before writing hbc.rs. hbc.rs
keeps a 3-line wrapper with the
signature intact plus one `mod` line:
9,982 -> 9,959 lines. Call sites
untouched (the two Windows arms in
emit_asm_inner, which already call the
hbc.rs wrapper by name).

Audit: return type String and the body
ends with the tail expression `out`,
so the wrapper tail call returns
exactly what the original returned on
every path. No return or break
anywhere; the three `continue`s stay
inside the for loop they belonged to,
moved whole with it. The one expect()
and the two asserts move identically,
messages included. No thread-local or
static is read or written and no
declaration moves. There are no free
names at all - only String, Option,
u32 and format! - so the module needs
no super:: import.

## Verification (~/workspace/hr-gate331/)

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
  labels331.py count).
- Coverage: 3,223 probes (27 new p331:
  21 win - compiled --target=windows
  with exact marker counts for the
  eight `call hbc_wsys_<nr>` rewrites,
  `call hbc_wthr_zalloc`, zero bare
  `syscall` lines, zero
  `.section .rodata`, the worker-boot
  `call hbc_pflush` insertion and the
  `.section .rdata,"r"` count; thread
  start/join/wait/name/detach/self/
  two/str/print/in-helper/bool/
  multiarg/once, mutex basic/timeout/
  eval/notify/notifyall/two/in-helper,
  thread+mutex both and worker-mutex;
  instrument mode rejects
  threads/mutex exact before emit, as
  the moved code only runs on the
  Windows target; 2 winplain sibling
  contrasts with no threads/mutex
  compiling windows in both modes with
  zero wsys/zalloc; 4 reject exact in
  both modes - mutexCreate argument,
  threadStart unknown, mutexLock type,
  threadJoin arity) PASS before/after
  in both modes, logs 10,751 lines
  each, byte-identical (the documented
  p323-memvarnum-dbf flake line matched
  this time; its stdout is not
  exact-checked since round 324,
  markers and assembler gate exact).
- Assembler-identity gate: 4,161
  programs (round-330 list 4,134 + 27
  p331 probes by absolute path, none
  missing), 0 differences in both
  modes; 2,748 (2,746 + 2 winplain)
  with .s instrument - the 21 win
  probes reject under instrument as
  threads/mutex programs - and 2,811
  (2,788 + 23) normal.
- Manifest instrument 2010/2010,
  row-counted (results.tsv 2,015 lines,
  header instrument true, 2,010 data
  rows, 0 false); normal 2009/2010
  (header false, 2,015 lines, 2,010
  data rows, only t230_registry_guard
  false, known).

Remote HEAD 07d8b75 at start and end
(git ls-remote origin refs/heads/main),
unmoved.

Accumulated patch on b6d86578, batch
327-336 round 5 of 10: 11 git status
entries (M src/hbc.rs +10/-127, 9,959
lines; new modules
mark_settime_argv_dispatch,
operr_helper_dispatch,
fold_case_chr_dispatch,
val_quiet_arg_dispatch and
win_thread_helpers_dispatch; notes for
rounds 327, 328, 329, 330 and 331).
The chain continues with round 332;
push preparation at batch close.

Next re-measured (census331-after.log):
operr_rewrite and compute_int_only
tied at 27; giants emit_asm_inner
3,379, check_stmts 970 (enum-observe),
real_main 447.
