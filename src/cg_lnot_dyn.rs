// The `Expr::LNot` Dyn-guarded arm of `cg_expr_inner`, extracted from
// hbc.rs in round 140 (2026-12-09). Split of src/hbc.rs, same method as
// rounds 14-139: the code moved verbatim. This is the single arm
// L15631-L15637 pre-move (7 lines: 1 guard, 5 body lines, 1 closing
// line), confirmed by ~/workspace/hr-gate140/audit140.py -- the figure
// inherited from the round-139 note (L15631 post-splice) was exact.
// Separability audit (before touching anything; audit140.py): the arm
// is a single contiguous run among the tail arms of `cg_expr_inner`,
// found by exact guard text restricted to the cg_expr_inner span --
// the guard text occurs ONCE in all of hbc.rs (L15631). 0 `return` /
// 0 `break` / 0 `continue`; ZERO closures. Braces 5/5 in the span:
// one structural pair, the `{}` format placeholder in `.Lnv{}`, and
// the three `{k}` pairs in the final format string. The body (code
// only -- the comment line contains a standalone `a`) uses `a` 1,
// `env` 1, `sigs` 1, `strs` 1, `out` 3 (two push_str + the cg_cond_jump
// argument), `target` 1, `fresh_lbl` 1, `cg_cond_jump` 1; no bare `e`,
// no `args`. Free names beyond the parameters: operr_enabled,
// expr_ty, cg_cond_jump, fresh_lbl, CgLocal, Expr, Sig, Target, Ty --
// all imported by name via `use super::{...}`.
// Forced deviations from the usual dispatcher shape:
// (a) there are TWO `LNot` arms in a row -- this Dyn-guarded one and
// an unguarded sibling -- and they are NOT collapsible into one
// dispatcher without preserving guard order (round-139 note). The
// dispatch arm is placed exactly where the Dyn arm stood -- after the
// `Log` catch-all, before the unguarded `LNot` sibling -- preserving
// match order. No other module holds an `Expr::LNot` arm (audit140.py
// lists all `Expr::LNot` mentions in src/cg_*.rs code: none).
// (b) `Expr::LNot` payload is Box<Expr> (hbc.rs enum L962:
// `LNot(Box<Expr>),`), so the dispatcher takes `a: &Box<Expr>`
// (cg_bin_expr / cg_send / cg_index_builtins precedent) -- the
// verbatim guard `matches!(&**a, Expr::Var(_))` needs that type, and
// the verbatim body calls `expr_ty(a, ...)` / `cg_cond_jump(a, ...)`
// deref-coerce it to &Expr. The call site passes `a: &Box<Expr>`.
// (c) every parameter is used, so NONE carries the `_` prefix:
// `handles(a, env, sigs, target)` (the guard needs all four) and the
// dispatcher takes all six `(a, env, sigs, strs, out, target)`.
// (d) exhaustivity (E0004, round-137 lesson): guards do not count
// towards exhaustivity, but NO catch-all is added here -- the
// unguarded sibling `Expr::LNot(a) => {` follows immediately and
// matches LNot, so the match stays exhaustive without one. Contrast
// the Log/Int/Nil rounds 137-139, where no later arm matched the
// variant and a catch-all was required.
// (e) `Ty` is in the `use super::{...}` line (round-126 lesson:
// `handles` compares `expr_ty(...) == Ty::Dyn`, E0433 without it),
// as are `operr_enabled` (hbc.rs L16107), `expr_ty`, `cg_cond_jump`
// and `fresh_lbl`.
// Coverage note: the arm emits `movq $1077, hbc_err_op(%rip)` once
// per Dyn site plus 4 lines containing `.Lnv` (cg_cond_jump's
// `jnz .Lnv{k}`, `jmp .Lnve{k}`, `.Lnv{k}:`, `.Lnve{k}:`). The 1077
// marker occurs nowhere else in hbc.rs and the `.Lnv` labels occur
// only in this arm, so the counts are Dyn-specific (round-123 lesson:
// the non-Dyn sibling emits neither). Probes in
// ~/workspace/hr-gate140/probes/, all verified mode-stable on the
// before binary (covcheck140.py, FAILURES: 0): lnot_dyn_true
// (`PRIVATE x := .T.` + `? .NOT. x`, 1/4, "\n.F."), lnot_dyn_false
// (`PRIVATE x := .F.` + `? .NOT. x`, 1/4, "\n.T."), lnot_dyn_double
// (`PRIVATE x := .T.` + `? .NOT. .NOT. x`, 1/4, "\n.T." -- only the
// inner `.NOT. x` is Dyn; the outer operand is not a Var, so it hits
// the sibling: guard-order preservation), lnot_dyn_local (`LOCAL x
// := .T.` + `? .NOT. x`, 0/0, "\n.F." -- negative control, sibling
// arm), lnot_dyn_num (`PRIVATE n := 5` + `? .NOT. n`, 1/4, rc 1,
// stderr "\nError BASE/1077  Argument error: .NOT.\nCalled from
// MAIN(2)  " -- the oracle's .NOT. error, exactly as the arm comment
// says). The next arm after the splice is printed by move140.py.
use super::{cg_cond_jump, expr_ty, fresh_lbl, operr_enabled, CgLocal, Expr, Sig, Target, Ty};

/// True when the operand is a bare Dyn variable and operator-error
/// reporting is enabled -- exactly the original guard, verbatim:
/// `operr_enabled(target) && matches!(&**a, Expr::Var(_)) &&
/// expr_ty(a, env, sigs) == Ty::Dyn`.
/// Positional: the dispatcher must stay exactly where the arm stood
/// (after the `Log` catch-all, before the unguarded `LNot` sibling).
pub(crate) fn handles(a: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], target: Target) -> bool {
    operr_enabled(target) && matches!(&**a, Expr::Var(_)) && expr_ty::expr_ty(a, env, sigs) == Ty::Dyn
}

/// Codegen for `.NOT.` of a Dyn variable: the moved arm, verbatim --
/// a non-logical cell ends with the oracle's .NOT. error (1077).
pub(crate) fn cg_lnot_dyn_builtin(a: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // A Dyn operand of a logical NOT VALUE: a non-logical cell ends with the oracle's .NOT. error.
    let k = fresh_lbl();
    out.push_str("    movq $1077, hbc_err_op(%rip)\n");
    cg_cond_jump::cg_cond_jump(a, env, sigs, strs, out, target, &format!(".Lnv{}", k));
    out.push_str(&format!("    movq $0, hbc_err_op(%rip)\n    mov $1, %rax\n    jmp .Lnve{k}\n.Lnv{k}:\n    movq $0, hbc_err_op(%rip)\n    xor %eax, %eax\n.Lnve{k}:\n"));
}
