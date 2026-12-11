# HBC split: the hb_cstr arm of cg_expr_inner — round 83 (2026-12-08)

## What moved

The hb_cstr arm of `cg_expr_inner` named in the round-82
handoff: its single guarded arm, old `hbc.rs` lines 15797–15830,
**34 lines**, moved to a new module `src/cg_hb_cstr.rs` (103
lines) as a dispatcher: `pub(crate) fn handles(id: &str) -> bool`
(`is_builtin(id, "hb_cstr")`, the guard moved inside) plus
`pub(crate) fn cg_hb_cstr_builtin(args, env, sigs, strs, out,
target)` (the moved arm, verbatim). The arm covers `HB_CStr(x)`,
which returns an OWNED string: strings pass through (a rodata
literal is cloned straight into the owned result, an owned variable
keeps its own copy, an owned temporary is released after cloning),
floats render the `Str()` default image via `cg_str_f64`, Dyn goes
through `cg_cstr_dyn`, and any other type renders via
`hbc_str_int_field` after `str_origin_asm`.

Correction to the round-82 note: the arm is 34 lines, not 61
(`~/workspace/hr-gate83/audit83.py`: single arm L15797–15830).

`src/hbc.rs`: 30,190 → **30,158 lines** (−32 net: 34 lines out, 1
dispatch line + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a dispatch arm placed exactly where it stood
(after the `hb_ntos` Dyn arm, before the `str`/`hb_ntos` arm):

```rust
Expr::Call(id,args) if cg_hb_cstr::handles(id) => { cg_hb_cstr::cg_hb_cstr_builtin(args,env,sigs,strs,out,target); }
```

plus `mod cg_hb_cstr;` next to `mod cg_hb_isstring;`. No
final `unreachable!` arm was needed: the arm is guarded, so the match
keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm
(round-78 lesson).

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15413–16594) is one `match e` with 124
  top-level arms. The hb_cstr arm appears exactly once at top
  level (`~/workspace/hr-gate83/audit83.py`, stateful Rust scanner as
  in rounds 75–82), so one dispatch arm at its position preserves
  match order exactly. The only earlier `Expr::Call` arms are
  `@dynchain`/`@dynchain_d` (disjoint ids), the dbf-result dispatcher
  (dbf names), `iif`, the round-82 `hb_isstring` dispatcher, the
  round-81 `isnumeric`/`isarray` dispatcher, `valtype`, the
  `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs`
  (Dyn), `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64),
  `hb_ntos` (F64) and `hb_ntos` (Dyn) -- all disjoint from `hb_cstr`,
  and no other dispatcher `handles` mentions this name (the name
  table in data_tables.rs L223 and the list in pin_params.rs L121 use
  `hb_cstr` in other functions, not in this match).
- 0 `return`, 0 `break`/`continue`, 0 bare `e`; brace balance 9/9;
  no nested fns; no closures. The 7 lines the scanner blanks are all
  `//` comments, not multiline string-literal continuations, so no
  round-79 dedent hazard (every body line starts with >= 12 spaces).
  The match IS the last statement of `cg_expr_inner` (closes at old
  line 16593, function at 16594, nothing after) -- irrelevant here,
  since the arm has no `return`.
- Free identifiers, all resolved via `super::`: fns `cg_expr`,
  `cg_str_f64`, `cg_cstr_dyn`, `expr_ty`, `str_origin_asm` (private
  fns of hbc.rs, visible to its child modules); re-export
  `is_builtin` (hbc.rs L90 `pub(crate) use builtin_names::{...}`);
  types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty` (enum variants
  resolve through them); `format!`/`matches!` are std macros.
- Forced deviations from the usual dispatcher shape:
  (a) the guard moves into `handles(id: &str)` (round-78 lesson),
  unparenthesised (round-54 lesson). The dispatch arm sits exactly
  where the arm stood, so guard order is unchanged.
  (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
  parameter at all -- the round-74 lesson in its strongest form, as
  in round 82: an unused parameter would raise warnings 9 -> 10;
  omitting it keeps the build at 9 warnings with no rename. `args`
  keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
  (c) the body uses bare `e` zero times, so the dispatcher needs NO
  extra `e` parameter (round-77 lesson checked and not applicable).
  (d) every body line starts with >= 12 spaces, so the dedent strips
  8 spaces from each line; there are no string-continuation lines to
  protect (round-79/81 lesson). The inverse check passes with 0 lines
  different.
- No true multiline-string hazard: the new module's brace balance is
  11 pairs (stateful scanner, comments and strings blanked).

## Move

`~/workspace/hr-gate83/move83.py` (same shape as move82.py, with
the span invariants asserted before writing anything). First
attempt compiled clean: build OK, warnings still 9, no revert
needed. The before binary (`~/workspace/hr-gate83/hbc-before`, sha
`2d6bfdd9679864d6aae6fe323c64913b6c7c3cdd0c404578f023d605d426461d`)
was built from the unmodified tree (saved
`~/workspace/hr-gate83/hbc-before.rs`, sha
`3e71a842dc4e2d2f8652a5fcecb947ed895c8d64bb0aeb1e1d881daeac3b3fb9`).
Gate entries and binaries live in `~/workspace/hr-gate83`
(persistent, round-64 lesson), not /tmp.

## Verification

- Build OK 1m30s release (rustc 1.100.1), 9 warnings; `cargo test`
  142/142.
- hello and t1711 byte-exact in normal and --instrument modes
  (`.s`/`.err`/`.rc` and run channels identical; hello run output
  "resultado de z: 32 / hola desde una funcion...", t1711 "1.75 0.25
  1.5"). The 1 `.out` difference in the byte check (t1711,
  instrument) is only the embedded before/after path (round-34
  lesson, not a code difference).
- Assembler gate, --instrument mode (`~/workspace/hr-gate83/
  gate83.sh`, list of 2317 programs = round-82 list):
  **2317 programs, 1554 `.s` per side, 0 differences**
  (`.s`, rc, stderr identical).
- Assembler gate, normal mode, cstr cluster (round-67 lesson):
  **27 programs, 27 `.s` per side, 0 differences**. The cluster is
  every program in the tree that calls `hb_CStr` (atokens-bb 4,
  round-bb 18, val-bb 4, t1711 1).
- Assembler gate, --instrument mode, cstr cluster, fast subset
  (26 programs; see the atokens_spec note below): **26 programs,
  26 `.s` per side, 0 differences**.
- t1523/t1534 are in the full gate list and compile rc 1 on both
  sides (expected rejections, no `.s` either side); t1711 rc 0 in
  both modes, both binaries.
- Full manifest in --instrument mode: **1993/1993** row-audited
  (header instrument true; 1249 exact channels + 616 expected
  compile rejections + 127 legacy pos trims + 1 cli = 1993;
  records `gen/linux-full-instrument-r83`).
- Full manifest in normal mode: **1992/1993** (header instrument
  false; the single FAIL is `tests/t230_registry_guard.prg`, row
  230, kind posx, the expected instrument-only guard, not a
  regression).
- Label audit: 0 collisions (533 templates, 1543 occurrences;
  `tools/audit_labels.py`).
- Branch exercise in the normal-mode cluster gate (before `.s`):
  all four `hb_cstr` branches emit: Str/StrOwn (`hbc_strcpy`) in 27
  files; F64 (`hbc_str_f64`) in 27 files, 2485 occurrences; Dyn
  (`cg_cstr_dyn`, `.Lcsi`/`.Lcsf`/`.Lcss` tag dispatch) in 26 files,
  245 label defs each; other types (`hbc_str_int_field`) in 26
  files, 320 occurrences.

## Incidents during the round (pre-existing, not regressions)

- A runtime restart killed the normal-cluster gate session
  (`proc_e2bf1ab77825`) with no confirmed result. Recovery from the
  saved outputs in `~/workspace/hr-gate83`: the before side was
  complete (108 files) and the after side 26/27 done; only
  `atokens_spec_adapted.prg` was missing its after `.s` (its
  `.stdout`/`.stderr` were created, the compile never finished).
  Re-ran just that file on the after binary (timeout 900, rc 0);
  its `.s` is byte-identical to the before side (24,269,993 bytes
  each). The instrument-cluster gate was then run on the 26 fast
  programs (`list83-fast.txt`).
- `tests/atokens-bb/programs/atokens_spec_adapted.prg` (20,121
  lines) is pre-existing slow to compile on BOTH binaries: the
  before binary also exceeds 120 s on it (probe timed out at 120 s,
  rc 124), and the after side took ~5 min wall. It is in neither
  `tests/manifest.txt` nor the full gate list, so it costs nothing
  there; it only makes the cstr-cluster gate slow. Not a regression
  and not a code problem -- a 20k-line program through a
  single-threaded compiler.

## Coverage limits (pre-existing, not regressions)

- There is no dedicated `hb_CStr` oracle checker in `tools/` (unlike
  `check_isstring.py` for round 82); coverage is the 27 black-box
  programs that call `hb_CStr` directly (atokens/round/val suites
  plus t1711), all in the gate, all four type branches exercised.
- Nothing in this arm is Windows-only or thread-related.

## Next candidates

In match order, the remaining `Expr::Call` arms of `cg_expr_inner`,
each with its own study (line numbers after this round): `substr`
(L15827, 70 lines + its Dyn one-liner L15826), `padr` (L15897, 73
lines), `hb_atokens` (L15970, 85 lines), `hb_jsonencode` (L16055,
52 lines), and further down the `file` arm and the `str`/`hb_ntos`
Dyn arms.
