# HBC-SPLIT-CG-STR-F64-2026-12-09 (round 125)

The `str` f64 arm of `cg_expr_inner` was separable whole and moved to
new `src/cg_str_f64.rs` (121 lines, measured) as dispatcher `handles` +
`cg_str_f64_builtin`, same shape as rounds 54-124. A single arm in
`cg_expr_inner` placed exactly where the arm was (after the
`cg_str_dyn` dispatcher, before the `hb_ntos` F64 arm);
`mod cg_str_f64;` after `mod cg_str_dyn;`. `hbc.rs`: 29,543 -> 29,542
lines (-1 net: 3-line arm -> one-liner + mod line).

## The arm

Old lines 15733-15735 pre-move (3 lines, 1 arm, 1 name -- the figure
inherited from the round-124 note was exact):

```rust
Expr::Call(id,args) if is_builtin(id,"str") && str_needs_f64(args,env,sigs) => {
    cg_str_f64(args,env,sigs,strs,out,target);
}
```

`str_needs_f64` (hbc.rs L16146 post-splice) is
`args.len()==3 || expr_ty(&args[0],env,sigs)==Ty::F64`: a float first
argument, or any explicit dec argument. The helper `cg_str_f64`
(L16151 post-splice) loads a float first argument with `cg_f64_load`
and converts any other first argument with `cvtsi2sd %rax, %xmm0`
(`mov $655360, %edi` packs the item metadata); width and dec are
evaluated once left to right; `hbc_str_f64` applies the `Str()`
sizing rules (flags 0/1/3 for 1/2/3 args).

## Audit (~/workspace/hr-gate125/audit125.py)

Single contiguous arm among the 74 top-level Call arms of
`cg_expr_inner` (the regex count is 74 now: round 124's `=>{`
no-space arm is gone, replaced by its dispatcher one-liner with
`=> {`, so the regex count and the true count agree again). 0
return/break/continue, 0 closures, braces 1/1; `id` 0 times in the
body -> dispatcher WITHOUT `id`, but the guard inspects
`args`/`env`/`sigs` through `str_needs_f64` (which itself calls
`expr_ty`), so `handles` is the 4-parameter form
(`id, args, env, sigs`, rounds 114/122 precedent); the body uses
args/env/sigs/strs/out/target 1 time each, no `_` prefix; args keeps
`&Vec<Expr>`. Verbatim: 0 lines different (inverse check in
move125.py, BEFORE writing hbc.rs -- round-122 lesson applied).
The helpers `cg_str_f64` and `str_needs_f64` stay in `hbc.rs` and
are called via `super::`, as in rounds 122-124.

Order preserved: the `hb_ntos` F64 arm (L15735 post-splice) also
calls `cg_str_f64`, but it is a SEPARATE arm with its own guard
(`hb_ntos` + F64 first arg) and stays behind; so do the `hb_ntos`
Dyn arm (L15741, `cg_ntos_dyn`), the `cg_hb_cstr` dispatcher and
the generic `str`/`hb_ntos` arm (L15745). A Dyn `str` still hits
the Dyn arm first, a float/3-arg `str` still hits this arm, and a
statically typed integer `str` still falls through to the generic
arm. No previous dispatcher's `handles` claims `str` with
`str_needs_f64` (the only code mention of `"str"` in `src/cg_*.rs`
is `cg_str_dyn.rs` line 109, the Dyn arm's own `handles`, which
sits BEFORE this arm in match order).

Note on the move script's printout: `move125.py` prints the
"spliced dispatch line" as the `cg_str_dyn` line and the "next arm"
as the new dispatch line. That is a label quirk, not a mis-splice:
the `mod cg_str_f64;` line is inserted at line 80, shifting every
later line by +1, so the dispatch arm sits at post-splice L15734
while the print uses the pre-insertion index. Verified directly
with `sed`/`grep` (dispatch at L15734, `mod` at line 80).

## Coverage: PASS in both modes, before and after

`covcheck125.py` (FAILURES: 0; `cov-after/` byte-identical to
`cov-before/`, including the `.run` files): 6 new probes in
`~/workspace/hr-gate125/probes/` -- f64 literal (`Str(3.14159)` ->
"3.14159", 1 `call hbc_str_f64`), f64 Var (`LOCAL f := 1.5`,
`Str(f)` -> "1.5", 1 call, the `cg_f64_load` path), f64 width/dec
(`Str(f, 6, 2)` -> "  1.50", 1 call), int 3-arg (`Str(5, 6, 2)` ->
"  5.00", 1 call + 1 `cvtsi2sd %rax, %xmm0`, the non-F64 first-arg
path), negative float (`Str(-3.14159)` -> "-3.14159", 1 call), f64
expression (`Str(f + 1.0, 8, 2)` -> "    3.50", 1 call) -- plus
negative controls `LOCAL n := 42` -> "42" and `Str(n, 5)` ->
"   42" with ZERO `hbc_str_f64` calls (generic arm) and 2 compile
rejections with the named error (`Str(n,1,2,3)`, `Str("hi")`) --
plus 7 fixtures (`str-decimals/strfmt.prg` 86 calls,
`str-concat-assign/accumulate.prg` 0, t1393/t1394/t1395/t1398 0
each, t1399 1 call), all rc 0 when run.

Marker note (rounds 108/110/114/118/123 lesson): the helper
`cg_str_f64` emits only calls, no labels of its own, so the
classifier counts `call hbc_str_f64`. The Dyn arm ALSO emits that
call for a Dyn float kind, and the `hb_ntos` F64 arm also calls
`cg_str_f64` -- so the marker only distinguishes THIS arm in
programs with no Dyn values and no `hb_ntos` sites, which is true
of every probe and fixture here. `StrZero` sites call `cg_str_f64`
via `cg_str_builtin` (hbc.rs L16348), not via this arm:
strfmt.prg's pinned 86 = 81 `Str(` + 7 `StrZero(` sites minus the
2 two-arg int sites (`Str(-7, 1)` and `Str(hb_memcheck(), 3)`)
that select the generic arm. Raw stdout asserted exactly (`?`
prints "\n" + value with no final newline; a plain `Str()` result
is printed in a 10-char field).

## Assembler gate: 398/398 PASS in both modes

Sample (`~/workspace/hr-gate125/list125.txt`, 4 workers): 30 first
pos2 + the 357 `.prg` mentioning `Str(` + fixtures + 8 probes +
t1523/t1534/t1711. `.s` byte-for-byte, rc and stderr identical
(348 `.s` per side in `--instrument`, 349 in normal; the rest are
expected compile rejections). Before binary `d6b2d26c...`
(post-round 124), after binary `19ef8f14...`.

## Verification (rustc 1.100.1)

- Build OK in 2m21s, **9 warnings** (`build125.log`); `cargo test
  --release`: **142/142** (`cargotest125.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences, unchanged vs rounds 107-124) (`audit125.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes; the 4 `.out` diffs are only the
  embedded before/after `.s` path (round-34 lesson), verified
  normalizing (`.s`/`.err`/`.rc` and execution output identical)
  (`bytecheck125.log`).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1993 data rows in `results.tsv`, all
  `pass=true`, `gen/linux-full-instrument-r125/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**, row-audited (1993 rows counted in
  `results.tsv`; only FAIL `tests/t230_registry_guard.prg`, the
  expected instrument-only guard; the runner exits 1 for that
  single expected failure) (`gen/linux-full-normal-r125/`).
- Hello, t1523, t1534, t1711 `exact channels` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no
  rebase or merge. README and `docs/BASELINE-2026-11-13.md`
  intact. No commit, no push.

## Next candidate

The `hb_ntos` F64 arm (L15735 post-splice, `cg_str_f64` call +
trim), then `hb_ntos` Dyn (L15741, `cg_ntos_dyn`), `str`/`hb_ntos`
(L15745), `errorlevel` (L15777), `descend` (L15790) and
`hbc_main_arg` (L15839). Each with its own study, no forcing.
