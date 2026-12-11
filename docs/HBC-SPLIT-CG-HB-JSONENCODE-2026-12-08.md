# HBC split: the hb_jsonencode arm of cg_expr_inner — round 87 (2026-12-09)

## What moved

The `hb_jsonencode` arm of `cg_expr_inner` named in the round-86 handoff:
old `hbc.rs` lines 15881–15932, **52 lines** (confirmed by
`~/workspace/hr-gate87/audit87.py`, exactly as the round-86 note said —
unlike `hb_cstr`, which was 34 lines not 61, and `padr`, 24 not 73),
moved to a new module `src/cg_hb_jsonencode.rs` (124 lines) as a
dispatcher: `pub(crate) fn handles(id: &str) -> bool`
(`is_builtin(id, "hb_jsonencode")`, the guard moved inside) plus
`pub(crate) fn cg_hb_jsonencode_builtin(args, env, sigs, strs, out, target)`
(the moved arm, verbatim). The arm builds the `hb_JsonEncode` request
struct on the stack (hrjson.c layout): 0 kind, 8 int/bool/date value or
container pointer or dyncell tag, 16 str len / dyncell payload /
container count, 24 the float meta for kind 2. The double value travels
in xmm0. Kinds: 1 int, 2 float, 3 bool, 4 string, 5 date, 6 hash,
7/8/10 arrays, 9 Dyn, 0 other. An owned string temporary releases after
the call (`hbc_freestr`, result saved across it on the stack).

`src/hbc.rs`: 29,984 → **29,934 lines** (−50 net: 52 lines out,
1 dispatch line + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a single dispatch arm placed exactly where it
stood (after the `cg_hb_atokens` dispatcher, before `hb_jsondecode`):

```rust
Expr::Call(id,args) if cg_hb_jsonencode::handles(id) => { cg_hb_jsonencode::cg_hb_jsonencode_builtin(args,env,sigs,strs,out,target); }
```

plus `mod cg_hb_jsonencode;` next to `mod cg_hb_atokens;`. No final
`unreachable!` arm was needed: the arm is guarded, so the match
keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm
(round-78 lesson).

## Separability audit (before touching anything)

- `cg_expr_inner` (starts line 15417) is one `match e` with 123
  top-level arms. The `hb_jsonencode` arm appears exactly once at top
  level (`~/workspace/hr-gate87/audit87.py`, stateful Rust scanner as
  in rounds 75–86), so one dispatch arm at its position preserves
  match order exactly. The only earlier `Expr::Call` arms are
  `@dynchain`/`@dynchain_d` (disjoint ids), the dbf-result dispatcher
  (dbf names), `iif`, the round-82 `hb_isstring` dispatcher, the
  round-81 `isnumeric`/`isarray` dispatcher, `valtype`, the
  `__defaultnil`/`hb_default` and `hb_defaultvalue` arms, `abs`
  (Dyn), `min`/`max` (Dyn, len 2), `str` (Dyn), `str` (f64),
  `hb_ntos` (F64) and `hb_ntos` (Dyn), the round-83 `hb_cstr`
  dispatcher, the `str`/`hb_ntos` arm, the round-84 `cg_substr`
  dispatcher, the round-85 `cg_padr` dispatcher, the round-86
  `cg_hb_atokens` dispatcher and `descend` — all disjoint from
  `hb_jsonencode`, and no other dispatcher `handles` mentions this
  name (no `hb_jsonencode` occurs in any other `src/cg_*.rs`).
- 0 `return` / 0 `break`/`continue`, 0 bare `e`, 0 bare `id` in the
  body; 7 `args` uses; brace balance 11/11; no nested fns; no
  closures at all, so no `e`-shadowing question arises. The 8 lines
  the scanner blanks are all `//` comments, not multiline
  string-literal continuations, so no round-79 dedent hazard: every
  body line starts with >= 12 spaces.
- The match is NOT the last statement of `cg_expr_inner` (it closes
  L16387; the fn closes L16454 with code after the match), so a
  `return` inside the moved body would NOT have been equivalent —
  but the body has 0 returns, so the move is safe regardless
  (round-54/84 lesson, checked explicitly this round).
- The body uses `id` ZERO times, so the dispatcher takes NO `id`
  parameter at all (round-74 lesson in its strongest form, as in
  rounds 82–86: an unused parameter would raise warnings 9 -> 10;
  omitting it keeps the build at 9 warnings with no rename).
  `args` keeps the exact bound type `&Vec<Expr>` (round-76 lesson).
  The body uses bare `e` ZERO times, so no extra `e` parameter
  (round-77/79/80/84 lesson). Free identifiers resolve via `super::`:
  fns `cg_expr`, `cg_f64_load`, `cg_value`, `expr_ty`; re-export
  `is_builtin`; types `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`.
- `~/workspace/hr-gate87/move87.py`: span invariants asserted
  (braces 11/11, 0 return/break/continue, 0 bare e, 0 id, 7 args,
  8 blanked lines all comments, min indent 12), new-module brace
  balance 13 pairs, inverse check 0 lines different.

## Gate

- Build OK 1m28s release (rustc 1.100.1), **9 warnings** (unchanged);
  `cargo test --release` **142/142**.
- Bytecheck hello + t1711 in both modes: `.s`/`.err`/`.rc` and
  execution output identical; the 4 `.out` diffs are only the embedded
  before/after path (round-34 lesson, same as round 86).
- Assembler gate (`~/workspace/hr-gate87/gate87.sh`,
  `list87.txt`: 55 programs = 11 jsonencode-cluster + hello +
  t1523/t1534/t1711 + 40 general non-AFill): **0 differences in
  --instrument and in normal mode** (40 with `.s` each). Branch
  exercised: `call hbc_json_encode` in 6 cluster `.s` files in both
  modes (14 calls in `jsonencode_bb.prg` alone, 4 in
  `json-safety/strings`, 2 in `json-safety/arrays_numbers`).
- Full manifest (`tests/manifest.txt`, runner
  `~/workspace/hr-gate87/run-manifest`, `--target linux` space form,
  round-68 lesson): **--instrument 1993/1993** (header instrument
  true; 1993 rows audited, all pass=true; records
  `gen/linux-full-instrument-r87/`); **normal 1992/1993** (header
  instrument false; only FAIL `tests/t230_registry_guard.prg`, the
  expected instrument-only guard). The manifest's 8 json rows
  (`jsonencode-bb`, `jsondecode-bb`, `json-safety` programs + rejects)
  all pass.
- Label audit (`tools/audit_labels.py`): **0 collisions**
  (533 templates, 1543 occurrences).

## Incidents

- None in the move. A repo-wide `grep` for the cluster hung in
  `gen/` (round-70 lesson, repeated): killed it and grepped `tests/`
  only — 11 cluster `.prg` files use `hb_jsonencode`.
- `bytecheck87.sh` exits 1 on the 4 `.out` diffs, as in round 86:
  the script compares `.out` directly, but `.out` embeds the
  before/after output path; verified by diff after normalising the
  path that the `.out` diffs are path-only.

## Next candidate

`hb_jsondecode`, now **L15883–15893, 11 lines** (verified in the
current tree, not inherited): the text borrows, an owned temporary
releases after the call, result is the Dyn pair (rax tag, rdx
payload). Each candidate needs its own study.

## State

- Gate inputs and before binary in `~/workspace/hr-gate87/`
  (`hbc-before`, sha 740a42ff…, `hbc-before.rs`, `audit87.py`,
  `move87.py`, `gate87.sh`, `bytecheck87.sh`, `list87.txt`,
  manifest logs, `run-manifest`).
- Accumulated unpushed patch: 10 modified files + 77 new notes +
  62 new modules; real figure `hbc.rs` 52,081 (HEAD) -> 29,934 lines.
- HEAD local still 45f6b8ca; remote re-verified at the start of the
  round: 3657916 (no change). No rebase, no commit, no push; next
  push must rebase onto 3657916, not ea61271.
- README and `docs/BASELINE-2026-11-13.md` intact.
- Round 88 started (`hb_jsondecode` arm of `cg_expr_inner`).
