# HBC split: `asc` (non-Dyn) arm of `cg_expr_inner` (round 115, 2026-12-09)

The `asc` (non-Dyn) `Expr::Call` arm of `cg_expr_inner` moved whole
from `src/hbc.rs` to new `src/cg_asc.rs` (117 lines), body verbatim,
dedent 8. The dispatcher sits exactly where the arm stood (after the
`cg_asc_dyn` dispatcher, before the `cg_strtran_space_builtins`
dispatcher); `mod cg_asc;` after `mod cg_asc_dyn;`.

## The arm

Single arm L15959-15967 (9 lines), confirmed by
`~/workspace/hr-gate115/audit115.py` — the figure inherited from the
round-114 note was exact. Guard, verbatim:

```rust
Expr::Call(id, args) if is_builtin(id, "asc") => {
```

Body: `cg_value` of `args[0]`, then `hbc_asc` takes the first byte
(0 for empty). When the argument is an owned string temporary
(`temp`: types `StrOwn` and is not a `Var`), the temporary is freed
with `hbc_freestr` after saving the result.

## Separability audit (audit115.py, before touching anything)

- Unique among the 122 top-level arms of the `cg_expr_inner` match,
  filtered by the exact guard text (round-91 lesson). `is_builtin` is
  exact case-insensitive equality, so the guard cannot match any other
  builtin. The other `is_builtin(id, "asc")` mentions in hbc.rs
  (L8117 type_expr, L10672/L13887 apply_moves, L16855 expr_ty) are in
  other functions, not this match. The sibling Dyn `asc` arm was
  already extracted in round 114, so its guard now lives in
  `cg_asc_dyn::handles`; the real positional fact is the arm directly
  BEFORE this one: the `cg_asc_dyn` dispatcher, which stays first, so
  a Dyn argument still takes the Dyn arm and a statically typed string
  still falls through to this one. No other dispatcher's `handles`
  matches `"asc"`.
- 0 `return` / 0 `break` / 0 `continue`; brace balance 2/2; no nested
  fns; no `process::exit`; 0 closures in the body (the `matches!` in
  the `let temp` line is a macro, round-109 lesson, and the `&&` there
  is a logical AND in an expression, not a closure — round-105
  lesson). The three `push_str` string lines are each a single line
  with their own trailing newline (round-60 lesson). The arm has a
  guard, so no final `unreachable!` arm is needed — the match keeps
  its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm.
- The body uses `id` 0 times (only the guard does), so the dispatcher
  takes NO `id` (rounds 82-89, 91, 93-99, 101-104, 106-107, 109-114
  pattern). Unlike round 114, the guard inspects ONLY `id`, so
  `handles` is the plain one-parameter form: `handles(id: &str) ->
  bool`. Body uses `args` 3, `env` 2, `sigs` 2, `strs` 1, `out` 4,
  `target` 1 — every parameter used, no `_` prefix. `args` keeps the
  exact bound type `&Vec<Expr>` (round-76 lesson). Body uses bare `e`
  0 times, so no extra `e` parameter (round-77/79/80/84 lesson).
  Indent histogram {12: 6, 16: 1}: dedent 8 (12 -> 4, 16 -> 8), the
  usual function-body level, NOT the 4-space dedent of rounds 84/89.
  Inverse check: 0 lines different. The name `cg_asc` has no double
  underscore, so no round-98 `non_snake_case` hazard.
- Reachability (round-102 lesson, verified against the `type_expr`
  guard before writing): `type_expr` admits `asc` with exactly one
  argument; if the argument types Dyn AND `DECIMAL_LOCAL_PROFILE` is
  on AND the program is not in macro context, it returns `Ok(Ty::I64)`
  — the DYNSTR-1 admission, taken by the Dyn arm first — and
  otherwise a Dyn argument is a compile error (`asc` expects a
  string). So this arm is reached exactly when the argument types
  `Ty::Str` or `Ty::StrOwn`; `expr_ty` returns `Ty::I64` for `asc`.
  No target gate on this path.

## Coverage (before binary, before the move, both modes)

Both runtime branch dimensions covered on the before binary BEFORE
the move (`~/workspace/hr-gate115/cov-before/`, `covcheck115.py`, all
rc 0 in both modes, one probe per dimension): temp (arg types StrOwn,
not a Var — `Asc(Chr(65)+"Z")` -> 65, the `call hbc_freestr` after
`call hbc_asc` frees the temporary), non-temp literal (`Asc("A")` ->
65, no freestr) and non-temp Var (`LOCAL s := "AZ"`, `Asc(s)` -> 65 —
the Var exclusion in `let temp`). The t859 strict control shows BOTH
branches in both modes (temp=13, nontemp=4, dyn=0); t860 (8 temp / 2
nontemp), t861 (1 nontemp), chr_float (13 temp), chr_float_lit (11
temp), dynarg (1 temp), t1028 (2 nontemp) and t1548 (3 nontemp) all
select this arm in both modes — verified against the emitted `.s`,
not assumed (round-108/110/114 lesson). Coverage re-verified
identical on the after binary: PASS (`cov-after/`,
`covcheck115.py`).

## Assembler gate: 0 differences

235 programs (round-113 list + 3 probes + 9 asc fixtures, includes
t1523/t1534/t1711): 0 differences in `--instrument` and in normal
mode (191 with `.s` in each mode). Gate inputs and before binary in
`~/workspace/hr-gate115/` (`hbc-before`, `audit115.py`, `move115.py`,
`gate115.sh`, `bytecheck115.sh`, `list115.txt`, `covcheck115.py`,
`cov-before/`, `cov-after/`, `probes/`, logs).

## Closure verification (2026-12-09, after Antonio authorized build and tests in chat)

The round as first run was NOT closed: its normal manifest was
truncated and three verification pieces were missing. This section
records the closure, run after the explicit authorization.

- **Truncated normal manifest (the incident).** The first
  `gen/linux-full-normal-r115/results.tsv` had only 1900 data rows
  (indices 0-1930, 1899 pass + 1 fail, the expected
  `t230_registry_guard`); the last 93 entries (1931-2023: 28 pos2, 58
  neg, 7 posx) never ran, so the 1992/1993 normal figure could not be
  affirmed. The truncated record is archived intact at
  `~/workspace/hr-gate115/normal-manifest-truncated/` (whole
  directory, `results.tsv` also copied to
  `normal-manifest-truncated-results.tsv`). The full normal manifest
  was re-run from scratch (4m21s) into `gen/linux-full-normal-r115/`
  with the runner's `--normal` flag (header `instrument false`
  verified): **1992/1993, 1998 lines = 5 header + 1993 data rows**,
  last row index 2023 (`tests/t313b_strparam_borrow.prg`, exact
  channels); the single FAIL is `tests/t230_registry_guard.prg`, the
  expected instrument-only guard. Log:
  `~/workspace/hr-gate115/manifest-normal-r115-close.log`.
- **Instrument manifest** (complete from the first run, re-checked):
  **1993/1993**, header `instrument true`,
  `gen/linux-full-instrument-r115/`.
- **Build:** `cargo build --release` OK, binary already fresh (0.43s,
  no recompile), rustc 1.100.1, **9 warnings**, 0 errors. Log:
  `~/workspace/hr-gate115/build115.log`. Binary sha
  `6cc259df…`.
- **`cargo test --release`: 142 passed, 0 failed.** Log:
  `~/workspace/hr-gate115/cargotest115.log`. (No test log existed for
  round 115 before this closure run.)
- **Label audit:** `tools/audit_labels.py`: **0 collisions** (533
  templates, 1546 occurrences, unchanged vs rounds 107-114). Log:
  `~/workspace/hr-gate115/audit115-close.log`.
- **hello + t1711 byte-exact in both modes:** bytecheck re-run
  (`bytecheck115.sh`, log `bytecheck115-close.log`): `.s`/`.err`/`.rc`
  and execution output identical before vs after; hello 50 bytes;
  t1711 41 bytes (`1.75 0.25 1.5`). The 4 `.out` diffs are only the
  embedded before/after path, round-34 lesson, verified normalizing —
  the same 4 diffs are in round 115's own `bytecheck.log`. Hello and
  t1711 are also `exact channels` rows in both new manifests.
- **Remote:** `origin/main` verified by fetch at the start of the
  closure: it is NO LONGER `dace2f71` — it advanced during the morning
  to **`920a742`** ("Bump version to 0.11.8", 2026-12-09 12:32 CET),
  with `dace2f71` as its ancestor (5 commits ahead of local HEAD
  `45f6b8ca` in total). No rebase or merge. **The next push must
  rebase onto `920a742`, not `dace2f71`.**

## State after round 115 (closed)

- `hbc.rs` 29,679 (post-114) -> **29,672 lines** (-7 net: 9-line arm
  -> 1 dispatcher line + 1 `mod` line). Note: `move115.log` records
  29,680 -> 29,673, i.e. one line higher at both ends; the net -7 is
  the same either way and 29,672 is the re-measured figure.
- Accumulated unpushed patch: **10 modified files + 105 new notes +
  90 new modules** (205 entries in `git status`; `git diff --stat`
  reads 5,722 insertions / 28,322 deletions, alignment noise as in
  rounds 48-49 — the real figure is `hbc.rs` 52,081 (HEAD) -> 29,672
  lines). HEAD local still `45f6b8ca`. README and
  `docs/BASELINE-2026-11-13.md` intact. No commit, no push.

## Next candidate (round 116)

The next inline arm after the splice is L15962-15966 (verified in the
spliced lines by `move115.py` — not a pre-splice estimate):
`Expr::Call(id,args) if id==INTERNAL_MEMVAR_READ=>{` — audit its
separability (return/break/continue, closures, `id` uses, branch
coverage) before moving it. After it comes `__mvput` (MACRO-N3L).
