# HBC-SPLIT-CG-HB-MEMOREAD-2026-12-08

Round 111 (2026-12-09): the `hb_memoread` (`hb_MemoRead(path)`)
`Expr::Call` arm of `cg_expr_inner` moved whole to new
`src/cg_hb_memoread.rs`, same method as rounds 14-110. No commit, no
push (remote `dace2f71`, verified at start and end; next push must
rebase onto the remote in force).

## What moved

- Single arm L15946-15952 (7 lines), confirmed by
  `~/workspace/hr-gate111/audit111.py` — the figure inherited from the
  round-110 note was exact. (The L15949-15955 range in the round-110
  module header was a stale pre-splice estimate; re-verify line ranges
  in the tree before citing them, round-109 lesson.)
- Dispatcher `cg_hb_memoread::handles(id)` /
  `cg_hb_memoread::cg_hb_memoread_builtin(args,env,sigs,strs,out,target)`
  sits exactly where the arm stood (after the round-110 `cg_fclose`
  dispatcher, before the `freadstr` arm); `mod cg_hb_memoread;` after
  `mod cg_fclose;` (hbc.rs L101).
- Body verbatim, dedent 8 (all 5 body lines 12-space indent).
  `hbc.rs` 29,698 -> 29,693 lines (arm 7 -> 1-liner + mod line).

## Separability audit (audit111.py, before touching anything)

- Arm unique among the 122 arms, filtered by the exact guard text
  `is_builtin(id,"hb_memoread") => {` (round-91 lesson). The same
  text also appears at L6246 (`type_expr`), L13850 (apply-moves) and
  L16953 (`expr_ty`) — different functions, not this match.
- 0 `return` / 0 `break` / 0 `continue`; brace balance 2/2; 0
  closures in the body (`matches!` is a macro, round-109 lesson, not a
  closure); no `process::exit`; no string-continuation lines.
- Body uses `id` 0 times, so the dispatcher goes WITHOUT `id`
  (rounds 82-89, 91, 93-99, 101-104, 106-110 pattern); `handles`
  still takes `id: &str`. All other parameters used (`args` 1, `env`
  2, `sigs` 2, `strs` 1, `out` 4, `target` 1), none with `_` prefix;
  `args` keeps the exact bound type `&Vec<Expr>`; bare `e` 0 times,
  so no extra `e` parameter. Imports: `cg_value`, `expr_ty`,
  `is_builtin`, `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- `hbc_fileio_memoread` template: the arm (L15949) is the ONLY
  emitter in the tree; the only other mention is the runtime-linker
  `contains` check at L26908, which links `memoread_linux.s` when the
  template is present and emits nothing itself.
- Match closes L16101, fn L16102 — the match IS the last statement of
  the function (moot here, 0 returns).

## Reachability

Verified against the `type_expr` guard at L6246-6250 before writing
this (round-102 lesson): admits `hb_memoread` only on ordinary Linux
native (`CURDIR_LINUX_NATIVE`, set from the target only — NOT from
`--instrument`, so the arm is exercised in BOTH gate modes) with the
decimal-local profile and outside macro context, and only with exactly
1 argument of type `Str`|`StrOwn`; the `expr_ty` guard at L16953
returns `Ty::StrOwn`. So `args[0]` is always present and typed.

## Coverage (covcheck111.py, before binary, both modes: PASS)

Sites classified positionally by the `hbc_freestr` between each `call
hbc_fileio_memoread` and its `add $32,%rsp` (round-108 lesson):

- `temp` branch (3 sites): `tests/memoread/boundary.prg` L4
  (`hb_MemoRead(AllTrim(...))`) and new probes
  `~/workspace/hr-gate111/probes/probe111-temp.prg` (concatenation
  `"..."+"..."` and `AllTrim(...)`, 2 sites).
- Non-`temp` branch (11 sites): `tests/memoread/binary.prg` (6:
  mr_read-body Var, 4 literals, Var `p`), `boundary.prg` (2
  literals), `runtime-size.prg` (1 literal) and
  `probe111-false.prg` (1 literal + 1 Var).
- The first covcheck111 run hypothesised 7 sites for `binary.prg`
  and FAILED; the corrected count (6) was verified against the
  emitted `.s`, not assumed — the mr_read-body site is a Var, not a
  second literal.
- Coverage re-verified identical on the after binary (cov-after/):
  PASS, 0 mismatches.
- The limit-* fixtures in `tests/memoread/` fail in `type_expr`
  before codegen, so the arm never runs for them and they are not
  gate rows.

## Verification

- Build OK 1m36s release (rustc 1.100.1), 9 warnings (baseline).
- `cargo test --release`: 142/142.
- Assembler gate (211 programs: round-110 list + memoread
  binary/boundary/runtime-size + probe111-temp/false):
  0 differences in `--instrument` and in normal mode (167 with `.s`
  in each mode).
- hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical); the 4 `.out` diffs are only the
  embedded before/after path, round-34 lesson, verified normalizing.
- Instrument manifest 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r111/`); normal 1992/1993 (header
  instrument false; only FAIL `tests/t230_registry_guard.prg`, the
  expected instrument-only guard).
- Label audit: 0 collisions (533 templates, 1546 occurrences,
  unchanged vs rounds 107-110).
- Remote verified at the start and end: `dace2f71`, no changes; no
  rebase or merge.
- Gate inputs and before binary in `~/workspace/hr-gate111/`
  (`hbc-before`, sha `79238c52…`, `hbc-before.rs`, `audit111.py`,
  `move111.py`, `gate111.sh`, `bytecheck111.sh`, `list111.txt`,
  `covcheck111.py`, `cov-before/`, `cov-after/`, `probes/`, build /
  test / manifest / gate logs). Note: `audit111.py` run after the
  move fails by design (the arm is gone); `audit111.log` was
  regenerated from the saved `hbc-before.rs`.

## Accumulated patch

10 modified files + 101 new notes + 86 new modules; real figure
`hbc.rs` 52,081 (HEAD) -> 29,693 lines. HEAD local still `45f6b8ca`;
next push must rebase onto `dace2f71`.

## Next candidate (round 112)

The `freadstr` arm (L15948-15952 after the splice, verified in the
spliced lines by move111.py — not a pre-splice estimate): 5 lines,
single `is_builtin(id,"freadstr")` guard, body uses `id` 0 times
(dispatcher WITHOUT id), Dyn branch (`hbc_dyn_to_i64`) over `args[0]`
and an `Expr::Int` literal branch over `args[1]`.
