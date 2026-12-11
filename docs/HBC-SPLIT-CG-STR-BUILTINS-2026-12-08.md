# HBC split: string-builtin arms of cg_expr_inner — round 54 (2026-12-08)

## What moved

The first move out of `cg_expr_inner` (5,789 lines, the codegen giant
named in the round-48 study): its contiguous run of one-arg (plus a few
two-arg) string builtins, old `hbc.rs` lines 17473–17659, 187 lines, 26
match arms, moved to a new module `src/cg_str_builtins.rs` (230 lines)
as a dispatcher: `pub(crate) fn handles(id: &str) -> bool` (the
disjunction of the 26 distinct builtin names) plus `pub(crate) fn
cg_str_builtin(id, args, env, sigs, strs, out, target)` (one if/else
chain whose branches are the moved arms, verbatim). The run is:
hb_hextonum, hb_base64decode, hb_strformat, hb_base64encode, asciisum,
charlist (Nil arm + plain arm), charnot, hb_asciiupper, hb_asciilower,
hb_strtohex, hb_numtohex, hb_dirsepadd/del/oos, hb_hextostr,
hb_fnameextset, hb_fnameextsetdef, hb_fnameext, hb_fnamenameext,
hb_fnamename, hb_fnamedir, hb_fnamesplit, getenv,
hb_fileexists/hb_direxists, hb_strisutf8.

`src/hbc.rs`: 34,762 → **34,577 lines** (−185 net). The run is replaced
in `cg_expr_inner` by a single arm placed exactly where hb_hextonum
stood:

```rust
Expr::Call(id,args) if cg_str_builtins::handles(id) => { cg_str_builtins::cg_str_builtin(id,args,env,sigs,strs,out,target); }
```

plus `mod cg_str_builtins;` next to `mod pin_params;`.

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15385–21173) is one `match e` with 218
  arms. The string-builtin run is contiguous (lines 17473–17659) and
  non-overlapping: no builtin name of the run appears in any other arm
  of the function (checked by program), so one dispatch arm at the
  position of the first arm preserves match order exactly.
- No `return`, `break` or `continue` anywhere in the run; the arms
  use only the bound `id`/`args` plus the function parameters
  (`env`, `sigs`, `strs`, `out`, `target`), never the whole `e`.
- Free identifiers, all resolved via `super::`: `cg_value`,
  `cg_expr`, `cg_data_value`, `cg_strformat`, `cg_dyn_free_old`,
  `cg_dyn_stack_release`, `expr_ty`, `fresh_lbl`, `is_builtin`, and
  the types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty` (`Target` is
  `Copy`, so it passes by value as before).
- The charlist Nil arm keeps its position directly before the plain
  charlist arm inside the chain, so its priority is unchanged.

## Mechanical changes, all forced by the move

- Each arm `Expr::Call(id,args) if <guard> => { ... }` becomes a
  branch `if <guard> { ... }` / `} else if <guard> { ... }` of one
  if/else chain, bodies dedented 4 spaces. The one-line hb_strformat
  arm stays one line — with one subtlety (see Incidents): a
  single-line branch must not close itself, because the next
  branch's `} else if` is what closes it.
- Verbatim check (programmatic, in `/tmp/do_move54.py`): reversing
  the dispatcher back to match arms reproduces the original span
  byte-for-byte, **0 lines differ** — re-verified independently
  against the span as it stands in HEAD (`45f6b8ca`), which no round
  had touched.

## Assembler-identity gate: PASS, 437/437

Sample (`/tmp/gate54-list.txt`, script `/tmp/gate54.sh`): first 150
`pos2` + first 50 `neg` rows + all 234 `.prg` files under `tests/`
whose source mentions one of the 26 builtin names (fixture dirs
ascii-lower, base64-decode, ct1, dir-sep-del/to-os, fname-*,
hb1/nth*, hex-to-str, path-exists, str-is-utf8, strformat-literal,
t800–t806, tct1/tct2 negs, valpar1, …) + t1523/t1534/t1711. `.s`
byte-for-byte, rc and stderr identical before/after (242 `.s` per
side, rc 242×0 / 195×1 deliberate rejections); `stdout.txt`
excluded as in round 34 (it embeds the output-dir path). Before
binary `/tmp/hbc-before-r54` (sha `a84d111b…`, the post-round-53
binary, tree unchanged); after binary sha `f2d09ece…`.

## Incidents (honest)

- The first version of the move script emitted the single-line
  hb_strformat branch as `} else if ... {cg_strformat(...);}` — a
  self-closed branch — so the following branch's `} else if` was
  one `}` too many and the first build failed (`unexpected closing
  delimiter`). Caught by the build before any gate ran; fixed with a
  one-character edit (drop the `}` so the next branch's `} else if`
  closes it), the script in `/tmp/do_move54.py` patched to match,
  and the verbatim check re-run clean against the HEAD span.
- The sample-list builder took ~84s (globbing `gen/`); the list
  itself was already written by then. No tree impact.

## Verification (rustc 1.100.1)

- `cargo build --release`: OK in 1m31s, **9 warnings** (no change);
  `cargo test --release`: **142/142**.
- `tools/audit_labels.py`: 0 collisions (533 templates, 1543
  occurrences).
- Full manifest `--instrument`: **1993/1993**, header `instrument
  true`, row-audited (1993 data rows, all `pass true`;
  `gen/linux-full-instrument-r54/`); hello, t1523, t1534, t1711
  `exact channels`.
- Full manifest normal (`--normal`, header `instrument false`
  verified): **1992/1993**; only failure `t230_registry_guard`,
  the known instrument-only guard — not a regression, not touched
  (`gen/linux-full-normal-r54/`).

## State of the accumulated patch

On `45f6b8ca`, uncommitted: **10 modified files** (3,981 insertions
/ 21,676 deletions in `git diff --stat`, diff-alignment noise as in
rounds 48–49 — the real figure is `hbc.rs` 52,081 (HEAD) → 34,577
lines) + **44 new notes** + **30 new modules** (`cg_str_builtins.rs`
is the 30th). Remote still `dfe1202` (DEL-1); no rebase or merge.
README and `docs/BASELINE-2026-11-13.md` untouched. No commit, no
push.

## Next candidates

- The rest of `cg_expr_inner`, arm by arm: the `char*`/`word*`
  clusters next to this run (charadd 17660, wordrem, charodd,
  charswap, ascpos/valpos, …) share the same dispatcher shape;
  then the big arms (`Expr::Send` 312, `valtype` 331, dbf-result
  `Call` 236, `hb_threadstart` 246, generic `Call` 385, `Bin` 263)
  each need their own study, no forcing.
- Or `type_expr` (4,331), `cg_stmts` (3,458), `parse_stmts`
  (2,381), `check_stmts` (2,258), same method.
