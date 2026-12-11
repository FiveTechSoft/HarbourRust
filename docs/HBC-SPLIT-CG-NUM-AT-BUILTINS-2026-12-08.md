# HBC split: cg_expr_inner num/at arms (round 58, 2026-12-08)

Thirty-fourth split of `src/hbc.rs`, same method as rounds 14-57: move
one small, self-contained cluster to a new module, with an
assembler-identity gate comparing generated `.s` byte-for-byte
before/after, plus build, `cargo test`, hello, t1711, label audit, and
both full manifests.

## What moved

The contiguous run of num/at arms of `cg_expr_inner` right after the
round-57 string-transform run, old `hbc.rs` lines 17481-17563 (83
lines, 5 arms, 5 distinct builtin names), to a new module
`src/cg_num_at_builtins.rs` (130 lines) as dispatcher `handles(id)`
(disjunction of the 5 names) + `cg_num_at_builtin(...)` (one if/else
chain with the arms verbatim). In `cg_expr_inner` the run is replaced
by a single arm placed exactly where `numtoken` stood. `hbc.rs`:
34,281 -> 34,200 lines (-81 net).

The 5 arms, in order:

1. `numtoken` (33 lines: string args snapshotted into owned copies,
   NIL/absent arg is ptr 0 / len 0, `hbc_numtoken_linux`)
2. `hb_at` (one line: `cg_hb_at(...)`)
3. `at` (17 lines: search snapshotted first, text evaluated last and
   borrowed, `hbc_at`)
4. `int` (15 lines: truncation toward zero; Dyn -> `cg_dyn_int_trunc`,
   F64 -> `cvttsd2si`, else identity)
5. `abs` (15 lines: type preserved; F64 clears the sign bit, else
   conditional negate)

Not moved: `is_output_call` (qout family) and the `asc` Dyn/plain
arms right after the run, then `strtran`, `space`, ... -- next
candidates below.

## Separability audit (before touching anything)

- No `return`/`break`/`continue` as code in the span (checked by
  program over the corrected span; comments carry no such words).
- The run is contiguous, so one dispatch arm placed where `numtoken`
  stood preserves match order exactly -- with one difference from
  rounds 54-57: the name `"abs"` DOES appear in one other arm guard
  of `cg_expr_inner`, the Dyn-specific arm at old line 16803
  (`is_builtin(id,"abs") && expr_ty(&args[0],env,sigs)==Ty::Dyn`).
  That arm precedes the run and is strictly more specific, so order
  is unchanged: a Dyn `abs` still hits 16803 first, and no arm
  between 17481 and the old `abs` arm (17549) matches `"abs"`
  (hb_at/at/int guards are name-specific). No arm between 16803 and
  17481 matches any of the 5 names either (checked by program over
  all arm heads in that range -- all name-specific guards -- and the
  four earlier dispatcher `handles` disjunctions do not include
  them). The `"int"` hit at old line 15073 is in `cg_expr`, a
  different function, not `cg_expr_inner`.
- Free identifiers: `cg_value`, `cg_f64_operand`, `cg_dyn_int_trunc`,
  `cg_hb_at`, `expr_ty`, `is_builtin` (all via `super::`) and the
  AST/codegen types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- No guard was parenthesised in match-guard position, so no
  `unused_parens` tweak was needed (unlike round 55).

Mechanical changes, all forced by the move: each arm
`Expr::Call(id,args) if <guard> => { ... }` becomes a branch
`if <guard> { ... }` / `} else if <guard> { ... }` of one if/else
chain; bodies stay byte-identical (12-space indent kept); the
one-line `hb_at` arm stays one line and is NOT self-closed (the
next branch's `} else if` closes it -- same fix as round 54's
`hb_strformat` arm and round 57's Dyn guards).
Verbatim check: rebuilding the arms from the dispatcher reproduces
the original span with 0 lines different.

## Assembler-identity gate: PASS, 189/189

Sample (`/tmp/gate58-list.txt`, script `/tmp/gate58.sh`, serial --
the sample is small once atokens is accounted for, see #3): first
30 `pos2` rows + all 159 `.prg` files under `tests/` whose source
mentions one of the 5 builtin names as a word (case-insensitive) +
t1523/t1534/t1711 (192 before dedup, 189 unique). `.s` byte-for-byte,
rc and stderr identical before/after (167 `.s` pairs; the other 22
are expected compile rejections on both sides; `*.stdout` excluded
as in round 34 -- it embeds the output-dir path). "Missing on both
sides" counts as identical, a `.s` on exactly one side would be a
real diff (round-56 lesson). Before binary
`~/workspace/hr-before-r58/hbc` (sha `83b9308f1e6bed77...`, the
post-round-57 binary: the tree was built before the move, no
reconstruction needed); after binary sha `29e1158c52edecc4...`.

## Incidents (honest)

1. The first span boundary I measured was wrong: I took 17481-17566,
   which includes the first two lines of the following
   `is_output_call` arm (the `abs` arm actually closes at 17563, the
   `is_output_call` arm opens at 17564). Caught by re-reading the
   numbered lines before writing the move script; the script asserts
   the span ends on the arm-closing `}` and the next line is the
   `is_output_call` guard, so the wrong boundary could not have
   slipped through. Corrected span 17481-17563, verbatim check clean.
2. Two harness slips during verification, no figures affected: one
   `hbc` invocation used `--normal`, which is a runner flag, not an
   `hbc` flag (usage error; normal-mode direct checks just omit
   `--instrument`), and one exec forgot the `PATH` export so `rustc`
   was not found when building the manifest runner. Both corrected
   and re-run clean.
3. The slow program, again: `tests/atokens-bb/programs/atokens_spec_adapted.prg`
   (632 KB / 20,121 lines) needed ~13 minutes wall on the before
   binary and a similar time on the after binary; the serial gate
   took ~21 minutes total, almost all of it this one program. Its
   `.s` is 24,272,980 bytes, byte-identical on both sides, rc 0/0,
   stderr empty. Pre-existing symmetric slowness (round 57), not a
   regression. Lesson for future gates with this program in the
   sample: parallelise (round 57) or accept the ~25-minute serial
   cost; do not kill the gate mid-atokens and reuse partial figures.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m31s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- hello byte-exact (50 bytes) and t1711 byte-exact in `--instrument`
  and normal modes; t1523/t1534 rc 0 in `--instrument`.
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1993 rows, all `pass true`;
  `gen/linux-full-instrument-r58/`); hello, t1523, t1534, t1711
  `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`, the
  known instrument-only guard -- not a regression, not touched
  (`gen/linux-full-normal-r58/`).

## Upstream moved again (not rebased)

During this round `origin/main` advanced from `dfe1202` (DEL-1) to
**`69fc839`** ("Win64 ABI fixes: ALIAS() struct-return, 6 symbols,
remove obsolete fieldpos", Antonio Linares, 2026-12-08 17:08 CET).
Three commits now sit ahead of local HEAD `45f6b8ca`: `dfe1202`
(DEL-1), `fd9a909` (inventory test), `69fc839`. The patch was NOT
rebased, as in rounds 40-41. 69fc839's `src/hbc.rs` hunks (2 one-word
changes `hrdbf_app_alias_select` -> `hrdbf_app_alias_enter` in the
DBF put/field arms of `cg_expr_inner`, plus the Windows
blob-embedding tweak dropping the `hrdbf_fieldpos.s` include) do not
overlap the arms moved in this round or any dispatcher run, so the
rebase should stay small -- but the next push must rebase onto
`69fc839` and re-verify the full manifest + DEL-1 suite on the
rebased tree. Verifying 69fc839 itself (Windows-focused: ALIAS()
struct-return, 6 symbols, delete-recall 8/8, index-write 7/7) is a
separate round's job, like round 41 did for DEL-1.

## What remains

- Next candidates in `cg_expr_inner`, same dispatcher shape: the
  arms right after this run -- `strtran`, `space`, ... -- then the
  big arms (`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236,
  `hb_threadstart` 246, generic `Call` 385, `Bin` 263), each with
  its own study, no forcing.
- Accumulated patch (uncommitted, on `45f6b8ca`): **10 modified
  files + 48 notes + 34 new modules**; `git diff --stat` reads
  3,989 insertions / 22,061 deletions, but that is diff-alignment
  noise as in rounds 48-49 -- the real figure is `hbc.rs` 52,081
  (HEAD) -> 34,200 lines. Remote now `69fc839`; no rebase or merge.
  README and `docs/BASELINE-2026-11-13.md` intact. No commit, no
  push.
