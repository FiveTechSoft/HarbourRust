# HBC split: the hb_atokens arm of cg_expr_inner — round 86 (2026-12-09)

## What moved

The `hb_atokens` arm of `cg_expr_inner` named in the round-85 handoff:
old `hbc.rs` lines 15879–15963, **85 lines** (confirmed by
`~/workspace/hr-gate86/audit86.py`, as the round-85 note said), moved
to a new module `src/cg_hb_atokens.rs` (166 lines) as a dispatcher:
`pub(crate) fn handles(id: &str) -> bool`
(`is_builtin(id, "hb_atokens")`, the guard moved inside) plus
`pub(crate) fn cg_hb_atokens_builtin(args, env, sigs, strs, out, target)`
(the moved arm, verbatim). The arm covers clean-room `hb_ATokens`:
rdi/rsi = string, rdx/rcx = separator (mode 1), r8 = mode (0 default,
1 string separator, 2 whole string), r9 = flags (bit0 skip, bit1
double-quote only). The result is a DArrS (cells + count,
`hbc_aclone_s` convention). Slots: 0/8 result, 16/24 string, 32/40
separator, 48 flags, 56 mode. The checker applies `val_lowering_gap`
to every argument; the arm asserts the SAME classifier here (panics
on an internal checker bug). A borrowed Dyn iterator (2 args, first a
Dyn Var) takes the `.Latborrow` path; a non-stringable first argument
(and no borrowed iterator) evaluates all args for effects and calls
`hbc_atokens_arg_error`; separator and flags are evaluated for effects
even when ignored; owned temporaries are freed after the
`hbc_atokens` call.

`src/hbc.rs`: 30,067 → **29,984 lines** (−83 net: 85 lines out,
1 dispatch line + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a single dispatch arm placed exactly where it
stood (after the `descend` arm, before `hb_jsonencode`):

```rust
Expr::Call(id,args) if cg_hb_atokens::handles(id) => { cg_hb_atokens::cg_hb_atokens_builtin(args,env,sigs,strs,out,target); }
```

plus `mod cg_hb_atokens;` next to `mod cg_padr;`. No final
`unreachable!` arm was needed: the arm is guarded, so the match
keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm
(round-78 lesson).

## Separability audit (before touching anything)

- `cg_expr_inner` (starts line 15416) is one `match e` with 123
  top-level arms. The `hb_atokens` arm appears exactly once at top
  level (`~/workspace/hr-gate86/audit86.py`, stateful Rust scanner as
  in rounds 75–85), so one dispatch arm at its position preserves
  match order exactly. The only earlier `Expr::Call` arms are
  `@dynchain`/`@dynchain_d` (disjoint ids), the dbf-result dispatcher
  (dbf names), `iif`, the round-82 `hb_isstring` dispatcher, the
  round-81 `isnumeric`/`isarray` dispatcher, `valtype`, the
  `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs`
  (Dyn), `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64),
  `hb_ntos` (F64) and `hb_ntos` (Dyn), the round-83 `hb_cstr`
  dispatcher, the `str`/`hb_ntos` arm, the round-84 `cg_substr`
  dispatcher, the round-85 `cg_padr` dispatcher and `descend` — all
  disjoint from `hb_atokens`, and no other dispatcher `handles`
  mentions this name (no `hb_atokens` occurs in any other
  `src/cg_*.rs`).
- 1 `return` (L15900, the arg-error branch) / 0 `break`/`continue`,
  0 bare `e`, 0 bare `id` in the body; 15 `args` uses; brace balance
  19/19; no nested fns; one closure let (`stringable`, param
  `a: &Expr`) plus the `|nm: &str|` closure inside the
  `val_lowering_gap` call — neither shadows `e`. The match IS the
  last statement of `cg_expr_inner` (closes at line 16470, function
  at 16471), so the `return;` inside the moved body returns from the
  dispatcher instead of from `cg_expr_inner` with identical effect
  (round-54/84 lesson).
- The 15 lines the scanner blanks are all `//` comments, not
  multiline string-literal continuations, so no round-79 dedent
  hazard (every body line starts with >= 12 spaces).
- Free identifiers, all resolved via `super::`: fns `cg_expr`,
  `cg_val_discard_arg`, `cg_value`, `expr_ty`, `fresh_lbl`,
  `val_lowering_gap` (private fns of hbc.rs, visible to its child
  modules); re-export `is_builtin` (hbc.rs L91
  `pub(crate) use builtin_names::{...}`); types `CgLocal`, `Expr`,
  `Sig`, `Target`, `Ty` (enum variants resolve through them);
  `format!`/`matches!`/`panic!` are std macros.
- Forced deviations from the usual dispatcher shape: (a) the arm has
  a guard, so the guard moves inside `handles` (round-78 lesson);
  (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
  parameter at all (round-74 lesson in its strongest form, as in
  rounds 82–85); `args` keeps the exact bound type `&Vec<Expr>`
  (round-76 lesson); (c) the body uses bare `e` ZERO times, so no
  extra `e` parameter is needed (round-77/79/80/84 lesson) — the
  only closures take their own parameters (`a`, `nm`), none of them
  `e`; (d) uniform strip-8 dedent, inverse check 0 lines different.

## Verification (gate 86)

- BEFORE binary saved in `~/workspace/hr-gate86/hbc-before`
  (sha `e2fc5e37…`, built from the round-85 tree) with
  `hbc-before.rs`; gate inputs/outputs in `~/workspace/hr-gate86/`
  (persistent, not `/tmp`).
- Build OK 1m28s release (rustc 1.100.1), **9 warnings**
  (unchanged — no `id` parameter, rounds 82–85); cargo test
  **142/142**.
- Bytecheck hello + t1711 in both modes: `.s`/`.err`/`.rc` and
  execution output identical; the only `.out` differences are the
  embedded before/after paths (round-34 lesson, not a code
  difference).
- Assembler-identity gate, `--instrument` mode, atokens sample
  (`~/workspace/hr-gate86/list86.txt`, 96 programs: 46 calling
  `hb_atokens` in some form, t1523/t1534/t1711, hello, 50 general):
  **63 `.s` per side, 0 differences**.
- Assembler-identity gate, normal mode, same 96 programs:
  **64 `.s` per side, 0 differences**.
- Branch exercise in the cluster (before `.s`, `--instrument`
  mode): `call hbc_atokens` in 20 files (56 calls);
  `hbc_atokens_arg_error` in 7 files; the borrowed-iterator path
  (`.Latborrow`) in 4 files; the owned-temp release
  (`call hbc_freestr`) in 20 files.
- `tests/atokens-bb/programs/atokens_spec_adapted.prg` (20,121
  lines) compiled separately before/after × instrument/normal in
  parallel (`~/workspace/hr-gate86/spec/run_spec.sh`): `.s`
  byte-identical in both modes (24,272,980 bytes instrument,
  24,269,993 bytes normal), `.err`/`.rc` identical, rc 0 on all
  four; the only `.out` differences are the embedded before/after
  paths (round-34 lesson). Slow in BOTH binaries (pre-existing, not
  a regression); it shared 1.5 CPUs with the two manifest runs this
  round, so the four compiles took ~30 min wall time.
- Instrument manifest **1993/1993** (header instrument true;
  1993 data rows row-audited, all `pass=true`; kinds: 1163 pos2 +
  616 neg + 70 posx + 66 streams2 + 57 pos + 9 posxe + 8 posx2 +
  2 streams + 1 posneg + 1 cli), records in
  `gen/linux-full-instrument-r86/`.
- Normal manifest **1992/1993** (header instrument false; only
  FAIL `tests/t230_registry_guard.prg`, the expected
  instrument-only guard, not a regression), records in
  `gen/linux-full-normal-r86/`.
- Label audit 0 collisions (533 templates, 1543 occurrences;
  `tools/audit_labels.py`).
- List built with relative paths (round-84 lesson), so gate stems
  carry no path prefix. Incident: the first `run_spec.sh` launch
  reported an output-drain timeout; inspection (`ps`) showed it
  was a single set of 4 jobs, each `hbc` having forked one child
  `hbc` — not a duplicate launch — and it completed normally.

## Next candidates, in match order

`hb_jsonencode` (now L15881, 52 lines — verify in the current tree
before citing; it sat at L15964 before this round's −83 shift), then
`hb_jsondecode`, `ctod` — each with its own study. `hb_atokens`
is done; do not re-move it.

## State

No commit, no push. HEAD local still 45f6b8ca; remote verified
3657916 via `git ls-remote` at the start of this round. Next push
must rebase onto 3657916, not ea61271. README and
docs/BASELINE-2026-11-13.md intact. Accumulated unpushed patch:
10 modified files + 76 new notes + 61 new modules; real figure
hbc.rs 52,081 (HEAD) -> 29,984 lines.
