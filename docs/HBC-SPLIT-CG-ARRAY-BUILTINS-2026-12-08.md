# HBC-SPLIT-CG-ARRAY-BUILTINS-2026-12-08

Round 62 (2026-12-08). Local, uncommitted, unpushed. Next step of the
`src/hbc.rs` split (rounds 14-61), same method: move one contiguous,
cleanly separable cluster to a new module, verify with a byte-for-byte
assembler-identity gate plus build, `cargo test`, hello, t1711, label
audit and both full manifests.

## What moved

The contiguous aclone/atail/asort arm run of `cg_expr_inner`, right
after the round-61 pad/val run: old `hbc.rs` lines 17559-17668 (110
lines, 3 arms, 3 builtin names), moved to a new module
`src/cg_array_builtins.rs` (162 lines) as dispatcher `handles` +
`cg_array_builtin`, same shape as rounds 54-61. In `cg_expr_inner`
the run is replaced by a single arm placed exactly where `aclone` was.

- `aclone` (14 lines): shared-local literal via
  `shared_local::emit_literal`, indexed shared cell via
  `cg_sarr_index` + `hbc_sarr_clone`, Dyn shared root via
  `cg_sarr_root` + `hbc_sarr_clone` (module-static slot or
  `-(%rbp)`), otherwise `hbc_aclone_s`/`hbc_aclone_i` on the flat
  array.
- `atail` (30 lines): indexed shared cell (same `cg_sarr_index`
  shape, last element load + `cg_dyn_clone_if_str`), Dyn shared
  root (same shape, `cg_sarr_root` to `%r11`), `Ty::DArrS` via
  `hbc_strcpy`, otherwise the flat element load with
  `cg_dyn_clone_if_str` (floats and strings are cloned so the
  consumer owns its copy while the cell keeps its own).
- `asort` (66 lines): non-array/NIL guard emits the runtime NIL
  pair after discarding every argument for effects; Dyn shared
  root via `cg_sarr_root` + `hbc_asort_flat_shared` /
  `hbc_asort_callback_shared` (block in `%r8`, captures get the
  owner's `%rbp` in `%r10`); 4-arg block sort via `hbc_asort_b`
  (cells, clamped start/count, block pointer, element family in
  `%r9`); otherwise `hbc_asort_s`/`hbc_asort_i` with start/count on
  the stack.

`hbc.rs`: 34,016 -> 33,908 lines (-108 net). Only `hbc.rs` changes
in this round (1 `mod` line + the dispatch arm); the new module is
the only other file added.

## Separability audit (before touching anything)

- The run is contiguous, so one dispatch arm placed where `aclone`
  stood preserves match order exactly.
- No builtin name of the run appears in any other top-level arm
  guard of `cg_expr_inner` (checked by program over the 158
  top-level arms of the function). The only other hits of
  `"atail"`/`"asort"` inside the function are nested checks inside
  other arm bodies or the nested valtype match at lines 16315,
  16553, 16579, 17839 -- 12-16 space indent, not top-level guards,
  so they cannot affect match order. `"aclone"` has no other hit in
  the function at all. The seven earlier dispatcher `handles`
  disjunctions do not include any of these names.
- Free identifiers: `cg_dyn_clone_if_str`, `cg_expr`,
  `cg_sarr_index`, `cg_sarr_root`, `cg_val_discard_arg`, `expr_ty`,
  `fresh_lbl`, `is_builtin` (all via `super::`), the
  `BLOCK_CAPTURES` and `CUR_FN` thread-locals (via `super::`, same
  pattern as SCOPES in round 44 and `BLOCK_CAPTURES` in round 61),
  the sibling modules `module_static` and `shared_local` (via
  `super::`, same pattern as `timestamp` in round 61) and the
  AST/codegen types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- The five `return;` sites in the run (aclone literal, aclone
  indexed cell, aclone Dyn root, atail indexed cell, asort
  non-array guard) return from this dispatcher instead of from
  `cg_expr_inner`; that is equivalent because the match is the last
  statement of `cg_expr_inner` (its closing `}` is immediately
  followed by the function's closing `}`, lines ~20425-20426), so
  the arm body ends, the match ends and the function ends either
  way -- same argument as the `val` arm in round 61 (and the `Bin`
  arm of the same function already uses `return;` the same way).
- Verbatim check: rebuilding the arms from the dispatcher
  reproduces the original span with 0 lines different.
- No guard was parenthesised, so no `unused_parens` tweak was
  needed (unlike round 55), and every chain line is on its own line
  with its own trailing newline (round-60 lesson). The three arms
  are all multi-line blocks, so the round-54/57 self-closing
  one-liner bug does not apply here.

## Incidents (honest)

1. The first build after the move gave 10 warnings instead of 9:
   `unused import: cg_value` -- the span never calls `cg_value`,
   it was in the import list by mistake. Removed from the `use`
   and from the header comment; warnings back to 9. (The audit
   script's free-identifier list was written from the header
   draft, not from the span; the build caught it.)
2. `/tmp` was wiped by a runtime restart between the audit and the
   gate, so `/tmp/gate61.sh` (the script to adapt) was gone. The
   gate script was rewritten from the round-61 pattern recorded in
   this note series; no figures depend on the lost file.

## Assembler gate: PASS, 172/172

Sample (`/tmp/gate62.sh`, 4 workers): 30 first `pos2` rows + all 139
`tests/` `.prg` mentioning one of the 3 names as a word
(case-insensitive: Harbour identifiers are) + t1523/t1534/t1711.
`.s` byte-for-byte, rc and stderr identical (149 `.s` pairs per
side; the other 23 are expected compile rejections; `*.stdout`
excluded as in round 34, the compiler stdout embeds the output-dir
path; a `.s` absent on both sides counts as identical, round-56
lesson). Before binary `771deff1...` (post-round-61, tree intact:
copied from the current tree before the move, sha256 matches the
post-round-61 binary recorded in round 61); after binary
`99ba9b8f...`. The slow `atokens_spec_adapted.prg` is not in this
sample (it mentions none of the 3 names), so the gate took ~11 s.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in ~1m30s, **9 warnings** (no change
  after the import fix); `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- Manifiesto completo `--instrument`: **1993/1993**, header
  `instrument true`, auditado fila a fila
  (`gen/linux-full-instrument-r62/`).
- Manifiesto normal (`--normal`, header `instrument false`
  verificado): **1992/1993**; único fallo
  `tests/t230_registry_guard.prg`, el guard solo-instrumento
  conocido -- not a regression, not touched.
- hello byte-exacto (50 bytes, stderr vacío, rc 0) and t1711
  byte-exacto in `--instrument`; hello, t1523, t1534, t1711 `exact
  channels` in both manifests.

## Accumulated patch state

On local HEAD `45f6b8ca`, uncommitted: 10 modified files + 52 new
notes + 37 new modules (99 entries in `git status`). `git diff
--stat` reads 3,968 insertions / 22,332 deletions, diff-alignment
noise as in rounds 48-49; the real figure is `hbc.rs` 52,081 (HEAD)
-> 33,908 lines. Remote is `69fc839` (Win64 ABI, verified in round
59); no rebase done. README and `docs/BASELINE-2026-11-13.md`
untouched. No commit, no push.

## Next candidates

Arms right after this run in `cg_expr_inner`: the day/month/dow,
cdow/cmonth, dtoc, sqrt/exp/log, tone, hb_idlesleep family (small
single-purpose arms, same dispatcher shape), then the big arms
(`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236,
`hb_threadstart` 246, generic `Call` 385, `Bin` 263), each with its
own study, no forcing.
