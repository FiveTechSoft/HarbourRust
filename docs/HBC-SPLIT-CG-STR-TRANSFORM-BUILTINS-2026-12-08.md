# HBC split: cg_expr_inner string-transform arms (round 57, 2026-12-08)

Thirty-third split of `src/hbc.rs`, same method as rounds 14-56: move
one small, self-contained cluster to a new module, with an
assembler-identity gate comparing generated `.s` byte-for-byte
before/after, plus build, `cargo test`, hello, t1711, label audit, and
both full manifests.

## What moved

The contiguous run of string-transform arms of `cg_expr_inner` right
after the round-56 hb_bat-family run, old `hbc.rs` lines 17479-17620
(142 lines, 8 arms, 11 distinct builtin names), to a new module
`src/cg_str_transform_builtins.rs` (193 lines) as dispatcher
`handles(id)` (disjunction of the 11 names) +
`cg_str_transform_builtin(...)` (one if/else chain with the arms
verbatim). In `cg_expr_inner` the run is replaced by a single arm
placed exactly where `replicate` stood. `hbc.rs`: 34,421 -> 34,281
lines (-140 net).

The 8 arms, in order:

1. `replicate` (16 lines: owned-temp / snapshot logic)
2. Dyn trim guard: `lower`/`upper`/`alltrim`/`trim`/`ltrim`/`rtrim`
   with `Ty::Dyn` -> `cg_dyn_string_unary` (one line)
3. trim family: `ltrim`/`rtrim`/`alltrim`/`trim` (9 lines)
4. `upper`/`lower` (8 lines, with the 4-line "ERP string batch
   (issue #1)" comment block above it, moved with the arm)
5. Dyn left/right guard: `left`/`right` with `Ty::Dyn` ->
   `cg_dyn_string_slice` (one line)
6. `left`/`right` (38 lines: literal-count fast path + snapshot
   fallback, Dyn-count handling with `cg_dyn_count_or_zero`)
7. `strdiff` (26 lines)
8. `atrepl` (27 lines)

Not moved: `numtoken`, `hb_at`, `at`, `int`, `abs` and everything
after them -- a different family (token/at/numeric), next candidates
below.

## Separability audit (before touching anything)

- No `return`/`break`/`continue` as code in the span (checked by
  program; the three hits were the words inside comments).
- No builtin name of the run appears in any other arm *guard* of
  `cg_expr_inner` (checked by program over the whole 15388-20832
  span). The one `"lower"` hit outside the run (line 15539) is a
  synthetic `Expr::Call("lower"...)` built inside the `@dynchain`
  arm body, not a guard, so it cannot shadow or be shadowed.
- The run is contiguous, so one dispatch arm placed where
  `replicate` stood preserves match order exactly. The Dyn guards
  keep their position before the plain trim / left-right arms, so
  their priority is unchanged.
- Free identifiers: `cg_value`, `cg_expr`, `expr_ty`,
  `expr_has_call`, `cg_dyn_string_unary`, `cg_dyn_string_slice`,
  `cg_dyn_count_or_zero`, `fresh_lbl`, `is_builtin` (all via
  `super::`) and the AST/codegen types `CgLocal`, `Expr`, `Sig`,
  `Target`, `Ty`.
- No guard was parenthesised in match-guard position, so no
  `unused_parens` tweak was needed (unlike round 55).

Mechanical changes, all forced by the move: each arm
`Expr::Call(id,args) if <guard> => { ... }` becomes a branch
`if <guard> { ... }` / `} else if <guard> { ... }` of one if/else
chain; bodies stay byte-identical (12-space indent kept); the two
one-line Dyn-guard arms stay one line and are NOT self-closed (the
next branch's `} else if`, or the final `}`, closes them -- same
fix as round 54's `hb_strformat` arm, see incident below).
Verbatim check: rebuilding the arms from the dispatcher reproduces
the original span with 0 lines different.

## Incidents (honest)

1. The move script failed twice on its own asserts before writing
   anything: first the arm regex required a trailing `}` that
   multi-line arms do not have; then the 4-line ERP comment block
   between the trim-family and upper/lower arms was not expected
   between arms. Both fixed in the script (comments travel with the
   following arm); the script then moved the run with the verbatim
   check clean.
2. Same one-liner bug as round 54: the script first emitted the two
   Dyn-guard arms self-closed (`... { stmt; }`), so the next branch
   contributed an extra `}` and the first build failed with
   `unexpected closing delimiter` at the left/right arm. Caught by
   the build before any gate; fixed by removing the trailing ` }`
   from both one-line branches (one char each, plus the script
   patched the same way). Lesson for future dispatcher moves: a
   one-line arm mid-chain is never self-closed.
3. A runtime restart wiped `/tmp` mid-gate (scripts, list and
   outputs gone; the repo, both binaries and the scratch tree in
   `~/workspace` survived intact). The gate was relaunched from
   scratch; no figure from the interrupted run is used below.
4. The `tar` copy of the repo to the scratch dir failed on
   ownership (files owned by uid 0 / gid 65534, same as round 53)
   but the extraction itself completed -- file lists identical.
   The reverse script also needed two fixes: skip the blank line
   after the fn signature, and treat only 8-space `//` lines as
   inter-arm prefixes (12-space `//` lines at the start of an arm
   body, e.g. the StrDiff/AtRepl/replicate comment blocks, are body
   lines). After the fixes the round-trip check passed.

## Assembler-identity gate: PASS, 667/667

Sample (`/tmp/gate57-list.txt`, driver `/tmp/gate57-driver.sh`,
worker `/tmp/gate57-worker.sh`, 4 workers in parallel -- the serial
gate was too slow for this sample, see #5): first 30 `pos2` rows +
all 634 `.prg` files under `tests/` whose source mentions one of the
11 builtin names as a word (case-insensitive) + t1523/t1534/t1711.
`.s` byte-for-byte, rc and stderr identical before/after (551 `.s`
pairs; the other 116 are expected compile rejections on both sides;
`*.stdout` excluded as in round 34 -- it embeds the output-dir
path). "Missing on both sides" counts as identical, a `.s` on
exactly one side would be a real diff (round-56 lesson). Before
binary `~/workspace/hr-before-r57/target/release/hbc`
(sha `7f6bcdbecce7...`, the post-round-56 binary: the scratch tree
was rebuilt by reversing the move, and its sha256 prefix matches
the recorded pre-move binary exactly); after binary sha
`83b9308f1e6bed77...`.

5. The slow program: `tests/atokens-bb/programs/atokens_spec_adapted.prg`
   (#34 in the sample) is a 632 KB / 20,121-line generated file that
   the repo's own `tests/atokens-bb/check.sh` compiles and runs
   ("full-spec"). The pre-move binary needed ~9 minutes wall
   (~7 min CPU) to compile it to a 24,272,980-byte `.s`; the
   post-move binary needed the same order of time. The slowness is
   pre-existing (it shows on the before binary) and symmetric, not
   a regression from this move. Its `.s` is byte-identical on both
   sides (same 24,272,980 bytes), rc 0/0, stderr empty on both.
   The serial gate was killed and relaunched in parallel because of
   this program plus a `/tmp` wipe (incidents 3-4 above); the
   parallel gate finished the other 666 programs in ~2 minutes.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m32s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1993 rows, all `pass true`;
  `gen/linux-full-instrument-r57/`); hello, t1523, t1534, t1711
  `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`,
  the known instrument-only guard -- not a regression, not touched
  (`gen/linux-full-normal-r57/`).

## What remains

- Next candidates in `cg_expr_inner`, same dispatcher shape: the
  arms right after this run -- `numtoken`, `hb_at`, `at`, `int`,
  `abs`, then `strtran`, `space`, ... -- then the big arms
  (`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236,
  `hb_threadstart` 246, generic `Call` 385, `Bin` 263), each with
  its own study, no forcing.
- Accumulated patch (uncommitted, on `45f6b8ca`): **10 modified
  files + 47 notes + 33 new modules**; `git diff --stat` reads
  3,987 insertions / 21,978 deletions, but that is diff-alignment
  noise as in rounds 48-49 -- the real figure is `hbc.rs` 52,081
  (HEAD) -> 34,281 lines. Remote still `dfe1202` (DEL-1); no
  rebase or merge. README and `docs/BASELINE-2026-11-13.md`
  untouched. No commit, no push.
