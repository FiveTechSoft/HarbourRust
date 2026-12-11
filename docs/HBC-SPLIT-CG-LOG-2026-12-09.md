# HBC split: `Log` arm of `cg_expr_inner` → `src/cg_log.rs` (round 139, 2026-12-09)

Split of `src/hbc.rs`, same method as rounds 14-138. The `Log` arm of
`cg_expr_inner` was separable whole and moved to the new module
`src/cg_log.rs` (77 lines, measured) as dispatcher `handles` +
`cg_log_builtin`, same shape as rounds 54-138.

## The arm

Single arm in `cg_expr_inner`, L15628-L15630 pre-move (3 lines: 1 guard,
1 body line, 1 closing line), confirmed by
`~/workspace/hr-gate139/audit139.py` — the figure inherited from the
round-138 note (L15628 post-splice) was exact:

```rust
Expr::Log(b) => {
    out.push_str(&format!("    mov ${}, %rax\n", if *b { 1 } else { 0 }));
}
```

The dispatch arm sits exactly where the arm stood (after the `Str`
unreachable arm, before the `LNot` Dyn-guarded arm), plus the E0004
catch-all `Expr::Log(_) => unreachable!("log handled by cg_log"),`
(round-137 lesson). `mod cg_log;` after `mod cg_nil;` (L119).
`hbc.rs`: 29,433 -> 29,433 lines (net 0: 3-line arm -> 2 lines +
1 mod line).

## Separability audit (before touching anything; audit139.py)

- Single contiguous run among the tail arms, found by exact guard text
  restricted to the `cg_expr_inner` span (L15469-L15837). The guard text
  `Expr::Log(b) => {` occurs TWICE in all of `hbc.rs` — L15628 here and
  L17716 in `cg_cond_jump` (`match cond { ... }`, a different function
  with a different body: `mov ${}, %eax / test %rax, %rax / jnz
  {true_label}`) — so the audit restricts the search to the span
  (round-136 lesson: same text, other function).
- 0 `return` / 0 `break` / 0 `continue`; ZERO closures; braces 4/4
  (one structural pair, the `{}` format placeholder, and the two brace
  pairs of `if *b { 1 } else { 0 }` — the first audit run wrongly
  asserted 2/2 and was corrected).
- Body uses `out` 1 and `b` 1 times, and NONE of env/sigs/strs/target,
  no bare `e`, no `args` — so the dispatcher takes only (b, out).
  Free names: none beyond the parameters, so the module needs NO
  `use super::{...}` line.
- No earlier dispatcher claims the arm: no other module holds an
  `Expr::Log(b) => {` arm. The only other `Expr::Log(b)` arm in
  `src/cg_*.rs` is the one-liner in `cg_afill_array_builtins.rs:53`,
  matching `&args[1]` (a Call argument), never the bare `Expr::Log`
  node this arm matches. The other 13 `Expr::Log` mentions in
  `src/cg_*.rs` are `matches!` tests and one-liner arms in other
  functions.

## Forced deviations

(a) The guard is the pattern itself, so `handles()` takes NO parameters
and returns true (cg_send / cg_int / cg_nil precedent).
(b) `Expr::Log` payload is bool (enum L960: `Log(bool),`), so the
dispatcher takes `b: &bool` — the verbatim body derefs it
(`if *b { 1 } else { 0 }`) and the call site passes `b: &bool`.
(c) NO env/sigs/strs/target parameters.
(d) Exhaustivity E0004 (round-137 lesson): no later arm matches
`Expr::Log` and there is no wildcard, so the catch-all follows the
dispatch arm — the exact precedent of the `Int` (round 137) and `Nil`
(round 138) catch-alls. Truly unreachable (`handles()` always true),
emits nothing.

## Coverage

The arm emits `mov $1, %rax` for .T. and `mov $0, %rax` for .F. — one
line per logical literal. The lines are NOT unique in a whole `.s` in
general (`mov $1, %rax` is also what `cg_int` emits for Int("1") and
what the LAnd/LOr/Cmp arm emits for its materialized true), so the
probes are chosen so the whole-`.s` counts are exact and mode-stable
(verified on the before binary, both modes):

- log_true (`? .T.`): `mov $1, %rax`=1, `mov $0, %rax`=0, "\n.T."
- log_false (`? .F.`): `mov $0, %rax`=1, `mov $1, %rax`=0, "\n.F."
- log_local (`local x := .T.` + `? x`): `mov $1, %rax`=1, "\n.T." — the
  `? x` loads a Var, not Log.
- log_eq (`? .T. == .T.` / `? .T. == .F.`): `mov $1, %rax`=5 (3 Log
  emissions + 2 materialized-true from the Cmp arm, `.Lbt1`/`.Lbt2`),
  `mov $0, %rax`=1, "\n.T.\n.F."
- log_iif (`? IIf(.F., 1, 2)`): `mov $0, %eax`=1 — the OTHER Log arm
  (`cg_cond_jump` L17716, untouched by this round) — and
  `mov $1, %rax`=1 (Int 1 in the IIf true branch); "\n         2"
  (`? <number>` right-aligns in a 10-wide field, round-135 lesson).

Probes in `~/workspace/hr-gate139/probes/`, plus the 4 round-138 nil
probes, the 4 round-137 int probes and the 5 round-135/136 dyn probes
as neighbor regression and the dyndisp check.sh ALL GREEN on both
binaries (`covcheck139.py`, FAILURES: 0; cov-before/ byte-identical to
cov-after/ excluding .exe per the round-129 lesson).

## Verification

- Build OK 1m28s rustc 1.100.1, 9 warnings (build139.log, after binary
  sha 273330f6…; before binary built with a full rebuild (touch
  src/*.rs, round-129 lesson) in 1m29s, sha 4694536b… — identical to the
  round-138 after binary: no tree change since), cargo test 142/142
  (cargotest139.log), hello byte-exact (50 bytes) and t1711 byte-exact
  (41 bytes) in both modes (bytecheck139.log; the .out diffs are only
  the embedded before/after path, round-34 lesson, verified
  normalizing), audit 0 collisions (533 templates, 1554 occurrences,
  unchanged vs round 138 — this module contains no .L tokens at all),
  instrument manifest 1993/1993 row-audited (header instrument true;
  1998 lines = 5 + 1993 rows, all pass=true), normal 1992/1993 (header
  instrument false; 1998 lines; only FAIL t230_registry_guard), remote
  verified at start and end: 920a742, no changes; no rebase or merge.
- Assembler gate 69/69 programs, 0 differences in both modes (58 with
  .s per mode; the other 11 are the expected compile rejections).
- No commit, no push. Gate inputs and before binary in
  `~/workspace/hr-gate139/`. Accumulated unpushed patch: 10 modified
  files + 129 new notes + 114 new modules; real figure hbc.rs 52,081
  (HEAD) -> 29,433 lines.

## Next candidate

The `LNot` Dyn-guarded arm of `cg_expr_inner` (L15631 post-splice),
then the remaining non-`Call` tail arms (`LAnd`/`LOr`/`Cmp`, `Inc`,
`Var`, …), each with its own study. Note for the `LNot` study: the
first `LNot` arm carries a guard (`operr_enabled(target) && ... &&
expr_ty(a, env, sigs) == Ty::Dyn`) and there is a second, unguarded
`LNot` arm right after it — the two arms are NOT collapsible into one
dispatcher without preserving the guard order, and the Dyn arm uses
`cg_cond_jump` plus `fresh_lbl`, so its dispatcher will need
(env, sigs, strs, out, target).
