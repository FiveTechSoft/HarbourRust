# HBC split: the `is_output_call` arm of `cg_expr_inner` (round 113, 2026-12-09)

Split of `src/hbc.rs`, same method as rounds 14-112: the `QOut` /
`QQOut` / `OutStd` / `OutErr` arm of `cg_expr_inner` (L15955-15958, 4
lines — the figure inherited from the round-112 note was exact) moved
verbatim to new `src/cg_is_output_call.rs` (143 lines), as dispatcher
`handles(id)` + `cg_is_output_call_builtin(id, args, env, sigs, strs,
out, target)`. The dispatcher one-liner sits exactly where the arm
stood (after the `cg_num_at_builtins` dispatcher, before the `asc`
(Dyn) arm); `mod cg_is_output_call;` after `mod cg_num_at_builtins;`.
Body verbatim, dedent 8. The dispatcher TAKES `id: &str` — the body
uses `id` 4 times (rounds 90, 92, 100, 105, 108 pattern); every other
parameter is used, so none carries the `_` prefix; `args` keeps
`&Vec<Expr>`; bare `e` 0 times, so no extra `e` parameter.

## Audit (before touching anything, `~/workspace/hr-gate113/audit113.py`)

- Unique arm among the 122 top-level arms of the `cg_expr_inner`
  match, filtered by the exact guard text `Expr::Call(id, args) if
  is_output_call(id) => {` (round-91 lesson).
- `is_output_call` is defined once, in `builtin_names.rs:45`, as
  `["qout", "qqout", "outstd", "outerr"].iter().any(|v|
  is_builtin(id, v))`; `is_builtin` is exact case-insensitive
  equality, so the guard cannot match any other builtin, and no other
  dispatcher's `handles` mentions `is_output_call` (searched every
  `src/*.rs`). The other `is_output_call(id)` mentions in `hbc.rs`
  (L5505, L5880, L6001, L6112, L6735, L7235, L8085, L10300, L10301,
  L13882, L16862) are in other functions, not this match.
- 0 `return` / 0 `break` / 0 `continue`; brace balance 1/1; no nested
  fns; no `process::exit`; 0 closures in the body (the guard has no
  `||`; the `&&` in the body line is logical AND, not a closure).
- No multi-line string literal, no string-continuation lines (no
  round-79 dedent hazard). Both body lines start with exactly 12
  spaces, so the dedent strips the usual 8. The match closes as the
  last statement of the function (match L16093, fn L16094) — moot
  anyway, since the body has 0 returns. The name has no double
  underscore (no round-98 `non_snake_case` hazard).
- Audit-script caveat: the blanked-text marker check reports
  `is_builtin(id, "qout")` / `"qqout"` / `"outerr"` and the `mov $1,
  %eax` template MISSING because they live inside string literals
  that the stateful scanner blanks; the raw span lines L15956-15957
  confirm all of them are present.

## Reachability

`type_expr` at `hbc.rs` L6735 exempts output calls from the
argument-type check (`Expr::Call(id, _) if ... is_output_call(id)
|| ... => {}` — any arity, any argument types), and `expr_ty` at
L16862 returns `Ty::Dyn` for them, so the arm is exercised in BOTH
gate modes (no target gate anywhere on this path). The arm has one
branch dimension — the four builtin names, which map to the
`(inline, raw, stderr)` triple passed to `cg_print_items`: `qout`
(false, false, false), `qqout` (true, false, false), `outstd` (true,
true, false), `outerr` (true, true, true).

## Coverage (before binary, before the move, both modes)

All four combos covered with one new probe per name
(`~/workspace/hr-gate113/probes/probe113-{qout,qqout,outstd,outerr}.prg`,
each a single Dyn item — `LOCAL v` with no initializer is Dyn,
round-110 lesson), classified positionally by three markers in the
emitted `.s` (`covcheck113.py`, `cov-before/`, all rc 0 in both
modes): `call hbc_print_nl` iff !inline (qout only); the
`cg_print_items` `movq $N, hbc_console_mode(%rip)` write ($1 iff
!stderr && !raw — qout, qqout — else $0); and the Dyn arm's `mov $N,
%edx` immediately before `call hbc_date_render` (1 qout/qqout, 0
outstd, 2 outerr). `cov113: PASS` (0 mismatches). The first
covcheck113 run FAILED on console_mode for qout/qqout: the `.s`
carries FOUR `hbc_console_mode` writes (the gtstd_close epilogue, the
`cg_print_items` head write, the unconditional $0 reset at the end of
`cg_print_items` at `hbc.rs` L19032, and the program epilogue) and
the classifier had taken the last one; the corrected classifier takes
the write at the head of the print sequence (one of the next 4 lines
is the item load `mov 0(%rsp), %rax`), verified against the emitted
`.s`, not assumed (round-108 lesson). Coverage re-verified identical
on the after binary: `cov113: PASS`.

## Verification

- Build OK 1m30s release (rustc 1.100.1), 9 warnings.
- `cargo test --release` 142/142.
- Assembler gate (216 programs, round-112 list + 4 new probes):
  0 differences in `--instrument` and in normal mode (172 with `.s`
  in each mode).
- hello + t1711 byte-exact in both modes (`.s`/`.err`/`.rc` and
  execution output identical; the 4 `.out` diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing).
- Instrument manifest 1993/1993 (header instrument true,
  `gen/linux-full-instrument-r113/`); normal 1992/1993 (header
  instrument false; only FAIL `tests/t230_registry_guard.prg`, the
  expected instrument-only guard).
- Label audit 0 collisions (533 templates, 1546 occurrences,
  unchanged vs rounds 107-112).
- Remote verified at the start and end: `dace2f71`, no changes; no
  rebase or merge. No commit, no push.
- Gate inputs and before binary in `~/workspace/hr-gate113/`
  (`hbc-before`, `hbc-before.rs`, `audit113.py`, `move113.py`,
  `gate113.sh`, `bytecheck113.sh`, `list113.txt`, `covcheck113.py`,
  `cov-before/`, `cov-after/`, `probes/`, build/test/manifest/gate
  logs).

## Next candidate (round 114)

The next inline arm after the splice is L15957-15967 (verified in the
spliced lines by `move113.py` — not a pre-splice estimate):
`Expr::Call(id, args) if is_builtin(id, "asc") &&
expr_ty(&args[0], env, sigs) == Ty::Dyn => {` — the `asc` (Dyn) arm
(DYNSTR-1), 11 lines. Audit its separability (return/break/continue,
closures, id uses, branch coverage) before moving it.
