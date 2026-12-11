# HBC split: the substr cluster of cg_expr_inner — round 84 (2026-12-08)

## What moved

The substr cluster of `cg_expr_inner` named in the round-83
handoff: the Dyn one-liner L15826 plus its single guarded arm,
old `hbc.rs` lines 15827–15896, **70 lines** (cluster 71 lines
total), moved to a new module `src/cg_substr.rs` (151 lines) as a
dispatcher: `pub(crate) fn handles(id: &str) -> bool`
(`is_builtin(id, "substr")`, the guard moved inside) plus
`pub(crate) fn cg_substr_builtin(args, env, sigs, strs, out,
target)` (the moved cluster, verbatim). The cluster covers
`SubStr(x, n [, m])`, which returns an OWNED string: the source is
snapshotted before later arguments can mutate/reassign its owner
(PERF-1 skips the snapshot copy when no later argument can run code
or assign), numeric arguments run once in source order, Dyn
position/length goes through the tag dispatch with Harbour's
catchable argument-error route, literal-only numeric operands take
the fast path without a snapshot, and a Dyn first argument goes
through `cg_dyn_substr`.

Correction to the round-83 note: the main arm is 70 lines
(L15827–15896), and the cluster including the Dyn one-liner is 71
lines (L15826–15896).

`src/hbc.rs`: 30,158 → **30,089 lines** (−69 net: 71 lines out,
1 dispatch line + 1 `mod` line in). The cluster is replaced in
`cg_expr_inner` by a single dispatch arm placed exactly where the
Dyn one-liner stood (after the `str`/`hb_ntos` arm, before `padr`):

```rust
Expr::Call(id,args) if cg_substr::handles(id) => { cg_substr::cg_substr_builtin(args,env,sigs,strs,out,target); }
```

plus `mod cg_substr;` next to `mod cg_hb_cstr;`. No final
`unreachable!` arm was needed: the cluster is guarded, so the match
keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm
(round-78 lesson).

## Separability audit (before touching anything)

- `cg_expr_inner` (lines 15414–16562) is one `match e` with 124
  top-level arms. The substr cluster appears exactly once at top
  level (`~/workspace/hr-gate84/audit84.py`, stateful Rust scanner as
  in rounds 75–83), so one dispatch arm at its position preserves
  match order exactly. The only earlier `Expr::Call` arms are
  `@dynchain`/`@dynchain_d` (disjoint ids), the dbf-result dispatcher
  (dbf names), `iif`, the round-82 `hb_isstring` dispatcher, the
  round-81 `isnumeric`/`isarray` dispatcher, `valtype`, the
  `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs`
  (Dyn), `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64),
  `hb_ntos` (F64) and `hb_ntos` (Dyn), the round-83 `hb_cstr`
  dispatcher and the `str`/`hb_ntos` arm — all disjoint from
  `substr`, and no other dispatcher `handles` mentions this name (the
  `substr` mentions in data_tables.rs, pin_params.rs and elsewhere are
  other functions, not this match).
- 1 `return` (L15869, inside the Dyn-args branch), 0
  `break`/`continue`, 0 bare `e` outside the `|e|` closure on
  L15874; brace balance 30/30; no nested fns; no closure lets. The
  match IS the last statement of `cg_expr_inner` (closes at line
  16561, function at 16562), so the `return;` inside the moved body
  returns from the dispatcher instead of from `cg_expr_inner` with
  identical effect (round-54 lesson).
- The 15 lines the scanner blanks are all `//` comments, not
  multiline string-literal continuations, so no round-79 dedent
  hazard (every body line starts with >= 12 spaces).
- Free identifiers, all resolved via `super::`: fns
  `cg_dyn_substr`, `cg_dyn_count_or_zero`, `cg_expr`, `cg_value`,
  `expr_has_call`, `expr_ty`, `fresh_lbl` (private fns of hbc.rs,
  visible to its child modules); re-exports `is_builtin` (hbc.rs L91
  `pub(crate) use builtin_names::{...}`) and `visit_expr_ref`
  (hbc.rs L82 `pub(crate) use visit::{...}`); types `CgLocal`,
  `Expr`, `Sig`, `Target`, `Ty` (enum variants resolve through
  them); `format!`/`matches!` are std macros.
- Forced deviations from the usual dispatcher shape: (a) the cluster
  is two arms, so the dispatcher keeps the Dyn-first order
  internally — the body opens with the Dyn branch
  (`cg_dyn_substr` + `return`), then the main arm verbatim; (b) the
  body uses `id` ZERO times, so the dispatcher takes NO `id`
  parameter at all (round-74 lesson in its strongest form, as in
  rounds 82–83); `args` keeps the exact bound type `&Vec<Expr>`
  (round-76 lesson); (c) the body uses bare `e` only as the `|e|`
  closure parameter (and its one use) on L15874, which shadows any
  outer `e` (round-80 lesson), so no extra `e` parameter is needed;
  (d) uniform strip-8 dedent, inverse check 0 lines different for
  the main body (the Dyn branch line is checked literally).

## Verification (gate 84)

- BEFORE binary saved in `~/workspace/hr-gate84/hbc-before`
  (sha `5cbc99f8…`, built from the round-83 tree) with
  `hbc-before.rs`; gate inputs/outputs in `~/workspace/hr-gate84/`
  (persistent, not `/tmp`).
- Build OK 1m31s release (rustc 1.100.1), **9 warnings**
  (unchanged — no `id` parameter, rounds 82–83); cargo test
  **142/142**.
- Bytecheck hello + t1711 in both modes: `.s`/`.err`/`.rc` and
  execution output identical; the only `.out` differences are the
  embedded before/after paths (round-34 lesson, not a code
  difference).
- Assembler-identity gate, `--instrument` mode, full list (2317
  programs): **1554 `.s` per side, 0 differences**.
- Assembler-identity gate, normal mode, substr cluster
  (`~/workspace/hr-gate84/list84.txt`, 107 programs calling
  `SubStr`, t1523/t1534/t1711 covered by the full list): **88 `.s`
  per side, 0 differences**; the 19 programs without `.s` are
  expected compile rejections (rc 1 on both sides, e.g. the
  `tests/substr/*-neg.prg` and `tests/byte-substr/limit-*.prg`
  fixtures).
- `tests/atokens-bb/programs/atokens_spec_adapted.prg` (20,121
  lines, slow in both binaries, not in the full list) compiled
  separately in `--instrument` mode on both sides: `.s`
  byte-identical (24,272,980 bytes per side), rc and stderr
  identical. (Note: round 83 measured 24,269,993 bytes per side;
  the before side here is the round-83 tree, not the round-82
  tree, so the size differs legitimately.)
- Branch exercise in the cluster (before `.s`, normal mode): the
  Dyn first-argument path via the 3 `tests/dyn-substr/*.prg`
  programs; the Dyn position/length branch (with its `return;`) in
  32 `.s` files (those containing `hbc_type_error`); the snapshot
  branch in 76 `.s` files (those containing `call hbc_strcpy`);
  `call hbc_substr` in 81 `.s` files.
- Instrument manifest **1993/1993** (header instrument true;
  1993 data rows row-audited, all `pass=true`; kinds: 1163 pos2 +
  616 neg + 70 posx + 66 streams2 + 57 pos + 9 posxe + 8 posx2 +
  2 streams + 1 posneg + 1 cli), records in
  `gen/linux-full-instrument-r84/`.
- Normal manifest **1992/1993** (header instrument false; only
  FAIL `tests/t230_registry_guard.prg`, the expected
  instrument-only guard, not a regression).
- Label audit 0 collisions (533 templates, 1543 occurrences;
  `tools/audit_labels.py`).
- Incident: an early `cat` of `~/workspace/hr-gate83/run-manifest`
  dumped the compiled binary into a session log (it is an ELF, not
  a script); harmless, but the runner is invoked as a binary, never
  `cat`-ed. `list84.txt` was built with absolute paths (grep from
  an absolute root), so gate stems carry the full path prefix —
  cosmetic only; the gate itself ran correctly.

## Next candidates, in match order

`padr` (now L15828, 24 lines), then `hb_atokens` (L15901, 85
lines), `hb_jsonencode` (L15986, 52 lines) — each with its own
study. `substr` is done; do not re-move it.

## State

No commit, no push. HEAD local still 45f6b8ca; remote still 3657916
(verified in round 83; not re-checked this round). Next push must
rebase onto 3657916, not ea61271. README and
docs/BASELINE-2026-11-13.md intact. Accumulated unpushed patch:
10 modified files + 74 new notes + 59 new modules; real figure
hbc.rs 52,081 (HEAD) -> 30,089 lines.
