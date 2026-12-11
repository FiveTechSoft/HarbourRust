# HBC split, round 64: mod/chr/round arms of `cg_expr_inner` (2026-12-08)

Fortieth split of `src/hbc.rs`, same method as rounds 14-63:
move one small, self-contained cluster to a new module, with an
assembler-identity gate comparing generated `.s` byte-for-byte
before/after on a sample weighted to the moved code, plus build,
`cargo test`, hello, t1711, label audit and both full manifests.

## What moved

The contiguous mod/chr/round arm run of `cg_expr_inner`, right after
the round-63 date/math run: old `hbc.rs` lines 17563-17660
(98 lines, 3 arms, 3 builtin names), moved to a new module
`src/cg_mod_chr_round_builtins.rs` (139 lines) as dispatcher
`handles` + `cg_mod_chr_round_builtin`, same shape as rounds 54-63.
In `cg_expr_inner` the run is replaced by a single arm placed
exactly where `mod` was.

The 3 arms:

- `mod` (24 body lines) — a Dyn dividend is unpacked by kind with
  the error DEFERRED (flag in rax, like the division operand);
  Harbour evaluates both arguments before validating the first
  one's type. Packs `10 | length<<16` into rax, spills the first
  operand, evaluates the second with `cg_f64_operand`, then
  `test %rax, %rax` / `jne hbc_type_error` / `call hbc_math_mod`.
- `chr` (7 body lines) — an F64 argument loads through
  `cg_f64_load` + `cvttsd2si`; anything else through `cg_expr`;
  then `mov %rax, %rdi` / `call hbc_chr`.
- `round` (61 body lines) — Clean-room Round: the helper returns
  the f64 pair convention (xmm0 = value, rdi = packed dec |
  length<<16). Every argument is checked with `round_lowering_gap`
  first (panic on a gap: a checker bug, never user input that
  compiled). Fewer than two args or a statically non-numeric
  evaluated arg emits a runtime "Argument error" throw through
  `hbc_round_arg_error` after evaluating every argument in order
  via `cg_round_discard_arg`; extras beyond the second argument are
  evaluated for their effects and discarded the same way, before
  the Dyn tag check. Valid path: Dyn first arg via `cg_div_operand`,
  else `cg_f64_operand`; second arg via `cg_f64_load` +
  `cvttsd2siq` if F64, else `cg_expr`; then `test %rax, %rax` /
  `jne hbc_type_error` / `call hbc_round`.

`src/hbc.rs`: 33,842 -> **33,746 lines** (-96 net: 98 lines out, 1
`mod` line + 1 dispatcher arm in).

## Separability audit (before touching anything)

- Run contiguous, so one dispatch arm placed where `mod` stood
  preserves `match` order exactly.
- No builtin name of the run appears in any other top-level arm
  guard of `cg_expr_inner` (checked by program over the 151
  top-level arms of the function, `cg_expr_inner` lines 15394-20246;
  each of the 3 names hits exactly one guard, all inside the span).
- The nine earlier dispatcher `handles` disjunctions
  (`cg_str_builtins`, `cg_char_builtins`, `cg_bin_builtins`,
  `cg_str_transform_builtins`, `cg_num_at_builtins`,
  `cg_strtran_space_builtins`, `cg_pad_val_builtins`,
  `cg_array_builtins`, `cg_date_math_builtins`) do not include any
  of these names.
- The single `return;` in the span (round arm, line 17631, fewer
  than two args or a statically non-numeric evaluated arg) now
  returns from the dispatcher instead of from `cg_expr_inner`;
  equivalent because the match is the last statement of
  `cg_expr_inner` (its closing `}` at line 20245 is immediately
  followed by the function's `}` at 20246), same argument as the
  `val` arm in round 61 and the five `return;` in round 62.
  Verified by reading the tail of the function, not assumed. No
  `break`/`continue` in the span.
- Free identifiers: `cg_div_operand`, `cg_expr`, `cg_f64_load`,
  `cg_f64_operand`, `cg_round_discard_arg`, `expr_ty`,
  `is_builtin`, `round_lowering_gap` (all via `super::`), and the
  AST/codegen types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim check: rebuilding the arms from the dispatcher reproduces
  the original span with **0 lines different** (round-trip through
  the move script's own parser, asserted before writing anything).

Mechanical changes, all forced by the move: each arm
`Expr::Call(id,args) if <guard> => { ... }` becomes a branch
`if <guard> { ... }` / `} else if <guard> { ... }` of one if/else
chain; bodies stay byte-identical (12-space indent kept). No guard
was parenthesised, so no `unused_parens` tweak was needed (unlike
round 55), and every chain line is on its own line with its own
trailing newline (round-60 lesson).

## Assembler gate: PASS, 387/387

Sample (`/tmp/gate64.sh`, 4 workers): 30 first `pos2` rows + all 354
`tests/` `.prg` mentioning one of the 3 names as a word
(case-insensitive: Harbour identifiers are) + t1523/t1534/t1711.
`.s` byte-for-byte, rc and stderr identical (324 `.s` per side; the
other 63 are expected compile rejections; `*.stdout` excluded as in
round 34, the compiler stdout embeds the output-dir path; a `.s`
absent on both sides counts as identical, round-56 lesson). Before
binary `475c6634...` (post-round-63, tree intact, saved at
`~/workspace/hr-before-r64/hbc`); after binary `54522d6c...`.
`atokens_spec_adapted.prg` is in this sample (it mentions `round`);
its `.s` is 24,272,980 bytes, identical on both sides, rc 0/0,
stderr empty — the same pre-existing symmetric slowness as rounds
57, 58 and 60 (~9-13 min per binary); gate total ~11 min with 4
workers.

Incident, honestly reported: a runtime restart wiped `/tmp` about
10 minutes into the first gate run, killing it with no result and
deleting the gate script, the sample lists and both output
directories. Nothing in the repo tree was affected: `hbc.rs` was
re-checked at 33,746 lines, the after binary still sha256
`54522d6c...`, the before binary at `~/workspace/hr-before-r64/hbc`
still `475c6634...`. The gate inputs and script were recreated from
the same pattern (same 387-program sample: 30 pos2 + 354 name
matches + t1523/t1534/t1711) and the gate re-ran clean. No reported
figure depends on the lost run. Lesson, same as rounds 47 and 62:
keep gate inputs and the before binary in the persistent workspace,
not only in `/tmp`; the before binary already was.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m32s, **9 warnings** (no change).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- Manifiesto completo `--instrument`: **1993/1993**, header
  `instrument true`, auditoría fila a fila (1993 data rows, all
  `pass=true`, in `gen/linux-full-instrument-r64/results.tsv`);
  hello, t1523, t1534, t1711 `exact channels`.
- Manifiesto normal (`--normal`, header `instrument false`
  verificado): **1992/1993**; único fallo
  `tests/t230_registry_guard.prg`, el guard solo-instrumento
  conocido -- no es regresión, no se tocó.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 54 new notes +
39 new modules** (102 entries in `git status`, 92 untracked + 10
modified; `git diff --stat` reads 3,999 insertions / 22,525
deletions, diff-alignment noise as in rounds 48-49 -- the real
figure is `hbc.rs` 52,081 (HEAD) -> 33,746). Remote still at
`69fc839` (Win64 ABI, verified in round 59); no rebase or merge, as
instructed. README and `docs/BASELINE-2026-11-13.md` untouched. No
commit, no push.

## Next candidates

The arm right after this run is `len` (lines 17565-17736, 172
lines, many nested matches and `return;` paths) -- a giant on its
own, not a small single-purpose run; it needs its own study, no
forcing. After it come `hb_hkeys` and the following arms. Then the
big arms (`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236,
`hb_threadstart` 246, generic `Call` 385, `Bin` 263), each with its
own study, no forcing.
