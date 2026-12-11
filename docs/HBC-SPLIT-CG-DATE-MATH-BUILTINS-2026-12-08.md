# HBC split, round 63: date/math arms of `cg_expr_inner` (2026-12-08)

Thirty-ninth split of `src/hbc.rs`, same method as rounds 14-62:
move one small, self-contained cluster to a new module, with an
assembler-identity gate comparing generated `.s` byte-for-byte
before/after on a sample weighted to the moved code, plus build,
`cargo test`, hello, t1711, label audit and both full manifests.

## What moved

The contiguous date/math arm run of `cg_expr_inner`, right after the
round-62 aclone/atail/asort run: old `hbc.rs` lines 17561-17628
(68 lines, 6 arms, 11 builtin names), moved to a new module
`src/cg_date_math_builtins.rs` (107 lines) as dispatcher `handles` +
`cg_date_math_builtin`, same shape as rounds 54-62. In `cg_expr_inner`
the run is replaced by a single arm placed exactly where `day` was.

The 6 arms:

- `day`/`month`/`dow` — one `cg_value` + `call hbc_<name>`, `xor %edx, %edx`.
- `cdow`/`cmonth` — one `cg_value` + `call hbc_<name>` + `hbc_strcpy`.
- `dtoc` — one `cg_value` + `call hbc_dtoc`.
- `sqrt`/`exp`/`log` — one `cg_f64_operand` + `call hbc_math_<name>`.
- `tone` — `cg_f64_operand` of `args[1]` + `call hbc_tone_linux`.
- `hb_idlesleep` (the long one, ~37 lines) — `None` => zeroed xmm0;
  an owned Dyn temporary unpacks by kind (float pair through
  `hbc_float_unpack`, int tags convert, NIL/other tags default to 0
  like `hb_parnd`) and is released by the standard full-kind protocol
  (`hbc_float_release`, `hbc_freestr` for tag-4 strings, `hbc_dfree`
  for tag-8 owned Dyn arrays, `hrobj_release` for tag-13 objects when
  classes are in the program); a borrowed Dyn unpacks the same way
  without release; anything else feeds `cg_f64_operand` directly.
  Ends with `call hbc_idlesleep`, `mov $1, %eax`, `xor %edx, %edx`.

`src/hbc.rs`: 33,908 -> **33,842 lines** (-66 net: 68 lines out, 1
`mod` line + 1 dispatcher arm in).

## Separability audit (before touching anything)

- Run contiguous, so one dispatch arm placed where `day` stood
  preserves `match` order exactly.
- No builtin name of the run appears in any other top-level arm
  guard of `cg_expr_inner` (checked by program over the 156
  top-level arms of the function, `cg_expr_inner` lines 15393-20312;
  each of the 11 names hits exactly one guard, all inside the span).
- The eight earlier dispatcher `handles` disjunctions
  (`cg_str_builtins`, `cg_char_builtins`, `cg_bin_builtins`,
  `cg_str_transform_builtins`, `cg_num_at_builtins`,
  `cg_strtran_space_builtins`, `cg_pad_val_builtins`,
  `cg_array_builtins`) do not include any of these names.
- No `return`/`break`/`continue` in the span, so no
  dispatcher-return equivalence argument is needed (unlike the `val`
  arm in round 61 and the 5 `return;` in round 62).
- Free identifiers: `cg_value`, `cg_f64_operand`, `expr_ty`,
  `dyn_expr_owned`, `fresh_lbl`, `is_builtin` (all via `super::`),
  the `CLASSES` thread-local (via `super::`, same pattern as
  `BLOCK_CAPTURES` in round 61 and `SCOPES` in round 44), and the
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
trailing newline (round 60 lesson). The one-line `hb_at` arm of
round 58 showed the self-closing one-liner bug is avoided the same
way; no arm in this run is a one-liner.

## Assembler gate: PASS, 115/115

Sample (`/tmp/gate63.sh`, 4 workers): 30 first `pos2` rows + all 82
`tests/` `.prg` mentioning one of the 11 names as a word
(case-insensitive: Harbour identifiers are) + t1523/t1534/t1711.
`.s` byte-for-byte, rc and stderr identical (95 `.s` per side; the
other 20 are expected compile rejections; `*.stdout` excluded as in
round 34, the compiler stdout embeds the output-dir path; a `.s`
absent on both sides counts as identical, round-56 lesson). Before
binary `99ba9b8f...` (post-round-62, tree intact); after binary
`475c6634...`. The "before" tree was reconstructed mechanically in
`~/workspace/hr-before-r63` by reversing the move with an inverse
script (span rebuilt from the new module, `mod` line removed,
module file deleted); its binary sha256 is exactly the recorded
post-round-62 binary `99ba9b8f079b69a4ffa375762596f145505784d8c7421512bf953c183f2441de`,
so the reconstruction is exact. `atokens_spec_adapted.prg` is not in
this sample (it mentions none of the 11 names), so the gate took
~18 s.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m30s, **9 warnings** (no change).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact, compiled and run directly with the new binary.
- Manifiesto completo `--instrument`: **1993/1993**, header
  `instrument true`, auditoría fila a fila 1993/1993 `pass true`
  (`gen/linux-full-instrument-r63/`); hello, t1523, t1534, t1711
  `exact channels`.
- Manifiesto normal (`--normal`, header `instrument false`
  verificado): **1992/1993**; único fallo `tests/t230_registry_guard.prg`,
  el guard solo-instrumento conocido -- no es regresión, no se tocó.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 53 new notes +
38 new modules** (101 entries in `git status`; `git diff --stat`
reads 3,997 insertions / 22,427 deletions, diff-alignment noise
as in rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
33,842). Remote still at `69fc839` (Win64 ABI, verified in round
59); no rebase or merge, as instructed. README and
`docs/BASELINE-2026-11-13.md` untouched. No commit, no push.

## Next candidates

The arms right after this run -- `mod`, `chr`, `round`, ... -- then
the big arms (`Expr::Send` 312, `valtype` 331, `Call` dbf-result
236, `hb_threadstart` 246, generic `Call` 385, `Bin` 263), each with
its own study, no forcing.
