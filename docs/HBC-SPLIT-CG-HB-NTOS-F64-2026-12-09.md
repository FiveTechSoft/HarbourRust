# HBC-SPLIT-CG-HB-NTOS-F64-2026-12-09 (round 126)

The `hb_ntos` F64 arm of `cg_expr_inner` was separable whole and
moved to new `src/cg_hb_ntos_f64.rs` (120 lines, measured) as
dispatcher `handles` + `cg_hb_ntos_f64_builtin`, same shape as
rounds 54-125. A single arm in `cg_expr_inner` placed exactly where
the arm was (after the `cg_str_f64` dispatcher, before the `hb_ntos`
Dyn arm); `mod cg_hb_ntos_f64;` after `mod cg_str_f64;`. `hbc.rs`:
29,542 -> 29,538 lines (-4 net: 6-line arm -> one-liner + mod line).

## The arm

Old lines 15735-15740 pre-move (6 lines, 1 arm, 1 name -- the figure
inherited from the round-125 note was exact):

```rust
Expr::Call(id,args) if is_builtin(id,"hb_ntos") && expr_ty(&args[0],env,sigs)==Ty::F64 => {
    // hb_ntos of a float (clean-room Round increment): the Str()
    // default image with spaces trimmed.
    cg_str_f64(args,env,sigs,strs,out,target);
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $3, %edx\n    call hbc_trim\n    mov %rax, 8(%rsp)\n    mov %rdx, 16(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    mov 16(%rsp), %rdx\n    add $32, %rsp\n");
}
```

The `Str()` default image of the float is produced with `cg_str_f64`
(L16147 post-splice) and then trimmed with `hbc_trim` (mode 3:
both ends); the untrimmed string is freed with `hbc_freestr` and
the trimmed result is left in `%rax`/`%rdx`.

## Audit (~/workspace/hr-gate126/audit126.py)

Single contiguous arm among the 74 top-level Call arms of
`cg_expr_inner`. 0 return/break/continue, 0 closures, braces 1/1;
`id` 0 times in the body -> dispatcher WITHOUT `id`, but the guard
inspects `args`/`env`/`sigs` through `expr_ty`, so `handles` is the
4-parameter form (`id, args, env, sigs`, rounds 114/122
precedent); the body uses args 1, env 1, sigs 1, strs 1, out 2,
target 1 times, no `_` prefix; args keeps `&Vec<Expr>`; bare `e` 0
times, so no extra `e` parameter. Verbatim: 0 lines different
(inverse check in move126.py, BEFORE writing hbc.rs -- round-122
lesson applied). The helper `cg_str_f64` stays in `hbc.rs` and is
called via `super::`, as in rounds 122-125.

Order preserved: the `hb_ntos` Dyn arm (L15737 post-splice,
`cg_ntos_dyn`), the `cg_hb_cstr` dispatcher (L15740) and the
generic `str`/`hb_ntos` arm (L15741) are AFTER, so a Dyn `hb_ntos`
still hits the Dyn arm first, a float `hb_ntos` still hits this
arm, and a statically typed integer `hb_ntos` still falls through
to the generic arm. No dispatcher module claims `"hb_ntos"` (zero
code mentions in `src/cg_*.rs`).

Incidents (both caught before any gate ran on a wrong tree):
(a) The first `move126.py` run failed its own inverse assert: the
reconstructed body lines still carried their trailing `\n` while
the comparison stripped it. The comparison was fixed
(`rb.rstrip('\n')`); the script had written NOTHING, because the
inverse check runs before any write -- the round-122 lesson
working exactly as designed.
(b) The first build failed with E0433: `handles` compares against
`Ty::F64`, but `Ty` was not in the module's `use super::{...}`.
`Ty` was added (precedent: `cg_abs_dyn`, `cg_str_dyn`,
`cg_minmax_dyn` import `Ty` the same way) and the post-splice
line numbers in the module header were corrected BEFORE the note
was written (round-124 lesson): fn ends L15942, helper L16147,
Dyn arm L15737, generic arm L15741 -- all verified against the
tree. The module was rebuilt and the sha is identical
(`7e59b1b0...`), so the gate results stand.

## Coverage: PASS in both modes, before and after

`covcheck126.py` (FAILURES: 0; `cov-after/` byte-identical to
`cov-before/`, including the `.run` files): 8 new probes in
`~/workspace/hr-gate126/probes/` -- f64 literal (`hb_ntos(3.14159)`
-> "3.14159", 1 `call hbc_trim` + 1 `call hbc_str_f64`), f64 Var
(`LOCAL f := 1.5`, `hb_ntos(f)` -> "1.5", 1 trim), negative float
(`hb_ntos(-2.5)` -> "-2.5", 1 trim), f64 expression (`hb_ntos(f +
1.0)` -> "2.5", 1 trim) -- plus the negative controls `LOCAL n :=
42`, `hb_ntos(n)` -> "42" with ZERO trim/str_f64 calls (generic
arm) and 2 compile rejections with the named error (`hb_ntos(n,
2)` "`hb_ntos` takes one argument in this increment",
`hb_ntos("hi")` "expects a numeric argument") -- plus the Dyn
controls `PRIVATE d := 1.5` -> "1.5" and `PRIVATE n := 42` -> "42"
(Dyn arm: `.Lntf`/`.Lnti` labels present, 1 each) and the Dyn
bad-tag probe (`PRIVATE s := "hi"` -> "Type error: NIL used as a
number" + Callstack, rc 1; the stdout prefix is asserted, the
full text -- which embeds the probe's absolute path -- is compared
before/after via the byte-identical cov directories) -- plus 4
fixtures (`c2-hbntos.prg` 0 trim, `round_probes_owned.prg` 3 trim
/ 6 str_f64, `round_probes_fixes.prg` 2 trim / 6 str_f64 / 2
`.Lntf`, `val_spec_adapted.prg` 15 trim / 198 str_f64 / 1
`.Lntf`, runs rc 1 by design: after 50 passing cases it hits the
documented "Limit: Val() of a number with an integer part above
2^53", line 383).

Marker note (rounds 108/110/114/118/123 lesson): the marker is
`call hbc_trim` -- the generic arm calls `hbc_str_int_plain` and
emits no trim. But the Dyn arm's float branch ALSO trims, so trim
alone does not distinguish THIS arm from the Dyn arm in programs
with Dyn values; the Dyn probes are pinned by their `.Lntf`/`.Lnti`
labels instead. `call hbc_freestr` is NOT a clean marker (5 in the
F64 probes -- the arm emits 1, the `?` output path the rest -- and
12 in the Dyn probes, from `cg_dyn_stack_release`).
val_spec_adapted's 17 `hb_ntos` sites reconcile as 2 int (generic)
+ 14 F64 (10 float literals + 3 divisions + `Sqrt(2)`) + 1 Dyn
(`Show`'s untyped parameter `r`); trim = 14 + 1 = 15. Raw stdout
asserted exactly (`?` prints "\n" + value with no final newline).

## Assembler gate: 155/155 PASS in both modes

Sample (`~/workspace/hr-gate126/list126.txt`, 4 workers): 30 first
pos2 + the 114 `.prg` mentioning `hb_ntos(` + fixtures + 8 probes
+ t1523/t1534/t1711. `.s` byte-for-byte, rc and stderr identical
(129 `.s` per side in each mode; the other 26 are expected compile
rejections, including `tests/fd1/builtins-probe/hb_ntos.prg`
"hash keys are strings" and `tests/t1695_...hb_ntos_float.prg`
with the named iif-mixed error). Before binary `19ef8f14...`
(post-round 125), after binary `7e59b1b0...`.

## Verification (rustc 1.100.1)

- Build OK in 1m33s, **9 warnings** (`build126.log`); `cargo test
  --release`: **142/142** (`cargotest126.log`).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences, unchanged vs rounds 107-125) (`audit126.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes; the 4 `.out` diffs are only the
  embedded before/after `.s` path (round-34 lesson), verified
  normalizing (`.s`/`.err`/`.rc` and execution output identical)
  (`bytecheck126.log`).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1993 data rows in `results.tsv`, all
  `pass=true`, `gen/linux-full-instrument-r126/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**, row-audited (1993 rows counted in
  `results.tsv`; only FAIL `tests/t230_registry_guard.prg`, the
  expected instrument-only guard; the runner exits 1 for that
  single expected failure) (`gen/linux-full-normal-r126/`).
- Hello, t1523, t1534, t1711 `exact channels` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no
  rebase or merge. README and `docs/BASELINE-2026-11-13.md`
  intact. No commit, no push.

## Next candidate

The `hb_ntos` Dyn arm (L15737 post-splice, `cg_ntos_dyn`), then
`str`/`hb_ntos` (L15741), `errorlevel` (L15773), `descend`
(L15786) and `hbc_main_arg` (L15835). Each with its own study, no
forcing.
