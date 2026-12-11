# HBC-SPLIT-CG-DEFAULT-2026-12-09

Round 121 (2026-12-09): the `__defaultnil` / `hb_default` /
`hb_defaultvalue` arms of `cg_expr_inner` were separable whole and
moved to new `src/cg_default_builtins.rs` (95 lines) as dispatcher
`handles` + `cg_default_builtin`, same shape as rounds 54-120. A
single dispatch arm in `cg_expr_inner` placed exactly where the
first arm stood. `hbc.rs` 29,546 -> 29,546 lines (net 0: two
one-liner arms -> one dispatch arm + one `mod` line).

## The arms

Old `hbc.rs` lines 15725-15726 (2 one-liner arms, 3 names -- the
figures inherited from the round-120 note were exact): the scalar
default setters and the default-value selector.

- L15725: `Expr::Call(id,args) if is_builtin(id,"__defaultnil") ||
  is_builtin(id,"hb_default") => {cg_default_setter(id,&args[0],
  &args[1],env,sigs,strs,out,target);}` -- `__defaultNIL(@x,
  fallback)` stores the fallback in the Dyn slot only when it is
  NIL; `hb_default(@x, fallback)` stores it when the slot's kind
  differs from the fallback's kind (I64/F64 normalize to number,
  Str/StrOwn to character). The setter result is NIL, not the
  selected value.
- L15726: `Expr::Call(id,args) if
  is_builtin(id,"hb_defaultvalue") => {cg_default_value(&args[0],
  &args[1],env,sigs,strs,out,target);}` -- `hb_defaultValue(a, b)`
  returns the first value when the kinds match, else the fallback.
  Non-scalar Dyn values hit the `.Ldf_limit` scalar-only limit at
  runtime ("Limit: hb_defaultValue supports scalar values only in
  this increment").

The helpers `cg_default_setter` (L29282) and `cg_default_value`
(L29253) stay in `hbc.rs` and are called via `super::`, exactly
like `cg_iif_tagged` / `cg_dyn_abs` / `cg_str_dyn` stayed behind
for the earlier dispatcher rounds. Only the two one-liner arms
move; the dispatcher body is the if/else chain over the two arm
bodies, verbatim, in original match order.

## Separability audit (audit121.py, before touching anything)

- Two adjacent one-liner arms, the only top-level arms of the
  `cg_expr_inner` match (74 arms) whose guards mention these names.
  The other mentions in `hbc.rs` (L6124/6132/6136/6141 `type_expr`
  admission, L7257/7279/7759 dyn_shape checks in other builtins,
  L13728/13729 `apply_moves`, L16700/16701 `expr_ty`, L17041 extern
  mask, L29290 inside `cg_default_setter` itself) are in other
  functions, not this match. No previous dispatcher's `handles`
  mentions any of the three names in code (checked programmatically
  over every `src/cg_*.rs`, comments excluded; the hits in
  `cg_ctod.rs`, `cg_fclose.rs` and friends are header comments
  pointing at this round).
- 0 `return` / `break` / `continue`, 0 closures, braces 2/2 in the
  span. The `cg_expr_inner` match DOES close as the last statement
  of the function (fn ends L15950) -- moot here anyway, since the
  bodies have 0 returns.
- The run's first arm uses `id` once (`cg_default_setter(id,
  ...)`), so -- unlike rounds 82-89, 91, 93-99, 101-104, 106-107
  and 109-120 -- the dispatcher DOES take `id: &str`. The second
  arm uses `id` 0 times, but the dispatcher needs `id` anyway to
  choose between the setter and the value branch, exactly as the
  original match order did (setter guard first, value guard
  second).
- The bodies use `args` 2, `env` 1, `sigs` 1, `strs` 1, `out` 1 and
  `target` 1 times each -- every parameter is used, so NONE carries
  the `_` prefix. `args` keeps the exact bound type `&Vec<Expr>`
  (round-76 lesson). Bare `e` is used 0 times, so the dispatcher
  needs NO extra `e` parameter (round-77/79/80/84 lesson).
- Verbatim: 0 lines different (inverse check in `move121.py`,
  before writing anything -- both arm bodies appear verbatim in
  the module, and the two original arm lines reconstruct exactly
  from them).

## Reachability (verified against the checker before writing)

`type_expr` at `hbc.rs` L6124 admits the setters only under
DECIMAL_LOCAL_PROFILE without threads/macros, with exactly 2 args,
the first `@{ordinary Dyn local}` (typed, caller-byref, static and
read-only slots are rejected by name), the second a typed scalar,
NIL, a Dyn variable, or a nested `hb_defaultvalue`; L6136 admits
`hb_defaultvalue` with exactly 2 args of the same shapes. `expr_ty`
at L16700/16701 returns `Ty::Dyn` for all three.

## Coverage (covcheck121.py, both modes, before and after)

6 new probes in `~/workspace/hr-gate121/probes/`:

- setter nil (`__defaultNIL(@x,7)`, `x:=nil` -> 7,
  `.Lds_store`/`.Lds_keep` in the `.s`), setter keep (`x:=2` -> 2),
  `hb_default` mismatch (`x:="keep"` -> 7), `hb_default` keep
  (`x:=2` -> 2);
- value (`hb_defaultValue(2,7)` -> 2, `(nil,7)` -> 7, `("a","b")`
  -> `"a"`, `(1.5,7)` -> 1.5, `.Ldf_first`/`.Ldf_done` in the
  `.s`) and value-limit (Dyn array variable -> "Limit:
  hb_defaultValue supports scalar values only in this increment",
  rc 1, `.Ldf_limit` in the `.s`);
- 2 negative controls: `__defaultNIL(x,7)` without `@` rejected
  with "scalar default setters require @ordinary_Dyn_local",
  `hb_defaultValue(7)` rejected with "takes exactly two
  arguments".

Plus the 6 existing fixtures (`tests/default-setters/memory.prg`,
`memory-short.prg`, `copy-control.prg` and `tests/dyn-string-slice`,
`dyn-string-unary`, `dyn-substr` `memory.prg`), all compiling with
arm labels in the `.s` and running rc 0 (memory fixtures print
`hb_memcheck` 0). Coverage re-verified identical on the after
binary: PASS (`cov-after/` byte-identical to `cov-before/`,
including the `.run` files). Note: `tests/default-setters/check.py`
needs `hbmk2`/oracle, unavailable in this VM; coverage here is
compile + labels + run output on both binaries.

## Assembler gate: PASS, 53/53 in both modes

Sample (`~/workspace/hr-gate121/list121.txt`, 4 workers): 30 first
`pos2` + the 12 `.prg` mentioning `__defaultnil`/`hb_default`
(including `tests/default-value/memory.prg`,
`tests/dynstr/bit_dyn.prg`, `tests/t1537_arginline_pos.prg`) + the
6 default-setter fixtures + 8 probes + t1523/t1534/t1711. `.s` byte
for byte, rc and stderr identical (51 `.s` per side; the other 2
are the negative-control rejections, identical on both sides).
Before binary `decae6ba…` (post-round-120, `~/workspace/hr-before-r121/hbc`),
after binary `65f6e2b0…`.

## Verification (rustc 1.100.1, logs in `~/workspace/hr-gate121/`)

- Build OK in 1m44s, 9 warnings (`build121.log`); `cargo test
  --release`: 142/142 (`cargotest121.log`).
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
  `gen/linux-full-instrument-r121/`).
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

The next inline arm after the splice is `abs` Dyn (L15727,
`cg_dyn_abs`), then `min`/`max` Dyn (L15730, `cg_dyn_minmax`),
`str` Dyn (L15733, `cg_str_dyn`), `str` f64 (L15736,
`cg_str_f64`), `hb_ntos` F64 (L15739), `hb_ntos` Dyn (L15745),
`str`/`hb_ntos` (L15749), `errorlevel` (L15781), `descend`
(L15794) and `hbc_main_arg` (L15843). Each with its own study, no
forcing.
