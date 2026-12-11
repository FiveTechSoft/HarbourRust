# HBC-SPLIT-CG-ERRORLEVEL-2026-12-09

Round 129 (2026-12-09): the `errorlevel` arm of `cg_expr_inner` was
separable whole and moved to new `src/cg_errorlevel.rs` (106 lines) as
dispatcher `handles` + `cg_errorlevel_builtin`, same shape as rounds
54-128. Single arm in `cg_expr_inner` placed exactly where it was
(after the `date` arm, before the `hb_milliseconds` arm);
`mod cg_errorlevel;` after `mod cg_padr;` (the dispatcher right before
it in match order -- the `date` arm between them is inline, no module).
`hbc.rs`: 29,512 -> 29,510 lines (-2 net: 4-line arm -> one-liner +
mod line).

## The arm

Old lines 15747-15750, 4 lines, 1 arm, 1 name -- the figure inherited
from the round-128 note was exact:

```rust
Expr::Call(id,args) if is_builtin(id,"errorlevel") => {
    if args.is_empty(){out.push_str("    movslq hbc_errorlevel(%rip), %rax\n");}
    else {cg_expr(&args[0],env,sigs,strs,out,target);out.push_str("    movslq hbc_errorlevel(%rip), %rdx\n    mov %eax, hbc_errorlevel(%rip)\n    mov %rdx, %rax\n");}
}
```

Getter reads the stored status, sign-extended into `%rax`. Setter
evaluates its argument FIRST (so nested setters work), then loads the
prior value into `%rdx`, stores the new value, and returns the prior
value in `%rax`. The final process status is the low 8 bits of the
stored value, via the exit syscall in the epilogue (see below).

## Audit

`~/workspace/hr-gate129/audit129.py`, before touching anything:

- Single contiguous arm among the 74 top-level `Call` arms, filtered
  by the exact guard text; the guard `is_builtin(id,"errorlevel")`
  hits exactly one top-level arm.
- 0 return/break/continue, 0 closures, braces 3/3 (arm brace + the
  `if` and `else` one-line blocks).
- `id` 0 times in the body -> dispatcher WITHOUT `id`, and the guard
  inspects ONLY `id`, so `handles` is the plain one-parameter form
  `handles(id: &str) -> bool` (round-115 precedent, unlike rounds
  114/122 where the guard also inspected args/env/sigs).
- The body uses args 2, env 1, sigs 1, strs 1, out 3, target 1 times
  -- every parameter is used, no `_` prefix; `args` keeps `&Vec<Expr>`.
- Bare `e` 0 times -> no extra `e` parameter (round-77/79/80/84 lesson).
- Free variables only via `super::`: `cg_expr`, `is_builtin`.
- No CODE mention of `"errorlevel"` in any `src/cg_*.rs` dispatcher.
  The other `errorlevel` mentions in `hbc.rs` are in other functions
  (checker admission L7800, `apply_moves` L13830, `expr_ty` L16690)
  or in the runtime epilogue (`.data` emission L23572, exit syscall
  L23661, lifecycle guard L28675) -- none of them is a `handles`.
- The `cg_expr_inner` match closes as the last statement of the
  function (fn ends L15916 pre-move) -- moot here anyway, since the
  body has 0 returns.
- Verbatim: 0 lines different (inverse check in `move129.py`, BEFORE
  writing `hbc.rs` -- round-122 lesson).

The `ERRORLEVEL_USED` thread-local is NOT touched by this arm: it is
set in `type_expr` (L7804) and read by the `.data` emission, the exit
syscall and the lifecycle guard -- all outside the moved span, so the
split does not disturb the lifecycle.

## Reachability

`type_expr` (L7800) admits `errorlevel` with zero or one I64
argument, ordinary Linux without macros; `expr_ty` returns `Ty::I64`.
So the arm is exercised by every `ErrorLevel()` getter and
`ErrorLevel(n)` setter -- in BOTH gate modes, with no target gate on
this path. Semantics per `tests/errorlevel/README.md` (oracle
core694428e1): `ErrorLevel()` initially 0, setter returns the prior
value and stores signed32; final process status is low8.

## Coverage

PASS in both modes, before and after (`covcheck129.py`, FAILURES: 0;
`cov-after/` byte-identical to `cov-before/` once the linked `.bin`
intermediates are excluded -- see below). 7 new probes in
`~/workspace/hr-gate129/probes/`:

- getter: `ErrorLevel()` -> `0`, 2 `hbc_errorlevel(%rip)` uses
  (1 getter + 1 exit mov), rc 0.
- setter: `ErrorLevel(7), ErrorLevel()` -> `0 7`, 4 uses
  (1 setter + 1 getter + 1 exit), rc 7.
- negative: `ErrorLevel(-1), ErrorLevel()` -> `0 -1`, rc 255
  (low-8 wrap).
- nested: `ErrorLevel(ErrorLevel(7)), ErrorLevel()` -> `7 0`,
  6 uses (2 setters + 1 getter + 1 exit), rc 0.
- expression arg: `ErrorLevel(3+4), ErrorLevel()` -> `0 7`, rc 7.
- Var arg: `LOCAL n := 42`, `ErrorLevel(n), ErrorLevel()` ->
  `0 42`, rc 42.
- wrap: `ErrorLevel(258), ErrorLevel()` -> `0 258`, rc 2.

Plus 2 compile rejections with the named error (`ErrorLevel(1, 2)`
"takes zero or one i64 argument", `ErrorLevel("hi")` "setter
requires i64"), the 8 `tests/errorlevel/` fixtures (changed-exit
rc 11, getter-setter rc 2, nested rc 0, quit rc 7, reject-llvm rc 7
with empty stdout -- it compiles on Linux, the rejection is
LLVM-only -- reject-windows rc 7 likewise, startup rc 9, wrap32
rc 1) and the 8 reject-* fixtures, all rc 1 with the named error
(reject-strdyn and reject-thread fail at the lifecycle guard
"excludes threads and macros").

Marker note (rounds 108/110/114/118/123 lesson): the marker is
`hbc_errorlevel(%rip)` -- total uses = 1 per getter site + 2 per
setter site + 1 exit mov; stores (`mov %eax, hbc_errorlevel(%rip)`)
= setter sites. The `.data` label `hbc_errorlevel:` and the exit
`mov hbc_errorlevel(%rip), %edi` are emitted once per program by the
epilogue, not by this arm, so they are asserted as present (1 each),
not as arm markers. `?` prints each value in a field of 10 with no
trailing newline.

Correction on the coverage comparison (this round's finding): after
the move, `diff -r cov-before cov-after` listed only the linked
`.bin` intermediates as differing. That is the round-34 lesson in
another form: `as` records the input `.s` path as an STT_FILE symbol
in the linked binary, and the two runs link from different
directories (`cov-before/` vs `cov-after/`). The `.s` files are
byte-identical and the `.run` outputs were compared in memory by
`covcheck129.py` and matched (FAILURES: 0). With the `.bin` files
removed, `diff -r` reports the two trees byte-identical. The `.bin`
files are intermediates, not evidence.

## Assembler gate

PASS, 61/61 in both modes (`~/workspace/hr-gate129/list129.txt`,
`gate129.sh`, 4 workers): 30 first pos2 + the 19 `.prg` mentioning
`ErrorLevel(` + the 9 probes + t1523/t1534/t1711. `.s` byte for byte,
rc and stderr identical (50 `.s` per side in each mode; the other 11
are expected compile rejections). Before binary `80b792e9...`
(post-round 128), after binary `45c941fa...`.

## Verification

- Build OK in 1m33s, rustc 1.100.1, 9 warnings, 0 errors
  (`build129.log`; a `touch` rebuild after the gate reproduced the
  identical sha `45c941fa...`, so the gate results still stand).
- `cargo test --release`: 142/142 (`cargotest129.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences, unchanged vs rounds 107-128) (`audit129.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes (`bytecheck129.log`); the 4 `.out`
  diffs are only the embedded before/after path (round-34 lesson),
  verified by direct diff.
- Full manifest `--instrument`: 1993/1993, header `instrument true`,
  row-audited (1993 data rows, indices 0-2023, all `pass=true`,
  `gen/linux-full-instrument-r129/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): 1992/1993, row-audited (1998 lines = 5 header + 1993
  data rows; only FAIL `tests/t230_registry_guard.prg`, the expected
  instrument-only guard; the runner exits 1 for that single expected
  failure, `gen/linux-full-normal-r129/`).
- Hello, t1523, t1534, t1711 `exact channels` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no rebase
  or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

## Next candidate

The `descend` arm (L15758 post-splice), then `hbc_main_arg`
(L15807 post-splice -- the round-128 figure L15809 was pre-move,
minus 2 net lines). Each with its own study, no forcing.

## Post-splice line numbers (verified against the tree BEFORE reporting, round-124 lesson)

- `mod cg_errorlevel;`: line 92.
- Dispatch arm: L15748 post-splice (L15747 pre-move + 1 for the mod line).
- `descend` arm: L15758. `hbc_main_arg` arm: L15807
  (verified with grep in `cg_expr_inner`).
- `cg_expr_inner` ends L15914 (was L15916, -2 net).
- `ERRORLEVEL_USED` set in `type_expr`: L7805 (was L7804, +1 mod line).
- `expr_ty` errorlevel: L16688 (was L16690, -2 net).
- `.data` emission: L23570 (was L23572, -2 net).
