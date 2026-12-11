# HBC split: Index family of cg_expr_inner (round 76, 2026-12-08)

The Index family of `cg_expr_inner` -- `IdxCompound`, `Index`,
`Index2`, `Index3`, `Index4` -- WAS separable whole and moved to a
new module `src/cg_index_builtins.rs` (410 lines) as five
dispatchers (`handles` + `cg_idx_compound_builtin`,
`cg_index_builtin`, `cg_index2_builtin`, `cg_index3_builtin`,
`cg_index4_builtin`), same shape as rounds 54-75. Five dispatch
arms in `cg_expr_inner` placed exactly where the arms stood, each
followed by its trailing guardless arm. `hbc.rs`: **31,819 ->
31,489 lines** (-330 net: -341 arm run + 5 dispatch lines + 5
exhaustivity arms + 1 mod line).

## What moved

Old `hbc.rs` lines 17625-17965 (341 lines, 5 arms, no guards), the
contiguous run right after the round-75 generic `Call` arm and
right before `Bin`:

- `IdxCompound` (48 lines, old 17625-17672): `a[i] op= e` on a
  fixed integer array -- index evaluated once and first, bounds
  check before the right side, load/operate/store together, yields
  the new cell value; wrapping arithmetic with the checked-i64
  overflow jump and the `*` bigmul guard.
- `Index` (143 lines, old 17673-17815): `a[i]` across the
  RefDyn / Hash (`hbc_hget`, owned-key temp) / AView / DArr /
  DArrDyn / Dyn (tag-8 count-at--8 and tag-16 object layouts, plus
  the S4 shared-array tag-16 dispatch and the ENUM_ARRBASE tag-18/19
  branches) / Dyn-alias-of-S4 / DArrRef / DArrS (hb_HKeys copy) /
  fixed-array (module-static base or frame base) roots.
- `Index2` (59 lines, old 17816-17874): `a[i][j]`, incl. the Dyn
  S4 path and the DArrRef2 borrowed-middle path.
- `Index3` (42 lines, old 17875-17916) and `Index4` (49 lines, old
  17917-17965): `a[i][j][k]` / `a[i][j][k][l]`, indices once left
  to right, every level bounds-checked, incl. the Dyn S4 path.

## Separability audit (before touching anything)

- Run is a single contiguous run of five arms, so five dispatch
  arms placed exactly where the arms stood preserve match order
  exactly. Each variant appears exactly once as a top-level arm of
  the `cg_expr_inner` match (117 top-level arms; `audit76.py`),
  so no other arm can claim an Index variant first.
  `handles` returns `true`: the arms are guardless and each is its
  variant's only arm, so the predicate is unconditionally true *in
  this position* -- positional, not a property of the bindings; the
  dispatchers must stay exactly where the arms stood.
- No `break`/`continue` in the run; no use of bare `e`:
  everything flows through the dispatcher parameters. The 12
  `return`s in the run (Index, Index2, Index3, Index4) are
  equivalent in the dispatchers: the match IS the last statement
  of `cg_expr_inner` (closes at old line 18222, function at
  18223, nothing after), so returning from a dispatcher ends the
  arm and returns from `cg_expr_inner` at the same point
  (round-74 lesson).
- Free identifiers all resolve via `super::`: fns
  `bigmul_guard`, `cg_aview_cell`, `cg_expr`, `cg_hash_key`,
  `cg_sarr_index`, `cg_sarr_root`, `expr_ty`, `fresh_lbl`,
  `is_sarr`, `ovf_jump`, `ovf_label`; thread-locals
  `CHECKED_I64`, `ENUM_ARRBASE_USED`; module `module_static`;
  types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim: reconstructing the five arms from the dispatcher
  bodies reproduces the original span with **0 lines different**
  (inverse check in `~/workspace/hr-gate76/move76.py`, before
  writing anything); brace balance 67 pairs (stateful scanner
  ignoring comments and string literals, round-68 lesson).

## Two forced deviations from the usual dispatcher shape

- (a) E0004 non-exhaustive patterns (round-75 lesson, times five):
  each moved arm was its variant's ONLY guardless arm, so
  guarding it made the match non-exhaustive (guards do not count
  towards exhaustivity). A trailing guardless arm
  `Expr::<Variant>(_, ...) => unreachable!(...)` right after each
  dispatcher restores exhaustivity; it can only fire if `handles`
  ever returned false, which it cannot (literal `true`).
- (b) The dispatchers take the bindings with EXACTLY the types
  the match binds (`id: &String`, `ie`/`ie2`/`ie3`/`ie4`/`re`:
  `&Box<Expr>`, `op: &char`), not the unboxed `&Expr`/`&str`: the
  Index arm's hash branch uses `&**ie` (old line 17692), which
  only typechecks through `&Box<Expr>`. With the exact bound types
  the bodies stay 100% verbatim. (No `id` clone in the run, so
  `&str` would also have worked for `id`; the exact bound type
  was kept for uniformity and zero type-level risk.)

## Assembler-identity gate: PASS, 1287/1287

Sample (`~/workspace/hr-gate76/list.txt`, 4 workers, inputs/outputs
in the persistent workspace per the round-64 lesson): the round-75
list (831: 30 first `pos2` rows + t1523/t1534/t1711 + classes,
pcount, chain-send, atokens-func, dyn-heap clusters + byref/aview/
pcount `t`-files + every-3rd `tests/t*.prg` sweep) plus
Index-family clusters (+456): `tests/arrayidx.prg`,
`tests/llvm-idxcompound/`, `tests/darray-cell-index/`,
`tests/darray-dyn-index/`, `tests/array-*/`, hash dirs/files,
`tests/nested-array-entry/`, `tests/shared-array-*/`,
`tests/local-array-declaration/`, `tests/delayed-nested-i64/`,
`tests/asort-phase*/`, `tests/call-index-linux/`,
`tests/method-arrays-b2/`, `tests/strarr*/`,
`tests/foreach-arr-linux/`, `tests/foreach-array-ends/`, and every
`.prg` matching a multi-level index or an `a[i] op= e` (grep).
`.s` byte for byte, rc and stderr identical; `*.stdout` excluded
(round-34 lesson); a `.s` absent on both sides counts as identical
(round-56 lesson). **1287 programs, 878 with `.s`, 0
differences**, in `--instrument` mode. rc identical both sides
(878 rc 0, 409 rc 1 expected rejections, **0 rc 127**). Before
binary `7b51ee15...` (the round-75 after binary = the exact
pre-move tree), saved as `~/workspace/hr-gate76/hbc-before`;
after binary `dc2613b3...`. Arms exercised in the emitted code:
`hbc_hget` (Hash read arm) in 66 `.s`, `hbc_bound_error`
(bounds arms) in 358 `.s`. The 12 Index-cluster programs with no
`.s` on either side (`tests/arrayidx.prg`, `llvm-idxcompound`
limit-*, `darray-cell-index` limit-*, `darray-dyn-index`
limit-*) are expected compile rejections (rc 1, stderr
identical both sides), not missing coverage.

## Verification (rustc 1.100.1)

- Build OK in 1m29s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions.
- hello byte-exact and t1711 byte-exact ("1.75 0.25 1.5"),
  compiled and run directly with the new binary (linked with
  `gcc -nostdlib`, since the emitted `.s` defines its own
  `_start`); their `.s` are byte-identical before/after in both
  modes. (The hbc stdout `.out` files differ only in the embedded
  output path `before.s` vs `after.s` -- round-34 lesson, not a
  difference.) t1523/t1534 compile rc 0 in normal and
  `--instrument` modes.
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r76/results.tsv`):
  1993 rows, all `pass=true`, 0 false (1249 exact channels + 616
  expected compile rejections + 127 legacy pos trims + 1 cli exact
  channels = 1993).
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard -- not a regression, not touched. Record:
  `gen/linux-full-normal-r76/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 66 new notes +
51 new modules** (`git diff --stat` reads alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
31,489). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote unchanged during this round: origin/main is still `ea61271`
("Exclude test evidence and scratch build artifacts from version
control", touches only `.gitignore`). No rebase done; the next push
must rebase onto `ea61271`, not `fd228c1` (and not `69fc839`).

## Next candidates

Next in match order after the Index family is `Expr::Bin` (263
lines, the last giant of `cg_expr_inner`) -- needs its own
separability study, no forcing. After it, the remaining giants,
each with its own study: `Expr::Send` (312), `valtype` (331),
`Call` dbf-result (236).
