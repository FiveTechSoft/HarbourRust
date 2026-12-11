# HBC split: the padr arm of cg_expr_inner — round 85 (2026-12-09)

## What moved

The `padr` arm of `cg_expr_inner` named in the round-84 handoff:
old `hbc.rs` lines 15828–15851, **24 lines**, moved to a new module
`src/cg_padr.rs` (96 lines) as a dispatcher:
`pub(crate) fn handles(id: &str) -> bool`
(`is_builtin(id, "padr")`, the guard moved inside) plus
`pub(crate) fn cg_padr_builtin(args, env, sigs, strs, out, target)`
(the moved arm, verbatim). The arm covers `PadR(x, n)`, which returns
an OWNED string: an owned temporary source stays live through the
count call, a borrowed source is snapshotted when the count argument
can run code (`expr_has_call`), a Dyn width goes through the tag
dispatch (integers exact, floats truncate toward zero, a non-numeric
width is 0), and a temporary/snapshot source is freed after
`hbc_padr` returns.

Correction to the round-82 note (confirmed by the round-84 note and
by `~/workspace/hr-gate85/audit85.py`): the `padr` arm is 24 lines
(L15828–15851), not 73.

`src/hbc.rs`: 30,089 → **30,067 lines** (−22 net: 24 lines out,
1 dispatch line + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a single dispatch arm placed exactly where it
stood (after the `cg_substr` dispatcher, before `date`):

```rust
Expr::Call(id,args) if cg_padr::handles(id) => { cg_padr::cg_padr_builtin(args,env,sigs,strs,out,target); }
```

plus `mod cg_padr;` next to `mod cg_substr;`. No final
`unreachable!` arm was needed: the arm is guarded, so the match
keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm
(round-78 lesson).

## Separability audit (before touching anything)

- `cg_expr_inner` (starts line 15415) is one `match e` with 123
  top-level arms. The `padr` arm appears exactly once at top level
  (`~/workspace/hr-gate85/audit85.py`, stateful Rust scanner as in
  rounds 75–84), so one dispatch arm at its position preserves match
  order exactly. The only earlier `Expr::Call` arms are
  `@dynchain`/`@dynchain_d` (disjoint ids), the dbf-result dispatcher
  (dbf names), `iif`, the round-82 `hb_isstring` dispatcher, the
  round-81 `isnumeric`/`isarray` dispatcher, `valtype`, the
  `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs`
  (Dyn), `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64),
  `hb_ntos` (F64) and `hb_ntos` (Dyn), the round-83 `hb_cstr`
  dispatcher, the `str`/`hb_ntos` arm and the round-84 `cg_substr`
  dispatcher — all disjoint from `padr`, and no other dispatcher
  `handles` mentions this name (no `padr` occurs in any other
  `src/cg_*.rs`).
- 0 `return`/`break`/`continue`, 0 bare `e`, 0 bare `id` in the
  body; 7 `args` uses; brace balance 5/5; no nested fns; no closure
  lets. The match IS the last statement of `cg_expr_inner` (closes
  at line 16492, function at 16493), so a `return;` inside the moved
  body would return from the dispatcher instead of from
  `cg_expr_inner` with identical effect (round-54 lesson) — moot
  here, the body has none.
- The 5 lines the scanner blanks are all `//` comments, not
  multiline string-literal continuations, so no round-79 dedent
  hazard (every body line starts with >= 12 spaces).
- Free identifiers, all resolved via `super::`: fns
  `cg_dyn_count_or_zero`, `cg_expr`, `cg_value`, `expr_has_call`,
  `expr_ty` (private fns of hbc.rs, visible to its child modules);
  re-export `is_builtin` (hbc.rs L91
  `pub(crate) use builtin_names::{...}`); types `CgLocal`, `Expr`,
  `Sig`, `Target`, `Ty` (enum variants resolve through them);
  `matches!` is a std macro.
- Forced deviations from the usual dispatcher shape: (a) the arm has
  a guard, so the guard moves inside `handles` (round-78 lesson);
  (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
  parameter at all (round-74 lesson in its strongest form, as in
  rounds 82–84); `args` keeps the exact bound type `&Vec<Expr>`
  (round-76 lesson); (c) the body uses bare `e` ZERO times, so no
  extra `e` parameter is needed (round-77/79/80 lesson); (d)
  uniform strip-8 dedent, inverse check 0 lines different.

## Verification (gate 85)

- BEFORE binary saved in `~/workspace/hr-gate85/hbc-before`
  (sha `14fca37b…`, built from the round-84 tree) with
  `hbc-before.rs`; gate inputs/outputs in `~/workspace/hr-gate85/`
  (persistent, not `/tmp`).
- Build OK 1m34s release (rustc 1.100.1), **9 warnings**
  (unchanged — no `id` parameter, rounds 82–84); cargo test
  **142/142**.
- Bytecheck hello + t1711 in both modes: `.s`/`.err`/`.rc` and
  execution output identical; the only `.out` differences are the
  embedded before/after paths (round-34 lesson, not a code
  difference).
- Assembler-identity gate, `--instrument` mode, padr sample
  (`~/workspace/hr-gate85/list85.txt`, 62 programs: 22 calling
  `padr`, t1523/t1534/t1711, hello, 36 general): **51 `.s` per
  side, 0 differences**.
- Assembler-identity gate, normal mode, same 62 programs:
  **52 `.s` per side, 0 differences**.
- Branch exercise in the cluster (before `.s`, `--instrument`
  mode): `call hbc_padr` in 16 files; the snapshot branch
  (`call hbc_strcpy`) in 18 files; the temp/snapshot release
  (`call hbc_freestr`) in 22 files; the Dyn-width path
  (`hbc_dyn_to_i64`) in 1 file.
- Instrument manifest **1993/1993** (header instrument true;
  1993 data rows row-audited, all `pass=true`; kinds: 1163 pos2 +
  616 neg + 70 posx + 66 streams2 + 57 pos + 9 posxe + 8 posx2 +
  2 streams + 1 posneg + 1 cli), records in
  `gen/linux-full-instrument-r85/`.
- Normal manifest **1992/1993** (header instrument false; only
  FAIL `tests/t230_registry_guard.prg`, the expected
  instrument-only guard, not a regression), records in
  `gen/linux-full-normal-r85/`.
- Label audit 0 collisions (533 templates, 1543 occurrences;
  `tools/audit_labels.py`).
- List built with relative paths this round (round-84 lesson), so
  gate stems carry no path prefix.

## Next candidates, in match order

`hb_atokens` (now L15879, 85 lines), then `hb_jsonencode` (now
L15964, 52 lines) — each with its own study. `padr` is done; do not
re-move it.

## State

No commit, no push. HEAD local still 45f6b8ca; remote verified
3657916 via `git ls-remote` at the start of this round. Next push
must rebase onto 3657916, not ea61271. README and
docs/BASELINE-2026-11-13.md intact. Accumulated unpushed patch:
10 modified files + 75 new notes + 60 new modules; real figure
hbc.rs 52,081 (HEAD) -> 30,067 lines.
