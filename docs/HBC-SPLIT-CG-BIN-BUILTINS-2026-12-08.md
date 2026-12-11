# HBC split: binary-string / OS-path builtin arms of cg_expr_inner — round 56 (2026-12-08)

## What moved

The third move out of `cg_expr_inner` (5,789 lines, the codegen giant
named in the round-48 study): its contiguous run of single-family
arms right after the round-55 char*/word* run, lines 17477–17560 of
the old `hbc.rs`, 84 lines, 12 match arms, 14 distinct builtin
names, moved to a new module `src/cg_bin_builtins.rs` (123 lines) as
a dispatcher: `pub(crate) fn handles(id: &str) -> bool` (the
disjunction of the 14 names) plus `pub(crate) fn cg_bin_builtin(id,
args, env, sigs, strs, out, target)` (one if/else chain whose
branches are the moved arms, verbatim). The run is: hb_bat/hb_brat,
hb_bsubstr, hb_bleft/hb_bright, hb_blen, hb_dirbase, hb_diskspace,
hb_osfilemask, hb_osdriveseparator, hb_ps, hb_libname, os, curdir.

`src/hbc.rs`: 34,503 → **34,421 lines** (−82 net: 84 lines out, 1
dispatch line + 1 `mod` line in). The run is replaced in
`cg_expr_inner` by a single arm placed exactly where hb_bat stood:

```rust
Expr::Call(id,args) if cg_bin_builtins::handles(id) => { cg_bin_builtins::cg_bin_builtin(id,args,env,sigs,strs,out,target); }
```

plus `mod cg_bin_builtins;` next to `mod cg_char_builtins;`.

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15387–20915) is one `match e` with 218
  arms. The hb_b*/OS-path run is contiguous (lines 17477–17560)
  and non-overlapping: no builtin name of the run appears in any
  other arm of the function (checked by program, inline in the
  audit step), so one dispatch arm at the position of the first
  arm preserves match order exactly.
- No `return`, `break` or `continue` anywhere in the run; the arms
  use only the bound `id`/`args` plus the function parameters
  (`env`, `sigs`, `strs`, `out`, `target`), never the whole `e`.
  The hb_diskspace arm's `unreachable!("checked disk selector")`
  is an expression inside the arm, not a control-flow escape, and
  moves verbatim.
- Free identifiers, all resolved via `super::`: `cg_value`,
  `expr_ty`, `is_builtin`, `fresh_lbl` (hb_diskspace only), and
  the types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- Verbatim check (programmatic, after the move in `/tmp/move56.py`
  + a separate reversal script): reversing the dispatcher back to
  match arms reproduces the original span, **0 lines differ**. The
  span was saved to `/tmp/span-r56.txt` before the move.

## Mechanical changes, all forced by the move

- Each arm `Expr::Call(id,args|_) if <guard> => { ... }` becomes a
  branch `if <guard> { ... }` / `} else if <guard> { ... }` of one
  if/else chain, bodies dedented 4 spaces. The three arms that
  bound `id,_` (hb_dirbase, os, curdir) receive `args` in the
  dispatcher like the rest; their bodies never touch it (the
  osfilemask/osdriveseparator/ps arms already carry a `let _=args;`
  inside, verbatim).
- No guard was parenthesised in match-guard position, so no
  `unused_parens` tweak was needed (unlike round 55). The build
  came out at 9 warnings on the first try after the move.

## Assembler-identity gate: PASS, 133/133

Sample (`/tmp/gate56-list.txt`, script `/tmp/gate56.sh`): first 30
`pos2` rows + all 98 `.prg` files under `tests/` whose source
mentions one of the 14 builtin names as a word (case-insensitive;
fixture dirs byte-at, byte-left-right, byte-len, byte-rat,
byte-substr, dirbase, diskspace, dyn-diskpath, libname,
os-file-mask, …) + t1523/t1534/t1711. `.s` byte-for-byte, rc and
stderr identical before/after (88 `.s` per side; the other 45 are
expected compile rejections on both sides — the limit-*/neg
programs, e.g. `byte-*/limit-*`, `libname/reject/nested-hash`,
`t1634`–`t1642` curdir negs). `*.stdout` excluded as in round 34
(it embeds the output-dir path). Before binary
`/tmp/hr-before-r56/hbc` (sha `6a257024…`, the post-round-55 binary,
tree unchanged); after binary sha `7f6bcdbecce7…`.

Gate-script fix, worth recording: the first version of
`/tmp/gate56.sh` ran `diff -q` on `.s` files that exist on
neither side (both binaries rejected the program) and `diff`
reported them as differing — a script artefact, not a real
difference. The script was fixed to treat "missing on both
sides" as identical (both rejected, rc/stderr compared
separately) and to flag a real diff only when a `.s` exists on
exactly one side. Re-run clean: 133/133, fail=0.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m29s, **9 warnings** (no change);
- `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1993 data rows, all `pass true`;
  `gen/linux-full-instrument-r56/`); hello, t1523, t1534, t1711
  `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`,
  the known instrument-only guard — not a regression, not touched
  (`gen/linux-full-normal-r56/`).

## What remains

- Next candidate in `cg_expr_inner`, same dispatcher shape: the
  arms right after this run — `replicate`, the trim family
  (Dyn `cg_dyn_string_unary` + plain ltrim/rtrim/alltrim/trim),
  upper/lower, left/right (Dyn slice + plain), strdiff, atrepl —
  then the big arms (`Expr::Send` 312, `valtype` 331, `Call`
  dbf-result 236, `hb_threadstart` 246, generic `Call` 385, `Bin`
  263), each with its own study, no forcing.
- The accumulated patch (local, unpushed, on `45f6b8ca`) is now
  10 modified files + 46 new notes + 32 new modules; `git diff
  --stat` reads 3,985 insertions / 21,836 deletions, diff-alignment
  noise as in rounds 48–49 — the real figure is `hbc.rs` 52,081
  (HEAD) → 34,421 lines. Remote is `dfe1202` (DEL-1); no rebase
  done in this round.
