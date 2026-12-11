# HBC split: `hbc_set_decimals` arm of `cg_expr_inner` (round 94, 2026-12-09)

The `hbc_set_decimals` (`SET DECIMALS TO <int>`) arm of `cg_expr_inner`
WAS separable whole and moved to new `src/cg_hbc_set_decimals.rs`
(87 lines) as dispatcher `handles(id)` + `cg_hbc_set_decimals_builtin(args,
_env, _sigs, _strs, out, _target)`, body verbatim. The arm (old lines
15895-15898, 4 lines — the figure inherited from round 93 was exact this
time). Audit (`~/workspace/hr-gate94/audit94.py`): unique among the 122
arms of the match, filtered by the exact guard text `id=="hbc_set_decimals"`
(round-91 lesson); 0 return/break/continue, 0 bare `e`; `id` 0 times in
the body (only the guard) → the dispatcher takes NO `id` parameter
(round-82/93 lesson); `args` 1 time, `out` 1 time; `env`/`sigs`/`strs`/
`target` 0 times → underscore-prefixed (`_env`, `_sigs`, `_strs`,
`_target`) keeping the uniform signature (round-93 lesson — first time
`strs` is unused too); braces 2/2; no nested fns; no closures; no
`process::exit`; 0 string-continuation lines; usual dedent of 8 (12→4).
`handles` uses plain `==`, not `is_builtin`, to preserve the exact guard
semantics (round-93 lesson). The match DOES close as the last statement
(match closes L16215, function L16216) — the round-88 correction
re-confirmed. Inverse check: 0 lines different. `hbc.rs` 29,812 →
29,810 lines.

## Assembler gate

Sample of 99 programs (round-93 list + `tests/t747_set_decimals.prg`,
`tests/str-decimals/strfmt.prg`, probe `~/workspace/hr-gate94/probe94.prg`):
0 differences in `--instrument` and in normal mode (80 with `.s` in each
mode). Coverage verified before accepting the gate (round-92 lesson):
`.Lset_decimals` appears in 7 before `.s` files (probe, t747, strfmt,
c_q17, h10_dynarg_ik3, unwind, p2h); the probe emits `movq $7,
.Lset_decimals(%rip)` (direct call `hbc_set_decimals(7)`), t747 emits
`movq $4` (`set decimals to 4`). The `_ => 2` fallback branch of the arm
is unreachable in any accepted program: the parser only ever builds this
call with an `Expr::Int` argument (`SET DECIMALS TO <integer>` enforced
at L2455-2464), and the `type_expr` guard at L7975 rejects a direct call
whose single argument is not `Expr::Int` ("internal SET DECIMALS store
expects one integer" — verified: a probe with a variable argument fails
rc 1 with that error on the before binary). So the `Expr::Int` branch is
the only reachable behaviour and it is exercised with two distinct values.

Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and execution
output identical; the 4 `.out` diffs are only the embedded before/after
path, round-34 lesson, verified normalizing the path).

## Verification

- Build OK 1m30s release (rustc 1.100.1), 9 warnings; cargo test
  `--release` 142/142.
- Instrument manifest 1993/1993 (header instrument true;
  `gen/linux-full-instrument-r94/`, 1993 rows audited, all pass=true).
- Normal 1992/1993 (header instrument false; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1543 occurrences).
- Remote re-verified at the start and end: 3657916, no change. No rebase,
  commit or push.
- Gate inputs and before binary in `~/workspace/hr-gate94/` (hbc-before,
  sha e05fb6b7…, hbc-before.rs, audit94.py, move94.py, gate94.sh,
  bytecheck94.sh, list94.txt, probe94.prg).

## Accumulated patch

10 modified files + 84 new notes + 69 new modules; real figure `hbc.rs`
52,081 (HEAD) -> 29,810 lines. HEAD local still 45f6b8ca; next push must
rebase onto 3657916. README and `docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 95)

The `hbc_set_datefmt` arm, verified in the current tree at L15897-15900
(4 lines), with its own study. It has the same shape as this arm
(`id=="hbc_set_datefmt"` guard, `Expr::Int` match with `unwrap_or(0)`
default, two `out.push_str` values) — expect the same dispatcher shape
(no `id` parameter, `_env`/`_sigs`/`_strs`/`_target`), and the same
coverage question: its `_ => 0` fallback is presumably also unreachable
via the `type_expr` guard at L7988 ("internal SET DATE/CENTURY store
expects one integer").
