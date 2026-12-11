# HBC split: char/word-builtin arms of cg_expr_inner — round 55 (2026-12-08)

## What moved

The second move out of `cg_expr_inner` (5,789 lines, the codegen giant
named in the round-48 study): its contiguous run of `char*`/`word*`
builtins, right after the round-54 string-builtin run, lines
17475–17550 of the old `hbc.rs`, 76 lines, 5 match arms, 24 distinct
builtin names, moved to a new module `src/cg_char_builtins.rs` (137
lines) as a dispatcher: `pub(crate) fn handles(id: &str) -> bool` (the
disjunction of the 24 names) plus `pub(crate) fn cg_char_builtin(id,
args, env, sigs, strs, out, target)` (one if/else chain whose branches
are the moved arms, verbatim). The run is:
charadd/charand/charor/charxor/charsub, wordrem/wordonly/wordone/
charrepl, charodd/chareven/charmix/charshl/charshr/charrll/charrlr,
charswap/charrem/charone/charonly/charmirr/wordswap, ascpos/valpos.

`src/hbc.rs`: 34,577 → **34,503 lines** (−74 net: 76 lines out, 1
dispatch line + 1 `mod` line in). The run is replaced in
`cg_expr_inner` by a single arm placed exactly where charadd stood:

```rust
Expr::Call(id,args) if cg_char_builtins::handles(id) => { cg_char_builtins::cg_char_builtin(id,args,env,sigs,strs,out,target); }
```

plus `mod cg_char_builtins;` next to `mod cg_str_builtins;`.

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15386–20981) is one `match e` with 218
  arms. The char/word run is contiguous (lines 17475–17550) and
  non-overlapping: no builtin name of the run appears in any other
  arm of the function (checked by program, `/tmp/audit55.py`), so
  one dispatch arm at the position of the first arm preserves match
  order exactly. (The names do appear in other functions —
  `expr_ty`, the arity/type checks around line 6394, `apply_moves`
  — but those are not arms of `cg_expr_inner` and are untouched.)
- No `return`, `break` or `continue` anywhere in the run; the arms
  use only the bound `id`/`args` plus the function parameters
  (`env`, `sigs`, `strs`, `out`, `target`), never the whole `e`.
- Free identifiers, all resolved via `super::`: `cg_value`,
  `expr_ty`, `is_builtin`, and the types `CgLocal`, `Expr`, `Sig`,
  `Target`, `Ty`. (No `fresh_lbl`, no `cg_expr`, no
  `cg_data_value` in this run.)
- Verbatim check (programmatic, in `/tmp/do_move55.py`):
  reversing the dispatcher back to match arms reproduces the
  original span byte-for-byte, **0 lines differ** — re-verified
  independently against the span as it stands in HEAD (`45f6b8ca`),
  which no round had touched, modulo exactly the 3 guard parens
  below.

## Mechanical changes, all forced by the move

- Each arm `Expr::Call(id,args) if <guard> => { ... }` becomes a
  branch `if <guard> { ... }` / `} else if <guard> { ... }` of one
  if/else chain, bodies dedented 4 spaces. All 5 arms are
  multi-line, so there was no single-line-branch subtlety like the
  hb_strformat one in round 54.
- One extra tweak, caught by the build: the three guards that were
  parenthesised in match-guard position (wordrem, charodd,
  charswap arms) lost their outer parens in the dispatcher,
  because in `if` position rustc lints them as unnecessary
  (`unused_parens`) — the first build after the move came out with
  12 warnings instead of 9. The parens were inert either way, so
  the semantics are unchanged and the verbatim check still passes
  modulo exactly those three lines. Warnings are back to 9.

## Assembler-identity gate: PASS, 97/97

Sample (`/tmp/gate55-list.txt`, script `/tmp/gate55.sh`): first 30
`pos2` rows + all 64 `.prg` files under `tests/` whose source
mentions one of the 24 builtin names (case-insensitive: fixture
dirs ct1, ct_bin, ct_misc, ct_pos, ct_str, ct_word, …) +
t1523/t1534/t1711. `.s` byte-for-byte, rc and stderr identical
before/after (41 `.s` per side; the other 56 are expected compile
rejections); `*.stdout` excluded as in round 34 (it embeds the
output-dir path). Before binary `/tmp/hbc-before-r55` (sha
`f2d09ece…`, the post-round-54 binary, tree unchanged); after
binary sha `6a257024…`.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m28s, **9 warnings** (no change
  after the paren fix; see above);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1993 data rows, all `pass true`;
  `gen/linux-full-instrument-r55/`); hello, t1523, t1534, t1711
  `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`,
  the known instrument-only guard — not a regression, not touched
  (`gen/linux-full-normal-r55/`).

## State of the accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files** (3,983 insertions
/ 21,752 deletions in `git diff --stat`, diff-alignment noise as in
rounds 48–49 — the real figure is `hbc.rs` 52,081 (HEAD) → 34,503
lines) + **45 new notes** + **31 new modules**
(`cg_char_builtins.rs` is the 31st). Remote still `dfe1202`
(DEL-1); no rebase or merge. README and
`docs/BASELINE-2026-11-13.md` untouched. No commit, no push.

## Next candidates

- The rest of `cg_expr_inner`, arm by arm: the neighbouring
  single-family arms just after this run (hb_bat/hb_brat,
  hb_bsubstr, hb_bleft/hb_bright, hb_blen, hb_dirbase,
  hb_diskspace, hb_osfilemask, hb_osdriveseparator, hb_ps, …)
  share the same dispatcher shape; then the big arms
  (`Expr::Send` 312, `valtype` 331, dbf-result `Call` 236,
  `hb_threadstart` 246, generic `Call` 385, `Bin` 263) each need
  their own study, no forcing.
- Or `type_expr` (4,331), `cg_stmts` (3,458), `parse_stmts`
  (2,381), `check_stmts` (2,258), same method.
