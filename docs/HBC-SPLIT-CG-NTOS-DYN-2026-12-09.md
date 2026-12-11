# HBC-SPLIT-CG-NTOS-DYN-2026-12-09 (round 127)

The `hb_ntos` Dyn arm of `cg_expr_inner` was separable whole and
moved to new `src/cg_ntos_dyn.rs` (131 lines, measured) as
dispatcher `handles` + `cg_ntos_dyn_builtin`, same shape as
rounds 54-126. A single arm in `cg_expr_inner` placed exactly where
the arm was (after the `cg_hb_ntos_f64` dispatcher, before the
`cg_hb_cstr` dispatcher); `mod cg_ntos_dyn;` after
`mod cg_hb_ntos_f64;`. `hbc.rs`: 29,538 -> 29,537 lines (-1 net:
3-line arm -> one-liner + mod line).

## The arm

Old lines 15737-15739 pre-move (3 lines, 1 arm, 1 name -- the figure
inherited from the round-126 note was exact):

```rust
Expr::Call(id,args) if is_builtin(id,"hb_ntos") && expr_ty(&args[0],env,sigs)==Ty::Dyn => {
    cg_ntos_dyn(&args[0],env,sigs,strs,out,target);
}
```

The helper `cg_ntos_dyn` (L16094 post-splice) dispatches on the
runtime payload tag of the Dyn cell: tag 0/9 int (`.Lnti`,
`hbc_str_int_plain`), tag 5 float (`.Lntf`, `hbc_float_unpack` +
`hbc_str_f64` + `hbc_trim` + `hbc_freestr`), any other tag jumps to
the plain `hbc_type_error` (`.Lntd` joins the two good paths). An
owned snapshot is released by `cg_dyn_stack_release` on each path
(before the error jump, after the int render, and after the float
unpack outputs are stashed across the release, which clobbers
caller-saved regs).

## Audit (~/workspace/hr-gate127/audit127.py)

Single contiguous arm among the 74 top-level Call arms of
`cg_expr_inner`. 0 return/break/continue, 0 closures, braces 1/1;
`id` 0 times in the body -> dispatcher WITHOUT `id`, but the guard
inspects `args`/`env`/`sigs` through `expr_ty`, so `handles` is the
4-parameter form (`id, args, env, sigs`, rounds 114/122
precedent); the body uses args 1, env 1, sigs 1, strs 1, out 1,
target 1 times, no `_` prefix; args keeps `&Vec<Expr>`; bare `e` 0
times, so no extra `e` parameter. Verbatim: 0 lines different
(inverse check in move127.py, BEFORE writing hbc.rs -- round-122
lesson applied). The helper `cg_ntos_dyn` stays in `hbc.rs` and is
called via `super::`, as in rounds 122-126.

Order preserved: the `hb_ntos` F64 dispatcher (L15736) is BEFORE,
the `cg_hb_cstr` dispatcher (L15739 post-splice) and the generic
`str`/`hb_ntos` arm (L15740) are AFTER, so a float `hb_ntos` still
hits the F64 arm first, a Dyn `hb_ntos` still hits this arm, and a
statically typed integer `hb_ntos` still falls through to the
generic arm. The only other CODE mention of `"hb_ntos"` in
`src/cg_*.rs` is the F64 dispatcher's `handles`
(`cg_hb_ntos_f64.rs` L108), whose guard requires `Ty::F64` --
disjoint from this arm's `Ty::Dyn`, so no overlap. No dispatcher
module claims `"hb_ntos"` for Dyn.

## Coverage: PASS in both modes, before and after

`covcheck127.py` (FAILURES: 0; `cov-after/` byte-identical to
`cov-before/`, including the `.run` files): 7 new probes in
`~/workspace/hr-gate127/probes/` -- Dyn int (`PRIVATE n := 42`,
`hb_ntos(n)` -> "42", 1 `.Lnti`/`.Lntf`/`.Lntd` each), Dyn float
(`PRIVATE f := 1.5` -> "1.5"), Dyn bad tag (`PRIVATE s := "hi"` ->
"Type error: NIL used as a number" + Callstack, rc 1), Dyn via
function return (`hb_ntos(GetN())` -> "42" and `hb_ntos(GetF())`
-> "1.5", the untyped function returning a PRIVATE memvar) -- plus
the negative controls `LOCAL n := 42` -> "42" and `LOCAL f := 1.5`
-> "1.5" with ZERO `.Lnt*` labels (generic and F64 arms) and 2
compile rejections with the named error (`hb_ntos(n, 2)`
"`hb_ntos` takes one argument in this increment", `hb_ntos("hi")`
"`hb_ntos` expects a numeric argument in this increment") -- plus
4 fixtures (`c2-hbntos.prg` 0 trim / 0 `.Lnt*`,
`round_probes_owned.prg` 3 trim / 6 str_f64 / 0 `.Lnt*`,
`round_probes_fixes.prg` 2 trim / 6 str_f64 / 2
`.Lntf`/`.Lnti`/`.Lntd`, `val_spec_adapted.prg` 15 trim / 198
str_f64 / 1 `.Lntf`/`.Lnti`/`.Lntd`, runs rc 1 by design: after 50
passing cases it hits the documented "Limit: Val() of a number
with an integer part above 2^53", line 383).

Marker note (rounds 108/110/114/118/123 lesson): the marker is
the `.Lnt*` labels -- unique to `cg_ntos_dyn` (grep over
`src/*.rs`: no other emitter). All three branch labels are emitted
in the .s for every Dyn site whatever the runtime tag is, so label
counts pin the ARM while the runtime stdout/rc pin the BRANCH taken
(int vs float vs bad tag). `call hbc_trim` / `call hbc_str_f64`
are emitted by the float-branch code, statically present for every
Dyn site, so they are asserted as present (1 each) for Dyn probes,
not as branch discriminators.

Correction against the .s (found while writing the probes): a Dyn
EXPRESSION argument does NOT hit this arm -- `hb_ntos(n + 1)` with
`PRIVATE n` goes to the GENERIC arm (`hrmacro_lookup` +
`hbc_dyn_to_i64` + `hbc_str_int_plain`): `expr_ty` of the `Bin` is
I64, not Dyn, because the `+` on Dyn operands is codegenned with
the operands converted to i64 first. And `hb_ntos(f * 2)` is a
compile rejection ("`*` on a Dyn value outside a Dyn-aware
consumer is a covered LIMIT (FD1)"). So the expression probes were
replaced by the function-return probes above, which DO hit the Dyn
arm. `hb_ntos(iif(.T., n, 0))` is also a compile rejection
(mixed-type iif), and array elements must be integers or logicals
in this increment, so neither is a Dyn-expression route either.

## Assembler gate: 154/154 PASS in both modes

Sample (`~/workspace/hr-gate127/list127.txt`, 4 workers): 30 first
pos2 + the 114 `.prg` mentioning `hb_ntos(` + fixtures + 7 probes
+ t1523/t1534/t1711. `.s` byte-for-byte, rc and stderr identical
(128 `.s` per side in each mode; the other 26 are expected compile
rejections, including `tests/fd1/builtins-probe/hb_ntos.prg` and
`t1695` with the named iif-mixed error). Before binary `7e59b1b0...`
(post-round 126), after binary `c9c52300...`.

## Verification (rustc 1.100.1)

- Build OK in 1m29s, **9 warnings** (`build127.log`); `cargo test
  --release`: **142/142** (`cargotest127.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences, unchanged vs rounds 107-126) (`audit127.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes; the 4 `.out` diffs are only the
  embedded before/after `.s` path (round-34 lesson), verified
  normalizing (`.s`/`.err`/`.rc` and execution output identical)
  (`bytecheck127.log`).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1993 data rows in `results.tsv`, indices
  0-2023, all `pass=true`, `gen/linux-full-instrument-r127/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**, row-audited (1993 rows counted in
  `results.tsv`, indices 0-2023; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only
  guard; the runner exits 1 for that single expected failure)
  (`gen/linux-full-normal-r127/`).
- Hello, t1523, t1534, t1711 `exact channels` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no
  rebase or merge. README and `docs/BASELINE-2026-11-13.md`
  intact. No commit, no push.

## Next candidate

The generic `str`/`hb_ntos` arm (L15740 post-splice), then
`errorlevel` (L15772), `descend` (L15785) and `hbc_main_arg`
(L15834). Each with its own study, no forcing.
