# HBC-SPLIT-CG-MVEXIST-2026-12-09

Round 118 (2026-12-09): the `__mvexist` arm of `cg_expr_inner` was
separable whole and moved to new `src/cg_mvexist.rs` (95 lines) as
dispatcher `handles` + `cg_mvexist_builtin`, same shape as rounds
54-117. Single arm in `cg_expr_inner` placed exactly where
`__mvexist` was. `hbc.rs` 29,655 -> 29,651 lines.

## The arm

Old `hbc.rs` lines 15966-15971 (6 lines, 1 arm, 1 name -- the
figure inherited from the round-117 note was exact): macro memvar
existence test. The name is evaluated with `cg_value`, the memvar
context is set with `cg_memvar_context`, and `hrmacro_exists`
answers 1/0; when the name is an owned string temporary (`temp`:
types `StrOwn` and is not a `Var`), the temporary is freed with
`hbc_freestr` after saving the result in `8(%rsp)`.

## Separability audit (audit118.py, before touching anything)

- Single contiguous arm, match order preserved; `"__mvexist"` hits
  exactly one top-level guard of `cg_expr_inner` (checked
  programmatically over the 83 top-level arms). The other
  `__mvexist` mentions in `hbc.rs` (L7372 `type_expr`, L13920
  `apply_moves`, L16863 `expr_ty`) are in other functions, not this
  match (L7374 is only the `__mvExist` error string inside the
  `type_expr` check). No other dispatcher's `handles` mentions the
  name (checked over every `src/*.rs`; the hits in `cg_mvput.rs`
  are comments pointing at this round).
- 0 `return` / `break` / `continue`, 0 closures, braces 2/2 (1/1
  in the body). The `matches!` in the `let temp` line is a macro
  (round-109 lesson) and the `&&` there is a logical AND in an
  expression, not a closure (round-105 lesson).
- The `cg_expr_inner` match DOES close as the last statement of
  the function (match closes L16058, fn L16059, per audit118.py)
  -- moot here anyway, since the body has 0 returns.
- The name `cg_mvexist` has no double underscore, so no round-98
  `non_snake_case` hazard.
- The body uses `id` ZERO times (only the guard does), so -- like
  rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-117 -- the
  dispatcher takes NO `id` parameter. The guard inspects ONLY `id`
  (`id=="__mvexist"`), so `handles` is the plain one-parameter
  form: `handles(id: &str) -> bool` (round-115 precedent).
- The body uses `args` 3, `env` 2, `sigs` 2, `strs` 1, `out` 4 and
  `target` 1 times -- every parameter is used, so NONE carries the
  `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
  (round-76 lesson). The body uses bare `e` ZERO times, so the
  dispatcher needs NO extra `e` parameter (round-77/79/80/84
  lesson).
- Body indent histogram {12: 4}: all 4 body lines start with 12
  spaces, so the dedent strips the usual 8 spaces per line (12 ->
  4, the function-body level). The inverse check in `move118.py`
  proves **0 lines different**.
- `cg_value`, `cg_memvar_context` and `expr_ty` are imported by
  name via `use super::{...}`; `CgLocal`, `Expr`, `Sig`, `Target`
  and `Ty` likewise.

## Reachability

Verified against the checker before writing this (round-102
lesson): `type_expr` at `hbc.rs` L7372 admits `__mvexist` with
exactly one argument of type `Str|StrOwn` -- a Dyn argument is a
compile error (unlike `__mvput`, which admits Dyn) -- and returns
`Ok(Ty::Bool)`; `expr_ty` at L16863 returns `Ty::Bool`. So this
arm is reached exactly when the argument types `Ty::Str` or
`Ty::StrOwn`, and `temp` is exactly the StrOwn non-Var case.
User programs write `__mvExist("name")`; the parser lowercases
the call to `__mvexist`.

## Coverage (before binary, before the move, both modes: PASS)

`covcheck118.py`, `~/workspace/hr-gate118/cov-before/`: 4 new
probes in `~/workspace/hr-gate118/probes/` -- temp
(`__mvExist("ab"+"cd")` prints `.F.`, `call hbc_freestr` after
`call hrmacro_exists` inside the arm), non-temp literal
(`__mvExist("nosuchvar123")` prints `.F.`, no freestr in the
arm), non-temp Var (`LOCAL s := "nosuchvar123"`, `__mvExist(s)`
prints `.F.`, no freestr in the arm) and exists (`PRIVATE
greeting := "hola"`, `__mvExist("greeting")` prints `.T.`) --
plus the 2 existing fixtures (`tests/memvar-seq-unwind/private-shadow.prg`
1x `hrmacro_exists`, `tests/memvar/context-macro/fixtures/defaults.prg`
4x). Coverage re-verified identical on the after binary: PASS
(`cov-after/` byte-identical to `cov-before/`, including the `.run`
files).

Corrections against the `.s` (round-108/110/114 lesson): a
whole-file search for `call hbc_freestr` ALSO matches the freestr
the `?` output path emits later in the `.s`, so the classifier
only counts a freestr between `call hrmacro_exists` and the arm's
closing `add $32, %rsp` (the first classifier run wrongly flagged
the lit/var probes as temp; the `.s` itself showed `call
hrmacro_exists` followed at once by `add $32, %rsp`). `defaults.prg`
has 4 `__mvExist` calls, not 2 (two per `OutStd` line, lines 2
and 4). And `tests/memvar/storage-oracle.prg` is NOT coverage --
it is not in `tests/manifest.txt` and does not compile standalone
(line 28 bare `Grand()` call rejected by the subset: "statement
not in the subset"), so it never reaches the `cg_expr_inner`
arm; it is an oracle-harness fixture. It IS in the gate sample,
rejected identically on both sides.

## Assembler gate: PASS, 40/40 in both modes

`~/workspace/hr-gate118/gate118.sh` (4 workers, inputs/outputs in
the persistent workspace): 30 first `pos2` + the 3
`tests/` programs mentioning `__mvExist` + the 4 probes +
t1523/t1534/t1711. `.s` byte for byte, rc and stderr identical
(39 `.s` per side; the other 1 is `storage-oracle.prg`, rejected
identically on both sides; `*.stdout` excluded as in round 34).
Before binary `b26ee646...` (post-round-117,
`~/workspace/hr-before-r118/hbc`); after binary `55165947...`.

## Verification (rustc 1.100.1)

- Build OK 1m31s, **9 warnings**, 0 errors (`build118.log`).
- `cargo test --release`: **142/142** (`cargotest118.log`).
- Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical; hello 50 bytes, t1711 41 bytes; the
  4 `.out` diffs are only the embedded before/after path,
  round-34 lesson, verified normalizing) (`bytecheck118.log`).
- Label audit: **0 collisions** (533 templates, 1546 occurrences,
  same as rounds 107-117) (`audit118.log`).
- Instrument manifest **1993/1993** (header `instrument true`,
  `gen/linux-full-instrument-r118/`); rows counted: `results.tsv`
  has 1998 lines = 5 header + **1993 data rows**, all `pass=true`
  (round-115 lesson: count the rows before affirming the figure).
- Normal manifest **1992/1993** (`--normal`, header `instrument
  false` verified, `gen/linux-full-normal-r118/`); rows counted:
  1998 lines = 5 header + **1993 data rows**; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only
  guard. The runner exits 1 for that single expected failure.
- hello, t1523, t1534, t1711 `pass=true` in both manifests.
- Remote verified at the start and end: `920a742`, no changes; no
  rebase or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.
- All verification pieces exist as files in
  `~/workspace/hr-gate118/` (`build118.log`, `cargotest118.log`,
  `audit118.log`, `gate-instrument.log`, `gate-normal.log`,
  `bytecheck118.log`, `cov-before.log`, `cov-after.log`,
  `manifest-instrument.log`, `manifest-normal.log`,
  `move118.log`) -- round-115 lesson applied: no figure is
  affirmed without its log on disk.

## Next candidate (round 119)

The `&` arm (macro eval, MACRO-N1), now L15968-15988 (21 lines,
verified on the lines spliced by move118.py): a Dyn branch
(text read from a Dyn memvar value, `fresh_lbl` +
`.Lmxbad`/`.Lmxend` labels, `hbc_macro_eval`, argument error on
a non-string tag) and a non-Dyn branch with the same temp/StrOwn
shape as this round (`cg_value` + `hbc_freestr` after saving the
result). A bigger study, no forcing. After it come the
`cg_pad_val_builtins` and following dispatchers (already moved).
