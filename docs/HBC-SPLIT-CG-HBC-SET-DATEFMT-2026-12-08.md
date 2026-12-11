# HBC split: `hbc_set_datefmt` arm of `cg_expr_inner` (round 95, 2026-12-09)

The `hbc_set_datefmt` (`SET DATE [TO] <format>`) arm of `cg_expr_inner`
WAS separable whole and moved to new `src/cg_hbc_set_datefmt.rs`
(96 lines) as dispatcher `handles(id)` +
`cg_hbc_set_datefmt_builtin(args, _env, _sigs, _strs, out, _target)`,
body verbatim. The arm (old lines 15897-15900, 4 lines — the figure
inherited from round 94 was exact). Audit
(`~/workspace/hr-gate95/audit95.py`): unique among the 122 arms of the
match, filtered by the exact guard text `id=="hbc_set_datefmt"`
(round-91 lesson); 0 return/break/continue, 0 bare `e`; `id` 0 times in
the body (only the guard) → the dispatcher takes NO `id` parameter
(round-82/93/94 lesson); `args` 1 time, `out` 1 time; `env`/`sigs`/
`strs`/`target` 0 times → underscore-prefixed (`_env`, `_sigs`, `_strs`,
`_target`) keeping the uniform signature (round-93/94 lesson); braces
2/2; no nested fns; no closures; no `process::exit`; 0
string-continuation lines; usual dedent of 8 (12→4). `handles` uses
plain `==`, not `is_builtin`, to preserve the exact guard semantics
(round-93 lesson). The match DOES close as the last statement (match
closes L16213, function L16214) — the round-88 correction re-confirmed.
Inverse check: 0 lines different. `hbc.rs` 29,810 → 29,808 lines.

## Assembler gate

Sample of 117 programs (round-94 list minus probe94, plus the SET DATE
cluster: `tests/set-dateformat/standard.prg`, `tests/set-dateformat/
words.prg`, `tests/set-date-command/*.prg` (11 files),
`tests/date-aadd/paths.prg`, `tests/date-aadd/streams.prg`,
`tests/date-aadd/streams_static.prg`, `tests/set-century/sharing.prg`,
`tests/param-dyn/date_direct.prg`, `tests/param-dyn/param_dyn.prg`, and
probes `~/workspace/hr-gate95/probe95.prg` /
`probe95-var.prg`): 0 differences in `--instrument` and in normal mode
(90 with `.s` in each mode). Coverage verified before accepting the gate
(round-92 lesson): `hbc_date_set_fmt` appears in 47 before `.s` files,
128 occurrences, and `.Ldate_pfmt` in the same 47 files, in both modes;
the probe emits the direct call `hbc_set_datefmt( 3 )` (rc 0). The
`_ => 0` fallback branch of the arm is unreachable in any accepted
program: the parser only ever builds this call with an `Expr::Int`
argument (`SET DATE [TO] <format>` maps the word to an index at
L2499-2508), and the `type_expr` guard at L7987-7990 rejects a direct
call whose single argument is not `Expr::Int` — verified on the before
binary with probe95-var.prg (`hbc_set_datefmt( n )` with a variable →
rc 1, "internal SET DATE/CENTURY store expects one integer"), and the
rejection is identical before/after (rc 1, same stderr). This confirms
the round-94 prediction for this arm, the same way round 94 confirmed
`hbc_set_decimals`.

Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and execution
output identical; the 4 `.out` diffs are only the embedded before/after
path, round-34 lesson, verified normalizing the path).

## Verification

- Build OK 1m31s release (rustc 1.100.1), 9 warnings; cargo test
  `--release` 142/142.
- Instrument manifest 1993/1993 (header instrument true;
  `gen/linux-full-instrument-r95/`, 1993 rows audited, all pass=true).
- Normal 1992/1993 (header instrument false; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1543 occurrences).
- Remote re-verified at the start and end: 3657916, no change. No rebase,
  commit or push.
- Gate inputs and before binary in `~/workspace/hr-gate95/` (hbc-before,
  sha 243be348…, hbc-before.rs, audit95.py, move95.py, gate95.sh,
  bytecheck95.sh, list95.txt, probe95.prg, probe95-var.prg).

## Accumulated patch

10 modified files + 85 new notes + 70 new modules; real figure `hbc.rs`
52,081 (HEAD) -> 29,808 lines. HEAD local still 45f6b8ca; next push must
rebase onto 3657916. README and `docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 96)

The `hbc_set_epoch` arm, verified in the current tree at L15916-15920
(5 lines: `id=="hbc_set_epoch"` guard, `Expr::Int` match with
`.expect("SET EPOCH literal validated by the parser")` and an
unreachable `unreachable!()` fallback), with its own study. Same
dispatcher shape expected (no `id` parameter, `_env`/`_sigs`/`_strs`/
`_target`), and the same coverage question: its `_ => unreachable!()`
fallback is presumably also unreachable via the `type_expr` guard at
L7987-7990 — verify with a probe, do not assume it.
