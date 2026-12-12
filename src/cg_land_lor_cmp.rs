// The combined `Expr::LAnd` / `Expr::LOr` / `Expr::Cmp` arm of
// `cg_expr_inner`, extracted from hbc.rs in round 142 (2026-12-09).
// Split of src/hbc.rs, same method as rounds 14-141: the code moved
// verbatim. This is the single arm L15636-L15643 pre-move (8 lines:
// 1 pattern, 6 body lines, 1 closing line), confirmed by
// ~/workspace/hr-gate142/audit142.py.
// Separability audit (before touching anything; audit142.py): the
// arm is a single contiguous run among the tail arms of
// `cg_expr_inner`, found by exact pattern text restricted to the
// cg_expr_inner span -- the text occurs in many other functions,
// but within the span it hits ONCE (L15636), immediately after the
// round-141 LNot catch-all and before the Inc arm.
// 0 `return` / 0 `break` / 0 `continue`; ZERO closures. Braces 5/5
// in the span: 1 structural open + 1 `{}` in the ".Lbt{}" format +
// 3 `{}` in the push_str format, against 1 + 3 format closes + 1
// structural close (round-139/141 lesson: the format braces count).
// The body uses `e` 1, `env` 1, `sigs` 1, `strs` 1, `out` 2
// (cg_cond_jump arg + push_str receiver), `target` 1, `cg_cond_jump`
// 1, `fresh_lbl` 1; no `args`. Free names beyond the parameters:
// cg_cond_jump, fresh_lbl, CgLocal, Expr, Sig, Target -- all
// imported by name via `use super::{...}` (no Ty: no guard
// comparison).
// Forced deviations from the usual dispatcher shape:
// (a) the body calls `cg_cond_jump(e, ...)` with the WHOLE
// expression `e` (round-141 warning), so the dispatcher takes
// `e: &Expr` as its first parameter alongside (env, sigs, strs,
// out, target); every parameter is used, so NONE carries the `_`
// prefix. The three variants share one arm, so there is no payload
// binding to take instead.
// (b) the pattern is unguarded, so `handles()` takes no arguments
// and is always true (cg_index_builtins / cg_lnot precedent).
// (c) exhaustivity (E0004, round-137 lesson): guards do not count,
// and after moving the arm NO later arm in cg_expr_inner matches
// LAnd/LOr/Cmp, so a catch-all with the same combined pattern
// `Expr::LAnd(_, _) | Expr::LOr(_, _) | Expr::Cmp(..) =>
// unreachable!("land/lor/cmp handled by cg_land_lor_cmp"),`
// follows the dispatch arm -- contrast round 140, where the
// sibling itself supplied exhaustivity. It is really unreachable
// (`handles()` always true) and emits nothing.
// (d) no other cg_* module holds an LAnd/LOr/Cmp codegen arm
// (audit142.py). The only cg_* mentions are non-arms:
// cg_dynchain.rs:124 constructs an Expr::Cmp to feed cg_cond_jump,
// cg_valtype.rs:136 is a matches!() predicate in ValType
// classification. cg_cond_jump itself (still in hbc.rs) holds its
// own Cmp/LAnd/LOr arms -- that is the condition machinery this
// arm CALLS, not a dispatcher (round-139 lesson: the other
// `Expr::Log(b) => {` in cg_cond_jump stays intact -- same here).
// Coverage note: the arm emits, per logical-VALUE site, exactly
// one `.Lbt{k}:` label definition (plus `xor %eax, %eax` /
// `jmp .Lbe{k}` / `mov $1, %rax` in the materialization block).
// `.Lbt` / `.Lbe` occur nowhere else in src/*.rs (audit142.py),
// so counting `^.Lbt\d+:` DEFINITIONS in a .s is arm-specific
// (round-123/134 lessons: `xor %eax, %eax` also occurs in runtime
// helpers, and jumps repeat the label text, so only definitions
// count). Nested comparisons inside a condition are NOT value
// sites: in `? ((1 == 1) .AND. (2 == 2))` the inner Cmps are
// evaluated by cg_cond_jump as jumps to the outer .Lbt label -- 1
// definition, not 3. Probes in ~/workspace/hr-gate142/probes/,
// all verified mode-stable on the before binary (covcheck142.py,
// FAILURES: 0): cmp_eq_true, cmp_eq_false, cmp_gt, cmp_ne,
// land_local, land_false, lor_true, lor_local, cmp_assign,
// land_nested_cmp, land_shortcircuit, cmp_two_sites, plus the
// round-141/140/139/138/137/136 neighbor probes and dyndisp
// check.sh. The next arm after the splice is printed by
// move142.py.
use super::{cg_cond_jump, fresh_lbl, CgLocal, Expr, Sig, Target};

/// True always -- the original pattern is unguarded. Positional:
/// the dispatcher must stay exactly where the arm stood (after the
/// LNot catch-all, before the `Inc` arm).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for a logical VALUE (hk198: comparisons produce
/// logicals): the moved arm, verbatim -- the same conditional-jump
/// machinery as conditions, materialized to 0/1. Short-circuit
/// preserved (hk203).
pub(crate) fn cg_land_lor_cmp_builtin(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // A logical VALUE (hk198: comparisons produce logicals):
    // the same conditional-jump machinery as conditions,
    // materialized to 0/1. Short-circuit preserved (hk203).
    let k = fresh_lbl();
    cg_cond_jump::cg_cond_jump(e, env, sigs, strs, out, target, &format!(".Lbt{}", k));
    out.push_str(&format!("    xor %eax, %eax\n    jmp .Lbe{}\n.Lbt{}:\n    mov $1, %rax\n.Lbe{}:\n", k, k, k));
}
