# HBC split: afill / array arms of cg_expr_inner (round 71, 2026-12-08)

The `afill` / `array` arms of `cg_expr_inner` were separable whole
and moved to a new module `src/cg_afill_array_builtins.rs` (135
lines) as dispatcher `handles` + `cg_afill_array_builtin`, same shape
as rounds 54-70. One arm in `cg_expr_inner` placed exactly where
`afill` was. `hbc.rs`: **32,500 -> 32,412 lines** (-88 net).

## What moved

Old `hbc.rs` lines 17577-17666 (90 lines, 2 arms, 2 names), the
contiguous run right after the round-70 hb_h* run:

- `afill` (14 lines): own MIT fresh `Array(n)` scalar fill. The
  constructor owns its buffer; constants cannot throw or alias
  after allocation. The fill value is materialised per shape
  (`Expr::Int` via `cg_i64_tagged`, `Expr::Log` as tag 3 with
  payload 0/1, `Expr::Nil` as tag 1), then a `fresh_lbl()` loop
  writes the pair into each of the n cells with the post-round-4
  labels `.Lafnew_loop{k}` / `.Lafnew_done{k}`.
- `array` (76 lines): `Array(n)` (Dyn-element array with n NIL
  slots, oracle m10), `Array(n, m)` (n children of m NILs each,
  oracle m3), `Array(n, m, k)` (oracle pr7) and `Array(n, m, k, l)`
  (hk103). The dimensions evaluate left to right (a Dyn dimension
  goes through `hbc_dyn_to_i64`); the value comes back as {ptr,
  len} from a temporary slot the caller owns. One-arg form via
  `hbc_asize` (emitted with `vas::emit_flat`); two/three/four-arg
  forms via `hbc_arraym` / `hbc_array3m` / `hbc_array4m`.

## Separability audit (before touching anything)

- Run contiguous, match order preserved.
- No builtin name of the run appears in any other top-level arm
  guard of `cg_expr_inner` (checked by program over the 94
  top-level arms; each name hits exactly one guard, inside the
  span, and has no other quoted occurrence in the function). The
  fifteen earlier dispatcher `handles` disjunctions do not include
  either name. (The other `afill`/`array` hits in the repo --
  `builtin_names.rs`, `ident_check.rs` name lists,
  `module_static.rs`, `pin_params.rs`, `shared_local.rs` -- are
  not `cg_expr_inner` guards and cannot affect match order.)
- No `return`/`break`/`continue` in the span, so no
  dispatcher-return equivalence argument is needed.
- Free identifiers: `cg_expr`, `cg_i64_tagged`, `expr_ty`,
  `fresh_lbl`, `is_builtin`, `vas::emit_flat` (all via `super::`),
  and the AST/codegen types `CgLocal`, `Expr`, `Sig`, `Target`,
  `Ty`.
- Verbatim: reconstructing the arms from the dispatcher reproduces
  the original span with **0 lines different** (inverse check in
  `~/workspace/hr-gate71/move71.py`, before writing anything).

## Round-4 history, watched on this move

The afill template once emitted `.Lft` plus k and `.Lft2` plus k,
which collided when k=4 made `.Lft2`+4 equal `.Lft`+24; round 4
renamed the second family to `.Lftb`. The moved afill arm uses
only `.Lafnew_loop` / `.Lafnew_done` (the post-round-4 shape); no
`.Lft` template is in the span, and the move keeps every label
string byte-identical. Verified after the move: the only `.Lft`
sites left in `hbc.rs` are the round-4-fixed pair at lines
25056-25072 (`.Lft@K@` / `.Lftb@K@`), untouched by this round,
and the moved arm's `.Lafnew` labels are intact in the before
tree. The gate below (which includes t1523/t1534, the round-4
fixtures) confirms the fix still holds byte for byte.

## Mechanical changes, all forced by the move

Each arm `Expr::Call(id,args) if <guard> => { ... }` becomes a
branch `if <guard> { ... }` / `} else if <guard> { ... }` of one
if/else chain; the bodies stay byte-identical (12-space indent
kept). Neither guard was parenthesised, so no `unused_parens`
tweak was needed (unlike round 55), and every chain line is on
its own line with its own trailing newline (round-60 lesson). The
chain and the function are both closed (round-67 lesson: brace
balance verified on code lines only, comments and string literals
excluded, before compiling -- round-68 lesson).

## Incidents

- None in the move itself: the move script passed every assert on
  the first run and the first build was clean (9 warnings, no
  change). One harness slip on the way there, not touching the
  tree: the first audit run launched from `~` and failed on
  relative paths (`src/hbc.rs` not found); re-run from the repo
  root, as the round-37 lesson says.

## Assembler-identity gate: PASS, 386/386

Sample (`~/workspace/hr-gate71/list.txt`, 4 workers, inputs/outputs
in the persistent workspace per the round-64 lesson): 30 first
`pos2` rows + the 355 `tests/` `.prg` mentioning `afill` or
`array` as a word (case-insensitive) + t1523/t1534/t1711. `.s`
byte for byte, rc and stderr identical; `*.stdout` excluded
(round-34 lesson); a `.s` absent on both sides counts as identical
(round-56 lesson). **386 programs, 272 with `.s`, 0
differences**, in `--instrument` mode, in 11m04s. `array` is
everywhere, so this is the second-largest gate sample after the
`len` round (885); `atokens_spec_adapted.prg` is in the sample and
its 24,272,980-byte `.s` is identical on both sides -- the
pre-existing symmetric slowness (~9-13 min per binary), not a
regression. Both arms are exercised: `.Lafnew` in 12 `.s`,
`hbc_asize` in 124, `hbc_arraym` in 65, `hbc_array3m` in 53,
`hbc_array4m` in 46.

Before binary `9c7f566b...` (post-round-70, same sha as the
round-70 after binary, confirming the tree intact), rebuilt in
`~/workspace/hr-before-r71` (rsync copy excluding target, .git
and gen, round-69 lesson; the move reverted there by the inverse
script `~/workspace/hr-gate71/revert71.py`, giving back exactly
32,500 lines) and saved as `~/workspace/hr-gate71/hbc-before`;
after binary `375f2755...`.

## Verification (rustc 1.100.1)

- Build OK in 1m30s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes, "1.75 0.25 1.5"), compiled and run
  directly with the new binary (linked with `gcc -nostdlib`,
  since the emitted `.s` defines its own `_start`); t1523/t1534
  compile rc 0 in normal and `--instrument` modes.
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r71/results.tsv`):
  1249 exact channels + 616 expected compile rejections + 127
  legacy pos trims + 1 cli exact channels = 1993. hello, t1523,
  t1534, t1711 `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard -- not a regression, not touched. Record:
  `gen/linux-full-normal-r71/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 61 new notes +
46 new modules** (117 entries in `git status`; `git diff --stat`
reads 5,302 insertions / 25,162 deletions, alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
32,412). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote is `fd228c1` ("Add runtime support files and d04
delete-with-index test"). It touches nothing in our patch. No
rebase done; the next push must rebase onto `fd228c1`, not
`69fc839`.

## Next candidates

The arms right after this run are the bit arms (`is_bitindex`,
`is_bitop`), `min`/`max`, `empty`, `procname`/`procline`,
`hb_eol`, `hb_memcheck`, and the following arms, then the big
arms (`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236,
generic `Call` 385, `Bin` 263), each with its own study, no
forcing.
