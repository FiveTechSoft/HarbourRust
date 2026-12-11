# HBC split: `hbc_set_epoch` arm of `cg_expr_inner` — round 96 (2026-12-09)

The `hbc_set_epoch` (`SET EPOCH TO <year>`) arm of `cg_expr_inner` WAS
separable whole and moved to new `src/cg_hbc_set_epoch.rs` (103 lines) as
dispatcher `handles(id)` + `cg_hbc_set_epoch_builtin(args, env, sigs, strs,
out, target)` (no `id` parameter: body does not use `id`, round-82
lesson). Guard arm sits exactly where it was (after the `hbc_quit` arm,
before the `hbc_set_century` arm).

Correction to nothing: the figure inherited from round 95 was exact —
the arm has 5 lines (L15916-15920), confirmed by
`~/workspace/hr-gate96/audit96.py`.

## Audit (`~/workspace/hr-gate96/audit96.py`)

- Unique among the 122 arms of the match (filtered by the exact guard
  text `id=="hbc_set_epoch"`, round-91 lesson); the other
  `hbc_set_epoch` mentions are the parser construction at L2526, the
  `type_expr` guard at L7988, the `apply_moves` guard at L13829 and the
  `expr_ty` guard at L17046 — different functions, not this match.
- 0 `return` / `break` / `continue`, 0 bare `e`; `id` 0 times in the body
  → dispatcher takes NO `id` parameter; `args` 1, `out` 1;
  `env`/`sigs`/`strs`/`target` 0 → `_` prefix keeping the uniform
  signature (first time `strs` is also unused was round 94; here the
  same four are unused, as in rounds 94-95); `handles` uses plain `==`,
  preserving the exact guard semantics (round-93 lesson).
- Braces 2/2; no closures, no nested fns, no `process::exit`. The one
  line the scanner blanks is the `//` comment at L15917 (comments are
  blanked, not a string continuation), so no round-79 dedent hazard:
  all 3 body lines start with 12 spaces → dedent 8 (12 → 4).
- Inverse check: 0 lines different.
- The match closes as the last statement (L16211, function L16212),
  re-confirmed.

## Fallback verified, not assumed (round-95 lesson)

The parser only builds the call with `Expr::Int` (`SET EPOCH TO <year>`
validates the literal 0..=9999 at L2518-2526) and the `type_expr` guard
at L7988-7990 rejects anything else — probe `probe96-var.prg`
(`hbc_set_epoch( n )` with a variable) → rc 1, "internal SET
DATE/CENTURY store expects one integer" on the before binary, identical
on after. So the `_ => unreachable!()` fallback is unreachable in any
accepted program, and the `.expect(...)` on the `Int` branch cannot fire
on a parser-validated literal. This is the round-95 prediction for this
arm, now confirmed the same way round 95 confirmed `hbc_set_datefmt`
and round 94 confirmed `hbc_set_decimals`.

## Gate

- Sample of 128 programs (round-95 list without probe95/probe95-var +
  probes probe96/probe96-var + SET EPOCH cluster: `tests/set-epoch/`
  9 files, `tests/setdate-bb/programs/setdate_epoch_only.prg`,
  `setdate_epoch_parse.prg`; `ctod_order_epoch` and `datever` already
  in the round-95 list): 0 differences in `--instrument` and in normal
  mode (96 with `.s` in each mode).
- Branch coverage verified before accepting the gate (round-92 lesson):
  `.Ldate_epoch` appears in 52 before `.s` files in both modes; the
  arm's direct emission `movq $1950, .Ldate_epoch(%rip)` in 18 files,
  plus $2000 (3), $1980 (2), $1900 (2), $9999 (1), $2050 (1).
- Probe96 (`hbc_set_epoch( 1950 )` direct call): rc 0, `movq $1950,
  .Ldate_epoch(%rip)` emitted once, identical on before and after.
- Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical; the 4 `.out` diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing).

## Verification

- Build OK 1m28s release (rustc 1.100.1), 9 warnings; cargo test
  `--release` 142/142.
- Instrument manifest 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r96/`, 1993 rows audited, all pass=true).
- Normal 1992/1993 (header instrument false; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1543 occurrences).
- `hbc.rs` 29,808 → 29,805 lines.

## State

- No rebase, commit or push. HEAD local still 45f6b8ca; remote
  re-verified at the start and end of the round: 3657916, no change.
  Next push must rebase onto 3657916.
- Gate inputs and before binary in `~/workspace/hr-gate96/`
  (`hbc-before`, sha dbf4effc…, `hbc-before.rs`, `audit96.py`,
  `move96.py`, `gate96.sh`, `bytecheck96.sh`, `list96.txt`,
  `probe96.prg`, `probe96-var.prg`).
- Accumulated unpushed patch: 10 modified files + 86 new notes + 71 new
  modules; real figure `hbc.rs` 52,081 (HEAD) → 29,805 lines.
- README and `docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 97)

The `hbc_set_century` arm, verified in the current tree at L15918-15921
(4 lines, `==` guard, `Expr::Int` match with `.unwrap_or(0)` and
fallback `_ => 0`), same shape as `hbc_set_datefmt` (round 95). Its
fallback is presumably also unreachable via the `type_expr` guard at
L7988-7990 — to verify with a probe, not assume. The parser builds it
with `Expr::Int("1"/"0")` for SET CENTURY ON/OFF (L2543/L2548).
