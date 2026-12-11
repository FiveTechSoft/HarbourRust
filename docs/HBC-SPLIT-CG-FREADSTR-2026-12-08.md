# HBC split: the `freadstr` arm of `cg_expr_inner` (round 112, 2026-12-09)

The `freadstr` (`FReadStr(handle, count)`) `Expr::Call` arm of `cg_expr_inner`
(L15948-15952, 5 lines) moved whole to new `src/cg_freadstr.rs` as
dispatcher `handles(id)` + `cg_freadstr_builtin(args, env, sigs, strs,
out, target)`, body verbatim, dedent 8. The dispatcher sits exactly
where the arm stood (after the `cg_hb_memoread` dispatcher, before the
`cg_str_builtins` dispatcher). `mod cg_freadstr;` added after
`mod cg_hb_memoread;`. Same method as rounds 14-111.

## Separability audit

`~/workspace/hr-gate112/audit112.py`, run before touching anything:

- The arm appears exactly once as a top-level arm of the
  `cg_expr_inner` match (122 arms), filtered by the exact guard text
  `is_builtin(id,"freadstr") => {` (round-91 lesson: the same text also
  appears in other functions -- the `type_expr` guard at L6255, L6265
  and L6266 and the `expr_ty` guard at L16949 -- different functions,
  not this match; no other dispatcher's `handles` mentions `freadstr`).
  `is_builtin` is exact case-insensitive equality, so the guard cannot
  match `fread`, `fcreate`, `fopen` or `fwrite`.
- 0 `return` / 0 `break` / 0 `continue`; brace balance 3/3 (arm `{`,
  single-line Dyn `if {...}`, single-line `if let ... {...}`); no
  nested fns; no `process::exit`; ZERO closures in the body (the guard
  has no `||`; the body has no `matches!` at all).
- Body: 3 lines, all 12-space indent (dedent 8); no multi-line
  string literal, no string-continuation lines; the `format!` template
  is a single physical line.
- Body uses `id` 0 times, so the dispatcher goes WITHOUT `id`
  (rounds 82-89, 91, 93-99, 101-104, 106-111 pattern); `handles`
  still takes `id: &str`. All other parameters used (`args` 3, `env`
  2, `sigs` 2, `strs` 1, `out` 3, `target` 1), so none carries the `_`
  prefix; bare `e` 0 times, so no extra `e` parameter.
- The `cg_expr_inner` match closes as the last statement of the
  function (match L16096, fn L16097) -- moot here anyway, since the
  body has 0 returns.
- The `hbc_fileio_readstr` template: the arm itself (hbc.rs L15951)
  is the ONLY mention in the whole `src/` tree; there is no
  runtime-linker `contains` check for it (unlike `hbc_fileio_memoread`
  in round 111). (Audit-script caveat: the blanked-text marker check
  in audit112.py reports the template MISSING because it lives inside
  a `format!` string literal that the stateful scanner blanks; the raw
  span line L15951 confirms it is present.)

## Reachability

Verified against the `type_expr` guard at L6253-6266 before writing
this (round-102 lesson): it admits `freadstr` only on ordinary Linux
native (`CURDIR_LINUX_NATIVE`, set from the target only -- NOT from
`--instrument`, so the arm is exercised in BOTH gate modes), with
exactly 2 arguments; `args[0]` must be `I64` or a Dyn `Var` (L6259-6260:
the Dyn exception applies only to `i==0` and `Expr::Var`); `args[1]`
must be an `Expr::Int` literal in 1..1048576 (L6265); the `expr_ty`
guard at L16949 returns `Ty::StrOwn`.

## Coverage

Verified on the before binary, before the move, in both modes
(`~/workspace/hr-gate112/cov-before/`, covcheck112.py: PASS, all rc 0;
re-verified identical on the after binary, `cov-after/`). Sites
classified positionally by the `call hbc_dyn_to_i64` immediately
before the `mov %rax, %rdi` of each `call hbc_fileio_readstr`
(round-108 lesson) -- 37 sites in total:

- Dyn branch -- 26 sites: tests/fileio-linux/programs/paths.prg (3),
  tests/flink-linux/programs/io-state.prg (1: `h:=r`, both Dyn),
  tests/fread-linux/programs/boundary.prg (21) and the new probe
  `~/workspace/hr-gate112/probes/probe112-dyn.prg` (1: `LOCAL h, s :=
  "hello"`, `h:=-1`).
- Non-Dyn branch -- 11 sites: tests/fileio-linux/programs/basic.prg
  (3, incl. the literal `FReadStr(-1,7)`), bounds.prg (2),
  consumption.prg (3), ownership.prg (2) and io-state.prg (1: the
  literal `FReadStr(-1,1)`).

The first covcheck112 run hypothesised io-state `[False, False]` and
boundary all-False and FAILED on both; the corrected counts were
verified against the emitted `.s`, not assumed -- a `LOCAL h` with no
initializer is Dyn and assignments (`h:=FCreate(...)`,
`h:=FOpen(...)`, `h:=r`) do NOT narrow it (round-110 lesson,
re-confirmed here).

The `if let Expr::Int(v)=&args[1]` branch always matches in admitted
programs: the `type_expr` guard (L6265) rejects any non-literal count
before codegen, so the no-emit fallthrough is unreachable via
`type_expr` and has no probe; the code still moves verbatim, so the
semantics are preserved regardless.

## Verification

- Build OK 1m28s release (rustc 1.100.1), 9 warnings;
  `cargo test --release` 142/142.
- Assembler gate (212 programs, round-111 list + probe112-dyn):
  0 differences in `--instrument` and in normal mode (168 with `.s`
  in each mode).
- Coverage re-verified identical on the after binary: PASS.
- hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical; hello 50 bytes; the 4 `.out` diffs are
  only the embedded before/after path, round-34 lesson, verified
  normalizing).
- Instrument manifest 1993/1993 (header instrument true,
  gen/linux-full-instrument-r112/), normal 1992/1993 (header instrument
  false; only FAIL tests/t230_registry_guard.prg, the expected
  instrument-only guard).
- Label audit 0 collisions (533 templates, 1546 occurrences,
  unchanged vs rounds 107-111).
- Remote verified at the start and end: dace2f71, no changes; no
  rebase or merge. No commit, no push.
- Gate inputs and before binary in `~/workspace/hr-gate112/`
  (hbc-before, hbc-before.rs, audit112.py, move112.py, gate112.sh,
  bytecheck112.sh, list112.txt, covcheck112.py, cov-before/,
  cov-after/, probes/, build/test/manifest/gate logs).
- Accumulated unpushed patch: 10 modified files + 102 new notes + 87
  new modules; real figure hbc.rs 52,081 (HEAD) -> 29,690 lines.
  HEAD local still 45f6b8ca; next push must rebase onto dace2f71.
  README and docs/BASELINE-2026-11-13.md intact.

## Next candidate (round 113)

The next inline arm after the splice is L15955-15958 (verified in the
spliced lines by move112.py): `Expr::Call(id, args) if
is_output_call(id) => {` -- audit its separability
(return/break/continue, closures, id uses, branch coverage) before
moving it.
