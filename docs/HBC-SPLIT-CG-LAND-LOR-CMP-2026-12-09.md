# HBC split: combined `LAnd`/`LOr`/`Cmp` arm of `cg_expr_inner` → `src/cg_land_lor_cmp.rs` (round 142, 2026-12-09)

Split of `src/hbc.rs`, same method as rounds 14-141. The combined
`LAnd`/`LOr`/`Cmp` arm of `cg_expr_inner` was separable whole and
moved to the new module `src/cg_land_lor_cmp.rs` (86 lines,
measured) as dispatcher `handles` + `cg_land_lor_cmp_builtin`,
same shape as rounds 54-141.

## The arm

Single arm in `cg_expr_inner`, L15636-L15643 pre-move (8 lines: 1
pattern, 6 body lines, 1 closing line), confirmed by
`~/workspace/hr-gate142/audit142.py`:

```rust
Expr::LAnd(_, _) | Expr::LOr(_, _) | Expr::Cmp(..) => {
    // A logical VALUE (hk198: comparisons produce logicals):
    // the same conditional-jump machinery as conditions,
    // materialized to 0/1. Short-circuit preserved (hk203).
    let k = fresh_lbl();
    cg_cond_jump(e, env, sigs, strs, out, target, &format!(".Lbt{}", k));
    out.push_str(&format!("    xor %eax, %eax\n    jmp .Lbe{}\n.Lbt{}:\n    mov $1, %rax\n.Lbe{}:\n", k, k, k));
}
```

The dispatch arm sits exactly where the arm stood (after the
round-141 LNot catch-all, before the `Inc` arm). `mod
cg_land_lor_cmp;` after `mod cg_lnot;` (L122).

## Study

- The arm is a single contiguous run among the tail arms, found by
  exact pattern text restricted to the `cg_expr_inner` span — the
  text occurs in many other functions, but within the span it hits
  ONCE (L15636), immediately after the LNot catch-all.
- 0 `return` / 0 `break` / 0 `continue`; ZERO closures. Braces 5/5
  in the span: 1 structural open + 1 `{}` in the `.Lbt{}` format +
  3 `{}` in the push_str format, against 1 + 3 format closes + 1
  structural close (round-139/141 lesson: the format braces count
  — the first draft of this note said "5 body lines"; the arm has
  6: 3 comment + 3 code lines, 8 − 2).
- Body uses `e` 1, `env` 1, `sigs` 1, `strs` 1, `out` 2, `target` 1,
  `cg_cond_jump` 1, `fresh_lbl` 1; no `args`.
- Free names beyond the parameters: `cg_cond_jump`, `fresh_lbl`,
  `CgLocal`, `Expr`, `Sig`, `Target` — all imported by name via
  `use super::{...}` (no `Ty`: no guard comparison).
- Forced deviation (round-141 warning, honoured): the body calls
  `cg_cond_jump(e, ...)` with the WHOLE expression `e`, so the
  dispatcher takes `e: &Expr` as its first parameter alongside
  (env, sigs, strs, out, target); every parameter is used, none
  `_`-prefixed. The three variants share one arm, so there is no
  payload binding to take instead.
- Catch-all REQUIRED (round-137 lesson): guards do not count for
  exhaustivity (E0004), and after moving the arm NO later arm in
  `cg_expr_inner` matches LAnd/LOr/Cmp (next arm is `Inc`), so
  `Expr::LAnd(_, _) | Expr::LOr(_, _) | Expr::Cmp(..) =>
  unreachable!("land/lor/cmp handled by cg_land_lor_cmp"),`
  follows the dispatch arm. It is really unreachable (`handles()`
  always true) and emits nothing.
- No other `cg_*` module holds an LAnd/LOr/Cmp codegen arm. The
  audit's first run tripped on two plain mentions and was corrected
  to assert on match arms (`... =>`) only: cg_dynchain.rs:124
  constructs an `Expr::Cmp` to feed `cg_cond_jump`, and
  cg_valtype.rs:136 is a `matches!()` predicate in ValType
  classification — neither is a codegen arm. `cg_cond_jump`
  itself (still in hbc.rs) holds its own Cmp/LAnd/LOr arms — that
  is the condition machinery this arm CALLS, not a dispatcher
  (round-139 lesson: the other `Expr::Log(b) => {` in
  `cg_cond_jump` stays intact — same here).
- Marker specificity: the arm emits, per logical-VALUE site,
  exactly one `.Lbt{k}:` label definition. `.Lbt` / `.Lbe` occur
  nowhere else in `src/*.rs`, so counting `^.Lbt\d+:` DEFINITIONS
  in a `.s` is arm-specific. `xor %eax, %eax` was NOT used as the
  marker: it also occurs in runtime helpers (round-134 lesson).
  Nested comparisons inside a condition are NOT value sites: in
  `? ((1 == 1) .AND. (2 == 2))` the inner Cmps are evaluated by
  `cg_cond_jump` as jumps to the outer `.Lbt` label — 1 definition,
  not 3.

## Coverage

PASS in both modes, before and after (covcheck142.py, FAILURES: 0;
cov-after/ byte-identical to cov-before/, excluding `.exe` per the
round-129 lesson): 12 new probes in
`~/workspace/hr-gate142/probes/` — cmp_eq_true (`? (1 == 1)`, 1
def, `"\n.T."`), cmp_eq_false (`? (1 == 2)`, 1, `"\n.F."`), cmp_gt
(`? (3 > 2)`, 1, `"\n.T."`), cmp_ne (`? (1 != 2)`, 1, `"\n.T."`),
land_local (`LOCAL x := .T.` + `? (x .AND. .T.)`, 1, `"\n.T."`),
land_false (`? (.T. .AND. .F.)`, 1, `"\n.F."`), lor_true
(`? (.F. .OR. .T.)`, 1, `"\n.T."`), lor_local (`LOCAL x := .F.`
+ `? (x .OR. .T.)`, 1, `"\n.T."`), cmp_assign (`LOCAL b :=
(1 == 1)` + `? b`, 1, `"\n.T."` — assignment is a value position;
`? b` is a Var, not a site), land_nested_cmp
(`? ((1 == 1) .AND. (2 == 2))`, 1, `"\n.T."` — inner Cmps are
conditions, not sites), land_shortcircuit (`? (.F. .AND.
(1 == 1))`, 1, `"\n.F."` — short-circuit preserved, hk203),
cmp_two_sites (`? (1 == 1)` + `? (2 == 2)`, 2, `"\n.T.\n.T."`) —
plus the 6 round-141 LNot probes + negative control, the 5
round-140 Dyn LNot probes, the 5 round-139 log probes, the 4
round-138 nil probes, the 4 round-137 int probes and the 5
round-135/136 dyn probes as neighbor regression and the dyndisp
check.sh ALL GREEN on both binaries.

Assembler gate 94/94 PASS in both modes (80 from round 141 + 12
new logic probes + t599/t600, which exercise the arm; 83 `.s` per
side in each mode; the other 11 are the expected compile
rejections). New note
docs/HBC-SPLIT-CG-LAND-LOR-CMP-2026-12-09.md (this file, 140 lines).

Next candidate: the `Inc` arm of `cg_expr_inner` (L15639
post-splice), then `Var`, … Note for the `Inc` study: the arm has
two branches (Dyn vs typed, with `RefI64` / `i64_meta_ref`
sub-branches) and an `if *prefix` tail in each; the body is long
and uses `fresh_lbl` and `v.off`/`v.ty` locals — measure the span
and the brace count (including the `{k}` format pairs) before
deciding separability, and check for `return`/`break`/`continue`
with the word-boundary regex.

## Verification

- Build OK 1m29s rustc 1.100.1, 9 warnings (build142.log, after
  binary sha bab93e61…; before binary sha 5ae14ccd… — identical to
  the round-141 after binary: no tree change since).
- cargo test 142/142 (cargotest142.log).
- hello byte-exact and t1711 byte-exact in both modes
  (bytecheck142.log; the `.out` diffs are only the embedded
  before/after path, round-34 lesson, verified normalizing).
- Audit 0 collisions in the move sense (audit142.py: the only
  `cg_*` mentions are the two non-arms above; `.Lbt`/`.Lbe`
  occur only in this arm).
- Instrument manifest 1993/1993 row-audited (header instrument
  true; 1993 rows, all pass=true; 0 FAIL lines).
- Normal manifest 1992/1993 (header instrument false; 1993 rows;
  only FAIL t230_registry_guard, the instrument-only guard —
  expected ceiling, not a regression).
- Remote verified at start and end: 920a742, no changes; no rebase
  or merge. No commit, no push.
- Gate inputs and before binary in `~/workspace/hr-gate142/`.
  Accumulated unpushed patch: 10 modified files + 132 new notes +
  117 new modules; real figure hbc.rs 52,081 (HEAD) -> 29,422 lines.
