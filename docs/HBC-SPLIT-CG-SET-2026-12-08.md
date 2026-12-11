# HBC-SPLIT-CG-SET-2026-12-08

Round 101 (2026-12-09): the generic `set` arm of `cg_expr_inner` moved
to new `src/cg_set.rs` (120 lines) as dispatcher `handles(id)` +
`cg_set_builtin(...)`, body verbatim, dedent 8. Same method as rounds
14-100. `hbc.rs` 29,785 -> 29,781 lines.

## The arm

Single arm L15926-15931 (6 lines), confirmed by
`~/workspace/hr-gate101/audit101.py` -- the figure inherited from the
round-100 note was exact (unlike `hb_cstr`, 34 lines not 61, and `padr`,
24 not 73):

```rust
Expr::Call(id,args) if is_builtin(id,"set") => {
    // Source checker admits only selector5 and literal/NIL values.
    // Set returns the previous epoch, including on a NIL no-op.
    out.push_str("    mov .Ldate_epoch(%rip), %rax\n    xor %edx, %edx\n");
    if let Some(Expr::Int(v))=args.get(1) {out.push_str(&format!("    movq ${}, .Ldate_epoch(%rip)\n",v));}
}
```

## Separability audit (before touching anything)

- Unique among the 122 arms of the match, filtered by the exact guard
  text `is_builtin(id,"set") =>` (round-91 lesson: the same text also
  appears in the `hbc_set_fixed` guard at L15925 -- with `||` before
  and `&& matches!` after -- and in other functions: the `type_expr`
  guard at L8008, the `apply_moves` guard at L13828 and the `expr_ty`
  guard at L17026 -- different functions, not this match).
- 0 `return` / 0 `break` / 0 `continue`; brace balance 2/2; no nested
  fns; no closures; no `process::exit`. The two lines the blanker
  reports as string-continuation lines are the two `//` comments
  (blanked by the scanner); all 4 body lines start with 12 spaces
  (indent histogram {12: 4}), so the dedent strips the usual 8 and
  there is no round-79 dedent hazard.
- Body uses: `id` 0, `args` 1, `out` 2, `env`/`sigs`/`strs`/`target` 0,
  bare `e` 0. Free identifiers resolve via `super::`: type `Expr`
  (`Expr::Int` variant); `is_builtin`; `format!` is a std macro.
- The match closes as the last statement of the function (match closes
  L16188, fn L16189) -- moot here, the body has 0 returns.

## Forced deviations from the usual dispatcher shape

- The body uses `id` ZERO times, so -- like rounds 82-89, 91, 93-99 --
  the dispatcher takes NO `id` parameter at all (round-74/82 lesson:
  a dispatcher parameter the body never uses raises the warning
  count). `handles` is a ONE-parameter `handles(id: &str) -> bool`
  preserving the plain `is_builtin(id,"set")` guard exactly
  (round-93 lesson: the guard uses `is_builtin`, not plain `==`, and
  `handles` must keep its exact semantics). The dispatch arm passes
  only `id` to `handles`.
- `env`, `sigs`, `strs`, `target` are unused, so they are
  underscore-prefixed (`_env`, `_sigs`, `_strs`, `_target`) to keep the
  uniform signature without raising the warning count (round-93
  lesson). `args` keeps the exact bound type `&Vec<Expr>` (round-76
  lesson).
- No extra `e` parameter (0 bare `e` uses). Inverse check: 0 lines
  different. New module brace balance 4/4 (stateful scanner, round-68
  lesson). Name `cg_set` has no double underscore, so no round-98
  `non_snake_case` hazard; no `cg___` reference in `src/` (only the
  pre-existing explanatory comment in `cg_setcentury.rs`).
- The single dispatch arm sits exactly where the arm stood (after the
  round-100 `hbc_set_fixed` dispatcher, before the `setcursor` arm),
  so guard order is unchanged. The arm has a guard, so no final
  `unreachable!` arm is needed.

## Reachability

`SET EPOCH TO n` does NOT reach this arm -- the parser builds
`hbc_set_epoch` for it (L2531, round-96 arm). This arm is reached only
by direct `Set(5, ...)` / `Set(5)` calls (and the `_SET_EPOCH` macro,
= 5, in `tests/set-epoch/macro.prg`). Per the `type_expr` guard at
L8008-8012, the only other `set` calls an accepted program can hold
are Int("2") (round-100 dispatcher, earlier) and Int("4") date-mask
(round-99 dispatcher, earlier), so in accepted programs this arm sees
exactly Int("5"). The `if let Some(Expr::Int(v))` no-write path is NOT
a `_ => default` fallback: it is the defined behaviour for NIL /
absent second arg (read-only, returns the previous epoch), and the
`type_expr` guard at L8011 rejects every other value kind -- the
rounds 94-98 pattern, exercised by the limit fixtures in the gate
list (`Set(5, n)` with a variable -> rc 1, "Set epoch value requires
NIL or an integer literal0..9999").

## Coverage (round-92 lesson)

No new probes were needed -- unlike round 100, the gate list already
exercises every reachable branch, verified on the before binary BEFORE
the move:

- `tests/set-epoch/epoch.prg` (21 `.Ldate_epoch` hits: stores $1950
  x2, $2001, $0, $9999 plus reads), `tests/set-epoch/epoch-only.prg`
  (7 hits: store $1980, reads, `Set(5, NIL)` no-op).
- Gate-wide (before `.s`, instrument mode): 54 files with
  `.Ldate_epoch` hits; write stores $0, $1900, $1925, $1950 x18,
  $1960, $1980 x2, $1990, $2000 x3, $2001, $2040, $2050, $9999.
- The rejection probe `tests/set-epoch/limit-runtime.prg`
  (`Set(5, n)`) is also in the list (rc 1 on both sides, compared via
  .rc/.stderr by the gate).

## Verification

- Build OK 1m29s release (rustc 1.100.1), 9 warnings (unchanged; the
  count of 10 in a bare `grep -c` is 9 individual warnings + the
  summary line, round-100 lesson).
- `cargo test --release` 142/142.
- Assembler gate (`~/workspace/hr-gate101/gate101.sh`, list of 155
  programs = round-100 list, unchanged): 0 differences in
  `--instrument` mode and in normal mode (116 with `.s` in each mode).
  Coverage above verified on the before `.s` before accepting the
  gate.
- Hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and run
  output identical; the 4 `.out` diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing).
- Full manifest `--instrument`: 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r101/`, 1993 rows audited pass=true).
  Full manifest normal: 1992/1993 (header instrument false,
  `gen/linux-full-normal-r101/`; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1543 occurrences,
  `tools/audit_labels.py` from the repo root).
- Remote re-verified at the start and end: 3657916, no change. No
  commit, no push, no rebase; next push must rebase onto 3657916.
- Gate inputs and before binary in `~/workspace/hr-gate101/`
  (`hbc-before`, sha f1ce35cc526daefa5572ce93fba432dc4f677cc4b6622954da687f9744fe054b,
  `hbc-before.rs`, `audit101.py`, `move101.py`, `gate101.sh`,
  `bytecheck101.sh`, `list101.txt`, `probe-before/`).

## Accumulated patch

10 modified files + 91 notes + 76 new modules; real figure `hbc.rs`
52,081 (HEAD) -> 29,781 lines. HEAD local still 45f6b8ca. README and
`docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 102)

The `setcursor` arm (now L15928-15931, 4 lines, guard
`is_builtin(id,"setcursor")`): two branches -- with an argument it
calls `cg_expr` on `args.first()` and emits `call hbc_cursor_set`,
without one it reads `hbc_cursor_mode`. Its body uses `args`, `env`,
`sigs`, `strs`, `out` AND `target` (all of them, so no `_` prefix
expected) and `id` 0 times; `cg_expr` must resolve via `super::`
(round-92 precedent: `cg_expr` is already imported that way in
`cg_set_date_mask.rs`). Verify coverage of both branches (argument /
no argument) before moving it.
