# HBC split: the hb_isstring arm of cg_expr_inner — round 82 (2026-12-08)

## What moved

The hb_isstring arm of `cg_expr_inner` named in the round-81
handoff: its single guarded arm, old `hbc.rs` lines 15770–15780,
**11 lines**, moved to a new module `src/cg_hb_isstring.rs` (69
lines) as a dispatcher: `pub(crate) fn handles(id: &str) -> bool`
(`is_builtin(id, "hb_isstring")`, the guard moved inside) plus
`pub(crate) fn cg_hb_isstring_builtin(args, env, sigs, strs, out,
target)` (the moved arm, verbatim). The arm covers `HB_ISSTRING(x)`:
.F. for literal Log/Float values and for a Var of a statically
non-string, non-Dyn type; .T. for a Var of a string type
(`Str`/`StrOwn`/`RefStrOwn`); otherwise it lowers to a `valtype`
call and tests the first byte for 'C' (67).

`src/hbc.rs`: 30,199 → **30,190 lines** (−9 net: 11 lines out, 1
dispatch line + 1 `mod` line in). The arm is replaced in
`cg_expr_inner` by a dispatch arm placed exactly where it stood
(after `iif`, before the round-81 `isnumeric`/`isarray` dispatcher):

```rust
Expr::Call(id, args) if cg_hb_isstring::handles(id) => { cg_hb_isstring::cg_hb_isstring_builtin(args, env, sigs, strs, out, target); }
```

plus `mod cg_hb_isstring;` next to `mod cg_isnumeric_isarray;`. No
final `unreachable!` arm was needed: the arm is guarded, so the match
keeps its round-75 final `Expr::Call(_, _) => unreachable!(...)` arm
(round-78 lesson).

## Separability audit (before touching anything)

- `cg_expr_inner` (old lines 15412–16603) is one `match e` with 124
  top-level arms. The hb_isstring arm appears exactly once at top
  level (`~/workspace/hr-gate82/audit82.py`, stateful Rust scanner as
  in rounds 75–81), so one dispatch arm at its position preserves
  match order exactly. The only earlier `Expr::Call` arms are
  `@dynchain`/`@dynchain_d` (disjoint ids), the dbf-result dispatcher
  (dbf names) and `iif` -- all disjoint from `hb_isstring`, and no
  other dispatcher `handles` mentions this name (the type checker at
  old L6581 and the move analysis at old L13701 use `hb_isstring` in
  other functions, not in this match).
- 0 `return`, 0 `break`/`continue`, 0 bare `e`; brace balance 6/6;
  no nested fns; no closures; no multiline string literals (no
  round-79 dedent hazard). The match IS the last statement of
  `cg_expr_inner` (closes at old line 16602, function at 16603,
  nothing after) -- irrelevant here, since the arm has no `return`.
- Free identifiers, all resolved via `super::`: fns `cg_expr`,
  `expr_ty` (private fns of hbc.rs, visible to its child modules);
  re-exports `is_builtin` and const `INTERNAL_VALTYPE` (hbc.rs L89
  `pub(crate) use builtin_names::{...}`); types `CgLocal`, `Expr`,
  `Sig`, `Target`, `Ty` (enum variants resolve through them).
- Forced deviations from the usual dispatcher shape:
  (a) the guard moves into `handles(id: &str)` (round-78 lesson),
  unparenthesised (round-54 lesson). The dispatch arm sits exactly
  where the arm stood, so guard order is unchanged.
  (b) the body uses `id` ZERO times, so the dispatcher takes NO `id`
  parameter at all -- the round-74 lesson in its strongest form: an
  unused parameter would raise warnings 9 -> 10; omitting it keeps
  the build at 9 warnings with no rename. `args` keeps the exact
  bound type `&Vec<Expr>` (round-76 lesson).
  (c) the body uses bare `e` zero times, so the dispatcher needs NO
  extra `e` parameter (round-77 lesson checked and not applicable).
  (d) every body line starts with 12 spaces (indents 12/16 only), so
  the dedent strips 8 spaces from each line; there are no
  string-continuation lines to protect (round-79/81 lesson). The
  inverse check passes with 0 lines different.
- No true multiline-string hazard: the new module's brace balance is
  8 pairs (stateful scanner, comments and strings blanked).

## Move

`~/workspace/hr-gate82/move82.py` (same shape as move81.py, with
the span invariants asserted before writing anything). First
attempt compiled clean: build OK, warnings still 9, no revert
needed. The before binary (`~/workspace/hr-gate82/hbc-before`, sha
`6968165c4212dd96c5c35e9fc3504d5f4af932ca429d2cfac4e19b7eaee10340`)
was built from the unmodified tree (saved
`~/workspace/hr-gate82/hbc-before.rs`, sha
`3c8affbaa5346f40fdbc661559db49ed8de91636d2315826877d9e595333bce9`).
Gate entries and binaries live in `~/workspace/hr-gate82`
(persistent, round-64 lesson), not /tmp.

## Verification

- Build OK 1m30s release (rustc 1.100.1), 9 warnings; `cargo test`
  142/142.
- hello and t1711 byte-exact in normal and --instrument modes
  (`.s`/`.err`/`.rc` and run channels identical; hello run output
  "resultado de z: 32 / hola desde una funcion...", t1711 "1.75 0.25
  1.5"). The 4 `.out` differences in the byte check are only the
  embedded before/after path (round-34 lesson, not a code difference).
- Assembler gate, --instrument mode (`~/workspace/hr-gate82/
  gate82.sh`, list of 2317 programs: round-81 list + the
  `tests/user-overrides/internal_valtype.prg` isstring program that
  was not in it): **2317 programs, 1554 `.s` per side, 0 differences**
  (`.s`, rc, stderr identical).
- Assembler gate, normal mode, isstring cluster only (round-67
  lesson): **10 programs, 8 `.s` per side, 0 differences** (6
  isstring-cluster programs + hello + t1711 + t1523/t1534; the
  latter two are expected compile rejections, rc 1 on both sides,
  no `.s` either side).
- t1523/t1534/t1711 compile rc 0/1 as expected in both modes, both
  binaries (t1711 also via the byte check).
- Full manifest in --instrument mode: **1993/1993** row-audited
  (header instrument true; 1249 exact channels + 616 expected
  compile rejections + 127 legacy pos trims + 1 cli = 1993;
  records `gen/linux-full-instrument-r82`).
- Full manifest in normal mode: **1992/1993** (header instrument
  false; the single FAIL is `tests/t230_registry_guard.prg`, the
  expected instrument-only guard, not a regression).
- Label audit: 0 collisions (533 templates, 1543 occurrences).
- Branch exercise in the instrument gate (before `.s`): the
  valtype-lowering branch (`cmpb $67, (%rax)`) appears in all 6
  isstring-cluster programs (8 occurrences total:
  literal-array-predicates 1+2, shared-tail-predicates 1+1,
  timestamp-phase1 1, user-overrides 2).

## Coverage limits (pre-existing, not regressions)

- Only 6 programs in the tree call `hb_isstring` directly; all 6
  are in the gate. The `tools/check_isstring.py` oracle checker
  (real Harbour, Linux/Wine) was not run -- it is outside the
  assembler-identity gate and needs the oracle, absent in this VM.
- Nothing in this arm is Windows-only or thread-related.

## Next candidates

In match order, the remaining `Expr::Call` arms of `cg_expr_inner`,
each with its own study: `hb_cstr` (L15797, 61 lines), `substr`
(L15859, 70 lines + its Dyn one-liner L15858), `padr` (L15929, 73
lines), `hb_atokens` (L16002, 85 lines), `hb_jsonencode` (L16087,
52 lines), and further down the `file` arm and the `str`/`hb_ntos`
Dyn arms.
