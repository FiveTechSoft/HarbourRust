// foreach_barr_lv_ok_dispatch, extracted from
// hbc.rs in round 283 (2026-12-12). Split of
// src/hbc.rs, same method as rounds 14-282: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the whole body
// of foreach_barr_lv_ok, one level shallower
// here). No exempt lines: no blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation can
// be touched), no odd-quote lines and no raw
// or multiline string literals. The inverse
// check in move283.py re-indents and compares
// 0 lines different, before writing hbc.rs.
// Re-measured after round 282:
// foreach_barr_lv_ok is 49 lines (a one-line
// signature, a 47-line body and the closing
// brace) with one call site -- the sub_mid arm
// of the FOR EACH check in hbc.rs itself --
// plus three recursive call lines in the body
// (If, While, and the shared For / ForEach /
// ForEachMulti arm); the wrapper keeps the name
// and signature exact, so the caller and the
// recursion are unchanged. Two nested helper
// fns ride along (mentions and print_ok): they
// are local to the body, so moving the whole
// body keeps them local.
// The span is the validator for the
// borrowed-ARRAY for-each loop variable (the
// middle collection of a four-level root,
// hk118/hk119): the variable is a view of an
// element array owned by the collection, so it
// may be indexed and read (x[j] in a print
// item), written through (x[j] := v, the
// ArrSet arms check only index and value), and
// measured (len(x), ValType(x) as print items);
// it may not be mentioned by an assignment,
// return, call statement, array write to
// another collection, mutating builtin
// (AAdd/ASize/AIns/ADel/AFill and the sub
// forms, on itself or with itself as the
// value), or a local/static initializer, at
// any nesting depth (if / while / for / nested
// for each / for-each-multi recurse). The
// rejection text stays with the caller; this
// span only classifies.
// Alternatives studied and left: real_main
// still needs a non-self-referential span;
// check_stmts still needs the enum-observe
// design; emit_asm_inner is the large
// remaining span; object_dyn_slots and
// discover_root_params are similar-sized whole
// bodies for later rounds.
// DESIGN (whole body as one helper): the
// nested mentions/print_ok helpers and the
// statement match are one predicate; splitting
// print_ok from the match would scatter the
// borrowed-array rules across files. The whole
// body inputs are already exactly the caller's:
// stmts and name in, bool out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same slice and name. There is no return,
// break or continue in the span; the bool
// result is the helper's, as before. The
// recursive calls resolve to the wrapper in
// hbc.rs via super::, which forwards with the
// same arguments, so recursion depth and
// evaluation order are unchanged. The closures
// in the body capture only the parameters. No
// thread-locals or statics are touched: the
// predicate is pure.
// Free names via super::: types Expr and Stmt,
// helper is_builtin, and the wrapper
// foreach_barr_lv_ok.
// NAME SHARING: module and fn share the name,
// so the caller qualifies to the module path
// (round-200 precedent).

use super::{foreach_barr_lv_ok, is_builtin, Expr, Stmt};

pub(crate) fn foreach_barr_lv_ok_dispatch(stmts: &[Stmt], name: &str) -> bool {
fn mentions(e: &Expr, name: &str) -> bool {
    match e {
        Expr::Seq(es) => es.iter().any(|e| mentions(e, name)),
        Expr::Set(v, r) => *v == name || mentions(r, name),
        Expr::Var(v) => v == name,
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => mentions(a, name) || mentions(b, name),
        Expr::Call(_, args) => args.iter().any(|a| mentions(a, name)),
        Expr::Index(id, i) | Expr::Index2(id, i, _) | Expr::Index3(id, i, _, _) | Expr::Index4(id, i, ..) => id == name || mentions(i, name),
        Expr::IdxCompound(id, i, _, r) => id == name || mentions(i, name) || mentions(r, name),
        _ => false,
    }
}
// A print item may READ the borrowed array: an element read x[j],
// len(x) or ValType(x) - never the whole array and never x as a
// call argument.
fn print_ok(e: &Expr, name: &str) -> bool {
    match e {
        Expr::Index(id, ie) if id == name => !mentions(ie, name),
        Expr::Call(f, args)
            if (is_builtin(f, "valtype") || is_builtin(f, "len"))
                && args.len() == 1
                && matches!(&args[0], Expr::Var(v) if v == name) =>
        {
            true
        }
        _ => !mentions(e, name),
    }
}
stmts.iter().all(|s| match s {
    Stmt::Print(_, items, _) => items.iter().all(|i| print_ok(i, name)),
    Stmt::Assign(_, _, e) | Stmt::Ret(_, Some(e)) => !mentions(e, name),
    Stmt::CallStmt(_, e) => !mentions(e, name),
    Stmt::ArrSet(_, _, ie, e) => !mentions(ie, name) && !mentions(e, name),
    Stmt::ArrSet2(_, _, i1, i2, e) => !mentions(i1, name) && !mentions(i2, name) && !mentions(e, name),
    Stmt::ArrSet3(_, _, i1, i2, i3, e) => !mentions(i1, name) && !mentions(i2, name) && !mentions(i3, name) && !mentions(e, name),
    Stmt::ArrSet4(_, _, i1, i2, i3, i4, e) => !mentions(i1, name) && !mentions(i2, name) && !mentions(i3, name) && !mentions(i4, name) && !mentions(e, name),
    Stmt::AAdd(_, id, e) | Stmt::ASize(_, id, e) | Stmt::AIns(_, id, e) | Stmt::ADel(_, id, e) => id != name && !mentions(e, name),
    Stmt::AFill(_, id, e, se, ce) => id != name && !mentions(e, name) && se.as_ref().map_or(true, |x| !mentions(x, name)) && ce.as_ref().map_or(true, |x| !mentions(x, name)),
    Stmt::AAddSub(_, id, i, e) | Stmt::ASizeSub(_, id, i, e) => id != name && !mentions(i, name) && !mentions(e, name),
    Stmt::AAddSub2(_, id, i, j, e) | Stmt::ASizeSub2(_, id, i, j, e) => id != name && !mentions(i, name) && !mentions(j, name) && !mentions(e, name),
    Stmt::AAddSub3(_, id, i, j, k, e) | Stmt::ASizeSub3(_, id, i, j, k, e) => id != name && !mentions(i, name) && !mentions(j, name) && !mentions(k, name) && !mentions(e, name),
    Stmt::Local(_, _, e) | Stmt::Static(_, _, e) => !mentions(e, name),
    Stmt::If(_, _, a, b) => foreach_barr_lv_ok(a, name) && foreach_barr_lv_ok(b, name),
    Stmt::While(_, _, b) => foreach_barr_lv_ok(b, name),
    Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => foreach_barr_lv_ok(b, name),
    _ => true,
})
}
