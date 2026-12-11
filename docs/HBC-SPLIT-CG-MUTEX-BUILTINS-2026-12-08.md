# HBC split: hb_mutexcreate / hb_mutexlock / hb_mutexunlock / hb_mutexeval / hb_mutexnotify / hb_mutexnotifyall / hb_mutexsubscribenow / hb_threadonce / hb_mutexsubscribe / hb_mutexqueueinfo arms of cg_expr_inner (round 69, 2026-12-08)

The mutex-family arms of `cg_expr_inner` were separable whole and
moved to a new module `src/cg_mutex_builtins.rs` (468 lines) as
dispatcher `handles` + `cg_mutex_builtin`, same shape as rounds
54-68. One arm in `cg_expr_inner` placed exactly where
`hb_mutexcreate` was. `hbc.rs`: **33,133 -> 32,725 lines** (-408 net).

## What moved

Old `hbc.rs` lines 17573-17982 (410 lines, 9 arms, 10 names), the
contiguous run right after the round-68 thread run:

- `hb_mutexcreate` (6 lines): `hbc_mutex_create`, tag 14.
- `hb_mutexlock` (29 lines): the mutex waits on the stack (f64
  literal loading clobbers rdi); optional second argument is a
  timeout in seconds, F64 via `cg_f64_load` and *1000, else
  `imul $1000`; no second argument waits forever (`-1`).
- `hb_mutexunlock` (7 lines): `hbc_mutex_unlock` on the handle.
- `hb_mutexeval` (28 lines): lock; evaluate the zero-argument
  block; unlock; the block's integer return is the expression's
  value (mt10/mt11).
- `hb_mutexnotify` / `hb_mutexnotifyall` (98 lines): marshal the
  value like a `hb_threadStart` argument (owned Dyn pair: strings
  deep-copied, objects retained when classes are active); the
  helper enqueues (notify) or broadcasts it (notifyAll).
- `hb_mutexsubscribenow` (82 lines): `hbc_mutex_subscribenow`
  (rdi=mutex, rsi=ms) -> rax = 0 timeout / 1 queued value / 2
  broadcast value, rdx = tag, rcx = payload. A broadcast payload is
  cloned here before the store (strings strcpy, objects retained
  when classes are active); a queued payload moves with its node.
  A timeout leaves the @variable untouched (mt13/mt14). The slot's
  previous payload is freed before the store.
- `hb_threadonce` (28 lines): `hb_threadOnce(@control [, bBlock])`
  -> logical (F4 oracles ton01/ton02/ton03). The control casilla is
  the futex state word: a LOCAL Dyn is addressed in-frame (tag at
  -off, payload at -off+8); a NIL STATIC is a RefDyn slot holding
  the casilla's address. `hbc_thread_once_enter` claims the slot
  (winner runs the block in its own thread with the same
  `call *%r11` shape as `hb_mutexEval`, then publishes .T. through
  `hbc_thread_once_done`; the block's return is discarded); losers
  slept on the futex and return .F.. The 1-arg form claims without
  a block (`hbc_thread_once_claim`, oracle ton03).
- `hb_mutexsubscribe` (82 lines): same shape as subscribenow but
  via `hbc_mutex_subscribe`.
- `hb_mutexqueueinfo` (50 lines): `hbc_mutex_queue_info`
  (rdi=mutex) -> rax = waiter count, rdx = queued values (read
  under the queue spinlock). 3-arg form: each count lands in its
  @variable as a Dyn runtime-int casilla (tag 0), freeing any old
  string or object payload first (`hb_mutexSubscribe`'s store
  pattern). 1-arg form: .T. (f03/mt18).

The remaining `hb_h*` arms (`hb_hscan` onwards, now line 17575)
are separate arms much later in `cg_expr_inner`, not part of this
run.

## Separability audit (before touching anything)

- Run contiguous, match order preserved.
- No builtin name of the run appears in any other top-level arm
  guard of `cg_expr_inner` (checked by program over the 97
  top-level arms; each name hits exactly one guard, this one). The
  fourteen earlier dispatcher `handles` disjunctions do not include
  these names.
- No `return`/`break`/`continue` in the span (the two `return`
  hits are comments), so no dispatcher-return equivalence argument
  is needed.
- Free identifiers: `cg_expr`, `cg_f64_load`, `cg_i64_tagged`,
  `cg_dyn_clone_if_str`, `dyn_expr_owned`, `expr_ty`, `fresh_lbl`,
  `is_builtin`, `obj_fresh` (all via `super::`), the `CLASSES`
  thread-local (via `super::`, same pattern as `BLOCK_CAPTURES` in
  round 61), and the AST/codegen types `CgLocal`, `Expr`, `Sig`,
  `Target`, `Ty`.
- Verbatim: reconstructing the arms from the dispatcher reproduces
  the original span with **0 lines different** (inverse check in
  `~/workspace/hr-gate69/move69.py`, before writing anything).

## Mechanical changes, all forced by the move

Each arm `Expr::Call(id,args) if <guard> => { ... }` becomes a
branch `if <guard> { ... }` / `} else if <guard> { ... }` of one
if/else chain; the bodies stay byte-identical (12-space indent
kept). No guard was parenthesised, so no `unused_parens` tweak was
needed (unlike round 55), and every chain line is on its own line
with its own trailing newline (round-60 lesson). The chain and the
function are both closed (round-67 lesson: brace balance verified
on code lines only, comments and strings stripped, before
compiling).

## Incidents

- The move script's span-end assert failed on the first run: I had
  taken END=17983, but that line is already the `hb_hscan` guard;
  the run ends at 17982. The script had written nothing; bounds
  corrected to 17573-17982 (410 lines) and re-run clean.
- The first `cp -a` of the repo to build the before tree copied
  `gen/` too (tens of thousands of manifest-record files, each
  warning "failed to preserve ownership", the known round-53
  ownership quirk) and was still copying after 4 minutes. Killed
  it and redid the copy with `rsync -a --exclude target --exclude
  .git --exclude gen` (106M, quiet). Lesson, added to the round-64
  one: exclude `gen/` (and `target/`, `.git/`) when copying the
  repo for a before tree.
- The inverse script's chain parser had a brace-depth bug: the
  `} else if` line nets zero depth change, so the loop sailed past
  every branch boundary and found only 1 arm. Fixed by treating a
  `    } else if` / `    }` line at depth 1 as a branch boundary.
  The before tree then rebuilt cleanly at 33,133 lines.
- The first instrument-gate run reported 63/63 differences: the
  gate script (copied from round 68) pointed BEFORE at
  `~/workspace/hr-before-r69/hbc`, which does not exist -- round
  68's before binary was copied to `hr-before-r68/hbc` directly,
  but this round's before binary lives at
  `hr-before-r69/target/release/hbc`, so the before side failed
  with rc 127 on every program. Harness slip, not a code problem;
  path fixed and the gate re-run clean (0 differences). Lesson:
  when copying a gate script, check that BEFORE actually exists
  before trusting a wall of DIFFs.

## Assembler-identity gate: PASS, 63/63 in both modes

Sample (`~/workspace/hr-gate69/list.txt`, 4 workers, inputs/outputs
in the persistent workspace per the round-64 lesson): 30 first
`pos2` rows + the 30 `tests/` `.prg` mentioning one of the 10 names
as a word (case-insensitive) + t1523/t1534/t1711. `.s` byte for
byte, rc and stderr identical; `*.stdout` excluded (round-34
lesson); a `.s` absent on both sides counts as identical
(round-56 lesson).

- Normal mode (no `--instrument`): **63 programs, 62 with `.s`,
  0 differences**. This is the pass that exercises the moved arms
  (round-67 lesson: thread code is rejected under `--instrument`).
  All 10 names are exercised: `hbc_mutex_create` in 26 `.s`,
  `hbc_mutex_lock` in 13, `hbc_mutex_unlock` in 12,
  `hbc_mutex_notify` in 18, `hbc_mutex_notify_all` in 4,
  `hbc_mutex_subscribe` in 18, `hbc_mutex_subscribenow` in 3,
  `hbc_thread_once_enter` in 3, `hbc_thread_once_claim` in 1,
  `hbc_mutex_queue_info` in 3; 0 thread rejections in normal mode.
- Instrument mode: **63 programs, 33 with `.s`, 0 differences**.
  29 thread programs are rejected identically under
  `--instrument` ("--instrument is not supported with threads in
  this increment"); `p111_object_data_threads_mutex_only.prg` is
  rejected identically by its own named rejection (object-valued
  DATA with threads).

Before binary `48521718...` (post-round-68, same sha as the
round-68 after binary, confirming the tree intact), built in the
mechanically reconstructed before tree `~/workspace/hr-before-r69`
(inverse script `~/workspace/hr-gate69/inverse69.py`); after binary
`628f4392...`.

## Verification (rustc 1.100.1)

- Build OK in 2m02s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes, `1.75 0.25 1.5`), compiled and run directly
  with the new binary (linked with `gcc -nostdlib`, since the
  emitted `.s` defines its own `_start`).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r69/results.tsv`):
  1249 exact channels + 616 expected compile rejections + 127
  legacy pos trims + 1 cli exact channels = 1993. hello, t1523,
  t1534, t1711 `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard -- not a regression, not touched.
  Record: `gen/linux-full-normal-r69/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 59 new notes +
44 new modules** (113 entries in `git status`; `git diff --stat`
reads 4,184 insertions / 23,731 deletions, alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
32,725). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote is `fd228c1` ("Add runtime support files and d04
delete-with-index test", 3 files: `runtime/chkstk_windows.c`,
`runtime/hrmemvar_impl.c`,
`tests/.../programs/d04_delete_with_index.prg`). It touches nothing
in our patch (no `src/hbc.rs`, no module of ours). No rebase done;
the next push must rebase onto `fd228c1`, not `69fc839`.

## Next candidates

The arms right after this run are the remaining `hb_h*` arms
(from `hb_hscan`, now line 17575), then the big arms
(`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236, generic
`Call` 385, `Bin` 263), each with its own study, no forcing.
