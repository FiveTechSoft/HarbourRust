# HBC-SPLIT-CG-STR-DYN-2026-12-09

Round 124 (2026-12-09): the `str` (Dyn) arm of `cg_expr_inner`
was separable whole and moved to new `src/cg_str_dyn.rs` (121
lines, measured, not estimated) as dispatcher `handles` +
`cg_str_dyn_builtin`, same shape as rounds 54-123. A single
dispatch arm in `cg_expr_inner` placed exactly where the arm
stood. `hbc.rs` 29,544 -> 29,543 lines (net -1: a 3-line arm ->
one dispatch arm + one `mod` line).

## The arm

Old `hbc.rs` lines 15731-15733 (3 lines, 1 arm, 1 name -- the
figure inherited from the round-123 note was the arm's end line,
L15733; the span start was re-measured here): `Str` over a Dyn
value.

- L15731: `Expr::Call(id,args) if
  is_builtin(id,"str")&&expr_ty(&args[0],env,sigs)==Ty::Dyn=>{`
  -- the operand is evaluated once; width/dec run FIRST (their
  effects and throws win over the kind error), an owned operand is
  protected by a landing pad while they run, and an invalid kind
  then throws the catchable type error under TRY (BASE/1099) or
  the plain type error otherwise. Kinds 0/9/5 render (integer via
  `hbc_str_int_field`, float via `hbc_str_f64`); any other kind is
  the error. The `.Lsd*` labels come from `cg_str_dyn` (L16055),
  which stays in `hbc.rs` and is called via `super::`, exactly
  like `cg_dyn_abs` stayed behind in round 122 and
  `cg_dyn_minmax` in round 123. Only the one arm moves.

## Separability audit (audit124.py, before touching anything)

- The arm is the only top-level arm of the `cg_expr_inner` match
  whose guard is `is_builtin(id, "str") &&
  expr_ty(&args[0], env, sigs) == Ty::Dyn`. The other
  `is_builtin(id, "str")` mentions in `hbc.rs` (L7726 `type_expr`
  admission, L13889 `apply_moves`, L16048-16050
  `check_str_num_args`, L16807 `expr_ty`) are in other functions,
  not this match.
- NOTE: the audit's arm regex counts 73 arms with `=> {`, but
  this arm is the ONLY top-level `Call` arm written `=>{` (no
  space before the brace), so the true count of top-level `Call`
  arms is 74 -- the regex misses exactly this one. (The audit
  script's span split had to be fixed for the same reason:
  `=> {` does not occur in this arm's guard line.)
- No dispatcher module claims "str": a code grep over
  `src/cg_*.rs` finds zero `"str"` mentions outside comments, so
  no previous `handles` can shadow it.
- The `str` f64 arm (L15733, `str_needs_f64`: 3 args or an F64
  first arg), the `hb_ntos` F64 arm, the `hb_ntos` Dyn arm, the
  `cg_hb_cstr` dispatcher and the generic `str`/`hb_ntos` arm
  (L15746) all sit AFTER this arm, so a Dyn `str` still hits this
  arm first, a float/3-arg `str` still falls through to the f64
  arm, and a statically typed integer `str` still falls through
  to the generic arm -- the same order argument as round 122
  established for `abs` vs `cg_num_at_builtins`. One dispatch
  arm placed exactly where the arm stood preserves it (after the
  `cg_minmax_dyn` dispatcher, before the `str` f64 arm).
- 0 `return` / `break` / `continue`, 0 closures, braces 1/1 in
  the span. The `cg_expr_inner` match DOES close as the last
  statement of the function (fn ends L15948) -- moot here anyway,
  since the body has 0 returns.
- The body uses `id` ZERO times (only the guard does), so -- like
  rounds 82-89, 91, 93-99, 101-104, 106-107, 109-120 and 122 --
  the dispatcher takes NO `id` parameter. But the guard ALSO
  inspects `args[0]` through `expr_ty` (which itself needs `env`
  and `sigs`), so `handles` is the four-parameter `handles`:
  `handles(id: &str, args: &[Expr], env: &[CgLocal], sigs:
  &[Sig]) -> bool`, preserving the exact guard semantics
  (round-114/122 precedent for args-inspecting guards). The
  dispatch arm passes `id,args,env,sigs` to `handles`.
- The body uses `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 1
  and `target` 1 times each -- every parameter is used, so NONE
  carries the `_` prefix. `args` keeps the exact bound type
  `&Vec<Expr>` (round-76 lesson); `handles` takes `&[Expr]`
  (round-99 precedent).
- The body uses bare `e` ZERO times, so the dispatcher needs NO
  extra `e` parameter (round-77/79/80/84 lesson).
- `cg_str_dyn`, `expr_ty` and `is_builtin` are imported by name
  via `use super::{...}` (precedent: `cg_abs_dyn` imports
  `cg_dyn_abs` and `expr_ty` the same way); `CgLocal`, `Expr`,
  `Sig`, `Target` and `Ty` likewise. `is_builtin` and
  `expr_ty`/`Ty` are used only by `handles` (the guard).
- Verbatim: 0 lines different (inverse check in `move124.py`,
  BEFORE writing `hbc.rs` -- round-122 lesson applied). The exact
  spacing is reproduced: `cg_str_dyn(args,env,sigs,strs,out,
  target);` has NO spaces after the commas, and the guard line
  has no spaces around `&&` and is written `=>{`.

## Reachability

Verified against the checker before writing (round-102 lesson):
`type_expr` at `hbc.rs` L7726 admits `str` with 1 to 3
arguments; `check_str_num_args` (L16046) admits a Dyn first
argument for `str` (and sets the STR_DYN thread-local flag),
width/dec must be I64; `expr_ty` at L16807 returns `Ty::StrOwn`
for `str`. So the arm is exercised whenever the first argument
types Dyn -- in BOTH gate modes, with no target gate on this
path.

## Coverage (covcheck124.py, before and after, both modes)

PASS, FAILURES: 0; `cov-after/` byte-identical to `cov-before/`,
including the `.run` files.

8 new probes in `~/workspace/hr-gate124/probes/`:

- Dyn int (`PRIVATE n := 42`, `Str(n)` -> "42", 6 `.Lsd` label
  defs).
- Dyn float (`PRIVATE f := 1.5`, `Str(f)` -> "1.5", 6 defs).
- Dyn width (`PRIVATE n := 42`, `Str(n, 5)` -> "   42", 10 defs:
  the pad path -- a PRIVATE memvar IS owned).
- Dyn owned temp (`Str(n + 1, 5)` -> "   43", 10 defs).
- Dyn dec (`Str(f, 6, 2)` -> "  1.50", 9 defs: pad, no
  `.Lsdyw`).
- Dyn bad tag (`PRIVATE s := "hi"`, `Str(s)` -> "Error BASE/1099
  Argument error: STR", rc 1, 6 defs).
- Negative controls: `LOCAL n := 42`, `Str(n)` -> "42" with ZERO
  `.Lsd` labels (generic arm) and `LOCAL f := 1.5`, `Str(f)` ->
  "1.5" with ZERO labels (str f64 arm).
- 2 negative compile controls rejected with the named error:
  `Str(n, 1, 2, 3)` ("`str` takes 1 to 3 arguments") and
  `Str("hi")` ("must be an integer or a float").

Per-site label-def counts, verified on the before binary: 1-arg
(any ownership) 6 (dynok, dynthr, dyw, dynfloat, dynrender,
dyndone); 2-arg owned (pad) 10 (+ dev, dynpad, dnp, dend);
3-arg owned (pad, no dyw) 9.

4 existing fixtures:

- `tests/dyn-numeric-args/programs/values.prg`: 86 Dyn labels,
  29 output lines, rc 0.
- `tests/dyn-numeric-args/programs/strfx.prg`: 28 Dyn labels --
  width-first evaluation order and the TRY/catchable pad path
  (`Str(n, Tick())`, `Str(Ok(s), Tick())`), rc 0.
- `tests/str-decimals/strfmt.prg`: 0 labels, the sibling f64
  arm, rc 0, 82 output lines.
- `tests/str-concat-assign/programs/accumulate.prg`: 0 labels,
  typed, rc 0, 8 output lines.

Label-classifier note (rounds 108/110/114/118/123 lesson):
`.Lsdf_*` (macro-contract code, `hbc.rs` L16303-16325) shares
the `.Lsd` prefix but is NOT a `cg_str_dyn` label, so the
classifier counts only `.Lsdyn*`, `.Lsdev`, `.Lsdnp`,
`.Lsdend`, `.Lsdyw`. The sibling arms emit NO `.Lsd` labels at
all (`cg_str_f64` only calls, the generic arm only calls,
`cg_ntos_dyn` emits `.Lnt*`), so zero is a clean negative
signal here. Raw stdout is asserted exactly in `covcheck124.py`:
`?` prints "\n" + the value with no trailing newline; a plain
`Str()` result is printed in a 10-char field (8 spaces before
"42", 9 before "1.5"), while a width/dec result keeps exactly
its own padding.

## Assembler gate: PASS, 398/398 in both modes

Sample (`~/workspace/hr-gate124/list124.txt`, 4 workers): 30
first `pos2` + the 357 `.prg` mentioning `Str(` + fixtures +
8 probes + t1523/t1534/t1711. `.s` byte for byte, rc and stderr
identical (348 `.s` per side in `--instrument`, 349 in normal
mode; the rest are expected compile rejections). Before binary
`f75211a2…` (post-round-123), after binary `d6b2d26c…`.

## Verification (rustc 1.100.1, logs in `~/workspace/hr-gate124/`)

- Build OK in 1m32s, **9 warnings** (`build124.log`); `cargo
  test --release`: **142/142** (`cargotest124.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences, unchanged vs rounds 107-123)
  (`audit124-close.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes; the 4 `.out` diffs are only
  the embedded before/after `.s` path (round-34 lesson),
  verified by diffing after normalizing (`.s`/`.err`/`.rc` and
  execution output identical).
- Full manifest `--instrument`: **1993/1993**, header
  `instrument true`, row-audited (1993 data rows, indices
  0-2023, all `pass=true`, `gen/linux-full-instrument-r124/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**, row-audited (1993 data rows counted
  in `results.tsv`, indices 0-2023; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only
  guard; `gen/linux-full-normal-r124/`).
- Hello, t1523, t1534, t1711 `exact channels` in both
  manifests.
- Remote verified at start and end: `920a742`, no changes; no
  rebase or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

## Next candidate

The `str` f64 arm (L15733, `cg_str_f64`), then `hb_ntos` F64
(L15736), `hb_ntos` Dyn (L15742, `cg_ntos_dyn`), `str`/`hb_ntos`
(L15746), `errorlevel` (L15778), `descend` (L15791) and
`hbc_main_arg` (L15840). Each with its own study, no forcing.
