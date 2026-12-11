# HBC-SPLIT-CG-NIL-2026-12-09

Round 138 (2026-12-09): the `Nil` arm of `cg_expr_inner` moved whole to
new module `src/cg_nil.rs` (70 lines, measured), same method as rounds
14-137. Local only; no commit, no push. Remote verified at start and
end: `920a742`, no changes; no rebase or merge.

## The arm

Pre-move span `L15624-L15627` in `src/hbc.rs` (4 lines: 1 guard, 2 body
lines, 1 closing line) — the figure inherited from the round-137 note
(`L15624` post-splice) was exact, confirmed by
`~/workspace/hr-gate138/audit138.py` before anything was touched:

```rust
Expr::Nil => {
    // NIL: the Dyn tag/payload pair (probe n1) - rax=tag, rdx=payload
    out.push_str("    mov $1, %eax\n    xor %edx, %edx\n");
}
```

Separability audit (`audit138.py`, `audit138.log`): single contiguous
run among the tail arms, found by exact guard text; the guard text
occurs exactly once in all of `hbc.rs`. 0 `return` / 0 `break` /
0 `continue` (word-boundary regex, round-119 lesson); ZERO closures.
Braces 1/1 in the span: one structural pair only — the comment and
the string literal carry no braces (unlike round 137, there is no `{}`
format placeholder here; the first audit run asserted 2/2 by mistake
and was corrected to 1/1). Body uses `out` 1 time, and NONE of
`env`/`sigs`/`strs`/`target`, no bare `e`, no `args` — so the
dispatcher takes only `(out)`. Free names: none beyond the parameter
(one comment plus one `out.push_str(...)` line with a plain string
literal), so the module needs NO `use super::{...}` line at all.
`Expr::Nil` is a unit variant (enum, `hbc.rs` L955: `Nil,`).

No earlier dispatcher claims the arm: the 21 other `Expr::Nil`
mentions in `src/cg_*.rs` (listed by the audit) are nested inspections
of Call arguments, `matches!` tests and one-liner arms in other
functions — never a top-level `Expr::Nil => {` arm matching the bare
`Expr::Nil` node this arm matches.

## Dispatcher shape (forced deviations)

- `handles()` takes NO parameters and returns `true`: the guard is the
  pattern itself (`Expr::Nil` with no extra condition) — `cg_send` /
  `cg_int` precedent (`handles()` with no args).
- `cg_nil_builtin(out: &mut String)`: NO value parameter — `Expr::Nil`
  is a unit variant, so there is nothing to pass.
- NO `env`/`sigs`/`strs`/`target` parameters — the body never uses
  them, so none carries the `_` prefix.
- (d) Exhaustivity (E0004, round-137 lesson): match arms with guards
  do not count towards exhaustivity, and no later arm matches
  `Expr::Nil` (the audit checks the tail of `cg_expr_inner`: no later
  Nil arm, no wildcard arm), so a catch-all follows the dispatch arm
  — the exact precedent of the `Int` catch-all added in round 137:
  `Expr::Nil => unreachable!("nil handled by cg_nil"),`
  It is truly unreachable (`handles()` returns true unconditionally)
  and emits nothing: the arm can only be reached when the guard fails,
  which never happens.
- The dispatch arm is placed exactly where the arm stood — after the
  `Float`/`FloatV` unreachable arm, before the `Str` unreachable arm —
  preserving match order.

Post-splice positions (printed by `move138.py` by re-reading the
written file, round-125 lesson): dispatch arm `L15625`, catch-all
`L15626`, `Str` unreachable arm `L15627`, `mod cg_nil;` at `L118`
(after `mod cg_int;`). Inverse check OK: 0 lines different (2 body
lines), verified BEFORE writing `hbc.rs` (round-122 lesson). Module
brace balance 2/2, comments stripped (round-67 lesson).

`hbc.rs`: 29,434 -> 29,433 lines (net -1: -4 arm +1 dispatch +1
catch-all +1 `mod` line).

## Coverage: the arm fires for every NIL value

The arm emits the Dyn tag/payload pair `mov $1, %eax` /
`xor %edx, %edx`. The pair is NOT unique in a whole `.s` (round-123
lesson): `mov $1, %eax` also comes from runtime helpers, the main
epilogue emits the identical pair right before `.Lret_main:` (the
implicit return-NIL of main), and `cg_afill_array_builtins.rs:54`
emits the same pair for an AFill NIL element. The classifier in
`covcheck138.py` therefore counts the pair only where the following
line is NOT `.Lret_main:`, in probes that never touch AFill. Four new
probes in `~/workspace/hr-gate138/probes/`, all verified on the before
binary first (marker counts + run output):

- `nil_value.prg` — `? NIL`: 1 pair, out `\nNIL`.
- `nil_local.prg` — `local x := NIL` + `? x`: 1 pair, out `\nNIL`
  (the `? x` loads a `Var`, not `Nil` — the pair is the initializer).
- `nil_eq.prg` — `? NIL == NIL` / `? NIL == 0`: 3 pairs (one per
  NIL operand), out `\n.T.\n.F.`.
- `nil_iif.prg` — `? IIf(.T., NIL, 1)`: 1 pair, out `\nNIL` (the NIL
  branch).

`covcheck138.py` runs all four in both modes (pairs + run output),
plus the 4 round-137 int probes and the 5 round-135/136 dyn probes
as neighbor regression and the `dyndisp` `check.sh`: FAILURES: 0 on
the BEFORE binary and 0 on the AFTER binary; `cov-before/` vs
`cov-after/` byte-identical excluding `.exe` (round-129 lesson:
linked binaries embed the `.s` path).

## Gate

- Build OK 1m29s, rustc 1.100.1, 9 warnings (`build138.log`; before
  binary built with a full rebuild — `touch src/*.rs`, round-129
  lesson — in 1m27s, sha `43fb10fa…`, identical to the round-137
  after binary: no tree change since; after binary sha `4694536b…`).
- `cargo test --release` 142/142 (`cargotest138.log`).
- Hello + t1711 byte-exact in both modes: `.s`/out/err/rc + run
  output identical (`bytecheck138.log`; hello 50 bytes, t1711 41
  bytes per the round-136 record).
- Assembler gate 64 programs (60 from round 137: 4 int probes + 5
  dyn probes + dyndisp family + 30 non-AFill + t1523/t1534/t1711,
  plus the 4 new nil probes), 53 with `.s`:
  **0 differences in both modes** (`gate-instrument.log`,
  `gate-normal.log`).
- Label-collision audit (`tools/audit_labels.py`,
  `audit138-run.log`): 533 templates, 1554 occurrences, 0 collisions
  — unchanged vs round 137; the new module contains no `.L` tokens.
- Full manifest `--instrument`: **1993/1993** (`manifest-instrument.log`;
  `results.tsv` 1998 lines = 5 header + 1993 rows, header instrument
  true, 1993 rows pass=true, 0 otherwise; index set identical to
  r137 — the gaps in the index column are a manifest property).
- Full manifest normal: **1992/1993** (`manifest-normal.log`;
  `results.tsv` 1998 lines, header instrument false, 1992 rows
  pass=true). The single FAIL is `tests/t230_registry_guard.prg`,
  the known instrument-only guard — not a regression, not fixed.

## State

No commit, no push. Gate inputs and before binary in
`~/workspace/hr-gate138/`. Accumulated unpushed patch: 10 modified
files + 128 new notes + 113 new modules; real figure `hbc.rs`
52,081 (HEAD) -> 29,433 lines.

## Next candidate

The `Log` arm of `cg_expr_inner` (`L15628` post-splice — the inline
immediately after the `Str` unreachable arm), then the remaining
non-`Call` tail arms (`LNot`, `LAnd`/`LOr`/`Cmp`, `Inc`, `Var`, …),
each with its own study. Note for the `Log` study:
`Expr::Log(b) => {` also occurs at `L17717` in another function, so
its audit must restrict the guard search to the `cg_expr_inner`
span (round-136 lesson).
