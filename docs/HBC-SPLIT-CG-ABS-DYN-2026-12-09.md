# HBC-SPLIT-CG-ABS-DYN-2026-12-09

Round 122 (2026-12-09): the `abs` (Dyn) arm of `cg_expr_inner` was
separable whole and moved to new `src/cg_abs_dyn.rs` (110 lines) as
dispatcher `handles` + `cg_abs_dyn_builtin`, same shape as rounds
54-121. A single dispatch arm in `cg_expr_inner` placed exactly
where the arm stood. `hbc.rs` 29,546 -> 29,545 lines (net -1: a
3-line arm -> one dispatch arm + one `mod` line).

## The arm

Old `hbc.rs` lines 15727-15729 (3 lines, 1 arm, 1 name -- the figure
inherited from the round-121 note was exact): `Abs` over a Dyn
value.

- L15727: `Expr::Call(id,args) if is_builtin(id,"abs") &&
  expr_ty(&args[0],env,sigs)==Ty::Dyn => {` -- the operand is an
  owned snapshot via `cg_mul_snapshot`, released in the helper; an
  integer tag stays an integer (`.Lab_i`, conditional negate), a
  float payload (tag 5) becomes a fresh owned heap float with the
  same metadata (`.Lab_f`, `hbc_float_unpack` / sign-bit clear /
  `hbc_float_new`), and any other tag is a clean type error
  (`.Lab_e`, `jmp hbc_type_error`).

The helper `cg_dyn_abs` (L29185) stays in `hbc.rs` and is called via
`super::`, exactly like `cg_default_setter` / `cg_default_value`
stayed behind in round 121 and `cg_iif_tagged` / `cg_str_dyn` in
earlier rounds. Only the one arm moves.

## Separability audit (audit122.py, before touching anything)

- The arm is the only top-level arm of the `cg_expr_inner` match
  (73 arms) whose guard mentions "abs". The other
  `is_builtin(id, "abs")` mentions in `hbc.rs` (L7711 `type_expr`
  admission, L13814 `apply_moves`, L16772 `expr_ty`) are in other
  functions, not this match.
- `cg_num_at_builtins` DOES mention "abs" in code (its non-Dyn arm,
  `} else if is_builtin(id,"abs") {`): that dispatcher's arm sits at
  L15875, AFTER this arm, so a Dyn abs still hits this arm first
  and a statically typed abs still falls through to the num/at arm
  -- the round-58 audit already established this order, and one
  dispatch arm placed exactly where the arm stood preserves it
  (after the `cg_default_builtins` dispatcher, before the `min` /
  `max` Dyn arm).
- 0 `return` / `break` / `continue`, 0 closures, braces 1/1 in the
  span. The `cg_expr_inner` match DOES close as the last statement
  of the function (fn ends L15950) -- moot here anyway, since the
  body has 0 returns.
- The body uses `id` 0 times (only the guard does), so -- like
  rounds 82-89, 91, 93-99, 101-104, 106-107 and 109-120 -- the
  dispatcher takes NO `id` parameter. But unlike all previous
  dispatchers except round 114, the guard ALSO inspects `args[0]`
  through `expr_ty` (which itself needs `env` and `sigs`), so
  `handles` is a four-parameter `handles`: `handles(id: &str, args:
  &[Expr], env: &[CgLocal], sigs: &[Sig]) -> bool`, preserving the
  exact guard semantics (round-114 precedent; the `&&` needs no
  parentheses in `if` position, round-55 lesson).
- The body uses `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 1 and
  `target` 1 times each -- every parameter is used, so NONE carries
  the `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
  (round-76 lesson); `handles` takes `&[Expr]` (round-99
  precedent). Bare `e` is used 0 times, so the dispatcher needs NO
  extra `e` parameter (round-77/79/80/84 lesson).
- Verbatim: 0 lines different (inverse check in `move122.py` --
  the arm body appears verbatim in the module, and the three
  original arm lines reconstruct exactly from it). Incident: the
  first run of the move script failed its own inverse check because
  the module body I had written used `&args[0], env, sigs, ...`
  (spaces after commas) while the original arm line has no spaces
  (`&args[0],env,sigs,...`). The script had already spliced
  `hbc.rs` before the assert, so the fix was to correct the single
  module body line to the exact original spacing and re-run the
  inverse check standalone against the saved before-tree copy
  (`hr-gate122/hbc-before.rs`): 0 lines different, `hbc.rs`
  29,545. Lesson: a move script must verify verbatim-ness BEFORE
  writing `hbc.rs`, or the tree is left half-moved on a failed
  assert.

## Reachability (verified against the checker before writing)

`type_expr` at `hbc.rs` L7711 admits `abs` with exactly one
argument; a numeric argument types I64/F64/NumLocal/Dyn and the
result type is preserved. `expr_ty` at L16772 returns the operand
type for `abs`. So the arm is exercised whenever the operand types
Dyn -- in BOTH gate modes, with no target gate on this path.

## Coverage (covcheck122.py, both modes, before and after)

4 new probes in `~/workspace/hr-gate122/probes/`:

- Dyn int (`PRIVATE n := -5`, `Abs(n)` -> 5), Dyn float (`PRIVATE f
  := -1.5`, `Abs(f)` -> 1.5), Dyn bad tag (`PRIVATE s := "hi"`,
  `Abs(s)` -> "Error BASE/1089  Argument error: ABS", rc 1, the
  `.Lab_e` branch) -- all with the `.Lab_i`/`.Lab_f`/`.Lab_e`
  labels in the `.s` (emitted only by `cg_dyn_abs`);
- negative control `LOCAL n := -5`, `Abs(n)` -> 5 with ZERO
  `.Lab_` labels, proving it selects the `cg_num_at_builtins` arm
  instead.

Plus the 3 existing fixtures (`tests/dyn-dyn-plus/context/c2-abs.prg`
1 site, `tests/dyn-numeric-args/programs/values.prg` 17 sites,
`tests/rt2/o_abs.prg` 1 site). Correction: `tests/rt2/o_abs.prg`
is an RT-2 error-expectation fixture -- `Abs(NIL)` hits the same
`.Lab_e` branch, and rc 1 with empty stdout and stderr
byte-identical to `o_abs.err` is the EXPECTED outcome, not a
failure. Coverage re-verified identical on the after binary: PASS
(`cov-after/` byte-identical to `cov-before/`, including the `.run`
files).

## Assembler gate: PASS, 49/49 in both modes

Sample (`~/workspace/hr-gate122/list122.txt`, 4 workers): 30 first
`pos2` + the 12 `.prg` mentioning `Abs(` + the 3 Dyn-abs fixtures
+ 4 probes + t1523/t1534/t1711. `.s` byte for byte, rc and stderr
identical (48 `.s` per side; the other is
`tests/fd1/builtins-probe/abs.prg`, rejected identically on both
sides -- a probe file that does not compile standalone).
Before binary `65f6e2b0…` (post-round-121,
`~/workspace/hr-gate122/hbc-before`), after binary `890a6e19…`.

## Verification (rustc 1.100.1, logs in `~/workspace/hr-gate122/`)

- Build OK in 1m32s, 9 warnings (`build122.log`); `cargo test
  --release`: 142/142 (`cargotest122.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences -- the +2 vs rounds 107-119 are the `.Liift{k}` /
  `.Liife{k}:` mentions in the round-120 module's header comment;
  the audit also counts comment text; no new template, no
  collision).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes; the 4 `.out` diffs are only the
  embedded before/after path (round-34 lesson), verified
  normalizing (`.s`, `.err`, `.rc` and execution output identical).
- Full manifest `--instrument`: 1993/1993, header `instrument
  true`, row-audited (1993 data rows, all `pass=true`,
  `gen/linux-full-instrument-r122/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): 1992/1993, row-audited (1993 rows counted in
  `results.tsv`; only FAIL `tests/t230_registry_guard.prg`, the
  expected instrument-only guard; the runner exits 1 for that
  single expected failure).
- Hello, t1523, t1534, t1711 `exact channels` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no
  rebase or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

## Next candidate

The next inline arm after the splice is `min`/`max` Dyn (L15730,
`cg_dyn_minmax`), then `str` Dyn (L15733, `cg_str_dyn`), `str` f64
(L15736, `cg_str_f64`), `hb_ntos` F64 (L15739), `hb_ntos` Dyn
(L15745), `str`/`hb_ntos` (L15749), `errorlevel` (L15781),
`descend` (L15794) and `hbc_main_arg` (L15843). Each with its own
study, no forcing.
