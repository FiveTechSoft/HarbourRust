# HBC split: `hbc_set_century` arm of `cg_expr_inner` — round 97 (2026-12-09)

The `hbc_set_century` (`SET CENTURY ON/OFF`) arm of `cg_expr_inner` WAS
separable whole and moved to new `src/cg_hbc_set_century.rs` (104 lines)
as dispatcher `handles(id)` +
`cg_hbc_set_century_builtin(args, env, sigs, strs, out, target)` (no `id`
parameter: body does not use `id`, round-82 lesson). Guard arm sits
exactly where it was (after the round-96 `hbc_set_epoch` dispatcher,
before the `__setcentury` arm).

Correction to nothing: the figure inherited from round 96 was exact —
the arm has 4 lines (L15918-15921), confirmed by
`~/workspace/hr-gate97/audit97.py`.

## Audit (`~/workspace/hr-gate97/audit97.py`)

- Unique among the 122 arms of the match (filtered by the exact guard
  text `id=="hbc_set_century"`, round-91 lesson); the other
  `hbc_set_century` mentions are the parser constructions at L2543/L2548,
  the `type_expr` guard at L7989, the `apply_moves` guard at L13830 and
  the `expr_ty` guard at L17043 — different functions, not this match.
- 0 `return` / `break` / `continue`, 0 bare `e`; `id` 0 times in the body
  → dispatcher takes NO `id` parameter; `args` 1, `out` 1;
  `env`/`sigs`/`strs`/`target` 0 → `_` prefix keeping the uniform
  signature (same four unused as in rounds 94-96); `handles` uses plain
  `==`, preserving the exact guard semantics (round-93 lesson).
- Braces 2/2; no closures, no nested fns, no `process::exit`. No
  string-continuation lines, so no round-79 dedent hazard: both body
  lines start with 12 spaces → dedent 8 (12 → 4).
- Inverse check: 0 lines different.
- The match closes as the last statement (L16208, function L16209),
  re-confirmed.

## Fallback verified, not assumed (round-95 lesson)

The parser only builds the call with `Expr::Int` (`SET CENTURY ON` →
`Int("1")`, `SET CENTURY OFF` → `Int("0")`, at L2543/L2548) and the
`type_expr` guard at L7989 rejects anything else — probe
`probe97-var.prg` (`hbc_set_century( n )` with a variable) → rc 1,
"internal SET DATE/CENTURY store expects one integer" on the before
binary, identical on after. So the `_ => 0` fallback is unreachable in
any accepted program, and the `.unwrap_or(0)` on the `Int` branch cannot
fire on a parser-validated literal. This is the round-96 prediction for
this arm, now confirmed the same way round 96 confirmed
`hbc_set_epoch`, round 95 confirmed `hbc_set_datefmt` and round 94
confirmed `hbc_set_decimals`.

## Gate

- Sample of 139 programs (round-96 list of 128 + SET CENTURY cluster:
  `tests/set-century/` 6 files, `tests/set-date-command/literal.prg`,
  `tests/set-dateformat/standard.prg` and `words.prg`,
  `tests/setdate-bb/programs/setdate_empty.prg` and
  `setter_only_century_off.prg`, `tests/t814_set_century_neg.prg`,
  `tests/date-iso-mask/iso.prg`, `tests/datever/datever.prg`,
  `tests/timestamp-phase2/state.prg` + probes probe97/probe97-var):
  0 differences in `--instrument` and in normal mode (102 with `.s` in
  each mode).
- Branch coverage verified before accepting the gate (round-92 lesson):
  `call hbc_date_set_century` appears in 18 before `.s` files, 70
  occurrences, in both modes (that count also includes the neighbouring
  `__setcentury` arm's emission; the moved arm is isolated by probe97,
  which emits exactly one `mov $1, %edi` + `call hbc_date_set_century`).
  Both `mov $1, %edi` (ON) and `mov $0, %edi` (OFF) forms occur in the
  cluster (e.g. `tests/set-century/literals.prg`: 4 × `$1`).
- Probe97 (`hbc_set_century( 1 )` direct call): rc 0, `mov $1, %edi` +
  `call hbc_date_set_century` emitted once, identical on before and
  after.
- Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical; the 4 `.out` diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing).

## Verification

- Build OK 1m31s release (rustc 1.100.1), 9 warnings; cargo test
  `--release` 142/142.
- Instrument manifest 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r97/`, 1993 rows audited, all pass=true).
- Normal 1992/1993 (header instrument false; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1543 occurrences).
- `hbc.rs` 29,805 → 29,803 lines.

## State

- No rebase, commit or push. HEAD local still 45f6b8ca; remote
  re-verified at the start and end of the round: 3657916, no change.
  Next push must rebase onto 3657916.
- Gate inputs and before binary in `~/workspace/hr-gate97/`
  (`hbc-before`, sha 68df881c…, `hbc-before.rs`, `audit97.py`,
  `move97.py`, `gate97.sh`, `bytecheck97.sh`, `list97.txt`,
  `probe97.prg`, `probe97-var.prg`).
- Accumulated unpushed patch: 10 modified files + 87 new notes + 72 new
  modules; real figure `hbc.rs` 52,081 (HEAD) → 29,803 lines.
- README and `docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 98)

The `__setcentury` arm, verified in the current tree at L15920-15925
(6 lines, `is_builtin(id,"__setcentury")` guard). It is bigger and
branchier than the `hbc_set_*` arms: it always emits
`call hbc_date_get_century`, then conditionally (Log on/off, Str
"on"/"off") emits a save/set/restore sequence with `call
hbc_date_set_century`, and always emits `mov $1,%edx`. Its body uses
`args` (`.first()`) and `out` only — check with its own audit whether
`id`/`env`/`sigs`/`strs`/`target` are unused, and whether the
`args.first()` match arms need the `&Vec<Expr>` bound type (round-76
lesson). Note the coverage trap (round-92 lesson): the cluster must
exercise both the change and no-change paths (literal ON/OFF vs no
argument / NIL), not just one.
