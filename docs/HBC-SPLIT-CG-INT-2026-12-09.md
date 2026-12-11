# HBC-SPLIT-CG-INT-2026-12-09

Round 137 (2026-12-09): the `Int` arm of `cg_expr_inner` moved whole to
new module `src/cg_int.rs` (68 lines, measured), same method as rounds
14-136. Local only; no commit, no push. Remote verified at start and
end: `920a742`, no changes; no rebase or merge.

## The arm

Pre-move span `L15620-L15622` in `src/hbc.rs` (3 lines: 1 guard, 1 body
line, 1 closing line) — the figure inherited from the round-136 note
(`L15620`) was exact, confirmed by `~/workspace/hr-gate137/audit137.py`
before anything was touched:

```rust
Expr::Int(v) => {
    out.push_str(&format!("    mov ${}, %rax\n", v));
}
```

Separability audit (`audit137.py`, `audit137.log`): single contiguous
run among the tail arms of `cg_expr_inner`, found by exact guard text;
the guard text occurs exactly once in all of `hbc.rs`. 0 `return` /
0 `break` / 0 `continue` (word-boundary regex, round-119 lesson);
ZERO closures. Braces 2/2 in the span: one structural pair plus the
`{}` placeholder in the format string. Body uses `out` 1 and `v` 1
times, and NONE of `env`/`sigs`/`strs`/`target`, no bare `e`, no
`args` — so the dispatcher takes only `(v, out)`. Free names: none
beyond the parameters (one `out.push_str(&format!(...))` line), so the
module needs NO `use super::{...}` line at all. `Expr::Int` payload
is `String` (enum, `hbc.rs` L931).

No earlier dispatcher claims the arm: every other `Expr::Int` mention
in `src/cg_*.rs` (21, listed by the audit) is a nested inspection of
a `Call` argument or a `Bin` operand inside a `Call`-arm body — those
arms match `Expr::Call`, never the bare `Expr::Int` node this arm
matches.

## Dispatcher shape (forced deviations)

- `handles()` takes NO parameters and returns `true`: the guard is the
  pattern itself (`Expr::Int(v)` with no extra condition) — `cg_send`
  precedent (`handles()` with no args).
- `cg_int_builtin(v: &str, out: &mut String)`: `v: &str` because the
  payload is `String`; the call site passes `v: &String` and
  deref-coerces. No `&String` needed: the verbatim body only formats
  `v`, never clones it into a key (round-136 lesson).
- NO `env`/`sigs`/`strs`/`target` parameters — the body never uses
  them, so none carries the `_` prefix.
- (d) Exhaustivity (E0004, found by the FIRST build of this round):
  match arms with guards do not count towards exhaustivity, and no
  later arm matches `Expr::Int`, so the guarded dispatch arm alone
  left `&Expr::Int(_)` uncovered. A catch-all follows the dispatch
  arm — the exact precedent of the `Send` catch-all that follows the
  `cg_send` dispatch arm:
  `Expr::Int(_) => unreachable!("int handled by cg_int"),`
  It is truly unreachable (`handles()` returns true unconditionally)
  and emits nothing: the arm can only be reached when the guard
  fails, which never happens. This is the first moved arm that needed
  a catch-all — the `Call`/`Send` arms always had one downstream.
  The move script `~/workspace/hr-gate137/move137.py` was amended to
  include the catch-all in the splice (the first build failed before
  it was added by hand-edit; the script now describes the final
  transformation).

Post-splice positions (printed by `move137.py` by re-reading the
written file, round-125 lesson): dispatch arm `L15621`, catch-all
`L15622`, `mod cg_int;` at `L117` (after `mod cg_dyn_send;`).
Inverse check OK: 0 lines different (1 body line), verified BEFORE
writing `hbc.rs` (round-122 lesson). Module brace balance 3/3,
comments stripped (round-67 lesson).

`hbc.rs`: 29,434 -> 29,434 lines (net 0: -3 arm +1 dispatch +1
catch-all +1 `mod` line).

## Coverage: the arm fires for every integer literal

Including compiler-folded ones: `424242 + 1` folds at compile time to
`Expr::Int("424243")` and emits `mov $424243, %rax` through this arm
(verified on the before binary). Four new probes in
`~/workspace/hr-gate137/probes/` (marker = the emission with the
distinctive literal value; plain small values are NOT Int-specific
because `mov $1, %rax` also comes from `Nil`/`Log` — round-123
lesson):

- `int_value.prg` — `? 424242`: `mov $424242, %rax` x1, out `\n    424242`.
- `int_expr.prg` — `? 424242 + x` (`x := 1`): `mov $424242, %rax` x1,
  out `\n    424243`. Bin operand, not foldable.
- `int_fold.prg` — `? 424242 + 1`: `mov $424243, %rax` x1, out
  `\n    424243`. Folded-literal path.
- `int_neg.prg` — `? -7`: `mov $-7, %rax` x1, out `\n        -7`
  (`? <number>` prints right-aligned in a field of 10, round-135
  lesson).

`covcheck137.py` runs all four in both modes (markers + run output),
plus the 5 round-135/136 dyn probes as neighbor regression and the
`dyndisp` `check.sh`: FAILURES: 0 on the BEFORE binary and 0 on the
AFTER binary; `cov-before/` vs `cov-after/` byte-identical excluding
`.exe` (round-129 lesson: linked binaries embed the `.s` path).

## Gate

- Build OK 1m31s, rustc 1.100.1, 9 warnings (`build137.log`; before
  binary built with a full rebuild — `touch src/*.rs`, round-129
  lesson — in 1m28s, sha `7b5b9f08…`, identical to the round-136 after
  binary: no tree change since; after binary sha `43fb10fa…`).
- `cargo test --release` 142/142 (`cargotest137.log`).
- Hello + t1711 byte-exact in both modes: `.s`/out/err/rc + run
  output identical (`bytecheck137.log`; hello 50 bytes, t1711 41
  bytes per the round-136 record).
- Assembler gate 60 programs (4 int probes + 5 dyn probes + dyndisp
  family + 30 non-AFill + t1523/t1534/t1711), 49 with `.s`:
  **0 differences in both modes** (`gate-instrument.log`,
  `gate-normal.log`).
- Label-collision audit (`tools/audit_labels.py`,
  `audit137-run.log`): 533 templates, 1554 occurrences, 0 collisions
  — unchanged vs round 136; the new module contains no `.L` tokens.
- Full manifest `--instrument`: **1993/1993** (`manifest-instrument.log`;
  `results.tsv` 1998 lines = 5 header + 1993 rows, header instrument
  true, 1993 rows pass=true, 0 otherwise).
- Full manifest normal: **1992/1993** (`manifest-normal.log`;
  `results.tsv` 1998 lines, header instrument false, 1992 rows
  pass=true). The single FAIL is `tests/t230_registry_guard.prg`,
  the known instrument-only guard — not a regression, not fixed.

## State

No commit, no push. Gate inputs and before binary in
`~/workspace/hr-gate137/`. Accumulated unpushed patch: 10 modified
files + 127 new notes + 112 new modules; real figure `hbc.rs`
52,081 (HEAD) -> 29,434 lines.

## Next candidate

The `Nil` arm of `cg_expr_inner` (`L15624` post-splice), the inline
immediately after the `Float` unreachable arm. After it remain the
other non-`Call` tail arms (`Log`, `LNot`, `LAnd`/`LOr`/`Cmp`,
`Inc`, `Var`, …), each with its own study. Note for the `Log` study:
`Expr::Log(b) => {` also occurs at `L17717` in another function, so
its audit must restrict the guard search to the `cg_expr_inner`
span (round-136 lesson).
