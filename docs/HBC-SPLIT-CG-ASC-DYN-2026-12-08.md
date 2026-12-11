# HBC split: `asc` (Dyn) arm of `cg_expr_inner` (round 114, 2026-12-09)

The `asc` (Dyn) `Expr::Call` arm of `cg_expr_inner` (DYNSTR-1) moved
whole from `src/hbc.rs` to new `src/cg_asc_dyn.rs` (134 lines), body
verbatim, dedent 8. The dispatcher sits exactly where the arm stood
(after the `cg_is_output_call` dispatcher, before the sibling non-Dyn
`asc` arm); `mod cg_asc_dyn;` after `mod cg_is_output_call;`.

## The arm

Single arm L15957-15967 (11 lines), confirmed by
`~/workspace/hr-gate114/audit114.py` — the figure inherited from the
round-113 note was exact. Guard, verbatim:

```rust
Expr::Call(id, args) if is_builtin(id, "asc") && expr_ty(&args[0], env, sigs) == Ty::Dyn => {
```

Body: `cg_data_value` of `args[0]`, then the tag dispatch — tags 2/4
are strings (first byte is the result, `.Ldasc_s`), an empty string
yields 0 (`.Ldasc_z`), any other tag jumps to `hbc_type_error`
(`.Ldasc_bad`, registered failure mode). The `.Ldasc_bad{{k}}:` line
is verbatim: `format!` turns `{{k}}` into a literal `{k}`, then
`.replace("{k}", ...)` substitutes the label number.

## Separability audit (audit114.py, before touching anything)

- Unique among the 122 top-level arms of the `cg_expr_inner` match,
  filtered by the exact guard text (round-91 lesson). The other
  `is_builtin(id, "asc")` mentions (L8116 type_expr, L10671/L13887
  apply_moves, L16864 expr_ty) are in other functions; the
  `expr_ty(&args[0], ...) == Ty::Dyn` mention at L15725 is the `iif`
  arm's inner `if`, not a guard. No other dispatcher's `handles`
  mentions `"asc"`.
- 0 `return` / 0 `break` / 0 `continue`; brace balance 1/1; no nested
  fns; no `process::exit`; 0 closures in the body (the guard has `&&`,
  not `||`). The two lines the audit flags as string-continuation
  lines are the `// DYNSTR-1` comment lines, not continuations.
- Body uses: `id` 0, `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 6,
  `target` 1, `e` 0. All 9 body lines start with exactly 12 spaces,
  so dedent 8. Inverse check: 0 lines different. New module brace
  balance (blanked): 3/3.
- Match closes L16091, fn L16092 — the match is the last statement of
  the function (moot: 0 returns).

## Forced deviations from the usual dispatcher shape

- The body uses `id` 0 times, so the dispatcher takes NO `id`
  (rounds 82-89, 91, 93-99, 101-104, 106-107, 109-112 pattern). But
  the guard also inspects `args[0]` through `expr_ty` (which itself
  needs `env` and `sigs`), so `handles` is the FIRST four-parameter
  `handles`: `handles(id: &str, args: &[Expr], env: &[CgLocal], sigs:
  &[Sig]) -> bool` (rounds 99-100 precedent for args-inspecting
  guards, extended to `env`/`sigs`). The dispatch arm passes
  `id,args,env,sigs` to `handles`.
- Every other parameter is used, so none carries the `_` prefix.
  `args` keeps `&Vec<Expr>`; `handles` takes `&[Expr]` (round-99
  precedent). No extra `e` parameter (`e` used 0 times).
- Imports via `use super::{cg_data_value, cg_dyn_stack_release,
  expr_ty, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target, Ty};`
  (`is_builtin`/`expr_ty`/`Ty` used only by `handles`).

## Reachability (verified against `type_expr` before writing)

`type_expr` at hbc.rs L8116-8123 admits `asc` with exactly one
argument; if the argument types Dyn AND `DECIMAL_LOCAL_PROFILE` is on
AND the program is not in macro context, it returns `Ok(Ty::I64)` —
the DYNSTR-1 admission — otherwise a Dyn argument is a compile error
(`asc` expects a string). `expr_ty` at L16864 returns `Ty::I64` for
`asc`. No target gate on this path; the arm is exercised in BOTH gate
modes whenever the profile flag is on for the program.

## Coverage (before binary, BEFORE the move, both modes)

`covcheck114.py`, `~/workspace/hr-gate114/cov-before/`: PASS.
Three new probes (`~/workspace/hr-gate114/probes/`, one Dyn item
each — `LOCAL v` with no initializer is Dyn, assignments do NOT
narrow the type, rounds 110-112), classified by the `.Ldasc_s`
marker in the emitted `.s` (Dyn arm) vs `call hbc_asc` (non-Dyn
arm), plus runtime execution of the linked program:

- `probe114-str.prg` (`v := "AB"`): Dyn arm, runs `65`.
- `probe114-empty.prg` (`v := ""`): Dyn arm, runs `0`.
- `probe114-num.prg` (`v := 65`): Dyn arm, runs to exit 1 with
  `Type error: NIL used as a number` (+ callstack).
- `tests/t859_asc_forms.prg` (negative control): non-Dyn arm in both
  modes.
- Correction against the `.s`, not assumed (round-108/110 lesson):
  the two pre-existing fixtures one might have guessed exercise the
  Dyn arm do NOT — `t1028` (untyped function parameter) and `t1548`
  (FOR EACH iteration variable) both select the non-Dyn arm.

Coverage re-verified identical on the after binary: PASS.

## Verification

- Build OK 1m30s release (rustc 1.100.1), 9 warnings.
- `cargo test --release` 142/142.
- Assembler gate (228 programs, round-113 list + 3 probes + 9
  asc-related fixtures): 0 differences in `--instrument` and in
  normal mode (184 with `.s` in each mode).
- hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical; hello 50 bytes; the 4 `.out` diffs are
  only the embedded before/after path, round-34 lesson, verified
  normalizing).
- Instrument manifest 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r114/`); normal 1992/1993 (header
  instrument false; only FAIL `tests/t230_registry_guard.prg`, the
  expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1546 occurrences,
  unchanged vs rounds 107-113).
- Remote verified at the start and end: `dace2f71`, no changes; no
  rebase or merge. No commit, no push.
- Gate inputs and before binary in `~/workspace/hr-gate114/`
  (`hbc-before`, `hbc-before.rs`, `audit114.py`, `move114.py`,
  `gate114.sh`, `bytecheck114.sh`, `list114.txt`, `covcheck114.py`,
  `cov-before/`, `cov-after/`, `probes/`, logs).
- Accumulated unpushed patch: 10 modified files + 104 new notes +
  89 new modules; real figure hbc.rs 52,081 (HEAD) -> 29,679 lines.
  HEAD local still `45f6b8ca`; next push must rebase onto `dace2f71`.
  README and `docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 115)

The sibling non-Dyn `asc` arm, L15959-15967 (9 lines, verified on the
lines spliced by move114.py — not a pre-splice estimate):

```rust
Expr::Call(id, args) if is_builtin(id, "asc") => {
```

Body: `temp`/`hbc_freestr` shape over `args[0]` with `cg_value`
(`temp` = `expr_ty(&args[0], env, sigs) == Ty::StrOwn` and not a
`Var`); `call hbc_asc` directly, no Dyn branch (that case is already
taken by the arm moved this round). Audit its separability
(return/break/continue, closures, id uses — the body appears to use
`id` 0 times, so the dispatcher would go without it — verify, don't
assume — and branch coverage: temp vs non-temp, both modes) before
moving it.
