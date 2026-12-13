// rewrite_field_stmts_dispatch,
// extracted from hbc.rs in round 289
// (2026-12-12). Split of src/hbc.rs, same
// method as rounds 14-288: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// rewrite_field_stmts, one level
// shallower here). No exempt lines: no
// blank lines, no column-0 lines, no line
// ending with a backslash (so no backslash
// continuation can be touched), no odd-quote
// lines and no raw or multiline string
// literals. The inverse check in move289.py
// re-indents and compares 0 lines different,
// before writing hbc.rs.
// Re-measured after round 288:
// rewrite_field_stmts is 51 lines (one-line
// signature, 49-line body, closing brace);
// mark_dynplus_rec and
// prepare_variadic_headers are 50;
// real_main 393, check_stmts 935 and
// emit_asm_inner 3,357 remain pending.
// One production call site, in
// real_main_prepare via super::, gated on
// FIELD declarations or DBF use in the
// program; the wrapper keeps the name and
// signature exact, so the caller is
// unchanged. No unit test calls it
// directly. The body recurses on nested
// statement lists (IF/WHILE/FOR/FOR EACH/
// SWITCH/TRY arms); those calls resolve to
// the hbc.rs wrapper via super::, exactly
// as the production caller does.
// The span is the DBF field-name statement
// rewrite: an assignment to a FIELD-
// declared name the function does not
// declare or shadow becomes a dbffieldput
// call carrying the declared alias, and
// every other statement has its expressions
// rewritten by rewrite_field_expr (bare
// undeclared identifiers become dbffieldref
// reads) with recursion into nested bodies.
// Under --harbour-rdd an assignment to any
// undeclared, unshadowed name is also
// marked dbffieldput with the bare marker
// so the checker can name the memvar
// semantics; that branch needs
// --harbour-rdd (Windows + Harbour 3.2) and
// is not exercisable on Linux, so the
// probes cover the Linux-reachable paths
// and this note records the rest.
// Alternatives studied and left:
// mark_dynplus_rec and
// prepare_variadic_headers (50) are next;
// real_main still needs a non-self-
// referential span; check_stmts still
// needs the enum-observe design;
// emit_asm_inner is the large remaining
// span.
// DESIGN (whole body as one helper): the
// field-store test, the harbour-rdd bare
// test and the per-statement expression
// dispatch are one pass over the same
// statement list sharing declared/shadows;
// splitting them would publish the
// recursion state for no gain. The
// whole-body input is already exactly the
// caller's: the statement list in,
// rewritten in place, nothing out.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing
// the same list and sets. There is no
// return and no break; the two continues
// are internal to the body's own statement
// loop (skip the generic dispatch after a
// field-store rewrite). No closures are
// defined; the FIELD_MAP closure captures
// only the body local id, as before.
// Thread-local audit: FIELD_MAP is only
// read here (one .with lookup per
// assignment statement); its declaration
// stays in hbc.rs because
// rewrite_field_expr also reads it and
// real_main_prepare writes it per function
// before the call, so the users do not all
// move together (lessons 30/285/287). It is
// read via super:: in the same order, once
// per assignment, exactly as before.
// hb_rdd() is likewise read via super::
// (a Cell get on HB_RDD), once per
// statement that was not already rewritten
// as a field store, as before.
// Free names via super::: types Expr and
// Stmt, fns hb_rdd, rewrite_field_expr and
// rewrite_field_stmts (the recursion, via
// the wrapper), and thread-local
// FIELD_MAP.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{hb_rdd, rewrite_field_expr, rewrite_field_stmts, Expr, Stmt, FIELD_MAP};

pub(crate) fn rewrite_field_stmts_dispatch(stmts: &mut [Stmt], declared: &std::collections::HashSet<String>, shadows: &mut Vec<String>) {
for s in stmts {
    // --harbour-rdd: an assignment to a name the function never declares
    // is NOT a field store in Harbour 3.2 (it assigns a memvar; measured
    // by tests/dbf/harbour-rdd). Mark it so the checker can say so
    // instead of the generic undefined-variable error.
    if let Stmt::Assign(n, id, e) = s {
        let fm = FIELD_MAP.with(|m| m.borrow().get(&id.to_ascii_lowercase()).cloned());
        if let Some(al) = fm {
            if !declared.contains(id.as_str()) && !shadows.iter().any(|x| x == id) {
                let mut e = std::mem::replace(e, Expr::Nil);
                rewrite_field_expr(&mut e, declared, shadows);
                *s = Stmt::CallStmt(*n, Expr::Call("dbffieldput".to_string(), vec![Expr::Str(id.clone()), Expr::Str(al), e]));
                continue;
            }
        }
    }
    if hb_rdd() {
        if let Stmt::Assign(n, id, e) = s {
            if !declared.contains(id.as_str()) && !shadows.iter().any(|x| x == id) {
                let mut e = std::mem::replace(e, Expr::Nil);
                rewrite_field_expr(&mut e, declared, shadows);
                *s = Stmt::CallStmt(*n, Expr::Call("dbffieldput".to_string(), vec![Expr::Str(id.clone()), Expr::Str("\u{1}bare".to_string()), e]));
                continue;
            }
        }
    }
    match s {
        Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::MemvarSet(_, _, _, e)
        | Stmt::CallStmt(_, e) | Stmt::SendStmt(_, e) | Stmt::Break(_, e) | Stmt::HDel(_, _, e) | Stmt::HDelAt(_, _, e)
        | Stmt::HFill(_, _, e) | Stmt::HSetCaseMatch(_, _, e) | Stmt::SelfSet(_, _, e) | Stmt::AIns(_, _, e)
        | Stmt::ADel(_, _, e) | Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) => rewrite_field_expr(e, declared, shadows),
        Stmt::Ret(_, e) => { if let Some(e) = e { rewrite_field_expr(e, declared, shadows); } }
        Stmt::Print(_, es, _) => { for e in es { rewrite_field_expr(e, declared, shadows); } }
        Stmt::HCopy(_, _, _, a, b) | Stmt::AFill(_, _, _, a, b) => { for e in [a, b].into_iter().flatten() { rewrite_field_expr(e, declared, shadows); } }
        Stmt::HSet(_, _, a, b) | Stmt::ArrSet(_, _, a, b) | Stmt::AAddSub(_, _, a, b) | Stmt::ASizeSub(_, _, a, b)
        | Stmt::SendSet(_, a, _, b) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); }
        Stmt::ArrSet2(_, _, a, b, e) | Stmt::AAddSub2(_, _, a, b, e) | Stmt::ASizeSub2(_, _, a, b, e) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(e, declared, shadows); }
        Stmt::ArrSet3(_, _, a, b, c, e) | Stmt::AAddSub3(_, _, a, b, c, e) | Stmt::ASizeSub3(_, _, a, b, c, e) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); rewrite_field_expr(e, declared, shadows); }
        Stmt::ArrSet4(_, _, a, b, c, d, e) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); rewrite_field_expr(d, declared, shadows); rewrite_field_expr(e, declared, shadows); }
        Stmt::If(_, c, t, el) => { rewrite_field_expr(c, declared, shadows); rewrite_field_stmts(t, declared, shadows); rewrite_field_stmts(el, declared, shadows); }
        Stmt::While(_, c, b) => { rewrite_field_expr(c, declared, shadows); rewrite_field_stmts(b, declared, shadows); }
        Stmt::For(_, _, a, b, c, body) => { rewrite_field_expr(a, declared, shadows); rewrite_field_expr(b, declared, shadows); rewrite_field_expr(c, declared, shadows); rewrite_field_stmts(body, declared, shadows); }
        Stmt::ForEach(_, _, c, body, _) => { rewrite_field_expr(c, declared, shadows); rewrite_field_stmts(body, declared, shadows); }
        Stmt::ForEachMulti(_, _, cs, body, _) => { for c in cs { rewrite_field_expr(c, declared, shadows); } rewrite_field_stmts(body, declared, shadows); }
        Stmt::Switch(_, sel, arms, otherwise) => { rewrite_field_expr(sel, declared, shadows); for (_, _, b) in arms { rewrite_field_stmts(b, declared, shadows); } if let Some((_, b)) = otherwise { rewrite_field_stmts(b, declared, shadows); } }
        Stmt::Try(_, body, catch, finally) => { rewrite_field_stmts(body, declared, shadows); if let Some((_, b)) = catch { rewrite_field_stmts(b, declared, shadows); } if let Some(b) = finally { rewrite_field_stmts(b, declared, shadows); } }
        Stmt::HMerge(..) | Stmt::HClear(..) | Stmt::MemvarDecl(..) | Stmt::MemvarUse(..) | Stmt::Exit(_) | Stmt::Loop(_) | Stmt::CatchBind(..) => {}
    }
}
}
