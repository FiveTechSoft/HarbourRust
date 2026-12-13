// date_static_cond_dispatch, extracted
// from hbc.rs in round 293 (2026-12-13).
// Split of src/hbc.rs, same method as
// rounds 14-292: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// date_static_cond, one level shallower
// here). One blank line is exempt from
// the dedent and moves byte-exact as it
// is. No column-0 lines, no line ending
// with a backslash (so no backslash
// continuation can be touched), no
// odd-quote lines and no raw or
// multiline string literals. The inverse
// check in move293.py re-indents and
// compares 0 lines different, before
// writing hbc.rs.
// Re-measured on the push-prep6 tree
// (197e71f plus the uncommitted round
// 292; rounds 278-291 already in remote
// as 4fd2940): date_static_cond is 46
// lines (one-line signature, 44-line
// body, closing brace); cg_sarr_store is
// also 46; real_main 407, check_stmts
// 970 and emit_asm_inner 3,379 remain
// pending. Took date_static_cond
// whole-body, the round-292 candidate:
// it is pure (no thread-local, no
// static, no side effect) where
// cg_sarr_store is codegen with label
// allocation, so the pure predicate goes
// first and cg_sarr_store is the
// round-294 candidate.
// Three production call sites, all in
// check_stmt_ret_for (the If arm's
// static-date-guard fold: two-branch
// check failure, poisoned merge, merge
// error), which keeps calling the hbc.rs
// wrapper with name and signature exact,
// so the caller is unchanged. No unit
// test calls it directly. The body
// recurses three times (the LNot arm and
// both sides of the comparison tail);
// the recursive calls still resolve to
// the hbc.rs wrapper, imported via
// super::, which delegates here, so the
// recursion shape is unchanged (the
// round-262 apply_moves precedent).
// The span decides whether an If guard's
// truth is fixed by a statically
// date-typed variable: a bare logical
// literal; negation, recursively;
// HB_ISNUMERIC / HB_ISARRAY of a date
// variable, constantly false; a date
// variable compared to NIL, never equal
// (and unequal under the Ne operators,
// undecided under any other); a
// ValType(date) comparison against a
// letter, in either operand order,
// decided by the letter being D; and a
// comparison of two recursively decided
// sub-conditions under Eq/EqEq/Ne.
// Everything else is undecided (None),
// and the caller then keeps the
// two-branch check.
// DESIGN (whole body as one helper): the
// arms share the date_var predicate and
// the recursion; splitting them would
// scatter one fold decision across two
// files. The whole-body inputs and
// output are already exactly the
// caller's: the expression and env in,
// the Option<bool> out.
// EQUIVALENCE: every arm and guard runs
// in the original order exactly once;
// nothing is evaluated in the caller
// beyond passing the same references.
// The two function-level returns leave
// the helper with the same values the
// original returns left the function
// with (the NIL and ValType comparison
// decisions), and the third return is
// inside the vt_letter closure and
// leaves that closure exactly as
// before; there
// is no break or continue. The date_var
// closure captures env, and the
// vt_letter closure captures date_var,
// exactly as before; both move
// together. No thread-local or static
// is read or written.
// Free names via super::: types CmpOp,
// Expr, Local and Ty, fns
// date_static_cond (the wrapper, for
// the recursion) and is_builtin.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{date_static_cond, is_builtin, CmpOp, Expr, Local, Ty};

pub(crate) fn date_static_cond_dispatch(e: &Expr, env: &[Local]) -> Option<bool> {
let date_var = |x: &Expr| matches!(x, Expr::Var(v) if env.iter().any(|l| l.name == *v && l.ty == Ty::Date));
match e {
    Expr::Log(b) => Some(*b),
    Expr::LNot(x) => date_static_cond(x, env).map(|b| !b),
    Expr::Call(id, args) if (is_builtin(id, "hb_isnumeric") || is_builtin(id, "hb_isarray"))
        && matches!(args.as_slice(), [a] if date_var(a)) => Some(false),

    Expr::Cmp(op, a, b) => {
        // A typed date slot never holds NIL (DATEPIN-2).
        if (matches!(a.as_ref(), Expr::Nil) && date_var(b)) || (matches!(b.as_ref(), Expr::Nil) && date_var(a)) {
            return match op {
                CmpOp::Eq | CmpOp::EqEq => Some(false),
                CmpOp::Ne => Some(true),
                _ => None,
            };
        }
        // HB_ISDATE/HB_ISNIL and friends desugar at parse time to
        // `ValType(x) == letter`; over a date slot ValType is "D".
        let vt_letter = |x: &Expr, y: &Expr| -> Option<bool> {
            if let (Expr::Call(c, args), Expr::Str(l)) = (x, y) {
                if is_builtin(c, "valtype") && matches!(args.as_slice(), [u] if date_var(u)) {
                    return Some(l == "D");
                }
            }
            None
        };
        if let Some(k) = vt_letter(a, b).or_else(|| vt_letter(b, a)) {
            return match op {
                CmpOp::Eq | CmpOp::EqEq => Some(k),
                CmpOp::Ne => Some(!k),
                _ => None,
            };
        }
        match (date_static_cond(a, env), date_static_cond(b, env)) {
            (Some(x), Some(y)) => match op {
                CmpOp::Eq | CmpOp::EqEq => Some(x == y),
                CmpOp::Ne => Some(x != y),
                _ => None,
            },
            _ => None,
        }
    }
    _ => None,
}
}
