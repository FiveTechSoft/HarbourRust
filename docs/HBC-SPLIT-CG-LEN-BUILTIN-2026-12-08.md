# Split of the `len` arm of `cg_expr_inner` (2026-12-08)

The `len` arm of `cg_expr_inner` -- a giant on its own, not a small
single-purpose run -- was separable whole and moved to a new module
`src/cg_len_builtins.rs` (226 lines) as dispatcher `handles` +
`cg_len_builtin`, same shape as rounds 54-64. In `cg_expr_inner` the
arm is replaced by a single arm placed exactly where `len` stood.
`hbc.rs`: **33,746 -> 33,576 lines** (-170 net).

The arm (old `hbc.rs` lines 17565-17736, 172 lines, 1 arm, 1 name):
a `return;` for each fast path -- shared-local literal (DECIMAL
profile, literal array length as an immediate), shared-local Dyn
cell (tag dispatch on the value pair, with `dyn_expr_owned` release),
string (the value pair's len half, freeing an owned StrOwn
temporary), fresh empty array (header-only allocation, freed here
before a later argument/item can throw) -- and a nested
`match &args[0]` for the rest: `__enumbase` send (element count
through the borrowed base pair, tags 18/19), variable (all
array/hash/ref types plus the Dyn runtime tag dispatch over tags
2/4/8/16/18/19, with module-static shared roots via
`module_static::storage`), hash index (tag dispatch on the borrowed
cell), and one/two/three-level array indexing (each with bounds
checks and the null-child "Argument error: LEN" failure mode).

## Separability audit (before touching anything)

- The arm is a single contiguous arm, so one dispatch arm placed
  where `len` stood preserves match order exactly.
- No builtin name of the run appears in any other top-level arm guard
  of `cg_expr_inner` (checked by program over the 149 top-level
  arms; `"len"` hits exactly one guard, this one). The ten earlier
  dispatcher `handles` disjunctions do not include `"len"`.
- Free identifiers: `cg_data_value`, `cg_dyn_stack_release`,
  `cg_expr`, `cg_sarr_root`, `cg_value`, `dyn_expr_owned`, `expr_ty`,
  `fresh_lbl`, `is_builtin`, `is_sarr` (all via `super::`), the
  sibling modules `cell_len`, `method_arrays`, `module_static`,
  `optional_empty`, `shared_local`, `vas` (via `super::`, same pattern
  as `timestamp` in round 61), the `CUR_FN`,
  `DECIMAL_LOCAL_PROFILE`, `ENUM_ARRBASE_USED`, `ENUM_VALUE_EMIT`,
  `MACRO_CONTEXT` thread-locals (via `super::`, same pattern as
  `BLOCK_CAPTURES` in round 61), and the AST/codegen types `CgLocal`,
  `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim: reconstructing the arm body from the dispatcher
  reproduces the original span with **0 lines different** (170 body
  lines; the check ran before anything was written).
- No `break`/`continue` in the span; six `return;` sites, see below.

## Documented nuance

The six `return;` sites in the span (shared-local literal,
shared-local Dyn cell, string, fresh empty array, shared Dyn
indexed cell, DArrRef2 indexed cell) now return from the dispatcher
instead of from `cg_expr_inner`; equivalent because the match is the
last statement of `cg_expr_inner` (its closing `}` is immediately
followed by the function's `}`, lines 20148-20149), same argument as
the `val` arm in round 61 and the five returns in round 62. Verified
by reading the function tail, not assumed.

Mechanical changes, all forced by the move: the arm
`Expr::Call(id,args) if <guard> => { ... }` becomes a branch
`if <guard> { ... }` of one if/else chain with a single branch; the
body stays byte-identical (12-space indent kept). No guard was
parenthesised, so no `unused_parens` tweak was needed (unlike round
55), and every chain line is on its own line with its own trailing
newline (round-60 lesson).

## Assembler-identity gate: PASS, 885/885

Sample (`~/workspace/hr-gate65/`, 4 workers, gate inputs and both
output directories in the persistent workspace per the round-64
lesson): 30 first `pos2` + the 852 `.prg` of `tests/` that mention
`len` as a word (case-insensitive) + t1523/t1534/t1711 -- the largest
sample yet, because `len` is everywhere. `.s` byte for byte, rc and
stderr identical (714 `.s` per side; the other 171 are expected
compile rejections; `*.stdout` excluded as in round 34). Before
binary `54522d6c...` (post-round-64, tree intact, saved at
`~/workspace/hr-before-r65/hbc` -- same sha as the round-64 after
binary, confirming the tree was untouched); after binary
`3efdef49...`. `atokens_spec_adapted.prg` is in this sample (it
mentions `len`); its `.s` is 24,272,980 bytes, identical on both
sides, rc 0/0, stderr empty -- the same pre-existing symmetric
slowness as rounds 57, 58, 60 and 64 (~9-13 min per binary); gate
total ~11.5 min with 4 workers.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m34s, **9 warnings** (no change).
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes) in normal and `--instrument` modes.
- Manifiesto completo `--instrument`: **1993/1993**, header
  `instrument true`, auditoría fila a fila (1993 data rows, all
  `pass=true`, in `gen/linux-full-instrument-r65/results.tsv`);
  hello, t1523, t1534, t1711 `exact channels`.
- Manifiesto normal (`--normal`, header `instrument false`
  verificado): **1992/1993**; único fallo
  `tests/t230_registry_guard.prg`, el guard solo-instrumento
  conocido -- no es regresión, no se tocó.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 55 new notes +
40 new modules** (105 entries in `git status`, 95 untracked + 10
modified; `git diff --stat` reads 4,001 insertions / 22,697
deletions, diff-alignment noise as in rounds 48-49 -- the real
figure is `hbc.rs` 52,081 (HEAD) -> 33,576). Remote still at
`69fc839` (Win64 ABI, verified in round 59); no rebase or merge, as
instructed. README and `docs/BASELINE-2026-11-13.md` untouched. No
commit, no push.

## Next candidates

The arm right after this run is `hb_hkeys` (line 17737), then the
following arms, and later the big arms (`Expr::Send` 312, `valtype`
331, `Call` dbf-result 236, `hb_threadstart` 246, `Call` genérico
385, `Bin` 263), each with its own study, no forcing.
