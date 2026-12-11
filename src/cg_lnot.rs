// The unguarded `Expr::LNot` sibling arm of `cg_expr_inner`,
// extracted from hbc.rs in round 141 (2026-12-09). Split of
// src/hbc.rs, same method as rounds 14-140: the code moved verbatim.
// This is the single arm L15633-L15636 pre-move (4 lines: 1 pattern,
// 2 body lines, 1 closing line), confirmed by
// ~/workspace/hr-gate141/audit141.py -- the figure inherited from the
// round-140 note (L15633 post-splice) was exact.
// Separability audit (before touching anything; audit141.py): the arm
// is a single contiguous run among the tail arms of `cg_expr_inner`,
// found by exact pattern text restricted to the cg_expr_inner span --
// the text occurs in many other functions, but within the span it
// hits ONCE (L15633), immediately after the Dyn dispatch line.
// 0 `return` / 0 `break` / 0 `continue`; ZERO closures. Braces 1/1
// in the span: one structural pair, no format braces (the xor string
// has none). The body uses `a` 1, `env` 1, `sigs` 1, `strs` 1, `out` 2
// (cg_expr arg + push_str receiver), `target` 1, `cg_expr` 1; no bare
// `e`, no `args`. Free names beyond the parameters: cg_expr,
// CgLocal, Expr, Sig, Target -- all imported by name via
// `use super::{...}` (no Ty: no guard comparison).
// Forced deviations from the usual dispatcher shape:
// (a) there are TWO `LNot` arms in a row -- the Dyn-guarded one
// (round 140, src/cg_lnot_dyn.rs) and this unguarded sibling -- and
// they are NOT collapsible into one dispatcher without preserving
// guard order (round-139/140 notes). The dispatch arm is placed
// exactly where the sibling stood -- after the Dyn dispatch, before
// the `LAnd`/`LOr`/`Cmp` arm -- preserving match order. No other
// cg_* module holds an `Expr::LNot` arm (audit141.py; mentions in
// factor_primary / llvm_scalar / macro_m1 / module_static /
// optional_empty / pin_params / visit / block_ret / cell_len are in
// unrelated functions, none a cg_expr_inner dispatcher).
// (b) `Expr::LNot` payload is Box<Expr> (hbc.rs enum:
// `LNot(Box<Expr>),             // .NOT. x (hk197)`), so the
// dispatcher takes `a: &Box<Expr>` (round-140 precedent) -- the
// verbatim body `cg_expr(a, ...)` deref-coerces it to &Expr.
// (c) the pattern is unguarded, so `handles()` takes no arguments
// and is always true (cg_index_builtins precedent); every other
// parameter is used, so NONE carries the `_` prefix.
// (d) exhaustivity (E0004, round-137 lesson): guards do not count,
// and after moving the sibling NO later arm in cg_expr_inner
// matches LNot, so a catch-all
// `Expr::LNot(_) => unreachable!("lnot handled by cg_lnot"),`
// follows the dispatch arm -- contrast round 140, where the
// sibling itself supplied exhaustivity. It is really unreachable
// (`handles()` always true) and emits nothing.
// Coverage note: the arm emits exactly one `    xor $1, %rax` per
// site, and that string occurs ONCE in all of src/*.rs (this arm,
// hbc.rs L15635). asm_helpers.rs emits `xor $1, %ecx` and
// cg_descend.rs `xor $1, %eax` -- different registers -- so a plain
// count of `xor $1, %rax` in a .s is sibling-specific (round-123
// lesson). The Dyn arm emits neither. Probes in
// ~/workspace/hr-gate141/probes/, all verified mode-stable on the
// before binary (covcheck141.py, FAILURES: 0): lnot_local (`LOCAL x
// := .T.` + `? .NOT. x`, 1 xor, "\n.F."), lnot_local_false (`LOCAL x
// := .F.`, 1, "\n.T."), lnot_lit_true (`? .NOT. .T.`, 1, "\n.F."),
// lnot_lit_false (`? .NOT. .F.`, 1, "\n.T."), lnot_cmp
// (`? .NOT. (1 == 1)`, 1, "\n.F." -- Cmp operand), lnot_double_local
// (`LOCAL x := .T.` + `? .NOT. .NOT. x`, 2, "\n.T." -- both levels
// hit the sibling), plus the negative control lnot_dyn_neg
// (round-140 lnot_dyn_true: `PRIVATE x := .T.` + `? .NOT. x`, 0 xor,
// 1x1077, 4 .Lnv lines, "\n.F." -- the Dyn dispatcher above must
// keep firing first). The next arm after the splice is printed by
// move141.py.
use super::{cg_expr, CgLocal, Expr, Sig, Target};

/// True always -- the original pattern is unguarded. Positional:
/// the dispatcher must stay exactly where the arm stood (after the
/// Dyn dispatch, before the `LAnd`/`LOr`/`Cmp` arm).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for `.NOT.` of a non-Dyn operand: the moved arm, verbatim
/// -- evaluate the operand, then flip the logical in rax.
pub(crate) fn cg_lnot_builtin(a: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    cg_expr(a, env, sigs, strs, out, target);
    out.push_str("    xor $1, %rax\n");
}
