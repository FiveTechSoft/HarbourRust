# HBC-SPLIT-CG-MACRO-EVAL-2026-12-09

Round 119 (2026-12-09): the `&` (macro eval, MACRO-N1) arm of
`cg_expr_inner` was separable whole and moved to new
`src/cg_macro_eval.rs` (112 lines) as dispatcher `handles` +
`cg_macro_eval_builtin`, same shape as rounds 54-118.

## The arm

Old `hbc.rs` lines 15968-15988 (21 lines, 1 arm, 1 name — the figure
inherited from the round-118 note was exact). Single arm in
`cg_expr_inner` placed exactly where `&` was (after the `cg_mvexist`
dispatcher, before the `cg_pad_val_builtins` dispatcher);
`mod cg_macro_eval;` after `mod cg_mvexist;`.

- Dyn branch: text read from a Dyn (memvar) value via `cg_data_value`;
  a string payload (tag 4) is the text; any other tag jumps to
  `.Lmxbad` and raises a clean argument error via `hbc_val_arg_error`
  (`.Lmxbad`/`.Lmxend` labels, `fresh_lbl`, `hbc_macro_eval`,
  `cg_dyn_stack_release` on both paths).
- Non-Dyn branch: same temp/StrOwn shape as round 118 — the text is
  evaluated with `cg_value`, `hbc_macro_eval` is called, and an owned
  string temporary is freed with `hbc_freestr` after saving the result.

## Audit (~/workspace/hr-gate119/audit119.py, before touching anything)

- Single contiguous arm, match order preserved; `"&"` hits exactly one
  top-level guard of `cg_expr_inner` (74 arms, checked
  programmatically by the exact guard text). The other `id=="&"`
  mentions in `hbc.rs` (L6735 type_expr exemption, L7379 type_expr
  admission, L13781 apply_moves, L16858 expr_ty) are in other
  functions, not this match; `src/cg_valtype.rs:156` has `mid=="&"`
  inside a nested match, not a `handles`. No previous dispatcher's
  `handles` mentions the name (checked programmatically over every
  `src/*.rs`).
- 0 `return` / 0 `break` / 0 `continue` (word-boundary check: the
  comment word "returns" in "after the evaluator returns its own Dyn
  result" tripped the naive substring assert in the first move script
  — fixed to a word-boundary regex, script wrote nothing before the
  fix); braces 8/8; no closures (`matches!` in the `let temp` line is
  a macro, round-109 lesson); the `cg_expr_inner` match closes as the
  last statement of the function (match closes L16054, fn L16055) —
  moot anyway, since the body has 0 returns.
- The body uses `id` 0 times → dispatcher WITHOUT `id`, `handles` in
  the plain one-parameter form (round-115 precedent). All other
  parameters used, no `_` prefix; `args` keeps `&Vec<Expr>`.
- Free vars only via `super::` (`cg_data_value`,
  `cg_dyn_stack_release`, `cg_value`, `expr_ty`, `fresh_lbl`).
- Verbatim: 0 lines different (inverse check in move119.py, before
  writing anything). Body indent histogram {12: 10, 16: 9}, dedent 8.

## Reachability

`type_expr` at `hbc.rs` L7379 admits `&` with exactly one argument of
type Str|StrOwn|Dyn, else the named error "macro text must be a
string", and returns `Ok(Ty::Dyn)`; `expr_ty` at L16858 returns
`Ty::Dyn`; L6735 exempts `&` calls whose checked type is Dyn from
type checking. So this arm is reached exactly when the argument types
Str, StrOwn or Dyn.

## Coverage (before binary, before the move, both modes: PASS)

`~/workspace/hr-gate119/probes/`, `covcheck119.py`,
`cov-before/` — re-verified identical on the after binary
(`cov-after/` byte-identical to `cov-before/`, including the `.run`
files). One probe per dimension, classified by markers in the `.s`:

- Dyn: `PRIVATE c := "1+2"`, `&(c)` → `3` (1x `call hbc_macro_eval`,
  1x `.Lmxbad`).
- Dyn-name: `PRIVATE x := 5`, `PRIVATE c := "x"`, `&c` → `5`
  (`.Lmxbad` present).
- Dyn-bad-tag: `PRIVATE n := 42`, `&(n)` → `Argument error` in
  runtime, rc 1 (the `.Lmxbad` branch fires).
- Temp: `&("v"+"i")` → `11` (`call hbc_freestr` after
  `call hbc_macro_eval` INSIDE the arm).
- Non-temp Var: `LOCAL c := "1+2"`, `&(c)` → `3` (no freestr in the
  arm).
- Negative control: `&(42)` rejected at compile time with the named
  error ("macro text must be a string").
- Plus the 17 `tests/macro-n1/ok/` fixtures, all with
  `call hbc_macro_eval` in the `.s` in both modes.

Corrections against the `.s`:

- The Dyn branch DOES contain `call hbc_freestr` — it is emitted by
  `cg_dyn_stack_release` (the `.Lhashdrop` shape), not by the temp
  logic, so the classifier must NOT assert its absence for Dyn
  probes (the first covcheck run flagged this on both Dyn probes).
- The first dynbad probe (untyped procedure parameter holding 42)
  was rejected at COMPILE time ("argument 1 of `test` must be a
  string, got an integer") because `pin_params` pins the parameter
  from the `&(x)` use; rewritten with a PRIVATE memvar holding 42,
  which is Dyn at runtime and fires `.Lmxbad`.
- `&(literal-text)` is precompiled by `macro_m1::precompile` in
  `factor_primary` and may never reach this arm, so the temp path
  needs a non-literal StrOwn (here `&("v"+i)`).

## Assembler gate: PASS, 83/83 in both modes

`~/workspace/hr-gate119/gate119.sh` (4 workers, inputs and outputs in
the persistent workspace): 30 first `pos2` + all macro fixtures
(`tests/macro-n1/ok/`, `macro-m1/`, `macro-n3c/`, `macro-n3i/`,
`macro-n3l/`, `macro-n3v/`, `macro-string/`, `macro/`,
`tests/*macro*.prg`) + 6 probes + t1523/t1534/t1711. `.s` byte for
byte, rc and stderr identical (73 `.s` per side; the other 10 are
expected compile rejections; `*.stdout` excluded as in round 34).
Before binary `55165947…` (post-round-118), after `9df3e87b…`.

## Verification (rustc 1.100.1)

- Build OK 1m27s, **9 warnings**, 0 errors (`build119.log`).
- `cargo test --release`: **142/142** (`cargotest119.log`).
- `tools/audit_labels.py`: **0 collisions** (533 templates, 1546
  occurrences) (`audit119.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in normal and `--instrument` modes
  (`bytecheck119.sh`, `bytecheck119.log`). The single `.out` diff
  (t1711 instrument) is only the embedded before/after path, round-34
  lesson, verified normalizing.
- Instrument manifest **1993/1993**, header `instrument true`,
  row-audited: 1993 data rows in `results.tsv`, all `pass=true`
  (`gen/linux-full-instrument-r119/`).
- Normal manifest **1992/1993**, header `instrument false`,
  row-audited: **1993 data rows counted** (round-115 lesson: count the
  rows before affirming the figure); only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard
  (`gen/linux-full-normal-r119/`; the runner exits 1 for that single
  expected failure).
- hello, t1523, t1534, t1711: `exact channels` in both manifests.
- Remote verified at the start and end: `920a742`, no changes; no
  rebase or merge. No commit, no push.

## State

- `hbc.rs` 29,651 → **29,632 lines** (-19 net).
- Accumulated unpushed patch: 10 modified files + 109 new notes +
  94 new modules; `git diff --stat` reads 10,665 insertions /
  33,305 deletions, diff-alignment noise as in rounds 48-49 — the
  real figure is `hbc.rs` 52,081 (HEAD) → 29,632 lines.
- README and `docs/BASELINE-2026-11-13.md` intact.

## Next candidate

The `&` arm was the last inline `Call` arm before the dispatcher
runs (the arms after the splice are all `cg_*::handles` dispatchers
already moved in rounds 54-118). The remaining inline `Call` arms of
`cg_expr_inner` are the 13 that precede it in match order: `iif`
(L15720), `__defaultnil`/`hb_default` (L15811, one-liner),
`hb_defaultvalue` (L15812, one-liner), `abs` Dyn (L15813), `min`/`max`
Dyn (L15816), `str` Dyn (L15819), `str` f64 (L15822), `hb_ntos` F64
(L15825), `hb_ntos` Dyn (L15831), `str`/`hb_ntos` (L15835),
`errorlevel` (L15867), `descend` (L15880) and `hbc_main_arg` (L15929)
— plus the non-`Call` tail arms (`DArrNew`, `Expr::Send` is already
dispatched via `cg_send`, `valtype` via `cg_valtype`). Any of these is
its own study, no forcing; the big arms (`Expr::Send` 312,
`valtype` 331, `Call` dbf-result 236, generic `Call` 385, `Bin` 263)
are mostly already dispatched — re-check their current state before
naming them as candidates again.
