# HBC-SPLIT-CG-HBC-QUIT — round 132 (2026-12-09)

The `hbc_quit` arm of `cg_expr_inner` was separable whole and moved
to new `src/cg_hbc_quit.rs` (131 lines, measured) as dispatcher
`handles` + `cg_hbc_quit_builtin`, same shape as rounds 54–131.
Single arm in `cg_expr_inner` placed exactly where it was (after the
`cg_hbc_main_arg` dispatcher, before the `cg_hbc_set_epoch`
dispatcher); `mod cg_hbc_quit;` after `mod cg_hbc_main_arg;`.
`hbc.rs`: 29,476 → 29,472 lines (-4 net: 6-line arm → one-liner + mod line).

The arm (old lines 15778–15783, 6 lines, 1 arm, 1 name — the figure
inherited from the round-131 note was exact): QUIT jumps back to
`_start`, just after `call hbc_fn_main` — the slot below the recorded
stack pointer still holds that return address. Two routes, chosen at
COMPILE time by the `EXIT_QUIT_ROUTE` thread-local: with INIT or EXIT
procedures, restore rsp from `hbc_quit_rsp`, test
`hbc_exit_quit_target`, and jump to `.Lexit_hooks_begin` (run the
EXIT hooks) or `.Lexit_hooks_done` (skip them); without them, restore
rsp, `sub $8, %rsp`, `ret` — straight back to `_start`.

## Audit

`~/workspace/hr-gate132/audit132.py`, before touching anything: single
contiguous arm among the 74 top-level `Call` arms by the `=> {`
regex; 0 return/break/continue, 0 closures, braces 3/3; `id` 0 times
in the body → dispatcher WITHOUT `id`, and the guard inspects ONLY
`id`, so `handles` is the plain one-parameter form
`handles(id: &str) -> bool` (round-115 precedent); the body uses
ONLY `out` (2 times), `args`/`env`/`sigs`/`strs`/`target` 0 times,
bare `e` 0 times — so the dispatcher takes only (`out`), the
smallest dispatcher signature of the round-54–132 runs (round-131's
`cg_hbc_main_arg` took `args`/`out`; round-116's `cg_memvar_read`
took `args`/`strs`/`out`); the original guard pattern is
`Expr::Call(id,_)`, and the dispatch arm keeps `Expr::Call(id, _)`.
Verbatim: 0 lines different (inverse check in `move132.py`, BEFORE
writing `hbc.rs` — round-122 lesson). No CODE mention of
`"hbc_quit"` in any `src/cg_*.rs` dispatcher, so no overlap. The
other `hbc_quit` mentions in `hbc.rs` are in other functions (the
parser L2450 turning QUIT into `Expr::Call("hbc_quit", vec![])`,
the checker admission L8021, `apply_moves` L13865, `expr_ty`
L16714, the epilogue L23533–23649). The `cg_expr_inner` match DOES
close as the last statement of the function (fn ends L15880
pre-move) — moot here anyway, since the body has 0 returns.

Caveat on the arm count: the `=> {` regex misses `id,_` arms such
as this one, `altd` and `hbc_blocknil`, so the true top-level `Call`
arm count is higher than 74. The arm is unique by exact guard text,
verified by grepping the match.

The only free name is the thread-local `EXIT_QUIT_ROUTE`
(`hbc.rs` L196), imported by name via `use super::EXIT_QUIT_ROUTE;`
— it is set at `hbc.rs` L28640 from `any(init || name ends with
"$exit") && QUIT_USED`, i.e. true exactly when the program has an
INIT procedure or an EXIT procedure and uses QUIT.

## Coverage

PASS in both modes, before and after (`covcheck132.py`,
FAILURES: 0; `cov-after/` byte-identical to `cov-before/`,
excluding the linked `.bin`/`.exe` files — the round-129 lesson:
`as` records the input `.s` path as an STT_FILE symbol in the
linked binary, so binaries differ by directory even when the `.s`
files are byte-identical).

4 new probes in `~/workspace/hr-gate132/probes/`:

- `probe132-quit-plain.prg` — plain QUIT in main, no INIT/EXIT
  procedures: ret route, output `"\nbefore"`, the `? "after"` after
  QUIT never prints.
- `probe132-quit-hooks.prg` — QUIT in main + EXIT hook: hooks
  route, `"\nmain\nexit"`.
- `probe132-quit-in-exit.prg` — QUIT inside the EXIT procedure
  itself: hooks route, `"\nmain\nexit"`.
- `probe132-quit-init.prg` — QUIT in main + an INIT procedure
  alone: hooks route, `"\ninit\nmain"`.

Plus 11 fixtures, all with exactly 1 hooks-route site and 0
ret-route sites, run outputs byte-exact on both binaries:

- `tests/exit-quit/main.prg` — `"\nmain\nfirst\nsecond"`.
- `tests/exit-quit/first.prg` — QUIT in FirstHook,
  `"\nmain\nfirst"`.
- `tests/exit-quit/deep.prg` — QUIT in a callee from FirstHook,
  `"\nmain\nfirst\ndeep"`.
- `tests/init-exit-quit/main.prg` —
  `"\ninit2\ninit1\nmain\nexit1\nexit2"`.
- `tests/init-exit-quit/exit.prg` — QUIT in FirstExit,
  `"\ninit2\ninit1\nmain\nexit1"`.
- `tests/exit-hooks/quit-hook.prg` and `quit-main.prg` —
  `"\nmain\nexit"` each.
- `tests/init-quit-noexit/direct.prg` — QUIT in INIT Second,
  `"\nsecond"` (see below).
- `tests/init-quit-noexit/deep.prg` — `"\nsecond\ndeep"`.
- `tests/init-quit-noexit/c2-main.prg` — `"\ninit\nmain"`.
- `tests/init-quit-noexit/c2-callee.prg` — `"\ninit\nmain\ndeep"`.

Plus `tests/errorlevel/quit.prg` (markers only: 1 hooks site;
the `ErrorLevel()` return semantics in the hook output are not
pinned here).

Corrections against expectations (not against the code): INIT
procedures run in REVERSE source order (per the exit-hooks
README), so the init-exit-quit fixtures print `init2` before
`init1`; the first covcheck pass expected source order and was
fixed. And QUIT during INIT without EXIT hooks is a RUNNING
route, not a rejection: `direct.prg` prints `"\nsecond"` and
exits 0 — INIT runs in reverse, Second's QUIT skips the remaining
INITs and Main.

Marker note (rounds 108/110/114/118/123 lesson): the marker is
`je .Lexit_hooks_begin` (hooks route) vs the PAIR
`mov hbc_quit_rsp(%rip), %rsp` immediately followed by
`sub $8, %rsp` (ret route). The prologue's
`mov %rsp, hbc_quit_rsp(%rip)` (store, opposite direction)
matches neither pattern.

## Pre-existing finding, NOT a regression

The "QUIT inside an INIT procedure" rejection at `hbc.rs` L23533
is DEAD code: it requires `!EXIT_QUIT_ROUTE`, but
`EXIT_QUIT_ROUTE` is set exactly when an init/`$exit` func exists
and QUIT is used — while the second conjunct requires an init
func containing `hbc_quit`. The conjunction can never fire. QUIT
in INIT is a running route (init-quit-noexit fixtures above), not
a rejection. Fixing or removing the dead check is a separate
change.

## Gate

Assembler gate 70/70 PASS in both modes (`list132.txt`: 30 first
`pos2` + the 29 `.prg` mentioning `QUIT`/`hbc_quit` + exit-quit /
init-exit-quit / init-quit-noexit / exit-hooks / errorlevel
fixtures + 4 probes + t1523/t1534/t1711; 67 `.s` per side in each
mode; the other 3 are expected compile rejections).
Before binary `9fa1d0cc…` (post-round-131,
`~/workspace/hr-gate132/hbc-before`), after binary `9d28daf2…`.

## Verification

- Build OK 1m34s, rustc 1.100.1, 9 warnings, 0 errors
  (`build132.log`); the before binary was built from a full
  rebuild (`touch src/*.rs`, round-129 lesson) in 1m33s
  (`build132-before.log`).
- `cargo test --release`: 142/142 (`cargotest132.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes (`.s`/`.err`/`.rc` and run
  output identical; the 4 `.out` diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing —
  `bytecheck132.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences, unchanged vs rounds 107–131) (`audit132.log`).
- Instrument manifest 1993/1993, row-audited (header `instrument
  true`; `results.tsv` 1998 lines = 5 header + 1993 data rows,
  all `pass=true`) — `gen/linux-full-instrument-r132/`.
- Normal manifest 1992/1993 (header `instrument false`;
  `results.tsv` 1998 lines = 5 + 1993 rows counted; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only
  guard; the runner exits 1 for that single expected failure) —
  `gen/linux-full-normal-r132/`.
- Hello, t1523, t1534, t1711 `exact channels` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no
  rebase or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

Gate inputs and before binary in `~/workspace/hr-gate132/`
(`hbc-before`, `hbc-before.rs`, `audit132.py`, `move132.py`,
`gate132.sh`, `bytecheck132.sh`, `list132.txt`, `covcheck132.py`,
`cov-before/`, `cov-after/`, `probes/`, logs). Before tree in
`~/workspace/hr-before-r132/`.

Accumulated unpushed patch: 10 modified files + 122 new notes +
107 new modules; real figure `hbc.rs` 52,081 (HEAD) → 29,472
lines. HEAD local still `45f6b8ca`; next push must rebase onto
`920a742`.

## Next candidate

The remaining inline one-liners in match order: `date` (L15748),
`hb_milliseconds` (L15752), `seconds` (L15755), `time` (L15758),
`altd`/`ctinit`/`ctexit` (L15772), `hbc_blocknil` (L15775) — plus
the `@dynchain`/`@dynchain_d` arm (L15609, a bigger study) and the
non-`Call` tail arms. Each with its own study, no forcing.
