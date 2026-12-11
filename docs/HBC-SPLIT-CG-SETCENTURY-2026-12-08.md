# HBC split: `__setcentury` arm of `cg_expr_inner` — round 98 (2026-12-09)

The `__setcentury` (`__SetCentury(...)`) arm of `cg_expr_inner` WAS
separable whole and moved to new `src/cg_setcentury.rs` (111 lines)
as dispatcher `handles(id)` +
`cg_setcentury_builtin(args, env, sigs, strs, out, target)` (no `id`
parameter: body does not use `id`, round-82 lesson). Guard arm sits
exactly where it was (after the round-97 `hbc_set_century` dispatcher,
before the `set` date-mask arm).

Correction to nothing: the figure inherited from round 97 was exact —
the arm has 6 lines (L15920-15925), confirmed by
`~/workspace/hr-gate98/audit98.py`.

## Audit (`~/workspace/hr-gate98/audit98.py`)

- Unique among the 122 arms of the match (filtered by the exact guard
  text `is_builtin(id,"__setcentury")`, round-91 lesson); the other
  `__setcentury` mentions are the `type_expr` guard at L7994, the
  `apply_moves` guard at L13824 and the `expr_ty` guard at L17042 —
  different functions, not this match.
- 0 `return` / `break` / `continue`, 0 bare `e`; `id` 0 times in the body
  → dispatcher takes NO `id` parameter; `args` 1, `out` 3;
  `env`/`sigs`/`strs`/`target` 0 → `_` prefix keeping the uniform
  signature (same four unused as in rounds 94-97); `handles` uses
  `is_builtin`, preserving the exact guard semantics (round-93 lesson —
  the guard was `is_builtin`, not a plain `==`, so unlike round 97 the
  dispatcher keeps `is_builtin`: case-insensitive, honours
  `USER_FUNC_NAMES`).
- Braces 5/5; no closures, no nested fns, no `process::exit`. No
  string-continuation lines, so no round-79 dedent hazard: all 4 body
  lines start with 12 spaces → dedent 8 (12 → 4).
- Inverse check: 0 lines different.
- The match closes as the last statement (L16206, function L16207),
  re-confirmed (round 97 said L16208/L16209 — shifted by the 2 lines
  round 97 removed).

## Naming deviation: `cg_setcentury`, not `cg___setcentury`

The first build after the move raised the warning count 9 → 11:
rustc's `non_snake_case` lint rejects the triple-underscore module and
function names and suggests exactly `cg_setcentury` /
`cg_setcentury_builtin`. Renamed both (file, `mod` decl, dispatch
one-liner, function) to the suggested spelling; warnings back to 9.
The header of `src/cg_setcentury.rs` records this; the `__setcentury`
builtin name is kept wherever the note or the module refers to the
Harbour call itself. No `cg___` reference remains anywhere in `src/`.

## Both branches verified with probes, not assumed (round-92 lesson)

The parser never builds this call — `SET CENTURY ON/OFF` lowers to
`hbc_set_century` (L2543/L2548) — so the arm is reached only by a direct
`__setcentury(...)` call, whose `type_expr` guard at L7994-7998 admits
zero or one literal Str/Log/Int/NIL argument. Both branches were
exercised on the before binary (all 8 probes rc 0, each emitting exactly
one `call hbc_date_get_century` and one `mov $1,%edx`):

- Change branch (`Some(v)`): probe98-log-t (`.T.` → `mov $1,%edi` +
  `call hbc_date_set_century`), probe98-log-f (`.F.` → `mov $0,%edi`),
  probe98-str-off (`"OFF"` → `mov $0,%edi`), probe98-str-on (`"on"` →
  `mov $1,%edi`, case-insensitive).
- No-change branch (`_ => None`): probe98-noarg (no argument),
  probe98-nil (`NIL`), probe98-int (`1`, an Int literal),
  probe98-str-other (`"foo"`, a Str that is neither on nor off) — each
  with zero `call hbc_date_set_century`.

Unlike the `hbc_set_*` fallbacks of rounds 94-97, the `_ => None`
fallback here IS reachable in accepted programs (Int and off-list Str
literals pass the L7994 guard), so it is covered by probes, not merely
argued unreachable.

## Gate

- Sample of 147 programs (round-97 list of 139 + the 8 probes above):
  0 differences in `--instrument` and in normal mode (110 with `.s` in
  each mode).
- Branch coverage verified before accepting the gate (round-92 lesson):
  `call hbc_date_set_century` in 22 before `.s` files, 74 occurrences
  (includes the SET CENTURY cluster via `hbc_set_century`);
  `call hbc_date_get_century` in 17 before `.s` files. Probe spot-check
  on the gate outputs: change probes set=1/get=1 on both sides,
  no-change probes set=0/get=1 on both sides.
- Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and execution
  output identical; the 4 `.out` diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing).

## Verification

- Build OK 1m28s release (rustc 1.100.1), 9 warnings; cargo test
  --release 142/142.
- Instrument manifest 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r98/`, 1993 rows audited pass=true),
  normal 1992/1993 (header instrument false; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1543 occurrences).
- `hbc.rs` 29,803 → 29,799 lines.

## State

- Gate inputs and before binary in `~/workspace/hr-gate98/`
  (`hbc-before`, sha 0741faf0…, `hbc-before.rs`, `audit98.py`,
  `move98.py`, `gate98.sh`, `bytecheck98.sh`, `list98.txt`,
  `probes/probe98-*.prg`).
- No commit or push. No rebase. HEAD local still 45f6b8ca; remote
  re-verified at the start of the round: 3657916, no change. Next push
  must rebase onto 3657916.
- Accumulated unpushed patch: 10 modified files + 88 new notes + 73 new
  modules; real figure `hbc.rs` 52,081 (HEAD) → 29,799 lines. README
  and `docs/BASELINE-2026-11-13.md` intact.
- Next candidate (round 99): the `set` date-mask arm (L15922-15934,
  13 lines, guard `is_builtin(id,"set") && expr_shape::set_date_mask_call(args)`),
  more branched: a `Var` second-argument path that calls `cg_expr` and
  emits a runtime mask check with a panic exit, plus a
  `standard_date_mask` literal path. Audit whether it uses
  `id`/`env`/`sigs`/`strs`/`target`/`e`, and note it contains a
  `return;` — verify the match still closes as the last statement of
  `cg_expr_inner` before moving it.
