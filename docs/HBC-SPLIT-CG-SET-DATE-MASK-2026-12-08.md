# HBC split: `set` date-mask arm of `cg_expr_inner` (round 99, 2026-12-09)

The `set` date-mask (`Set(4, ...)` / `SET DATE FORMAT ...`)
`Expr::Call` arm of `cg_expr_inner` WAS separable whole and moved to new
`src/cg_set_date_mask.rs` (118 lines) as dispatcher `handles(id, args)` +
`cg_set_date_mask_builtin(args, env, sigs, strs, out, target)`. The arm
(L15922-15934, 13 lines — the figure inherited from the round-98 note was
exact this time, unlike hb_cstr, 34 lines not 61, and padr, 24 not 73).

## Audit

`~/workspace/hr-gate99/audit99.py` (same stateful Rust scanner as
audit80.py): the arm appears exactly once as a top-level arm of the
`cg_expr_inner` match (122 arms), filtered by the exact guard text
`is_builtin(id,"set") && expr_shape::set_date_mask_call(args)` (round-91
lesson: the other `set_date_mask_call` mentions are the `type_expr` guard
at L8007, the `apply_moves` guard at L11008 and the `expr_ty` guard at
L17040 — different functions, not this match). One dispatch arm placed
exactly where it stood preserves match order exactly; the arm before is
the round-98 `__setcentury` dispatcher, the arm after is the
`hbc_set_fixed` arm. 1 `return` / 0 `break` / 0 `continue`; brace balance
6/6; no nested fns; no closures; no `process::exit`; no
string-continuation lines, so no round-79 dedent hazard (indent histogram
{12: 5, 16: 6}). The match closes as the last statement of the function
(match closes L16202, fn L16203), so the `return;` at L15927 — which
returns from the dispatcher instead of from `cg_expr_inner` — is
equivalent (rounds 87-98 re-confirmed the match closes last).

Deviations from the usual dispatcher shape, all documented in the module
header:

- The body uses `id` ZERO times (only the guard does), so — like rounds
  82-89, 91, 93, 94, 95, 96, 97 and 98 — the dispatcher takes NO `id`
  parameter. But unlike all previous dispatchers, the guard ALSO inspects
  `args` (`expr_shape::set_date_mask_call(args)`), so `handles` is the
  FIRST two-parameter `handles`: `handles(id: &str, args: &[Expr]) ->
  bool`, preserving the exact guard semantics (round-93 lesson —
  `is_builtin` is case-insensitive and honours USER_FUNC_NAMES; the `&&`
  needs no parentheses in `if` position, round-55 lesson). The dispatch
  arm passes `id,args` to `handles`.
- The body uses `env`, `sigs`, `strs`, `out` and `target` (1, 1, 5, 4 and
  1 bare uses), so — unlike rounds 94-98 — NONE of them is
  underscore-prefixed; the uniform signature stays as-is. `args` keeps
  the exact bound type `&Vec<Expr>` (round-76 lesson); `handles` takes
  `&[Expr]` because `set_date_mask_call` takes `&[Expr]`.
- The body uses bare `e` ZERO times, so the dispatcher needs NO extra `e`
  parameter (round-77/79/80/84 lesson). There are no closures at all.
- Dedent 8 (12 -> 4, 16 -> 8); inverse check 0 lines different; module
  brace balance 8/8 via the stateful scanner (round-68 lesson). The name
  `cg_set_date_mask` has no double underscore, so no round-98
  `non_snake_case` hazard. Free identifiers resolve via `super::`:
  `cg_expr` and `fresh_lbl`, the `expr_shape` module, type `Expr`,
  `is_builtin` (guard only, in `handles`).

## Coverage

Both branches plus the no-second-argument read path are exercised by
fixtures already in the gate list (round-92 lesson — verified on the
before `.s` outputs before accepting the gate, in both modes, identical
counts):

- `Var` branch: `tests/set-date-command/runtime.prg` (`SET DATE FORMAT
  TO mask` with a LOCAL var, twice) — `call hbc_date_check_mask` in 5
  before `.s` files, 27 occurrences; `call hbc_date_set_mask` in 7
  files, 51 occurrences; runtime.prg itself: check 2, set 2, get 5,
  `hbc_panic_exit` 9 times on both sides.
- Literal `standard_date_mask` branch: `tests/set-date-command/literal.prg`
  (`SET DATE FORMAT TO "dd/mm/yyyy"` / `"MM-DD-YY"` / `("yyyy/mm/dd")`)
  — set 3, check 0.
- Read path (`Set(4)` with no second argument, emits only
  `call hbc_date_get_mask`): literal.prg — get 8; `call
  hbc_date_get_mask` in 9 before `.s` files, 156 occurrences.
- The seven `limit-*.prg` named rejections (rc 1, no `.s`) are in the
  list as regression rows.

No new probes were needed: unlike the `__setcentury` arm of round 98,
both branches already had fixtures in the list.

## Gate

- Sample of 147 programs (round-98 list, unchanged — the
  set-date-command fixtures were already in it): 0 differences in
  `--instrument` and in normal mode (110 with `.s` in each mode).
- Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and execution
  output identical; the 1 `.out` diff — t1711 instrument — is only the
  embedded before/after output path, round-34 lesson, verified
  normalizing).

## Verification

- Build OK 1m28s release (rustc 1.100.1), 9 warnings; cargo test
  --release 142/142.
- Instrument manifest 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r99/`, 1993 rows audited pass=true),
  normal 1992/1993 (header instrument false; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1543 occurrences).
- `hbc.rs` 29,799 -> 29,788 lines.

## State

- Gate inputs and before binary in `~/workspace/hr-gate99/`
  (`hbc-before`, sha f261029e…, `hbc-before.rs`, `audit99.py`,
  `move99.py`, `gen_move99.py`, `gate99.sh`, `bytecheck99.sh`,
  `list99.txt`).
- No commit or push. No rebase. HEAD local still 45f6b8ca; remote
  re-verified at the start and end of the round: 3657916, no change.
  Next push must rebase onto 3657916.
- Accumulated unpushed patch: 10 modified files + 89 new notes + 74 new
  modules; real figure `hbc.rs` 52,081 (HEAD) -> 29,788 lines. README
  and `docs/BASELINE-2026-11-13.md` intact.
- Next candidate (round 100): the `hbc_set_fixed` arm (now L15924-15928,
  5 lines — verify in the tree, figures shifted -11 by this move),
  guard `id=="hbc_set_fixed" || is_builtin(id,"set") &&
  matches!(args.first(),Some(Expr::Int(v))if v=="2")`. Caution: the body
  uses `id` once (`if id=="hbc_set_fixed"`), so unlike rounds 82-99 the
  dispatcher WOULD take `id` (round-90/92 lesson); and the guard is a
  compound `||`, so `handles` must preserve both halves exactly,
  including the plain `==` on the first half (round-93 lesson).
