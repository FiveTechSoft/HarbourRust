# HBC-SPLIT-CG-MINMAX-DYN-2026-12-09

Round 123 (2026-12-09): the `min`/`max` (Dyn) arm of `cg_expr_inner`
was separable whole and moved to new `src/cg_minmax_dyn.rs` (127
lines) as dispatcher `handles` + `cg_minmax_dyn_builtin`, same shape
as rounds 54-122. A single dispatch arm in `cg_expr_inner` placed
exactly where the arm stood. `hbc.rs` 29,545 -> 29,544 lines (net
-1: a 3-line arm -> one dispatch arm + one `mod` line).

## The arm

Old `hbc.rs` lines 15729-15731 (3 lines, 1 arm, 2 names -- the
figure inherited from the round-122 note was exact): `Min`/`Max`
over Dyn values.

- L15729: `Expr::Call(id,args) if (is_builtin(id,"min") ||
  is_builtin(id,"max")) && args.len()==2 &&
  expr_ty(e,env,sigs)==Ty::Dyn => {` -- both operands become owned
  snapshots via `cg_minmax_snapshot` (left to right); integer tags
  compare as integers (`jle`/`jge`), float tags (tag 5) as doubles
  (`jbe`/`jae`, NaN loses to the second operand via `jp`), and any
  other tag is a clean type error (`.Lmm_err`, `jmp
  hbc_type_error`); the result is the chosen operand's Dyn cell.
  The `.Lmm_*` labels come from `cg_dyn_minmax` (L29207), which
  stays in `hbc.rs` and is called via `super::`, exactly like
  `cg_dyn_abs` stayed behind in round 122. Only the one arm moves.

## Separability audit (audit123.py, before touching anything)

- The arm is the only top-level arm of the `cg_expr_inner` match
  (73 arms) whose guard mentions "min" or "max". The other
  `is_builtin(id, "min")` / `is_builtin(id, "max")` mentions in
  `hbc.rs` (L6186 `type_expr` admission, L13734 `apply_moves`,
  L15022/L15024 `fold_int` constant folding, L15101/L15107
  `cg_expr`, L16708 `expr_ty`) are in other functions, not this
  match.
- `cg_bit_misc_builtins` DOES handle non-Dyn min/max (its `} else
  if is_builtin(id, "min") || is_builtin(id, "max") {` chain):
  that dispatcher's arm sits at L15894, AFTER this arm, so a Dyn
  min/max still hits this arm first and a statically typed min/max
  still falls through to the bit_misc arm -- the same order
  argument as round 122 established for `abs` vs
  `cg_num_at_builtins`. One dispatch arm placed exactly where the
  arm stood preserves it (after the `cg_abs_dyn` dispatcher, before
  the `str` Dyn arm).
- 0 `return` / `break` / `continue`, 0 closures, braces 1/1 in the
  span. The `cg_expr_inner` match DOES close as the last statement
  of the function (fn ends L15949) -- moot here anyway, since the
  body has 0 returns.
- The body uses `id` 1 time (`is_builtin(id, "max")` chooses the
  comparison direction), so -- like round 121 -- the dispatcher
  takes an `id` parameter. But the guard ALSO inspects the whole
  call expression through `expr_ty(e, env, sigs)` (which itself
  needs `env` and `sigs`), so `handles` is the FIRST
  five-parameter `handles`: `handles(id: &str, args: &[Expr], e:
  &Expr, env: &[CgLocal], sigs: &[Sig]) -> bool`, preserving the
  exact guard semantics (round-114 precedent for
  args/env/sigs-inspecting guards, extended to `e` because
  `expr_ty` is called on the whole call; round 120 already passed
  `e` to a dispatcher builtin, but this is the first `handles`
  that needs it).
- The parentheses around the `||` in the guard are SEMANTICALLY
  required (`&&` binds tighter than `||`), so they stay in
  `handles` verbatim -- `unused_parens` does not fire for required
  parens (round-55 lesson: only gratuitous parens in `if`
  position warn).
- The body uses `args` 2, `env` 1, `sigs` 1, `strs` 1, `out` 1 and
  `target` 1 times each -- every parameter is used, so NONE carries
  the `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
  (round-76 lesson); `handles` takes `&[Expr]` (round-99
  precedent). Bare `e` is used 0 times in the body, so the
  dispatcher builtin needs NO extra `e` parameter
  (round-77/79/80/84 lesson) -- only `handles` takes `e`.
- Verbatim: 0 lines different (inverse check in `move123.py`,
  run BEFORE writing `hbc.rs` -- the round-122 lesson: the arm
  body appears verbatim in the module, and the three original arm
  lines reconstruct exactly from it; the exact original spacing
  (`&args[0],&args[1]`, no spaces after commas) is reproduced in
  the module body).

## Reachability (verified against the checker before writing)

`type_expr` at `hbc.rs` L6186 admits `min`/`max` with exactly two
arguments; a numeric Dyn on either side makes the result `Ty::Dyn`
(the comparison is by kind at run time and the result is the
chosen operand as a Dyn cell), and mixed numeric types also type
Dyn. `expr_ty` at L16708 returns `Ty::Dyn` when either argument
types Dyn or the types are mixed. So the arm is exercised
whenever the call types Dyn -- in BOTH gate modes, with no target
gate on this path. Mixed typed args (e.g. `Min(1, 1.0)`) ALSO hit
this arm: `minmax_mixed_tys` makes them Dyn.

## Coverage (covcheck123.py, both modes, before and after)

7 new probes in `~/workspace/hr-gate123/probes/`:

- Dyn int min (`PRIVATE a := 3, b := 7`, `Min(a, b)` -> 3), Dyn int
  max (`Max(a, b)` -> 7), Dyn float (`PRIVATE x := 1.5, y := 2.5`,
  `Min(x, y)` -> 1.5, the double path), Dyn mixed (`PRIVATE a :=
  3, x := 1.5`, `Min(a, x)` -> 1.5);
- Dyn bool and Dyn string bad tags (`PRIVATE t := .T., f := .F.`,
  `Min(t, f)` and `PRIVATE s := "hi"`, `Min(s, 1)` -> "Type error:
  NIL used as a number", rc 1) -- the snapshot rejects
  non-numeric Dyn values before comparison;
- negative control `LOCAL a := 3, b := 7`, `Min(a, b)` -> 3 with
  ZERO Dyn-specific labels, proving it selects the
  `cg_bit_misc_builtins` arm instead.

All Dyn probes show the 13 Dyn-specific `.Lmm_` label definitions
in the `.s` (emitted only by `cg_dyn_minmax`).

Plus 8 existing fixtures (`tests/mixed-minmax/memory.prg` 4 sites
= 52 labels, `tests/dyn-numeric-args/programs/values.prg` 30
sites = 390, `tests/dyn-numeric-args/programs/throws.prg` 2 sites
= 26, `tests/rt2/o_max.prg` 1 site = 13,
`tests/t1068_minmax_mixed_neg.prg` 1 site = 13, `Min(1, 1.0)` ->
1, `tests/fd1/ok/h10_dynarg_ik12.prg` and `h10_dynarg_im7.prg` 1
site each = 13, `tests/val-local-store/retag.prg` 2 sites = 26).
Correction: `tests/rt2/o_max.prg` is an RT-2 error-expectation
fixture -- `Max(NIL, 1)` hits the arm, and rc 1 with empty stdout
and stderr byte-identical to `o_max.err` is the EXPECTED outcome,
not a failure. Coverage re-verified identical on the after binary:
PASS (`cov-after/` byte-identical to `cov-before/`, including the
`.run` files).

Classifier correction (rounds 108/110/114/118 lesson, applied
here): the non-Dyn bit_misc arm ALSO emits `.Lmm_done` /
`.Lmm_first` (`src/cg_bit_misc_builtins.rs:98,105`), so a first
pass counting every `.Lmm_` label misclassified typed fixtures
(t1066, hk473, hk474, t1067: 12 `.Lmm_` defs, all done/first) as
Dyn coverage. The classifier counts only the 13 Dyn-specific
labels (eval, chk, af, ai, ad, bf, bi, bd, dbl, second, err,
catch, end); one Dyn site emits exactly 13.

## Assembler gate: PASS, 66/66 in both modes

Sample (`~/workspace/hr-gate123/list123.txt`, 4 workers): 30 first
`pos2` + the 26 `.prg` mentioning `Min(` or `Max(` + the 8
coverage fixtures + 7 probes + t1523/t1534/t1711. `.s` byte for
byte, rc and stderr identical (57 `.s` per side; the other 9 are
expected compile rejections, including
`tests/t1069_minmax_string_neg.prg` and
`tests/t1070_minmax_arity_neg.prg`, rejected by the checker with
the named error). Before binary `890a6e19…` (post-round-122,
`~/workspace/hr-gate123/hbc-before`), after binary `f75211a2…`.

## Verification (rustc 1.100.1, logs in `~/workspace/hr-gate123/`)

- Build OK in 1m32s, 9 warnings (`build123.log`); `cargo test
  --release`: 142/142 (`cargotest123.log`).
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
  `gen/linux-full-instrument-r123/`).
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

The next inline arm after the splice is `str` Dyn (L15733,
`cg_str_dyn`), then `str` f64 (L15736, `cg_str_f64`), `hb_ntos`
F64 (L15739), `hb_ntos` Dyn (L15745), `str`/`hb_ntos` (L15749),
`errorlevel` (L15781), `descend` (L15794) and `hbc_main_arg`
(L15843). Each with its own study, no forcing.
