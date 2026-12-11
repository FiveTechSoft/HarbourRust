# HBC-SPLIT-CG-STRTRAN-SPACE-BUILTINS-2026-12-08

Round 60 (2026-12-08). Local, uncommitted, unpushed. Next step of the
`src/hbc.rs` split (rounds 14-59), same method: move one contiguous,
cleanly separable cluster to a new module, verify with a byte-for-byte
assembler-identity gate plus build, `cargo test`, hello, t1711, label
audit and both full manifests.

## What moved

The contiguous strtran/space arm run of `cg_expr_inner`, right after
the round-58 num/at run: old `hbc.rs` lines 17507-17540 (34 lines,
2 arms, 2 distinct builtin names), moved to a new module
`src/cg_strtran_space_builtins.rs` (71 lines) as dispatcher
`handles` + `cg_strtran_space_builtin`, same shape as rounds 54-58. In `cg_expr_inner` the run is replaced by
a single arm placed exactly where `strtran` was.

- `strtran` (27 lines): snapshots earlier borrowed strings before
  later effects (owned temporaries stay live), evaluates up to 5
  arguments into a 96-byte stack frame, calls `hbc_strtran` or
  `hbc_strtran_limit`, releases snapshots.
- `space` (7 lines): `Ty::F64` count via `cg_f64_operand` +
  `hbc_space_count_f64`, otherwise `cg_expr`, then `hbc_space`.

`hbc.rs`: 34,200 -> 34,168 lines (-32 net). Only `hbc.rs` changes
in this round (1 `mod` line + the dispatch arm); the new module is
the only other file added.

## Separability audit (before touching anything)

- No `return` / `break` / `continue` in the span (checked by program).
- Neither name appears in any other arm guard of `cg_expr_inner`
  (checked by program: within the function, `is_builtin(id,"strtran")`
  and `is_builtin(id,"space")` hit exactly once each, the two guard
  lines themselves; the other hits in `hbc.rs` are in other functions,
  not guards of this match). The five earlier dispatcher `handles`
  disjunctions do not include them.
- The run is contiguous, so one dispatch arm placed where `strtran`
  stood preserves match order exactly.
- Free identifiers: `cg_value`, `cg_expr`, `cg_f64_operand`,
  `expr_ty`, `expr_has_call`, `is_builtin` (all via `super::`) and
  the AST/codegen types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim check: rebuilding the arms from the dispatcher reproduces
  the original span with 0 lines different.

## Incidents (honest)

1. The first version of the move script built the if/else chain from
   strings without trailing newlines, so the `if strtran {`, the
   `} else if space {` and the final `}` lines were joined onto the
   following body lines in the new module (`if ... {  // Snapshot...`,
   `} else if ... {  if expr_ty...`, `}}` at the end). It compiled
   and behaved identically (Rust ignores the line joins), but the
   file was cosmetically wrong and the reverse script's line-count
   assert caught it. Fixed by splitting the three joined lines;
   the module is now 71 lines with the chain on its own lines.
   Lesson: appended chain lines need their own trailing newlines;
   assert the module's chain shape before building.
2. The reverse script (for the "before" tree) initially counted the
   function's closing `}` as part of the chain (34 lines, not 33);
   fixed to take exactly 33 chain lines plus the fn close.
3. The "before" scratch rebuild is exact: its binary sha256
   (`29e1158c...`) matches the post-round-58 binary, so the
   reconstruction is byte-identical to the pre-round tree.

## Assembler gate: PASS, 146/146

Sample (`/tmp/gate60.sh`, 4 workers): 30 first `pos2` rows + all 113
`tests/` `.prg` mentioning `strtran` or `space` as a word +
t1523/t1534/t1711. `.s` byte-for-byte, rc and stderr identical
(110 `.s` pairs per side; the other 36 are expected compile
rejections; `*.stdout` excluded as in round 34, the compiler stdout
embeds the output-dir path). Before binary `29e1158c...` (identical
to post-round-58: tree intact); after binary `1fc6b594...` (differs
from the first post-move build `3b4d9a9c...` only because the
joined-lines fix changed embedded Rust line numbers in the new
module, same pattern as rounds 48-49).

The slow program again: `tests/atokens-bb/programs/atokens_spec_adapted.prg`
(632 KB / 20,121 lines, mentions `space` 35 times) took ~9-13 min per
binary; gate total ~11 min with 4 workers. Its `.s` (24,272,980 bytes)
is identical on both sides, rc 0/0, stderr empty -- pre-existing
symmetric slowness, not a regression.

## General verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m29s, 9 warnings (unchanged).
- `cargo test --release`: 142/142.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543 occurrences).
- Full manifest `--instrument`: 1993/1993, header `instrument true`,
  row audit 1993/1993 `pass true` (`gen/linux-full-instrument-r60/`).
- Full manifest normal (`--normal`, header `instrument false`
  verified): 1992/1993; only failure `t230_registry_guard`, the
  known instrument-only guard -- not a regression, not touched.
- hello, t1523, t1534, t1711: `exact channels` in both manifests.

## Accumulated patch state

On local HEAD `45f6b8ca`, uncommitted: 10 modified files + 50 new
notes + 35 new modules (95 entries in `git status`). `git diff --stat`
reads 3,992 insertions / 22,096 deletions, diff-alignment noise as in
rounds 48-49; the real figure is `hbc.rs` 52,081 (HEAD) -> 34,168
lines. Remote is `69fc839` (Win64 ABI, verified in round 59); no
rebase done. README and `docs/BASELINE-2026-11-13.md` untouched.
No commit, no push.

## Next candidates

Arms right after this run in `cg_expr_inner`: the padc/rat/stuff/
isdigit/isalpha/isupper/islower/strzero family arm, `padl`, the two
`val` arms, `padr`, then the `timestamp`/`dtos`/`stod`/`year`/`ascan`
family -- then the big arms (`Expr::Send` 312, `valtype` 331, `Call`
dbf-result 236, `hb_threadstart` 246, generic `Call` 385, `Bin` 263),
each with its own study, no forcing.
