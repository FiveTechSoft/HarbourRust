# HBC split: INTERNAL_CELL_INC arm of cg_expr_inner (round 74, 2026-12-08)

The `INTERNAL_CELL_INC` (cell-increment) arm of `cg_expr_inner`
was separable whole and moved to a new module
`src/cg_cell_inc_builtins.rs` (63 lines) as dispatcher `handles` +
`cg_cell_inc_builtin`, same shape as rounds 54-73. One arm in
`cg_expr_inner` placed exactly where it stood. `hbc.rs`:
**32,220 -> 32,201 lines** (-19 net).

## What moved

Old `hbc.rs` lines 17619-17639 (21 lines, 1 arm, 1 internal name),
the single arm right after the round-73 eval/pcount/hb_pvalue run.
Two paths inside the one arm:

- Shared-local branch: `expr_shape::cell_path(&args[0])` yields a
  multi-index path over a shared local (`shared_local::active()` and
  `shared_local::current(name)`), the root is materialised with
  `cg_sarr_root`, each index is bounds-checked against the shared
  cell (`.Lscierr` / `.Lscinum`), the cell is incremented by
  `delta` (+1 for `Int("1")`, else -1, `jo hbc_type_error`), the
  pre-increment form also leaves the new value in `%rax`, and the
  branch ends with an early `return;`.
- Fall-through (static-array) branch: `args[0]` must be a plain
  `Expr::Index` over a `Ty::Arr(k)` local; the index is
  bounds-checked (`.Lcierr`), the cell at `lea -off(%rbp)` is
  incremented in place (checked `ovf_jump()` under `CHECKED_I64`,
  else `jo hbc_type_error`), pre-increment form again in `%rax`.

## Separability audit (before touching anything)

- Run is a single contiguous arm, so one dispatch arm placed
  exactly where it stood preserves match order exactly.
- `INTERNAL_CELL_INC` occurs exactly once in `cg_expr_inner`, in
  its own guard (checked by program over the 85 top-level
  `Expr::Call` arms; `~/workspace/hr-gate74/audit74.py`), and no
  earlier dispatcher `handles` disjunction includes it (no `cg_*`
  module mentions the name). The other occurrences in `hbc.rs`
  (checker, `apply_moves`, `expr_ty`) are different functions, not
  competing arms.
- Free identifiers: `cg_expr`, `cg_sarr_root`,
  `expr_shape::cell_path`, `fresh_lbl`, `ovf_jump`,
  `shared_local::active` / `shared_local::current` (all via
  `super::`), plus the thread-local `CHECKED_I64` and the types
  `Expr`, `Ty`. The guard is not parenthesised, so no
  `unused_parens` tweak was needed (unlike round 55).
- Verbatim: reconstructing the arm from the dispatcher reproduces
  the original span with **0 lines different** (inverse check in
  `~/workspace/hr-gate74/move74.py`, before writing anything).

## The `return;` and why it is equivalent in the dispatcher

The single `return;` (shared-local branch, old line 17629) returns
from the dispatcher instead of from `cg_expr_inner`. That is
equivalent here: the match IS the last statement of
`cg_expr_inner` (its tail closes the match at old line 18623 and
then the function at 18624, nothing follows), so a dispatcher
return ends the arm and returns from `cg_expr_inner` at exactly
the same point as the original `return;`, and `cg_expr` then runs
its trailing match in both versions. Belt and braces:
`operr_builtin_code` returns `None` for this id (its table holds
only abs/int/max/round/val/len/upper), so that trailing match is a
no-op for a cell increment either way. No `break`/`continue` in
the span.

## Mechanical changes, all forced by the move

- The arm `Expr::Call(id,args) if id==INTERNAL_CELL_INC => { ... }`
  becomes the body of `cg_cell_inc_builtin`, verbatim, with the
  `return;` kept. Single arm, so no if/else chain.
- First single-arm dispatcher whose body never mentions `id`, so
  the first build raised a new `unused variable: id` warning
  (9 -> 10 warnings). Fixed the idiomatic way: the parameter is
  now `_id`, keeping the uniform dispatcher signature shape; no
  extra line in the body. Warnings back to **9**. (`move74.py`
  was updated to match.)

## Assembler-identity gate: PASS, 55/55

Sample (`~/workspace/hr-gate74/list.txt`, 4 workers, inputs/outputs
in the persistent workspace per the round-64 lesson): 30 first
`pos2` rows (same set as round 73) + all 21 `.prg` in
`tests/fixed-cell-increment/`, `tests/literal-cell-step/` and
`tests/shared-cell-increment/` + `tests/t897_inc_elem_neg.prg` +
t1523/t1534/t1711. `.s` byte for byte, rc and stderr identical;
`*.stdout` excluded (round-34 lesson); a `.s` absent on both sides
counts as identical (round-56 lesson). **55 programs, 41 with
`.s`, 0 differences**, in `--instrument` mode. Before binary
`fc42855e...` (same sha as the round-73 after binary, confirming
the tree intact), saved as `~/workspace/hr-gate74/hbc-before`;
after binary `34957e69...`. No rc 127 anywhere (41 rc 0, 14 rc 1
expected rejections). Both paths exercised in the emitted code:
the shared-local branch (`.Lscierr`/`.Lscinum`) in 2 `.s`
(`shared.prg`, `repeat.prg`, 46 occurrences) and the static-array
branch (`.Lcierr`) in 4 `.s` (30 occurrences).

## Verification (rustc 1.100.1)

- Build OK in 1m28s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions.
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes, "1.75 0.25 1.5"), compiled and run
  directly with the new binary (linked with `gcc -nostdlib`,
  since the emitted `.s` defines its own `_start`); their `.s`
  are byte-identical before/after in both modes. t1523/t1534
  compile rc 0 in normal and `--instrument` modes.
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r74/results.tsv`):
  1249 exact channels + 616 expected compile rejections + 127
  legacy pos trims + 1 cli exact channels = 1993. hello, t1523,
  t1534, t1711 `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard -- not a regression, not touched. Record:
  `gen/linux-full-normal-r74/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 64 new notes +
49 new modules** (`git diff --stat` reads alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
32,201). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote advanced during this round: origin/main is now `ea61271`
("Exclude test evidence and scratch build artifacts from version
control", touches only `.gitignore`), past `fd228c1` ("Add runtime
support files and d04 delete-with-index test"). Neither touches
anything in our patch. No rebase done; the next push must rebase
onto `ea61271`, not `fd228c1` (and not `69fc839`).

## Next candidates

The arm right after this run is the generic `Call` arm (385
lines, the catch-all for ordinary calls) -- the next arm in match
order, but a giant on its own; it needs its own separability
study, no forcing. After it come the big arms (`Expr::Send` 312,
`valtype` 331, `Call` dbf-result 236, `Bin` 263), each with its
own study, no forcing.
