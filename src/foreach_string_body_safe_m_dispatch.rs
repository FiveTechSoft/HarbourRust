// foreach_string_body_safe_m_dispatch,
// extracted from hbc.rs in round 300
// (2026-12-13). Split of src/hbc.rs, same
// method as rounds 14-299: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// foreach_string_body_safe_m, one level
// shallower here). No blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation
// can be touched), no odd-quote lines and
// no raw or multiline string literals.
// The inverse check in move300.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured on the push-prep6 tree
// (1ae914e plus the uncommitted rounds
// 297-299 patch; rounds 292-296 already
// in remote as 184447a, tree identical
// to 1ae914e): no 43-line whole body
// remains; foreach_string_body_safe_m
// measures 42 lines (one-line signature,
// 40-line body, closing brace), the
// largest whole body below the pending
// giants real_main 407, check_stmts 970
// and emit_asm_inner 3,379 (next whole
// bodies: gtstd_terminal_boundaries,
// discard_main_return_values and cg_expr
// at 41 each). Chosen over a tranche
// inside a giant: the whole body is one
// fail-closed predicate with exactly the
// callers' inputs, while the giants'
// separable runs carry loop continues,
// shared mutable state or process exits.
// Call sites: the foreach_string_body_
// safe wrapper in hbc.rs (asg=false, for
// string iteration), check_stmts in
// hbc.rs (asg=true, the STRARR borrowed-
// string verdict) and cg_stmt_foreach
// (asg=true, same verdict at codegen);
// all keep calling the hbc.rs wrapper,
// so the callers are unchanged. The
// verdict is directly probeable: a false
// verdict on a string collection is the
// named observation-only rejection, and
// on a string array it drops the loop
// variable to the Dyn path (no .Lfsn/
// .Lfso borrowed-string labels, and
// scalar stores of Len/Asc results or
// hash lookups by the variable are then
// rejected by name), while a true
// verdict compiles and runs.
// The span is the shared body-safety
// proof for borrowed-string for-each
// variables: every statement must be a
// print of read-only observations
// (literals, variables, operators, hash
// index by the variable, the enum getter
// sends, or the pure builtin calls asc/
// len/valtype/empty/chr/hb_ntos/str/
// trim/ltrim/rtrim/alltrim/iif), an if
// whose condition reads safely and whose
// branches recurse, an exit/loop/bare
// return, or -- only when asg -- an
// assignment to another name of a scalar
// expression where the variable appears
// only as the direct argument of len/
// asc/valtype/empty or as a hash index.
// Everything else fails closed.
// DESIGN (whole body as one helper): the
// nested int_only and read predicates
// and the statement walk are one
// fail-closed rule in a fixed order;
// splitting by phase would scatter it.
// EQUIVALENCE: every expression is
// evaluated in the original order with
// the same short-circuiting; nothing is
// evaluated in the caller beyond passing
// the same references. There is no
// return, break or continue in the body
// (it is one all() expression); the
// wrapper tail-calls the helper. The
// two recursive calls in the If arm keep
// their verbatim spelling and resolve
// through the imported hbc.rs wrapper,
// exactly as the aview_expr_safe split
// does, so recursion goes wrapper ->
// helper as before. The nested int_only
// and read fns move with the body (only
// the body calls them, plus their own
// recursion; they capture nothing). The
// closures capture only the parameters
// lv and asg. The thread-local
// ENUM_INDEX_CHECK declaration stays in
// hbc.rs (check_stmts pushes/pops it);
// the body reads it once, in the
// original position inside the Send
// guard, via super::.
// Free names via super::: types Expr
// and Stmt, fns foreach_string_body_
// safe_m (the wrapper, for recursion)
// and is_builtin, and the thread-local
// ENUM_INDEX_CHECK.

use super::{foreach_string_body_safe_m, is_builtin, Expr, Stmt, ENUM_INDEX_CHECK};

pub(crate) fn foreach_string_body_safe_m_dispatch(stmts: &[Stmt], lv: &str, asg: bool) -> bool {
fn int_only(e: &Expr, lv: &str) -> bool {
    match e {
        Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Str(_) | Expr::Nil | Expr::Log(_) => true,
        Expr::Var(v) => v != lv,
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => int_only(a, lv) && int_only(b, lv),
        Expr::LNot(e) => int_only(e, lv),
        // h[ c ]: the borrowed string as a hash key (the checker types
        // the lookup; a non-hash root is rejected there).
        Expr::Index(_, ix) => matches!(ix.as_ref(), Expr::Var(v) if v == lv) || int_only(ix, lv),
        Expr::Call(id, args) if ["len", "asc", "valtype", "empty"].iter().any(|n| is_builtin(id, n)) =>
            args.iter().all(|a| matches!(a, Expr::Var(v) if v == lv) || int_only(a, lv)),
        _ => false,
    }
}
fn read(e: &Expr, lv: &str) -> bool {
    match e {
        Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Str(_)
            | Expr::Var(_) | Expr::Nil | Expr::Log(_) => true,
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b)
            | Expr::LAnd(a, b) | Expr::LOr(a, b) => read(a, lv) && read(b, lv),
        Expr::LNot(e) => read(e, lv),
        Expr::Index(_, ix) => read(ix, lv),
        // Getter spelling alone never proves a user method is pure.
        Expr::Send(recv,name,args) if args.is_empty()
            && matches!(recv.as_ref(),Expr::Var(id) if id==lv || ENUM_INDEX_CHECK.with(|v|v.borrow().contains(id)))
            && ["__enumindex","__enumisfirst","__enumislast"].iter().any(|n|name.eq_ignore_ascii_case(n)) => true,
        Expr::Call(id, args) if ["asc", "len", "valtype", "empty", "chr",
            "hb_ntos", "str", "trim", "ltrim", "rtrim", "alltrim", "iif"]
            .iter().any(|n| is_builtin(id, n)) => args.iter().all(|e|read(e, lv)),
        _ => false,
    }
}
stmts.iter().all(|s| match s {
    Stmt::Print(_, es, _) => es.iter().all(|e|read(e, lv)),
    Stmt::If(_, c, a, b) => read(c, lv) && foreach_string_body_safe_m(a, lv, asg)
        && foreach_string_body_safe_m(b, lv, asg),
    Stmt::Assign(_, id, e) if asg => id != lv && int_only(e, lv),
    Stmt::Exit(_) | Stmt::Loop(_) | Stmt::Ret(_, None) => true,
    _ => false,
})
}
