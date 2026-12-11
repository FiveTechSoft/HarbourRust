# Split of the hash arms of `cg_expr_inner` (2026-12-08)

The contiguous hash arm run of `cg_expr_inner`, right after the
round-65 `len` arm, was separable whole and moved to a new module
`src/cg_hash_builtins.rs` (117 lines) as dispatcher `handles` +
`cg_hash_builtin`, same shape as rounds 54-65. In `cg_expr_inner` the
run is replaced by a single arm placed exactly where `hb_hkeys`
stood. `hbc.rs`: **33,576 -> 33,503 lines** (-73 net).

The run (old `hbc.rs` lines 17567-17641, 75 lines, 4 arms, 4 names):

- `hb_hkeys` (11 lines): the helper copies every key into a NEW
  array the caller owns; the hash slot goes by address and is never
  mutated; `hbc_hkeys` or `hbc_hkeys_dyn` under
  `HASH_I64_LITERAL`.
- `hb_hhaskey` (24 lines): the key evaluates first (borrowed), then
  the hash slot goes by address; returns rax = 1/0. An owned key
  temporary is freed right after the call (leak fixed in iteration
  52; t544).
- `hb_hpos` (24 lines): same key-first pattern; returns the 1-based
  live position or 0 (hk162/hk163); owned key temporary freed right
  after the call.
- `hb_hcasematch` (16 lines): default dialect preserves the old
  emission exactly; under `hash_case_logical_profile()` with 2 args
  the new flag and old result are kept across a possible allocation
  via `hbc_hsetcasematch`, otherwise the flag is just read.

## Separability audit (before touching anything)

- The run is contiguous, so one dispatch arm placed where `hb_hkeys`
  stood preserves match order exactly.
- No builtin name of the run appears in any other top-level arm guard
  of `cg_expr_inner` (checked by program over the 106 top-level
  arms; each name hits exactly one guard, inside the span, and has no
  other occurrence anywhere in the function). The eleven earlier
  dispatcher `handles` disjunctions do not include any of these
  names.
- Free identifiers: `cg_hash_key`, `cg_value`, `expr_ty`,
  `is_builtin`, `hash_case_logical_profile` (all via `super::`), the
  `HASH_I64_LITERAL` thread-local (via `super::`, same pattern as
  `BLOCK_CAPTURES` in round 61), and the AST/codegen types `CgLocal`,
  `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim: reconstructing the arms from the dispatcher reproduces
  the original span with **0 lines different** (75 lines; the check
  ran before anything was written).
- No `return`/`break`/`continue` in the span.

Not moved, deliberately: the big `hb_threadstart` arm (246 lines)
follows immediately (now line 17569) and is a study of its own; the
other `hb_h*` arms (`hb_hscan`, `hb_hkeyat`, `hb_hvalueat`,
`hb_hget`, `hb_hgetdef`, `hb_hsetdef`, `hb_hclone`, `hb_hvalues`)
are separate arms much later in `cg_expr_inner` (old lines 18426+,
now `hb_hscan` at 18353), not part of this run.

Mechanical changes, all forced by the move: each arm
`Expr::Call(id, args) if <guard> => { ... }` becomes a branch
`if <guard> { ... }` / `} else if <guard> { ... }` of one if/else
chain; bodies stay byte-identical (12-space indent kept). No guard
was parenthesised, so no `unused_parens` tweak was needed (unlike
round 55), and every chain line is on its own line with its own
trailing newline (round-60 lesson). One incident in the move script
itself: the inverse-check regex used `\)` instead of `\}` and failed
on the first `} else if` chain line; the script had written nothing
yet, the regex was fixed, and the move re-ran clean.

## Assembler-identity gate: PASS, 188/188

Sample (`~/workspace/hr-gate66/`, 4 workers, gate inputs and both
output directories in the persistent workspace per the round-64
lesson): 30 first `pos2` + the 155 `.prg` of `tests/` that mention
one of the 4 names as a word (case-insensitive) + t1523/t1534/t1711.
`.s` byte for byte, rc and stderr identical (154 `.s` per side; the
other 34 are expected compile rejections; `*.stdout` excluded as in
round 34). Before binary `3efdef49...` (post-round-65, saved at
`~/workspace/hr-before-r66/hbc` -- same sha as the round-65 after
binary, confirming the tree was untouched); after binary
`b93a1962...`. `atokens_spec_adapted.prg` is not in this sample
(mentions none of the 4 names), so the gate took only ~8 s.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m31s, **9 warnings** (no change).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes), compiled and run directly with the new
  binary (linked with `gcc -nostdlib`, since the emitted `.s`
  defines its own `_start`).
- Manifiesto completo `--instrument`: **1993/1993**, header
  `instrument true`, auditoría fila a fila (1993 data rows, all
  `pass=true`, in `gen/linux-full-instrument-r66/results.tsv`);
  hello, t1523, t1534, t1711 `exact channels`.
- Manifiesto normal (`--normal`, header `instrument false`
  verificado): **1992/1993**; único fallo
  `tests/t230_registry_guard.prg`, el guard solo-instrumento
  conocido -- no es regresión, no se tocó.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 56 new notes +
41 new modules** (106 entries in `git status`, 96 untracked + 10
modified; `git diff --stat` reads 4,003 insertions / 22,772
deletions, diff-alignment noise as in rounds 48-49 -- the real
figure is `hbc.rs` 52,081 (HEAD) -> 33,503). Remote still at
`69fc839` (Win64 ABI, verified by fetch in round 65); no rebase or
merge, as instructed. README and `docs/BASELINE-2026-11-13.md`
untouched. No commit, no push.

## Next candidates

The arm right after this run is `hb_threadstart` (line 17569, 246
lines) -- a giant on its own, needs its own study, no forcing.
After that, the remaining `hb_h*` arms (`hb_hscan`, `hb_hkeyat`,
`hb_hvalueat`, `hb_hget`, `hb_hgetdef`, `hb_hsetdef`, `hb_hclone`,
`hb_hvalues`, now from line 18353), then the big arms
(`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236, `Call`
genérico 385, `Bin` 263), each with its own study, no forcing.
