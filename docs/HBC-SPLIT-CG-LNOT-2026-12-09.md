# HBC split: `LNot` unguarded sibling arm of `cg_expr_inner` → `src/cg_lnot.rs` (round 141, 2026-12-09)

Split of `src/hbc.rs`, same method as rounds 14-140. The `LNot` arm
of `cg_expr_inner` without a guard was separable whole and moved to
the new module `src/cg_lnot.rs` (77 lines, measured) as dispatcher
`handles` + `cg_lnot_builtin`, same shape as rounds 54-140.

## The arm

Single arm in `cg_expr_inner`, L15633-L15636 pre-move (4 lines: 1
pattern, 2 body lines, 1 closing line), confirmed by
`~/workspace/hr-gate141/audit141.py` — the figure inherited from the
round-140 note (L15633 post-splice) was exact:

```rust
Expr::LNot(a) => {
    cg_expr(a, env, sigs, strs, out, target);
    out.push_str("    xor $1, %rax\n");
}
```

The dispatch arm sits exactly where the arm stood (after the Dyn
dispatch, before the `LAnd`/`LOr`/`Cmp` arm). `mod cg_lnot;` after
`mod cg_lnot_dyn;` (L121).

## Study

- The arm is a single contiguous run among the tail arms, found by
  exact pattern text restricted to the `cg_expr_inner` span — the
  text `Expr::LNot(a) => {` occurs in many other functions
  (`expr_names`, `cg_cond_jump` L17714, ...), but within the span it
  hits ONCE (L15633), immediately after the Dyn dispatch line.
  0 `return` / 0 `break` / 0 `continue`; ZERO closures. Braces 1/1
  (one structural pair, no format braces). Body uses `a` 1, `env` 1,
  `sigs` 1, `strs` 1, `out` 2 (cg_expr arg + push_str receiver),
  `target` 1, `cg_expr` 1; no bare `e`, no `args`.
- Free names beyond the parameters: `cg_expr`, `CgLocal`, `Expr`,
  `Sig`, `Target` — all via `use super::{...}` (no `Ty`: no guard
  comparison, so the round-126 lesson does not apply).
- `Expr::LNot` payload is `Box<Expr>` (hbc.rs enum:
  `LNot(Box<Expr>),             // .NOT. x (hk197)`), so the
  dispatcher takes `a: &Box<Expr>` (round-140 precedent) — the
  verbatim body `cg_expr(a, ...)` deref-coerces it to `&Expr`.
- No other cg_* module holds an `Expr::LNot` arm (audit141.py).
  Mentions in `factor_primary` / `llvm_scalar` / `macro_m1` /
  `module_static` / `optional_empty` / `pin_params` / `visit` /
  `block_ret` / `cell_len` are in unrelated functions, none a
  `cg_expr_inner` dispatcher.
- The two `LNot` arms were NOT collapsed (round-139/140 warning):
  guard order is preserved — Dyn dispatch first (L15633), sibling
  dispatch second (L15634).
- Exhaustivity (E0004, round-137 lesson): guards do not count, and
  after moving the sibling NO later arm in `cg_expr_inner` matches
  `LNot` (next arm is `LAnd`/`LOr`/`Cmp`), so a catch-all
  `Expr::LNot(_) => unreachable!("lnot handled by cg_lnot"),`
  follows the dispatch arm (L15635) — contrast round 140, where the
  sibling itself supplied exhaustivity. It is really unreachable
  (`handles()` always true) and emits nothing.
- The pattern is unguarded, so `handles()` takes no arguments and
  is always true (`cg_index_builtins` precedent); every other
  parameter is used, so NONE carries the `_` prefix.
- The match closes as the last statement of `cg_expr_inner`, so a
  `return` inside the moved span would be equivalent anyway — moot,
  the body has 0 returns.

## Coverage

The arm emits exactly one `    xor $1, %rax` per site, and that
string occurs ONCE in all of `src/*.rs` (this arm, hbc.rs L15635).
`asm_helpers.rs` emits `xor $1, %ecx` and `cg_descend.rs`
`xor $1, %eax` — different registers — so a plain count of
`xor $1, %rax` in a `.s` is sibling-specific (round-123 lesson).
The Dyn arm emits neither. Probes in
`~/workspace/hr-gate141/probes/`, all verified mode-stable on the
before binary (`covcheck141.py`, FAILURES: 0):

- `lnot_local` (`LOCAL x := .T.` + `? .NOT. x`, 1 xor, `"\n.F."`),
- `lnot_local_false` (`LOCAL x := .F.`, 1, `"\n.T."`),
- `lnot_lit_true` (`? .NOT. .T.`, 1, `"\n.F."`),
- `lnot_lit_false` (`? .NOT. .F.`, 1, `"\n.T."`),
- `lnot_cmp` (`? .NOT. (1 == 1)`, 1, `"\n.F."` — Cmp operand),
- `lnot_double_local` (`LOCAL x := .T.` + `? .NOT. .NOT. x`, 2,
  `"\n.T."` — both levels hit the sibling),
- negative control `lnot_dyn_neg` (round-140 `lnot_dyn_true`:
  `PRIVATE x := .T.` + `? .NOT. x`, 0 xor, 1x1077, 4 `.Lnv` lines,
  `"\n.F."` — the Dyn dispatcher above must keep firing first;
  round-140 instruction).

Plus the 5 round-140 Dyn probes, the 5 round-139 log probes, the 4
round-138 nil probes, the 4 round-137 int probes and the 5
round-135/136 dyn probes as neighbor regression and the dyndisp
`check.sh` ALL GREEN on both binaries.

## Verification

- Build OK 1m30s rustc 1.100.1, 9 warnings (`build141.log`, after
  binary sha 5ae14ccd…; before binary sha 44bdd9f9… — identical to
  the round-140 after binary: no tree change since), `cargo test`
  142/142 (`cargotest141.log`), hello byte-exact and t1711
  byte-exact in both modes (`bytecheck141.log`; the `.out` diffs are
  only the embedded before/after path, round-34 lesson, verified
  normalizing), audit 0 collisions (533 templates, 1559
  occurrences, unchanged from round 140 — the new module's header
  mentions no new label templates), instrument manifest 1993/1993
  row-audited (header instrument true; 1993 rows, all pass=true),
  normal 1992/1993 (header instrument false; 1993 rows; only FAIL
  t230_registry_guard), remote verified at start and end: 920a742,
  no changes; no rebase or merge. No commit, no push. Gate inputs
  and before binary in `~/workspace/hr-gate141/`. Accumulated
  unpushed patch: 10 modified files + 131 new notes + 116 new
  modules; real figure hbc.rs 52,081 (HEAD) -> 29,427 lines.
- Assembler gate 80/80 PASS in both modes (74 from round 140 + 6
  lnot probes; 69 `.s` per side in each mode; the other 11 are the
  expected compile rejections). Coverage `cov-after/` byte-identical
  to `cov-before/`, excluding `.exe` per the round-129 lesson.

## Next candidate

The remaining non-Call tail arms of `cg_expr_inner`: the combined
`LAnd`/`LOr`/`Cmp` arm (L15636 post-splice) — a single arm with a
three-way pattern and a comment block, then `Inc`, `Var`, … — each
with its own study. Note for the `LAnd`/`LOr`/`Cmp` study: the body
calls `cg_cond_jump(e, ...)` with the whole expression `e` (not a
payload binding), so its dispatcher will need `e` as a parameter
alongside the usual `(env, sigs, strs, out, target)`; and the
format string carries `{k}` pairs, so the brace count must include
them (round-139 lesson).
