# HBC split: hb_threadjoin / hb_threadwait / hb_threadself / hb_threadid / hb_threadismain / hb_threaddetach / hb_threadwaitforall arms of cg_expr_inner (round 68, 2026-12-08)

The thread-family arms of `cg_expr_inner` were separable whole and
moved to a new module `src/cg_thread_builtins.rs` (177 lines) as
dispatcher `handles` + `cg_thread_builtin`, same shape as rounds
54-67. One arm in `cg_expr_inner` placed exactly where
`hb_threadjoin` was. `hbc.rs`: **33,259 -> 33,133 lines** (-126 net).

## What moved

Old `hbc.rs` lines 17571-17698 (128 lines, 7 arms, 7 names), the
contiguous run right after the round-67 `hb_threadstart` arm:

- `hb_threadjoin` (59 lines): `hbc_thread_join_grab` (rdi=handle ->
  rax=ok, rdx=result tag, rcx=result payload, fresh ownership for the
  caller). With a `ByRef` second argument the result is stored into
  the variable after releasing the slot's previous payload (owned
  string, or object when classes are active); without it the result
  is discarded, freeing an owned-string payload.
- `hb_threadwait` (29 lines): the handle waits on the stack (f64
  literal loading clobbers rdi); optional second argument is a
  timeout in seconds, F64 via `cg_f64_load` and *1000, else
  `imul $1000`; no second argument waits forever (`-1`).
- `hb_threadself` (6 lines): `hbc_thread_self`, tag 14.
- `hb_threadid` (15 lines): no argument -> this thread's kernel tid
  (`hbc_thread_id`); with a handle -> the tid the worker stored at
  boot, offset 80 (`hbc_thread_id_of`).
- `hb_threadismain` (6 lines): `hbc_thread_is_main`.
- `hb_threaddetach` (7 lines): `hbc_thread_detach` on the handle.
- `hb_threadwaitforall` (6 lines): `hbc_thread_waitall`, returns 1.

The mutex family (`hb_mutexcreate` onwards, now line 17573) was NOT
moved: it is the next run and its own round. The remaining `hb_h*`
arms (`hb_hscan` onwards, now line 17983) are separate
arms much later in `cg_expr_inner`, not part of this run.

## Separability audit (before touching anything)

- Run contiguous, match order preserved.
- No builtin name of the run appears in any other top-level arm
  guard of `cg_expr_inner` (checked by program over the top-level
  arms; each name hits exactly one guard, this one; the only other
  textual hit of "hb_threadwait" is the substring inside the
  "hb_threadwaitforall" guard line itself). The twelve earlier
  dispatcher `handles` disjunctions do not include these names.
- No `return`/`break`/`continue` in the span, so no
  dispatcher-return equivalence argument is needed.
- Free identifiers: `cg_expr`, `cg_f64_load`, `expr_ty`, `fresh_lbl`,
  `is_builtin` (all via `super::`), the `CLASSES` thread-local (via
  `super::`, same pattern as `BLOCK_CAPTURES` in round 61), and the
  AST/codegen types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim: reconstructing the arms from the dispatcher reproduces
  the original span with **0 lines different** (inverse check in
  `~/workspace/hr-gate68/move68.py`, before writing anything).

## Mechanical changes, all forced by the move

Each arm `Expr::Call(id,args) if <guard> => { ... }` becomes a
branch `if <guard> { ... }` / `} else if <guard> { ... }` of one
if/else chain; the bodies stay byte-identical (12-space indent
kept). No guard was parenthesised, so no `unused_parens` tweak was
needed (unlike round 55), and every chain line is on its own line
with its own trailing newline (round-60 lesson). The chain and the
function are both closed (round-67 lesson: verify brace balance of
the new module before compiling).

## Incidents

- The move script's brace-balance assert failed on the first run
  (36 `{` vs 37 `}`) before writing anything. The imbalance was not
  in the code: the header comment line
  `` `if <guard> { ... }` / `} else if <guard> { ... }` `` carries
  2 opens and 3 closes in a naive count. Reworded to
  `` `if <guard> { ... }` / `else if <guard> { ... }` ``; the real
  (comment-free) balance is 33/33. Lesson: a naive brace counter
  counts comment braces too -- keep header comments brace-balanced
  or count code lines only.
- The first two full-manifest attempts failed at once with the
  runner's usage error. Cause found and reproduced: I passed
  `--target=linux` (equals form) to `run_native_manifest`, which
  only accepts the space form `--target linux` (its arg parser
  matches exact strings). Harness slip, not a repo problem. The
  instrument manifest was then run with the space form into
  `/tmp/test-manifest-r68` and the record copied to
  `gen/linux-full-instrument-r68/`; the normal manifest ran directly
  into `gen/linux-full-normal-r68/`. No figure depends on the failed
  attempts.

## Assembler-identity gate: PASS, 123/123 in both modes

Sample (`~/workspace/hr-gate68/list.txt`, 4 workers, inputs/outputs
in the persistent workspace per the round-64 lesson): 30 first
`pos2` rows + the 90 `tests/` `.prg` mentioning one of the 7 names
as a word (case-insensitive) + t1523/t1534/t1711. `.s` byte for byte,
rc and stderr identical; `*.stdout` excluded (round-34 lesson); a
`.s` absent on both sides counts as identical (round-56 lesson).

- Normal mode (no `--instrument`): **123 programs, 105 with `.s`,
  0 differences**. This is the pass that exercises the moved arms
  (round-67 lesson: thread code is rejected under `--instrument`).
  All 7 arms are exercised: `hbc_thread_join_grab` in 72 `.s`,
  `hbc_thread_wait` in 72, `hbc_thread_self` in 3,
  `hbc_thread_id`/`hbc_thread_id_of` in 2, `hbc_thread_is_main` in
  1, `hbc_thread_detach` in 2, `hbc_thread_waitall` in 1; 0 thread
  rejections in normal mode.
- Instrument mode: **123 programs, 33 with `.s`, 0 differences**
  (thread programs rejected identically under `--instrument`, as in
  round 67).

Before binary `f896ecab...` (post-round-67, same sha as the round-67
after binary, confirming the tree intact), saved in
`~/workspace/hr-before-r68/hbc`; after binary `48521718...`.

## Verification (rustc 1.100.1)

- Build OK in 1m30s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes, `1.75 0.25 1.5`), compiled and run directly
  with the new binary (linked with `gcc -nostdlib`, since the
  emitted `.s` defines its own `_start`).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r68/results.tsv`):
  1249 exact channels + 616 expected compile rejections + 127
  legacy pos trims + 1 cli exact channels = 1993. hello, t1523,
  t1534, t1711 `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`,
  the known instrument-only guard -- not a regression, not touched.
  Record: `gen/linux-full-normal-r68/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 58 new notes +
43 new modules** (111 entries in `git status`; `git diff --stat`
reads 4,007 insertions / 23,146 deletions, alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
33,133). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote advanced during this round: `origin/main` is now `fd228c1`
("Add runtime support files and d04 delete-with-index test", 3
files, 121 insertions: `runtime/chkstk_windows.c`,
`runtime/hrmemvar_impl.c`,
`tests/.../programs/d04_delete_with_index.prg`). It touches nothing
in our patch (no `src/hbc.rs`, no module of ours). No rebase done;
the next push must rebase onto `fd228c1`, not `69fc839`.

## Next candidates

The arms right after this run are the mutex family
(`hb_mutexcreate`, `hb_mutexlock`, `hb_mutexunlock`,
`hb_mutexeval`, `hb_mutexnotify`/`hb_mutexnotifyall`,
`hb_mutexsubscribenow`, `hb_threadonce`, `hb_mutexsubscribe`,
`hb_mutexqueueinfo`), then the remaining `hb_h*` arms (from
`hb_hscan`), then the big arms (`Expr::Send` 312, `valtype` 331,
`Call` dbf-result 236, generic `Call` 385, `Bin` 263), each with
its own study, no forcing.
