// rewrite_field_expr_dispatch,
// extracted from hbc.rs in round 308
// (2026-12-14). Split of src/hbc.rs,
// same method as rounds 14-307: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// rewrite_field_expr, one level
// shallower here). No exempt lines:
// no blank, column-0, backslash-
// ending, odd-quote or raw-string
// lines. The inverse check in
// move308.py re-indents and compares
// 0 lines different, before writing
// hbc.rs. Re-measured on the tree
// after round 307 (fd1_floaty split,
// uncommitted on f1f1a1be; remote
// main 906d01f7): the largest whole
// bodies below the pending giants
// real_main (447-line span to its
// column-0 close), check_stmts 970
// and emit_asm_inner 3,379 are
// rewrite_field_expr and cg_stmts
// tied at 37 lines, then
// validate_persistent and
// str_dyn_fail_helper at 36.
// rewrite_field_expr is taken first:
// cg_stmts is the central statement
// dispatcher (13 parameters, twelve
// cg_stmt_* module calls, two
// thread-locals, the shared-local
// collect and the trace/overflow
// bookkeeping), so its blast radius
// is disproportionate for a tied
// span; it stays the next candidate.
// This body is separable: it is the
// DBF field-name expression rewrite
// (a bare undeclared, unshadowed
// identifier becomes a dbffieldref
// call carrying the FIELD-declared
// alias when FIELD_MAP has one), and
// every other expression arm recurses
// into its children. No return, no
// break, no continue. Two closures:
// the shadows membership test and
// the FIELD_MAP read, each capturing
// only the body local id, as before.
// Recursion: the 23 self-calls
// resolve to the hbc.rs wrapper via
// super::, exactly as the external
// call sites in
// rewrite_field_stmts_dispatch do
// (same arrangement as round 289).
// Thread-local audit: FIELD_MAP is
// only read here, once, in the Var
// arm, in the same position; its
// declaration stays in hbc.rs and
// real_main_prepare still installs
// the per-function map before the
// rewrite. The whole-body pattern
// makes it mechanical: hbc.rs keeps
// a 3-line wrapper with the
// signature intact, so every caller
// keeps calling the wrapper
// unchanged. The effect is directly
// probeable: in a DBF program each
// expression arm containing a field
// read prints the field value only
// if the arm recursed and the Var
// arm rewrote it, while declared
// locals, parameters and block
// shadows print their own values.
// DESIGN (whole body as one helper):
// the Var rewrite, the block-shadow
// bookkeeping and the per-arm
// recursion share one declared set
// and one shadows stack; splitting
// by arm would publish that state
// for no gain. The whole-body input
// is already exactly the caller's:
// the expression in, rewritten in
// place, nothing out.
// EQUIVALENCE: every expression is
// visited in the original order
// exactly once; nothing is evaluated
// in the caller beyond passing the
// same expression, set and stack.
// Free names via super::: the Expr
// type, the FIELD_MAP thread-local
// and the rewrite_field_expr wrapper
// (recursion) only.

use super::{rewrite_field_expr, Expr, FIELD_MAP};

pub(crate) fn rewrite_field_expr_dispatch(e: &mut Expr, declared: &std::collections::HashSet<String>, shadows: &mut Vec<String>) {
match e {
    Expr::Var(id) => {
        if !declared.contains(id) && !shadows.iter().any(|x| x == id) {
            let al = FIELD_MAP.with(|m| m.borrow().get(&id.to_ascii_lowercase()).cloned()).unwrap_or_default();
            let mut a = vec![Expr::Str(id.clone())];
            if !al.is_empty() { a.push(Expr::Str(al)); }
            *e = Expr::Call("dbffieldref".to_string(), a);
        }
    }
    // `(@x)` names stay as-is: declared variables read as borrows;
    // undeclared ones fail at type_expr with the undefined-variable
    // message (field-by-ref is outside S7).
    Expr::RefEval(_) => {}
    Expr::BlockLit(_, ps, es) => {
        let base = shadows.len();
        shadows.extend(ps.iter().cloned());
        for x in es { rewrite_field_expr(x, declared, shadows); }
        shadows.truncate(base);
    }
    Expr::Seq(es) | Expr::ArrLit(es) => { for x in es { rewrite_field_expr(x, declared, shadows); } }
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); }
    Expr::LNot(a) => rewrite_field_expr(a, declared, shadows),
    Expr::Call(_, args) => { for a in args { rewrite_field_expr(a, declared, shadows); } }
    Expr::Index(_, a) => rewrite_field_expr(a, declared, shadows),
    Expr::Index2(_, a, b) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); }
    Expr::Index3(_, a, b, c) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); }
    Expr::Index4(_, a, b, c, d) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); rewrite_field_expr(d, declared, shadows); }
    Expr::IdxCompound(_, a, _, r) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(r, declared, shadows); }
    Expr::Set(_, r) => rewrite_field_expr(r, declared, shadows),
    Expr::HashLit(ps) => { for (k, v) in ps { rewrite_field_expr(k, declared, shadows); rewrite_field_expr(v, declared, shadows); } }
    Expr::Send(o, _, args) => { rewrite_field_expr(o, declared, shadows); for a in args { rewrite_field_expr(a, declared, shadows); } }
    Expr::FloatV(..) | Expr::Float(..) | Expr::Int(_) | Expr::Str(_) | Expr::Inc(..)
    | Expr::ByRef(_) | Expr::FuncRef(_) | Expr::DArrNew | Expr::SelfObj | Expr::SelfGet(_)
    | Expr::Nil | Expr::Log(_) => {}
}
}
