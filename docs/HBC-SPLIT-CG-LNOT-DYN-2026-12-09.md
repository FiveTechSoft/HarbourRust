# HBC split: `LNot` Dyn-guarded arm of `cg_expr_inner` → `src/cg_lnot_dyn.rs` (round 140, 2026-12-09)

Split of `src/hbc.rs`, same method as rounds 14-139. The `LNot` arm
of `cg_expr_inner` guarded on a Dyn operand was separable whole and
moved to the new module `src/cg_lnot_dyn.rs` (85 lines, measured) as
dispatcher `handles` + `cg_lnot_dyn_builtin`, same shape as rounds
54-139.

## The arm

Single arm in `cg_expr_inner`, L15631-L15637 pre-move (7 lines: 1
guard, 5 body lines, 1 closing line), confirmed by
`~/workspace/hr-gate140/audit140.py` — the figure inherited from the
round-139 note (L15631 post-splice) was exact:

```rust
Expr::LNot(a) if operr_enabled(target) && matches!(&**a, Expr::Var(_)) && expr_ty(a, env, sigs) == Ty::Dyn => {
    // A Dyn operand of a logical NOT VALUE: a non-logical cell ends with the oracle's .NOT. error.
    let k = fresh_lbl();
    out.push_str("    movq $1077, hbc_err_op(%rip)\n");
    cg_cond_jump(a, env, sigs, strs, out, target, &format!(".Lnv{}", k));
    out.push_str(&format!("    movq $0, hbc_err_op(%rip)\n    mov $1, %rax\n    jmp .Lnve{k}\n.Lnv{k}:\n    movq $0, hbc_err_op(%rip)\n    xor %eax, %eax\n.Lnve{k}:\n"));
}
```

The dispatch arm sits exactly where the arm stood (after the `Log`
catch-all, before the unguarded `LNot` sibling), with NO E0004
catch-all: the sibling `Expr::LNot(a) => {` follows immediately and
matches `LNot`, so the match stays exhaustive without one (contrast
the Log/Int/Nil rounds 137-139). `mod cg_lnot_dyn;` after
`mod cg_log;` (L120). `hbc.rs`: 29,433 -> 29,428 lines (net -5:
7-line arm -> 1-line dispatch + 1 mod line).

## Separability audit (before touching anything; audit140.py)

- Single contiguous run among the tail arms, found by exact guard
  text restricted to the `cg_expr_inner` span (L15470-L15837); the
  guard text occurs ONCE in all of `hbc.rs` (L15631). The unguarded
  sibling `Expr::LNot(a) => {` follows immediately at L15638 — the
  two are NOT collapsible into one dispatcher without preserving
  guard order (round-139 note), and the sibling is what makes the
  catch-all unnecessary.
- 0 `return` / `break` / `continue` (word-boundary regex, round-119
  lesson); ZERO closures; braces 5/5 in the span (one structural
  pair, the `{}` format placeholder in `.Lnv{}`, and the three `{k}`
  pairs in the final format string).
- Body (code only — the comment line contains a standalone `a`, so
  word counts run on comment-stripped lines) uses `a` 1, `env` 1,
  `sigs` 1, `strs` 1, `out` 3 (two `push_str` + the `cg_cond_jump`
  argument — the first audit run asserted 2 and was corrected),
  `target` 1, `fresh_lbl` 1, `cg_cond_jump` 1; no bare `e`, no `args`.
  Free names beyond the parameters: `operr_enabled`, `expr_ty`,
  `cg_cond_jump`, `fresh_lbl`, `CgLocal`, `Expr`, `Sig`, `Target`,
  `Ty` — all imported via `use super::{...}`.
- No earlier dispatcher claims the arm: no other module holds an
  `Expr::LNot` arm in code. The match closes as the last statement
  of `cg_expr_inner`, so a `return` inside the moved span would be
  equivalent anyway — moot, the body has 0 returns.
- `Expr::LNot` payload is `Box<Expr>` (enum L962:
  `LNot(Box<Expr>),`), so the dispatcher takes `a: &Box<Expr>`
  (`cg_bin_expr` / `cg_send` / `cg_index_builtins` precedent) — the
  verbatim guard `matches!(&**a, Expr::Var(_))` needs that type, and
  the verbatim body calls `expr_ty(a, ...)` / `cg_cond_jump(a, ...)`
  deref-coerce it to `&Expr`. The call site passes `a: &Box<Expr>`.
- `Ty` is in the `use super::{...}` line (round-126 lesson:
  `handles` compares `expr_ty(...) == Ty::Dyn`, E0433 without it),
  as are `operr_enabled` (hbc.rs L16107), `expr_ty`, `cg_cond_jump`
  and `fresh_lbl`. `operr_enabled(target)` is true for
  `Target::Linux` (both gate modes), so the arm is exercised in both
  modes.
- Verbatim: 0 lines different (inverse check in move140.py, BEFORE
  writing hbc.rs — round-122 lesson). Module brace balance 7/7
  (comments stripped).

## Coverage

PASS in both modes, before and after (covcheck140.py, FAILURES: 0;
cov-after/ byte-identical to cov-before/, excluding .exe per the
round-129 lesson): 5 new probes in `~/workspace/hr-gate140/probes/`
— lnot_dyn_true (`PRIVATE x := .T.` + `? .NOT. x`, 1077-marker 1,
`.Lnv` lines 4, `"\n.F."`), lnot_dyn_false (`PRIVATE x := .F.` +
`? .NOT. x`, 1/4, `"\n.T."`), lnot_dyn_double (`PRIVATE x := .T.` +
`? .NOT. .NOT. x`, 1/4, `"\n.T."` — only the inner `.NOT. x` is
Dyn; the outer operand is not a Var, so it hits the sibling:
guard-order preservation), lnot_dyn_local (`LOCAL x := .T.` +
`? .NOT. x`, 0/0, `"\n.F."` — negative control, the sibling arm),
lnot_dyn_num (`PRIVATE n := 5` + `? .NOT. n`, 1/4, rc 1, stderr
`"\nError BASE/1077  Argument error: .NOT.\nCalled from MAIN(2)  "`
— the oracle's .NOT. error, exactly as the arm comment says; the
first covcheck run asserted the stderr without the leading `\n` and
with a trailing `\n`, and was corrected from `od -c` output) —
plus the 5 round-139 log probes, the 4 round-138 nil probes, the 4
round-137 int probes and the 5 round-135/136 dyn probes as neighbor
regression and the dyndisp check.sh ALL GREEN on both binaries.

Marker note (round-123 lesson): the `movq $1077, hbc_err_op(%rip)`
marker occurs nowhere else in hbc.rs and the `.Lnv` labels occur
only in this arm, so the counts are Dyn-specific; the sibling arm
emits neither.

## Verification

- Build OK 1m29s rustc 1.100.1, 9 warnings (build140.log, after
  binary sha 44bdd9f9…; before binary sha 273330f6… — identical to
  the round-139 after binary: no tree change since), cargo test
  142/142 (cargotest140.log), hello byte-exact and t1711 byte-exact
  in both modes (bytecheck140.log; the .out diffs are only the
  embedded before/after path, round-34 lesson, verified normalizing).
- Assembler gate 74/74 PASS in both modes (69 from round 139 + 5
  lnot probes; 63 .s per side in each mode; the other 11 are the
  expected compile rejections).
- Label audit 0 collisions (533 templates, 1559 occurrences, vs 1554
  in round 139 — +5 occurrences are the `.Lnv{k}` / `.Lnve{k}`
  mentions in the new module's header comment, round-120 lesson: no
  new template names; this module adds no new `.L` template).
- Instrument manifest 1993/1993 row-audited (header instrument true;
  1998 lines = 5 + 1993 rows, all pass=true), normal 1992/1993
  (header instrument false; 1998 lines; only FAIL t230_registry_guard),
  remote verified at start and end: 920a742, no changes; no rebase
  or merge. No commit, no push. Gate inputs and before binary in
  ~/workspace/hr-gate140/. Accumulated unpushed patch: 10 modified
  files + 130 new notes + 115 new modules; real figure hbc.rs 52,081
  (HEAD) -> 29,428 lines.

## Next candidate

The unguarded `LNot` sibling arm of `cg_expr_inner` (L15633
post-splice), then the remaining non-Call tail arms (`LAnd`/`LOr`/
`Cmp`, `Inc`, `Var`, …), each with its own study. Note for the
sibling study: it is just `cg_expr(a, ...)` + `xor $1, %rax`, so its
dispatcher will need only `(a, env, sigs, strs, out, target)` and
its `handles` will be the plain pattern (no guard) — but the
Dyn-guarded dispatcher placed above it must keep firing first, so
the sibling's coverage probes must pin the Dyn/typed split the
same way the lnot_dyn_local probe does here.
