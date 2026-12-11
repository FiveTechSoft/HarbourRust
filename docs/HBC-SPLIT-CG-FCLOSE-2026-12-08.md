# HBC split: the `fclose` arm of `cg_expr_inner` (round 110, 2026-12-09)

The `fclose` (`FClose(handle)`) `Expr::Call` arm of `cg_expr_inner`
(L15944-15948, 5 lines) moved whole to new `src/cg_fclose.rs` as
dispatcher `handles(id)` + `cg_fclose_builtin(args, env, sigs, strs,
out, target)`, body verbatim, dedent 8. The dispatcher sits exactly
where the arm stood (after the `cg_fwrite` dispatcher, before the
`hb_memoread` arm). `mod cg_fclose;` added after `mod cg_fwrite;`.
Same method as rounds 14-109.

## Separability audit

`~/workspace/hr-gate110/audit110.py`, run before touching anything:

- The arm appears exactly once as a top-level arm of the
  `cg_expr_inner` match (122 arms), filtered by the exact guard text
  `is_builtin(id,"fclose") => {` (round-91 lesson: the same text also
  appears in other functions -- the `type_expr` guard at L6264 and
  the `expr_ty` guard at L16958 -- different functions, not this
  match). `is_builtin` is exact case-insensitive equality, so the
  guard cannot match `fread`, `fcreate`, `fopen`, `fwrite`,
  `freadstr` or `hb_memoread`.
- 0 `return` / 0 `break` / 0 `continue`; brace balance 2/2 (arm `{`
  + Dyn `if {...}`); no nested fns; no `process::exit`; ZERO closures
  in the body (the guard has no `||`).
- Body: 3 lines, all 12-space indent (dedent 8); no multi-line
  string literal, no string-continuation lines.
- Body uses `id` 0 times, so the dispatcher goes WITHOUT `id`
  (rounds 82-89, 91, 93-99, 101-104, 106-109 pattern); `handles`
  still takes `id: &str`. All other parameters used (`args` 2, `env`
  2, `sigs` 2, `strs` 1, `out` 3, `target` 1), so none carries the
  `_` prefix; `args` keeps `&Vec<Expr>`; bare `e` 0 times, so no
  extra `e` parameter.
- The `hbc_fileio_close` template is mentioned nowhere else in
  `src/*.rs` except the arm itself (hbc.rs L15947).
- The match closes as the last statement of the function (match
  L16104, fn L16105) -- moot, 0 returns.
- The figure inherited from round 109 was exact (L15944-15948);
  the L15952-15956 range in the round-109 module header was a stale
  pre-splice estimate (round-109 lesson).

## Coverage (before binary, before the move)

`~/workspace/hr-gate110/covcheck110.py` on the before binary, both
modes: PASS, 0 mismatches. Both branch dimensions covered, sites
classified positionally by the `hbc_dyn_to_i64` in the 6 lines before
each `call hbc_fileio_close` (round-108 lesson):

- Dyn-handle branch: the new probe
  `~/workspace/hr-gate110/probes/probe110-dyn.prg` (`LOCAL
  h,s:="hello"`, `h:=-1`, `? FClose(h)`, probe109-dyn pattern) emits
  exactly 1 `call hbc_dyn_to_i64` for its 1 `call hbc_fileio_close`
  in both modes; AND `tests/fileio-linux/programs/paths.prg` takes
  the Dyn branch at all 5 close sites (dyn_total=10: 5 closes + 2
  writes + 3 readstrs, every handle use Dyn), because `LOCAL h, s :=
  <string>` makes `h` Dyn and `h:=FCreate(s)` does NOT narrow it --
  assignment does not update the tracked type. The first covcheck110
  run hypothesised all-False for paths.prg and FAILED on it; the
  corrected expectation was verified against the emitted `.s` (each
  close has the `call hbc_dyn_to_i64` 2 lines above it, right after
  the Dyn Var tag/payload load), not assumed.
- Non-Dyn branch: 11 close sites across the other 5 fixtures, all
  with no `hbc_dyn_to_i64` before them -- basic.prg (4, incl. the
  `FClose(-1)` Int literal), bounds.prg (2), consumption.prg (2),
  effects.prg (1, `FClose(FCreate(...))`), ownership.prg (2, loop
  body, one site each). In these fixtures the handle comes from
  `FCreate`/`FOpen` assigned to a fresh `LOCAL h:=...` (typed I64 by
  the initializer) or from an Int literal.
- Reachability (verified against the `type_expr` guard at L6251-6264
  before writing, round-102 lesson): `fclose` is admitted only on
  ordinary Linux native (`CURDIR_LINUX_NATIVE`, set from the target
  only -- NOT from `--instrument`, so the arm is exercised in BOTH
  gate modes) and only with exactly 1 argument: arg0 an `I64` handle
  or a `Dyn` variable (runtime-checked); `expr_ty` at L16958 returns
  `Ty::Bool`.
- The reject case in `tests/fileio-linux/reject/nested-hash.prg`
  (`FClose(FCreate(Take(h)))`) fails in `type_expr` before codegen,
  so the arm never runs for it and it is not a gate row.

## Verification

- Build OK 1m29s release (rustc 1.100.1), 9 warnings.
- `cargo test --release` 142/142.
- Assembler gate (207 programs: round-109 list + probe110-dyn):
  0 differences in `--instrument` and in normal mode (163 with `.s`
  in each mode).
- Coverage re-verified identical on the after binary (covcheck110.py
  with `BINARY`/`OUT` overrides: PASS, 0 mismatches).
- hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical; hello 50 bytes; the 4 `.out` diffs are
  only the embedded before/after path, round-34 lesson, verified
  normalizing).
- Instrument manifest 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r110/`, 1993 rows audited pass=true).
- Normal manifest 1992/1993 (header instrument false; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1546 occurrences, unchanged
  vs rounds 107-109).
- Remote verified at the start and end: dace2f71, no change during the
  round; no rebase or merge.

## State after round 110

- Gate inputs and before binary in `~/workspace/hr-gate110/`
  (`hbc-before`, `hbc-before.rs`, `audit110.py`, `move110.py`,
  `gate110.sh`, `bytecheck110.sh`, `list110.txt`, `covcheck110.py`,
  `cov-before/`, `cov-after/`, `probes/`, build/manifest logs).
- Accumulated unpushed patch: 10 modified files + 100 new notes + 85
  new modules; real figure hbc.rs 52,081 (HEAD) -> 29,698 lines.
- HEAD local still 45f6b8ca; next push must rebase onto dace2f71.
- README and `docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 111)

The `hb_memoread` arm (now L15946-15952, 7 lines, simple guard); its
body uses `id` 0 times, so the dispatcher will go WITHOUT `id`; it
has a `temp`/`freestr` shape over `args[0]` (StrOwn non-`Var`) and
uses `cg_value`.
