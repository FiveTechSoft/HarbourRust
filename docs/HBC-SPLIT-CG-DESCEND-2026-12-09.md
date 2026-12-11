# HBC-SPLIT-CG-DESCEND-2026-12-09

Round 130 (2026-12-09): the `descend` arm of `cg_expr_inner` moved to
`src/cg_descend.rs` (170 lines) as dispatcher `handles` +
`cg_descend_builtin`, same shape as rounds 54-129.

## The move

- Old span: lines 15758-15790, 33 lines, 1 arm, 1 name. The figure
  inherited from the round-129 note was exact (re-measured by
  `~/workspace/hr-gate130/audit130.py`).
- Single arm in `cg_expr_inner` placed exactly where it was (after the
  `cg_errorlevel` dispatcher, before the `cg_hb_atokens` dispatcher);
  `mod cg_descend;` after `mod cg_errorlevel;` (line 93).
- `hbc.rs`: 29,510 -> 29,479 lines (-31 net: 33-line arm -> one-liner
  + mod line).
- The arm: `Descend(x)` with a `match` on `expr_ty(&args[0], env, sigs)`:
  - `Ty::Str | Ty::StrOwn`: `cg_value`, then `call hbc_descend_str`;
    a temporary owned argument (StrOwn, non-Var) is spilled to the
    stack and freed with `hbc_freestr` after the call.
  - `Ty::Date`: `cg_value`, then `call hbc_descend_date`.
  - `Ty::Bool`: `cg_expr`, then `xor $1, %eax`.
  - Anything else: F64 via `cg_f64_load`, otherwise `cg_expr` +
    `cvtsi2sd %rax, %xmm0`, then `call hbc_descend_num`.

## Audit

`~/workspace/hr-gate130/audit130.py`, before touching anything:

- Single contiguous arm among the 74 top-level `Call` arms; exactly
  one guard mentions `"descend"`: `is_builtin(id,"descend")`.
- 0 `return` / 0 `break` / 0 `continue`; 0 closures (`matches!` is a
  macro, round-109 lesson); braces 10/10.
- `id` 0 times in the body -> dispatcher WITHOUT `id`, and the guard
  inspects ONLY `id`, so `handles` is the plain one-parameter form
  `handles(id: &str) -> bool` (round-115 precedent).
- Body uses `args` 9, `env` 8, `sigs` 8, `strs` 5, `out` 12, `target` 5
  times: every parameter used, no `_` prefix; `args` keeps
  `&Vec<Expr>`; bare `e` 0 times, so no extra `e` parameter.
- Free variables only via `super::`: `cg_value`, `cg_expr`,
  `cg_f64_load`, `expr_ty`, `is_builtin`, `Ty`.
- No CODE mention of `"descend"` in any `src/cg_*.rs` dispatcher.
  The other `descend` mentions in `hbc.rs` are in other functions
  (checker admission L7821 post-splice, `apply_moves` L13838,
  `expr_ty` L16663) or the FOR EACH trailing-keyword parse (L1367)
  and the object-enumeration `lDescend` protocol (comments only).
- The `cg_expr_inner` match closes as the last statement of the
  function (fn ends L15883 post-splice) -- moot, 0 returns.
- Verbatim: **0 lines different** (inverse check in `move130.py`,
  BEFORE writing `hbc.rs` -- round-122 lesson).

## Reachability

`type_expr` (L7821 post-splice) admits `descend` with exactly one
argument: `Str|StrOwn -> StrOwn`, `Date -> I64`, `Bool -> Bool`,
`I64|F64 -> F64`; any other kind (Dyn, NIL, arrays) is the named
compile error "`Descend` takes a string, date, logical or number in
this increment (...)". `expr_ty` (L16663) mirrors it. A Dyn argument
never reaches the arm (compile error, not a runtime branch).

Semantics (`tests/descend-func/README.md`, oracle Harbour 3.2
`rtl/descend.c`): a string maps every byte `b` to `256-b` into an
owned copy (length preserved; a single NUL byte maps to NUL through
the formula); a date returns the integer `5231808 - julian day` (the
packed civil date goes through `hbc_date_days` plus the 1970-01-01
anchor JDN 2440588); a number returns `-value` as a double (default
10.2 metadata); a logical flips.

## Coverage

PASS in both modes, before and after (`covcheck130.py`, FAILURES: 0;
`cov-after/` byte-identical to `cov-before/`, excluding the linked
`.bin`/`.exe` files -- round-129 lesson: `as` records the input `.s`
path as an STT_FILE symbol in the linked binary).

12 new probes in `~/workspace/hr-gate130/probes/`:

- str literal: `Asc(Descend("A"))` -> 191, 1 `call hbc_descend_str`.
- str Var: `LOCAL s := "abc"`, `Asc(Descend(s))` -> 159.
- str temp: `Asc(Descend("a"+"b"))` -> 159, 1 temp spill.
- str empty: `Len(Descend(""))` -> 0.
- date: `Descend(0d20260101)` -> 2770766, 1 `call hbc_descend_date`.
- date empty: `Descend(CToD(""))` -> 3510780 (the DECLARED gap pinned
  in `date_empty.ours`: the oracle gives 5231808, this increment
  gives 3510780).
- bool: `Descend(.T.), Descend(.F.)` -> ".F. .T.", zero descend calls.
- int: `Descend(5)` -> -5.00, `Descend(5) == -5` -> .T., 2
  `call hbc_descend_num`.
- int Var: `LOCAL n := 42`, `Descend(n)` -> -42.00.
- f64: `Descend(1.5) == -1.5` -> .T.
- f64 Var: `LOCAL f := 1.5`, `Descend(f) == -1.5` -> .T.
- f64 expression: `Descend(f + 1.0) == -2.5` -> .T.

Plus 5 compile rejections with the named error (`Descend()` and
`Descend(1, 2)` "takes one argument in this increment";
`Descend(NIL)` and a Dyn `Descend(d)` "takes a string, date, logical
or number in this increment (a dynamic value)"; `Descend({1})`
"... (an array)").

Plus the 7 existing fixtures, all with arm markers in the `.s` and
output matching their oracle captures:

- `tests/descend-func/programs/descend_func.prg` (4 str / 3 date /
  5 num / 0 temp; output byte-exact vs
  `expected/descend_func.linux.out`).
- `tests/descend1/`: grid68 (68 num), ctx_int (19 num), ctx_dbl
  (8 num), ctx_assign (21 num), boundary (34 num), date_empty
  (2 date; vs `.ours` + the in-range line == oracle, check.sh logic).
- `bash tests/descend1/check.sh` on the before AND the after binary:
  ALL GREEN, 6/6.

## Marker corrections

(Rounds 108/110/114/118/123 lesson: count markers only where the arm
emits them, not globally.)

- The markers are `call hbc_descend_str` / `call hbc_descend_date` /
  `call hbc_descend_num`.
- `call hbc_freestr` is NOT a clean temp marker: the Asc/`?` output
  paths also free strings (1 freestr in the non-temp str probes, 2 in
  the temp one). The temp marker is the tight 4-line spill sequence
  `mov %rax, 16(%rsp)` / `mov %rdx, 24(%rsp)` / `mov (%rsp), %rdi` /
  `call hbc_freestr`: 1 in the temp probe, 0 in every other probe and
  in `descend_func` (whose four str arguments are all literals).
- A loose `mov %rax, 16(%rsp)` count is WRONG: the `"a"+"b"` concat
  and the outer `"[" + Descend(...) + "]"` concat emit the same
  spill.
- `?` prints each value in a field of 10 with no trailing newline;
  logicals print ".F." / ".T." with a single space between
  comma-separated values.

## Pre-existing finding (not a regression, not in the moved arm)

The emitted `DESCEND_HELPER`'s `hbc_descend_date` (src/asm_helpers.rs
L12407; the instruction is L12456) contains `sub %rax, %r10d`, which
GNU `as` rejects ("register type mismatch for `sub`"). hbc's own
assembler (the direct-build path) accepts it and the date branch
works end to end (`check.sh` ALL GREEN, the date probes run and print
2770766 / 3510780). So date coverage runs via hbc direct build, not
via gcc-linking the `.s`; the `.s` markers still prove the branch.
The helper text is untouched by this round; fixing the operand size
(`sub %rax, %r10`) is a separate change.

## Assembler gate

`~/workspace/hr-gate130/gate130.sh`, 60 programs (30 first pos2 + the
10 `.prg` mentioning `Descend(` + 7 descend fixtures + 17 probes +
t1523/t1534/t1711): **0 differences in both modes** (55 with `.s`
per side in each mode; the other 5 are expected compile rejections).
Before binary `45c941fa…` (post-round-129), after binary
`e987028f…`.

## Verification

- Build OK 1m33s, rustc 1.100.1, 9 warnings, 0 errors
  (`build130.log`).
- `cargo test --release`: **142/142** (`cargotest130.log`).
- Hello byte-exact (50 bytes) and t1711 byte-exact (41 bytes,
  `1.75 0.25 1.5`) in both modes (`bytecheck130.log`); the 4 `.out`
  diffs are only the embedded before/after path (round-34 lesson,
  verified by direct diff).
- `tools/audit_labels.py`: 0 collisions (533 templates, 1548
  occurrences, unchanged vs rounds 107-129).
- Instrument manifest **1993/1993**, header `instrument true`,
  row-audited (1993 data rows, indices 0-2023, all `pass=true`,
  `gen/linux-full-instrument-r130/`).
- Normal manifest **1992/1993**, header `instrument false`,
  row-audited (1993 data rows counted in `results.tsv`, indices
  0-2023; only FAIL `tests/t230_registry_guard.prg`, the expected
  instrument-only guard; the runner exits 1 for that single expected
  failure), `gen/linux-full-normal-r130/`.
- Hello, t1523, t1534, t1711 `exact channels` in both manifests.
- Remote verified at start and end: `920a742`, no changes; no rebase
  or merge. No commit, no push. README and
  `docs/BASELINE-2026-11-13.md` intact.

## Next candidate

The `hbc_main_arg` arm (L15776 post-splice), the last inline `Call`
arm of `cg_expr_inner`. Each with its own study, no forcing.
