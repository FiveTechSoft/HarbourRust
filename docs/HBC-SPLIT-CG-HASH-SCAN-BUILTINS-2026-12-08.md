# HBC split: hb_hscan / hb_hkeyat / hb_hvalueat / hb_hget / hb_hgetdef / hb_hsetdef / hb_hclone / hb_hvalues arms of cg_expr_inner (round 70, 2026-12-08)

The remaining `hb_h*` arms of `cg_expr_inner` were separable whole and
moved to a new module `src/cg_hash_scan_builtins.rs` (277 lines) as
dispatcher `handles` + `cg_hash_scan_builtin`, same shape as rounds
54-69. One arm in `cg_expr_inner` placed exactly where `hb_hscan`
was. `hbc.rs`: **32,725 -> 32,500 lines** (-225 net).

## What moved

Old `hbc.rs` lines 17575-17801 (227 lines, 8 arms, 8 names), the
contiguous run right after the round-69 mutex run. The first four
hash arms (`hb_hkeys`, `hb_hhaskey`, `hb_hpos`, `hb_hcasematch`)
were already moved in round 66 to `cg_hash_builtins.rs`; these are
the remaining eight, all sharing the key-first-then-slot-by-address
pattern with the registered clean bound-error exit on a miss or an
out-of-range position:

- `hb_hscan` (29 lines): the value evaluates first (borrowed),
  normalised to the Dyn pair rsi=tag, rdx=payload (a plain integer
  gets tag 0); then the start (rcx: 0 = scan from the first entry --
  omitted, NIL and an explicit 0 all mean the same to the oracle,
  hk179/hk182); then the slot by address. Returns rax = the 1-based
  insertion-order position or 0 (hk178-hk183).
- `hb_hkeyat` (16 lines): the position evaluates first, then the
  slot by address. `hbc_hkeyat` returns the stored key ptr/len or 0
  out of range, which takes the registered clean bound-error exit
  (BASE/1187 dialog family -- hk184). The key is COPIED out with
  `hbc_strcpy`: the caller owns an independent copy that survives
  the hash.
- `hb_hvalueat` (17 lines): the position evaluates first, then the
  slot by address. `hbc_hvalueat` returns the entry's {tag, payload}
  pointer or 0 out of range, which takes the registered clean
  bound-error exit (hk185). Returns rax = tag, rdx = payload (the
  value is only read); the hash keeps its payload, so the builtin
  call returns an owned copy via `cg_dyn_clone_if_str`.
- `hb_hget` (37 lines): key first (borrowed), then the slot by
  address; `hbc_hget` returns the entry's {tag, payload} pointer or
  0 on a miss, which takes the registered clean bound-error exit
  (hk158a/b/d). The default IS evaluated after the key and its value
  discarded (hk158f1/f2/f3: effects fire even on a miss, before the
  error). An owned key copy (e.g. `hb_HGet(h, keys[i])`) is freed
  right after `hbc_hget` returns (same pattern as the `h[k]` read).
- `hb_hgetdef` (51 lines): `hbc_hget` does the lookup (borrowed
  hash and key); a miss is NOT an error here -- the default's saved
  Dyn cells are returned instead (or NIL when no default was given),
  and the key is never added (hk194). The default evaluates after
  the key, before the lookup. A pure i64 default is materialised as
  tag 0; a logical as tag 3. On a hit the unused owned default is
  released via `cg_dyn_stack_release` while the hit is preserved.
- `hb_hsetdef` (53 lines): key first (borrowed), then the default's
  Dyn cells (a pure i64 is materialised with `cg_i64_tagged` so
  `hbc_hsetdef`'s stored-tag comparison keeps a present integer,
  t592; no default becomes a NIL cell) plus the has_def flag in r8,
  then the slot by address; `hbc_hsetdef` applies the measured
  add/keep/overwrite rules (hk196/hk196b/hk196d). Returns rax = tag,
  rdx = payload, an owned copy.
- `hb_hclone` (12 lines): the helper deep-copies every entry into a
  NEW block the caller owns (hk166: fully independent); the source
  slot is passed by address and never mutated. Returns rax = data
  pointer, rdx = count.
- `hb_hvalues` (12 lines): the helper copies every value cell into
  a NEW array the caller owns; the hash slot is passed by address
  and never mutated. Returns rax = data pointer, rdx = count.

## Separability audit (before touching anything)

- Run contiguous, match order preserved.
- No builtin name of the run appears in any other top-level arm
  guard of `cg_expr_inner` (checked by program over the 106
  top-level arms; each name hits exactly one guard, inside the span,
  and has no other quoted occurrence in the function). The thirteen
  earlier dispatcher `handles` disjunctions do not include any of
  these names.
- No `return`/`break`/`continue` in the span, so no
  dispatcher-return equivalence argument is needed.
- Free identifiers: `cg_value`, `cg_i64_tagged`,
  `cg_dyn_clone_if_str`, `cg_dyn_stack_release`, `dyn_expr_owned`,
  `expr_ty`, `is_builtin` (all via `super::`), and the AST/codegen
  types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim: reconstructing the arms from the dispatcher reproduces
  the original span with **0 lines different** (inverse check in
  `~/workspace/hr-gate70/move70.py`, before writing anything).

## Mechanical changes, all forced by the move

Each arm `Expr::Call(id, args) if <guard> => { ... }` becomes a
branch `if <guard> { ... }` / `} else if <guard> { ... }` of one
if/else chain; the bodies stay byte-identical (12-space indent
kept). No guard was parenthesised, so no `unused_parens` tweak was
needed (unlike round 55), and every chain line is on its own line
with its own trailing newline (round-60 lesson). The chain and the
function are both closed (round-67 lesson: brace balance verified
on code lines only, comments excluded, before compiling).

## Incidents

- None in the move itself: the first run of the move script passed
  every assert and the first build was clean (9 warnings, no
  change). Two harness slips on the way there, neither touching the
  tree: the first gate-list builder parsed `tests/manifest.txt`
  with the kind in column 2 instead of column 1, so it found 0
  `pos2` rows; fixed (kind is column 1) and the list rebuilt as 30
  first `pos2` + 88 name hits + t1523/t1534/t1711 = 121 programs.
  And a repo-wide `grep` for the manifest runner hung on `gen/`
  (tens of thousands of record files); killed it and read the
  invocation from `docs/INSTRUMENT-MANIFEST-2026-12-08.md` instead
  (`rustc --edition=2021 -O tools/run_native_manifest.rs`, then the
  runner with `--target linux`, space form -- round-68 lesson).

## Assembler-identity gate: PASS, 121/121

Sample (`~/workspace/hr-gate70/list.txt`, 4 workers, inputs/outputs
in the persistent workspace per the round-64 lesson): 30 first
`pos2` rows + the 88 `tests/` `.prg` mentioning one of the 8 names
as a word (case-insensitive) + t1523/t1534/t1711. `.s` byte for
byte, rc and stderr identical; `*.stdout` excluded (round-34
lesson); a `.s` absent on both sides counts as identical
(round-56 lesson). **121 programs, 107 with `.s`, 0 differences**,
in `--instrument` mode. All 8 names are exercised: `hbc_hscan`
in 5 `.s`, `hbc_hkeyat` in 9, `hbc_hvalueat` in 5, `hbc_hget` in
48 (the `hb_hgetdef`/`hb_hsetdef` arms call it too),
`hbc_hsetdef` in 9, `hbc_hclone` in 13, `hbc_hvalues` in 16;
`hb_hgetdef` has 11 programs in the sample, all with `.s` (its
codegen calls `hbc_hget`, so there is no `hbc_hgetdef` symbol to
grep for).

Before binary `628f4392...` (post-round-69, same sha as the
round-69 after binary, confirming the tree intact), saved directly
in `~/workspace/hr-before-r70/hbc` before the move; after binary
`9c7f566b...`.

## Verification (rustc 1.100.1)

- Build OK in 1m28s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- hello byte-exact (50 bytes, stderr empty, rc 0) and t1711
  byte-exact (41 bytes), compiled and run directly with the new
  binary (linked with `gcc -nostdlib`, since the emitted `.s`
  defines its own `_start`).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (`gen/linux-full-instrument-r70/results.tsv`):
  1249 exact channels + 616 expected compile rejections + 127
  legacy pos trims + 1 cli exact channels = 1993. hello, t1523,
  t1534, t1711 `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`
  (legacy pos trims final LF only), the known instrument-only
  guard -- not a regression, not touched. The runner exits 1 on
  that single expected failure. Record:
  `gen/linux-full-normal-r70/`.

## Accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files + 60 new notes +
45 new modules** (114 entries in `git status`; `git diff --stat`
reads 4,959 insertions / 24,731 deletions, alignment noise as in
rounds 48-49 -- the real figure is `hbc.rs` 52,081 (HEAD) ->
32,500). README and `docs/BASELINE-2026-11-13.md` intact. No commit,
no push.

Remote is `fd228c1` ("Add runtime support files and d04
delete-with-index test", 3 files: `runtime/chkstk_windows.c`,
`runtime/hrmemvar_impl.c`,
`tests/.../programs/d04_delete_with_index.prg`). It touches nothing
in our patch (no `src/hbc.rs`, no module of ours). No rebase done;
the next push must rebase onto `fd228c1`, not `69fc839`.

## Next candidates

The arms right after this run are `afill` (own MIT fresh-array
fill, with the `fresh_lbl` collision history of round 4),
`array`, and the following arms, then the big arms
(`Expr::Send` 312, `valtype` 331, `Call` dbf-result 236, generic
`Call` 385, `Bin` 263), each with its own study, no forcing.
