# HBC-SPLIT-CG-SETCURSOR-2026-12-08

Round 102 (2026-12-09): the `setcursor` arm of `cg_expr_inner` moved
to new `src/cg_setcursor.rs` (101 lines) as dispatcher `handles(id)` +
`cg_setcursor_builtin(...)`, body verbatim, dedent 8. Same method as
rounds 14-101. `hbc.rs` 29,781 -> 29,779 lines.

## The arm

Single arm L15928-15931 (4 lines), confirmed by
`~/workspace/hr-gate102/audit102.py` -- the figure inherited from the
round-101 note was exact:

```rust
Expr::Call(id,args) if is_builtin(id,"setcursor") => {
    if let Some(a)=args.first(){cg_expr(a,env,sigs,strs,out,target);out.push_str("    mov %rax, %rdi\n    call hbc_cursor_set\n");}
    else {out.push_str("    mov hbc_cursor_mode(%rip), %rax\n    xor %edx, %edx\n");}
}
```

## Separability audit (before touching anything)

- Unique among the 122 arms of the match, filtered by the exact guard
  text `is_builtin(id,"setcursor") => {` (round-91 lesson: the same
  text also appears in other functions -- the `type_expr` guard at
  L8015, the `apply_moves` guard at L13830 and the `expr_ty` guard at
  L17024 -- different functions, not this match).
- 0 `return` / 0 `break` / 0 `continue`; brace balance 3/3; no nested
  fns; no closures; no `process::exit`. No string-continuation lines,
  so no round-79 dedent hazard: both body lines start with 12 spaces
  (indent histogram {12: 2}).
- Body uses: `id` 0, `args` 1, `env` 1, `sigs` 1, `strs` 1, `out` 3,
  `target` 1, bare `e` 0. Free identifiers resolve via `super::`:
  `cg_expr` (as in `cg_set_date_mask.rs`), type `Expr`; `is_builtin`
  (re-exported from `builtin_names.rs`, as in `cg_hb_isstring.rs`).
- The match closes as the last statement of the function (match closes
  L16184, fn L16185) -- moot here, the body has 0 returns.

## Forced deviations from the usual dispatcher shape

- The body uses `id` ZERO times, so -- like rounds 82-89, 91, 93-101
  -- the dispatcher takes NO `id` parameter at all (round-74/82 lesson:
  a dispatcher parameter the body never uses raises the warning
  count). `handles` is a ONE-parameter `handles(id: &str) -> bool`
  preserving the plain `is_builtin(id,"setcursor")` guard exactly
  (round-93 lesson: the guard uses `is_builtin`, not plain `==`, and
  `handles` must keep its exact semantics). The dispatch arm passes
  only `id` to `handles`.
- Unlike rounds 93-101, the body uses `args`, `env`, `sigs`, `strs`,
  `out` AND `target` (all of them), so NONE is underscore-prefixed;
  the uniform signature stays as-is. `args` keeps the exact bound
  type `&Vec<Expr>` (round-76 lesson).
- No extra `e` parameter (0 bare `e` uses). Inverse check: 0 lines
  different. New module brace balance 5/5 (stateful scanner, round-68
  lesson). Name `cg_setcursor` has no double underscore, so no
  round-98 `non_snake_case` hazard; no `cg___` reference in `src/`
  (only the pre-existing explanatory comment in `cg_setcentury.rs`).
- The single dispatch arm sits exactly where the arm stood (after the
  round-101 `cg_set` dispatcher, before the `inkey` arm), so guard
  order is unchanged. The arm has a guard, so no final `unreachable!`
  arm is needed.

## Reachability

The `type_expr` guard at L8015 admits `SetCursor` with zero or one
argument typing as I64 (literal or variable -- the modes.prg fixture
uses a FOR-loop variable `SetCursor(i)`), and the `expr_ty` guard at
L17024 types it I64; a non-I64 argument is rejected before codegen.
The with-arg branch therefore sees any I64 expression and `cg_expr`
emits it generally. (Correction made during the round: an early draft
of the move header claimed a variable argument was rejected -- wrong;
modes.prg compiles `SetCursor(i)` on the before binary.)

## Coverage (round-92 lesson)

No new probes were needed -- unlike round 100, the gate list already
exercises both branches, verified on the before binary BEFORE the
move. The two cursor fixtures were NOT in the round-101 list, so they
were added to `list102.txt` (157 programs, up from 155):

- `tests/cursor-stdin/programs/modes.prg` (3x `call hbc_cursor_set`,
  4x `mov hbc_cursor_mode`, variable-argument form `SetCursor(i)`).
- `tests/cursor-stdin/programs/order.prg` (1x set, 3x mode, including
  the effectful-argument form `SetCursor(Mode(p))`).
- Coverage re-verified identical in the after `.s` (same counts).

## Verification

- Build OK 1m31s release (rustc 1.100.1), 9 warnings (unchanged).
- `cargo test --release` 142/142.
- Assembler gate (`~/workspace/hr-gate102/gate102.sh`, list of 157
  programs = round-101 list + the 2 cursor fixtures): 0 differences
  in `--instrument` mode and in normal mode (118 with `.s` in each
  mode). Coverage above verified on the before `.s` before accepting
  the gate.
- Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and run
  output identical; the 4 `.out` diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing).
- Full manifest `--instrument`: 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r102/`, 1993 rows audited pass=true).
  Full manifest normal: 1992/1993 (header instrument false,
  `gen/linux-full-normal-r102/`; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1543 occurrences,
  `tools/audit_labels.py` from the repo root).
- Remote re-verified at the start and end: 3657916, no change. No
  commit, no push, no rebase; next push must rebase onto 3657916.
- Gate inputs and before binary in `~/workspace/hr-gate102/`
  (`hbc-before`, sha 66e5c1784468be0970a64c7e8f3709e320be3408e77bca43f0fd9b8a507b860b,
  `hbc-before.rs`, `audit102.py`, `move102.py`, `gate102.sh`,
  `bytecheck102.sh`, `list102.txt`).

## Accumulated patch

10 modified files + 92 notes + 77 new modules; real figure `hbc.rs`
52,081 (HEAD) -> 29,779 lines. HEAD local still 45f6b8ca. README and
`docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 103)

The `inkey` arm (now L15930-15934, 5 lines, guard
`is_builtin(id,"inkey")`): two branches -- blocking (`num_fold::num_lit`
folds to 0.0 -> `call hbc_inkey_block_linux`) vs timeout
(`num_fold::inkey_literal_ms(a).expect("INKEY literal validated")` ->
`call hbc_inkey`). Cautions: the body contains TWO closures
(`|a|num_fold::num_lit(a)...` and `|a|num_fold::inkey_literal_ms(a)...`)
-- audit whether they capture anything outside the moved body (they
only touch `args` and the `num_fold` module path, so a verbatim move
should keep them working, but verify); the `.expect(...)` panics on
unvalidated input, which is the pre-existing defined behaviour (the
`type_expr` guard at L8022-8029 validates first). Its body uses
`args` and `out` only (`id` 0 times; `env`/`sigs`/`strs`/`target` all
unused, so `_` prefix expected). Verify coverage of BOTH branches
before moving it (blocking `Inkey(0)` / `Inkey(0.0)` vs timeout
`Inkey(n)`), in the gate list and, if a branch has no fixture, with
probes verified on the before binary first.
