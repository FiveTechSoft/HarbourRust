# HBC-SPLIT-CG-HBC-SET-FIXED-2026-12-08

Round 100 (2026-12-09): the `hbc_set_fixed` arm of `cg_expr_inner` moved
to new `src/cg_hbc_set_fixed.rs` (94 lines) as dispatcher `handles(id,
args)` + `cg_hbc_set_fixed_builtin(...)`, body verbatim, dedent 8.
Same method as rounds 14-99. `hbc.rs` 29,788 -> 29,785 lines.

## The arm

Single arm L15924-15928 (5 lines), confirmed by
`~/workspace/hr-gate100/audit100.py` -- the figure inherited from the
round-99 note was exact (unlike `hb_cstr`, 34 lines not 61, and `padr`,
24 not 73):

```rust
Expr::Call(id,args) if id=="hbc_set_fixed" || is_builtin(id,"set") && matches!(args.first(),Some(Expr::Int(v))if v=="2") => {
    out.push_str("    mov .Lset_fixed(%rip), %rax\n    xor %edx, %edx\n");
    let value=if id=="hbc_set_fixed"{args.first()}else{args.get(1)};
    if let Some(Expr::Log(v))=value{out.push_str(&format!("    movq ${}, .Lset_fixed(%rip)\n",if *v{1}else{0}));}
}
```

## Separability audit (before touching anything)

- Unique among the 122 arms of the match, filtered by the exact guard
  text `hbc_set_fixed` (round-91 lesson: the other mentions are the
  parser construction at L2479, the `type_expr` guard at L8001/L8003,
  the `apply_moves` guard at L13831 and the `expr_ty` guard at L17028 --
  different functions, not this match).
- 0 `return` / 0 `break` / 0 `continue`; brace balance 6/6; no nested
  fns; no closures (the `||` the scanner reports is the guard's OR);
  no `process::exit`; no string-continuation lines. All 3 body lines
  start with 12 spaces (indent histogram {12: 3}), so the dedent strips
  the usual 8.
- Body uses: `id` 1, `args` 2, `out` 2, `env`/`sigs`/`strs`/`target` 0,
  bare `e` 0. Free identifiers resolve via `super::`: type `Expr`
  (`Expr::Int` / `Expr::Log` variants); `is_builtin`; `format!` is a
  std macro.
- The match closes as the last statement of the function (match closes
  L16191, fn L16192) -- moot here, the body has 0 returns.

## Forced deviations from the usual dispatcher shape

- The body uses `id` ONCE (L15926, `if id=="hbc_set_fixed"`), so --
  like rounds 81/90/92, unlike rounds 82-89, 91, 93-99 -- the
  dispatcher DOES take `id: &str`. And the guard ALSO inspects `args`
  (`matches!(args.first(),Some(Expr::Int(v))if v=="2")`), so `handles`
  is a TWO-parameter `handles(id: &str, args: &[Expr]) -> bool`, the
  round-99 pattern. The compound `||` guard is preserved character-
  verbatim with NO added parentheses (round-55 lesson; `&&` already
  binds tighter than `||` exactly as in the original). The dispatch arm
  passes `id,args` to `handles`.
- `env`, `sigs`, `strs`, `target` are unused, so they are
  underscore-prefixed (`_env`, `_sigs`, `_strs`, `_target`) to keep the
  uniform signature without raising the warning count (round-93
  lesson). `args` keeps the exact bound type `&Vec<Expr>` (round-76
  lesson); `handles` takes `&[Expr]`.
- No extra `e` parameter (0 bare `e` uses). Inverse check: 0 lines
  different. New module brace balance 8/8 (stateful scanner, round-68
  lesson). Name `cg_hbc_set_fixed` has no double underscore, so no
  round-98 `non_snake_case` hazard; no `cg___` reference in `src/`
  (only the pre-existing explanatory comment in `cg_setcentury.rs`).
- The single dispatch arm sits exactly where the arm stood (after the
  round-99 `set` date-mask dispatcher, before the generic `set` arm --
  which MUST stay after it, since `set` with first arg `Int("2")`
  would otherwise match the generic arm first), so guard order is
  unchanged. The arm has a guard, so no final `unreachable!` arm is
  needed.

## Coverage (round-92 lesson)

NO fixture in the gate list exercised this arm (`tests/set-fixed/`
holds only `check.py`/`limits.py` generators, no `.prg`), so 8 probes
in `~/workspace/hr-gate100/probes/` cover every reachable branch,
verified on the before binary BEFORE the move and re-checked identical
on the after `.s`:

- `probe100-fixed-on.prg` (`SET FIXED ON` -> `movq $1, .Lset_fixed`,
  read 1 / store1 1), `probe100-fixed-off.prg` (`SET FIXED OFF` ->
  `movq $0`, read 1 / store0 1) -- the `hbc_set_fixed` + `Log` path.
- `probe100-set2-log.prg` (`Set(2, .T.)` -> `movq $1`) -- the `set`
  path with first arg `Int("2")` + `Log`.
- `probe100-set2-read.prg` (`Set(2)` -> read only, no store),
  `probe100-set2-nil.prg` (`Set(2, NIL)` -> read only),
  `probe100-fixed-nil.prg` (`hbc_set_fixed( NIL )` -> read only).

The `if let Some(Expr::Log(v))` no-write path is NOT a `_ => default`
fallback: it is the defined behaviour for NIL / absent second arg, and
the `type_expr` guard at L8001-8005 rejects every other value kind --
verified on the before binary with `probe100-reject.prg`
(`Set(2, 1)` -> rc 1, "Set FIXED accepts literal logical or NIL
only") and `probe100-var.prg` (`hbc_set_fixed( n )` with a variable ->
rc 1, same message), the rounds 94-98 pattern.

## Verification

- Build OK 1m28s release (rustc 1.100.1), 9 warnings (unchanged; the
  earlier count of 10 was 9 individual warnings + the summary line).
- `cargo test --release` 142/142.
- Assembler gate (`~/workspace/hr-gate100/gate100.sh`, list of 155
  programs = round-99 list + 8 probes): 0 differences in `--instrument`
  mode and in normal mode (116 with `.s` in each mode). Coverage above
  verified on the before `.s` before accepting the gate.
- Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and run
  output identical; the 4 `.out` diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing).
- Full manifest `--instrument`: 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r100/`). Full manifest normal: 1992/1993
  (header instrument false, `gen/linux-full-normal-r100/`; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1543 occurrences).
- Remote re-verified at the start and end: 3657916, no change. No
  commit, no push, no rebase; next push must rebase onto 3657916.
- Gate inputs and before binary in `~/workspace/hr-gate100/`
  (`hbc-before`, sha 4c23b438ca0458c1…, `hbc-before.rs` reconstructed by
  inverse splice, `audit100.py`, `move100.py`, `gate100.sh`,
  `bytecheck100.sh`, `list100.txt`, `probes/`).

## Accumulated patch

10 modified files + 90 notes + 75 new modules; real figure `hbc.rs`
52,081 (HEAD) -> 29,785 lines. HEAD local still 45f6b8ca. README and
`docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 101)

The generic `set` arm (now L15926-15931, 6 lines, guard
`is_builtin(id,"set")`): the `Set(5)` epoch read/write fallback. Its
body uses `args` and `out` only (no `id` use), but it is the generic
fallback for every `set` call, so its dispatcher MUST stay exactly in
position after the `hbc_set_fixed` dispatcher -- verify the position
and the `Set(5)` / `Set(5, n)` / `Set(5, NIL)` coverage before moving
it.
