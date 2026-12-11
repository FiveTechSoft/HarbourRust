# HBC-SPLIT-CG-FWRITE-2026-12-08

Round 109 (2026-12-09): the `fwrite` arm of `cg_expr_inner` moved whole
to new `src/cg_fwrite.rs` (153 lines) as dispatcher `handles(id)` +
`cg_fwrite_builtin(args, env, sigs, strs, out, target)`, body verbatim,
dedent 8. The arm (L15942-15951, 10 lines — the figure inherited from
round 108 was exact; the L15948-15957 range in the round-108 module
header was a stale pre-splice estimate, corrected in the new module's
header). The dispatcher sits exactly where the arm was (after the
`cg_fcreate_fopen` dispatcher, before the `fclose` arm). No commit, no
push, no rebase.

## Separability audit (`~/workspace/hr-gate109/audit109.py`)

- Unique among the 122 arms, filtered by the exact guard text
  `is_builtin(id,"fwrite") => {` (round-91 lesson: the same text also
  appears in the `type_expr` guard at L6252/L6256 and the `expr_ty`
  guard at L16967 — different functions, not this match).
- 0 `return` / 0 `break` / 0 `continue`; braces 3/3 (blanked); no
  nested fns; no `process::exit`; ZERO closures in the body (the single
  `matches!` in the temp line is a macro, not a closure; the guard has
  no `||`).
- Body uses `id` 0 times, so the dispatcher goes WITHOUT `id` (rounds
  82-89, 91, 93-99, 101-104, 106-107 pattern); `handles` still takes
  `id: &str`. All other parameters used without `_` prefix (`args` 3,
  `env` 4, `sigs` 4, `strs` 2, `out` 7, `target` 2). `args` keeps the
  exact bound type `&Vec<Expr>`.
- Body indent uniform 12 spaces (8 lines); no string-continuation
  lines; all three `push_str` templates are single physical lines.
- `hbc_fileio_write` template: the arm itself (hbc.rs L15948) is the
  ONLY mention in all of `src/*.rs` — no collision possible. (The
  in-span marker check on the blanked span reports the template
  markers MISSING because they live inside string literals, which the
  stateful scanner blanks; the raw span contains `hbc_dyn_to_i64`,
  `hbc_fileio_write` and `hbc_freestr` once each.)
- Match closes L16112, fn L16113 — the match is the last statement of
  the function (moot: 0 returns).
- Move script (`move109.py`): brace balance of the new module 5/5
  (blanked); inverse check 0 lines different; joint test passed (the
  `use super::{...}` line sits on its own line).

## Coverage (before binary, BEFORE the move, both modes)

`covcheck109.py`: PASS on the 6 `tests/fileio-linux/programs/*.prg`
fixtures + the new probe `~/workspace/hr-gate109/probes/probe109-dyn.prg`,
all rc 0 in both modes, sites classified positionally by the
`hbc_freestr` in the 5 lines after each `call hbc_fileio_write`
(round-108 lesson: verify the expectation against the emitted `.s`).

- Dyn-handle branch: the probe (`LOCAL h,s:="hello"`, `h:=-1`,
  `? FWrite(h,s)`, probe106-dyn pattern) emits exactly 1
  `call hbc_dyn_to_i64` for its 1 `call hbc_fileio_write` in both
  modes. No fixture has a Dyn handle (every fixture handle comes from
  `FCreate`/`FOpen`, an `Int` literal, or `Handle(a)` returning -1).
- `temp` branch (StrOwn non-`Var` second argument): the
  `"abc"+Chr(0)+"def"` concatenation in basic.prg, the concatenation in
  consumption.prg, `Upper("abc")` in ownership.prg.
- No-`freestr` path: string literals (`FWrite(-1,"a")` in basic.prg,
  `"new"`/`"x"` in paths.prg), a `Var` holding a `StrOwn`
  (`FWrite(h,s)` in bounds.prg), and a user function returning
  `Ty::Str` (`FWrite(Handle(a),Text(b))` in effects.prg — verified
  against the emitted `.s`, not assumed).
- Reachability (verified against the `type_expr` guard at L6250-6263
  before writing, round-102 lesson): `fwrite` is admitted only on
  ordinary Linux native (`CURDIR_LINUX_NATIVE`, set from the target
  only — NOT from `--instrument`, so the arm is exercised in BOTH gate
  modes) and only with exactly 2 arguments: arg0 an `I64` handle or a
  `Dyn` variable (runtime-checked), arg1 a typed string (`Str` or
  `StrOwn`); `expr_ty` at L16967 returns `Ty::I64`.

## Verification

- Build OK 1m29s release (rustc 1.100.1), 9 warnings.
- `cargo test --release` 142/142.
- Assembler gate (207 programs: round-108 list + probe109-dyn):
  0 differences in `--instrument` and in normal mode (163 with `.s`
  in each mode).
- Coverage re-verified identical on the after binary (covcheck109-after.py:
  PASS, 0 mismatches).
- hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical; hello 50 bytes; the 4 `.out` diffs are
  only the embedded before/after path, round-34 lesson, verified
  normalizing).
- Instrument manifest 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r109/`, 1993 rows audited pass=true).
- Normal manifest 1992/1993 (header instrument false; only FAIL
  `tests/t230_registry_guard.prg`, the expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1546 occurrences, unchanged
  vs rounds 107-108).
- Remote verified at the start and end: dace2f71, no change during the
  round; no rebase or merge.

## State after round 109

- Gate inputs and before binary in `~/workspace/hr-gate109/`
  (`hbc-before`, `hbc-before.rs`, `audit109.py`, `move109.py`,
  `gate109.sh`, `bytecheck109.sh`, `list109.txt`, `covcheck109.py`,
  `cov-before/`, `cov-after/`, `probes/`).
- Accumulated unpushed patch: 10 modified files + 99 new notes + 84
  new modules; real figure hbc.rs 52,081 (HEAD) -> 29,701 lines.
- HEAD local still 45f6b8ca; next push must rebase onto dace2f71.
- README and `docs/BASELINE-2026-11-13.md` intact.

## Next candidate (round 110)

The `fclose` arm (now L15944-15948, 5 lines, simple guard); its body
uses `id` 0 times, so the dispatcher will go WITHOUT `id`; it has a
Dyn branch (`hbc_dyn_to_i64`) and no `temp`/`freestr` shape.
