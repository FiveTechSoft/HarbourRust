# HBC split: the `Expr::Bin` arm of cg_expr_inner — round 77 (2026-12-08)

## What moved

The last giant of `cg_expr_inner` named in the round-76 handoff: its
single `Expr::Bin` arm, old `hbc.rs` lines 17636–17891, **256 lines**,
moved to a new module `src/cg_bin_expr.rs` (316 lines) as a dispatcher:
`pub(crate) fn handles() -> bool` (literal `true`) plus
`pub(crate) fn cg_bin_expr_builtin(op, a, b, e, env, sigs, strs, out,
target)` (the moved arm, verbatim). The arm covers date arithmetic
(`hbc_date_diff` / `hbc_date_add`), Dyn `+`/`*`/`-`
(`cg_dyn_dyn_plus` / `cg_dyn_dyn_mul`), string–Dyn concat, string `-`
(`hbc_strminus`), string `+` (`hbc_strcat`, with the `bin_concat`
fast path and the `CG_ARENA_ROOT` root flag), D3 DBF decimal arithmetic
(`hrdbf_app_arith`), the immediate-rhs fast path, the scalar-slot-rhs
shuffle, and the generic spill path with the overflow / bigmul guards.

`src/hbc.rs`: 31,489 → **31,236 lines** (−253 net: 256 lines out, 2
dispatch lines + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a single arm placed exactly where it stood (it was
the last arm of the match):

```rust
Expr::Bin(op, a, b) if cg_bin_expr::handles() => { cg_bin_expr::cg_bin_expr_builtin(op, a, b, e, env, sigs, strs, out, target); }
Expr::Bin(_, _, _) => unreachable!("bin handled by cg_bin_expr"),
```

plus `mod cg_bin_expr;` next to `mod cg_index_builtins;`.

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15407–17893) is one `match e` with 122
  top-level arms. The `Bin` arm appears exactly once at top level
  (`~/workspace/hr-gate77/audit77.py`, stateful Rust scanner as in
  rounds 75–76), so one dispatch arm at its position preserves match
  order exactly; it was the last arm of the match.
- No `break`/`continue` in the span; brace balance 51/51. The 12
  `return`s are equivalent in the dispatcher: the match IS the last
  statement of `cg_expr_inner` (closes at old line 17892, function at
  17893, nothing after), so returning from the dispatcher ends the
  arm and returns from `cg_expr_inner` at the same point (round-74
  lesson). All 12 are plain statements, none inside a closure.
- Free identifiers, all resolved via `super::`: fns `bigmul_guard`,
  `bigmul_guard_f`, `cg_dyn_dyn_mul`, `cg_dyn_dyn_plus`, `cg_expr`,
  `cg_f64_load`, `cg_string_dyn_concat`, `cg_value`, `dynplus_marked`,
  `expr_ty`, `mul_mixed_tys`, `ovf_jump`, `ovf_label`; module
  `bin_concat` (`selected`/`emit`); thread-locals `CG_ARENA_ROOT`,
  `CHECKED_I64`, `DBF_USED`; types `CgLocal`, `Expr`, `Sig`,
  `Target`, `Ty`. `scalar_slot_rhs` and `arena_root` are locals
  defined inside the span.
- Verbatim check (programmatic, in `~/workspace/hr-gate77/move77.py`
  before writing anything): reversing the dispatcher back to the
  match arm reproduces the original span, **0 lines differ**. The
  module's brace balance was verified ignoring braces inside comments
  and string literals (round-68 lesson): 53 pairs.

## Mechanical changes, all forced by the move

- (a) The moved arm was its variant's ONLY guardless arm, so guarding
  it made the match non-exhaustive (E0004: guards do not count
  towards exhaustivity, round-75 lesson). A trailing guardless arm
  `Expr::Bin(_, _, _) => unreachable!(...)` right after the
  dispatcher restores exhaustivity; it can only fire if `handles`
  ever returned false, which it cannot (literal `true`).
- (b) The dispatcher takes the bindings with EXACTLY the types the
  match binds (`op: &char`, `a`/`b`: `&Box<Expr>`), not the unboxed
  `&Expr`/`&str`: the body uses `&**b` and `a.as_ref()`, which only
  typecheck through `&Box<Expr>` (round-76 lesson). With the exact
  bound types the body stays 100% verbatim.
- (c) The body uses bare `e` twice (`dynplus_marked(e)`, old lines
  17666 and 17670), so the dispatcher takes an extra `e: &Expr`
  parameter passed through from the arm; the body itself is untouched.
  (Not to be confused with `src/cg_bin_builtins.rs`, round 56: that
  module is the binary-string / OS-path *named builtins*, a different
  thing; this module is the `Expr::Bin` operator arm.)

The move compiled first try, no revert needed. No new warnings: the
dispatcher uses `op`, `a`, `b` and `e`, so no round-74 `unused
variable: id` issue arises.

## Verification

- Build OK 1m31s, rustc 1.100.1, **9 warnings** (same as before).
  AFTER binary sha
  `39fcb85eda1a28d467130fc52ef271b96a1ad13689f67f7946ef9658ef56aafd`;
  BEFORE binary (round-76 tree) sha
  `dc2613b35c606673b7bb1ee5e4cac605d34c15a704cc8da87ef2a30177bbd92c`,
  saved at `~/workspace/hr-gate77/hbc-before` with gate inputs/outputs
  in the persistent workspace (round-64 lesson), not `/tmp`.
- `cargo test --release`: **142/142**.
- Assembler-identity gate (`~/workspace/hr-gate77/gate77.sh`,
  `--instrument` mode): **1788 programs, 1196 with `.s`, 0
  differences** (`.s` byte-identical, rc and stderr identical; a `.s`
  absent on both sides counts as identical, round-56 lesson). List =
  round-76 list (1287) + Bin-branch clusters: date (99), dbf, dyn
  (234), concat/strcat, arith, f64/float (125).
- Bin branches exercised in the gate (`.s` counts in `before-out`):
  `hbc_date_diff` 9, `hbc_date_add` 18, `hbc_strcat` 777,
  `hrdbf_app_arith` 2, `hbc_dyn_to_i64` 55. The string `-` branch was
  not in the list, so it was run separately over both binaries:
  `tests/strmin1/m1–m5.prg` + `tests/macro/m1-values.prg`, all
  identical, 5 of them emitting `hbc_strminus`
  (`~/workspace/hr-gate77/strmin/`).
- `tools/audit_labels.py`: 0 collisions.
- hello byte-exact and t1711 byte-exact ("1.75 0.25 1.5"), compiled
  and run directly with the new binary (linked with `gcc -nostdlib`,
  since the emitted `.s` defines its own `_start`); their `.s` are
  byte-identical before/after in both modes. (The hbc stdout `.out`
  files differ only in the embedded output path `before.s` vs
  `after.s` -- round-34 lesson, not a difference.) t1523/t1534
  compile rc 0 in normal and `--instrument` modes.
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r77/results.tsv`):
  1993 rows, all `pass=true`, 0 false.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard -- not a regression, not touched. Record:
  `gen/linux-full-normal-r77/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 67 new notes +
52 new modules** (`git diff --stat` reads alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
31,236). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote unchanged during this round: origin/main is still `ea61271`
("Exclude test evidence and scratch build artifacts from version
control", touches only `.gitignore`). No rebase done; the next push
must rebase onto `ea61271`, not `fd228c1` (and not `69fc839`).

## Next candidates

Remaining giants of `cg_expr_inner`, each with its own separability
study, no forcing (measured this round, match order): the `valtype`
`Call` arm (331 lines, L16489–16819), `Expr::Send` (312 lines,
L15582–15893), the `Call` dbf-result arm (236 lines, L15987–16222).
After those, the next largest arm is the `hb_isnumeric`/`hb_isarray`
`Call` arm (167 lines).
