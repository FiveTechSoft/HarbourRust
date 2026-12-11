# HBC-SPLIT-CG-PAD-VAL-BUILTINS-2026-12-08

Round 61 (2026-12-08). Local, uncommitted, unpushed. Next step of the
`src/hbc.rs` split (rounds 14-60), same method: move one contiguous,
cleanly separable cluster to a new module, verify with a byte-for-byte
assembler-identity gate plus build, `cargo test`, hello, t1711, label
audit and both full manifests.

## What moved

The contiguous pad/val/date/ascan arm run of `cg_expr_inner`, right
after the round-60 strtran/space run: old `hbc.rs` lines 17557-17710
(154 lines, 9 arms, 24 distinct builtin names counting the 9
timestamp-family names), moved to a new module
`src/cg_pad_val_builtins.rs` (212 lines) as dispatcher `handles` +
`cg_pad_val_builtin`, same shape as rounds 54-60. In `cg_expr_inner`
the run is replaced by a single arm placed exactly where `padc` was.

- `padc`/`rat`/`stuff`/`isdigit`/`isalpha`/`isupper`/`islower`/
  `strzero` (3 lines): one arm delegating to `cg_str_builtin`.
- `padl` (25 lines): source borrows, width borrows (Dyn width via
  `cg_dyn_count_or_zero`, float width truncates toward zero), fill
  borrows; 96-byte save block, calls `hbc_padl`.
- `val`, Dyn guard (8 lines): Dyn string value via `hbc_val`,
  non-string Dyn falls through to `hbc_val_arg_error`.
- `val`, generic (47 lines): clean-room Val with the f64-pair
  convention; no argument or a statically non-string first argument
  emits a runtime "Argument error" throw after every argument was
  evaluated for effects; extras beyond the first are evaluated and
  ignored; includes the `val_lowering_gap` checker-bug panic.
- `timestamp` family (1 line): one-liner delegating to
  `timestamp::emit`.
- `dtos` (5 lines): date to string via `hbc_dtos`, Dyn date is a
  type error.
- `stod`/`hb_stod` (9 lines): string to date via `hbc_stod`.
- `year` (4 lines): date year via `hbc_year`.
- `ascan` (52 lines): array scan; Str/StrOwn target via
  `hbc_ascan_s`, block target with per-element indirect calls
  (captures via `BLOCK_CAPTURES`, 2-parameter blocks get the
  1-based position), otherwise `hbc_ascan`.

`hbc.rs`: 34,168 -> 34,016 lines (-152 net). Only `hbc.rs` changes
in this round (1 `mod` line + the dispatch arm); the new module is
the only other file added. Note: there is no `padr` arm after this
run -- `padr` already has its own arm at old line 16958, before the
runs moved in rounds 54-60.

## Separability audit (before touching anything)

- The run is contiguous, so one dispatch arm placed where `padc`
  stood preserves match order exactly.
- No builtin name of the run appears in any other top-level arm
  guard of `cg_expr_inner` (checked by program over the 77
  top-level arms of the function). The only other
  `timestamp::family` hit inside the function is in the nested
  valtype match at line 16582, not a top-level arm, so it cannot
  affect match order. The six earlier dispatcher `handles`
  disjunctions do not include any of these names.
- Free identifiers: `cg_data_value`, `cg_dyn_count_or_zero`,
  `cg_dyn_stack_release`, `cg_expr`, `cg_str_builtin`,
  `cg_val_discard_arg`, `cg_value`, `expr_ty`, `fresh_lbl`,
  `is_builtin`, `val_lowering_gap` (all via `super::`), the
  `BLOCK_CAPTURES` thread-local (via `super::`, same pattern as
  SCOPES in round 44), the sibling module `timestamp` (via
  `super::`, same pattern as round 53) and the AST/codegen types
  `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- The single `return;` in the run (val generic arm, empty /
  non-stringable first argument) returns from the dispatcher
  instead of from `cg_expr_inner`; that is equivalent because the
  match is the last statement of `cg_expr_inner` (its closing `}`
  is immediately followed by the function's closing `}`), so the
  arm body ends, the match ends and the function ends either way.
  (The `Bin` arm of the same function already uses `return;` the
  same way.)
- Verbatim check: rebuilding the arms from the dispatcher
  reproduces the original span with 0 lines different, except the
  timestamp one-liner, which is split into a chain-open line plus
  its body line (same tokens, whitespace-identical).

## Incidents (honest)

1. The verbatim check's first version advanced its cursor by the
   reconstructed arm length instead of the original segment length,
   so the timestamp one-liner (1 original line vs 3 reconstructed
   lines) made the check compare the wrong lines and fail. The
   script asserts before writing anything, so nothing was written;
   fixed by tracking the original segment length per arm and
   re-run clean.
2. No paren tweak, no self-closing one-liner bug: no guard was
   parenthesised, and the timestamp one-liner was split into a
   chain-open line plus its body line on purpose (round-54/57
   lesson). Every chain line is its own line with its own trailing
   newline (round-60 lesson).
3. The "before" binary was built from the current tree with no
   recompilation needed (`cargo build` finished in 0.04s, fingerprints
   matching the post-round-60 tree); its sha256 is `1fc6b594...`,
   matching the post-round-60 binary recorded in round 60.

## Assembler gate: PASS, 435/435

Sample (`/tmp/gate61.sh`, 4 workers): 30 first `pos2` rows + all 402
`tests/` `.prg` mentioning one of the 24 names as a word
(case-insensitive: Harbour identifiers are) + t1523/t1534/t1711.
`.s` byte-for-byte, rc and stderr identical (332 `.s` pairs per
side; the other 103 are expected compile rejections; `*.stdout`
excluded as in round 34, the compiler stdout embeds the output-dir
path; a `.s` absent on both sides counts as identical, round-56
lesson). Before binary `1fc6b594...` (post-round-60, tree intact);
after binary `771deff1...`. Gate total ~41 s: the slow
`atokens_spec_adapted.prg` is not in this sample (it mentions none
of the 24 names), so no 9-minute program this time.

## General verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m30s, 9 warnings (unchanged).
- `cargo test --release`: 142/142.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- Full manifest `--instrument`: 1993/1993, header `instrument true`,
  row audit 1993/1993 `pass true` (`gen/linux-full-instrument-r61/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): 1992/1993; only failure `t230_registry_guard`, the
  known instrument-only guard -- not a regression, not touched.
- hello, t1523, t1534, t1711: `exact channels` in both manifests.

## Accumulated patch state

On local HEAD `45f6b8ca`, uncommitted: 10 modified files + 51 new
notes + 36 new modules (97 entries in `git status`). `git diff --stat`
reads 3,861 insertions / 22,117 deletions, diff-alignment noise as in
rounds 48-49; the real figure is `hbc.rs` 52,081 (HEAD) -> 34,016
lines. Remote is `69fc839` (Win64 ABI, verified in round 59); no
rebase done. README and `docs/BASELINE-2026-11-13.md` untouched.
No commit, no push.

## Next candidates

Arms right after this run in `cg_expr_inner`: `aclone`, `atail`,
`asort` (array arms with shared-local handling), then the big arms
(`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236,
`hb_threadstart` 246, generic `Call` 385, `Bin` 263), each with its
own study, no forcing.
