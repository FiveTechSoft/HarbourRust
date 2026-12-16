// collect_declared_dispatch,
// extracted from hbc.rs in round
// 344 (2026-12-16). Split of
// src/hbc.rs, same method as
// rounds 14-343: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// collect_declared, one level
// shallower here). The inverse
// check in move344.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// EIGHTH round of batch 337-346,
// accumulated uncommitted on
// e2cfbbc9 plus the rounds
// 337-343 patch (push-prep11;
// rounds 327-336 confirmed pushed
// as remote main cb68eac, tree
// identical to e2cfbbc9). Push
// preparation comes at batch
// close, after round 346.
// Re-measured on that tree (hbc.rs
// 9,919 lines; census344.log in
// ~/workspace/hr-gate344/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, expr_mentions
// at 26, data_store_check and
// alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at
// 24, receiver_pin_class stands
// alone at 23, and method_lookup,
// main, free_vars, collect_declared,
// cg_num and cg_f64_operand tie at
// 21. collect_declared goes next as
// the smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe;
// expr_mentions is called from all
// over the checker and codegen;
// data_store_check writes the
// DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO;
// the finalize_threads pair rewrites
// the whole emitted assembly for
// threaded programs, and its Windows
// leg is only reached on the Windows
// target; receiver_pin_class reads
// the CLASSES table and is called
// from the checker, the pin pass and
// method-results; method_lookup also
// reads CLASSES and is called from
// checker, codegen and
// method-results; main is the
// process entry point with the
// borrow-retry child-process dance;
// free_vars is called from the
// checker and block-body analysis;
// cg_num and cg_f64_operand emit
// assembly (fresh labels, numeric
// -local lowering) from codegen
// call sites. This collector has
// three external call sites
// (real_main_prepare twice, for the
// FIELD-conflict check and the DBF
// field-rewrite declared set, and
// foreach_local_epochs once, for its
// taken-name set) and only ever
// inserts declared names into the
// HashSet the caller hands it.
// What it does: walk a statement
// list and insert every declared
// name into out: Local, Static,
// MemvarSet, MemvarDecl, MemvarUse,
// For and ForEach loop variables
// and CatchBind in the first match,
// every ForEachMulti variable in
// its own arm; then recurse into
// If branches, While/For/ForEach/
// ForEachMulti bodies, Switch arms
// and otherwise, and Try body,
// catch (inserting the catch
// variable first when present) and
// finally. Every other statement
// shape declares and recurses
// nothing.
// AUDIT: the return type is unit
// and there is no return, break or
// continue in the body, so the
// wrapper tail call is exact on
// every path. No closure and no
// nested fn moves. Recursion goes
// through super::collect_declared,
// the hbc.rs wrapper, in the same
// order and number of calls as
// before. No thread-local or
// static is read or written and no
// declaration moves. Free names via
// super::: the fn collect_declared
// itself and the type Stmt. out is
// inserted into in place through
// the same inserts in the same
// order. Every external call site
// keeps calling the hbc.rs wrapper
// with name and signature exact, so
// the callers are unchanged.
// DESIGN (whole body as one
// helper): the declaration match
// and the recursion match share one
// out set and one traversal order;
// splitting an arm out would
// publish a partial collector for
// no gain. The whole-body input is
// already exactly the caller's: one
// statement list in, its declared
// names inserted into out.
// EQUIVALENCE: the same declared
// names are collected from the same
// statement shapes, nested the same
// way, and the same shapes collect
// nothing, exactly as before.

use super::{collect_declared, Stmt};

pub(crate) fn collect_declared_dispatch(stmts: &[Stmt], out: &mut std::collections::HashSet<String>) {
for s in stmts {
    match s {
        Stmt::Local(_, id, _) | Stmt::Static(_, id, _) | Stmt::MemvarSet(_, _, id, _) | Stmt::MemvarDecl(_, _, id) | Stmt::MemvarUse(_, id)
        | Stmt::For(_, id, ..) | Stmt::ForEach(_, id, _, _, _) | Stmt::CatchBind(_, id) => { out.insert(id.clone()); }
        Stmt::ForEachMulti(_, vs, _, _, _) => { for id in vs { out.insert(id.clone()); } }
        _ => {}
    }
    match s {
        Stmt::If(_, _, t, el) => { collect_declared(t, out); collect_declared(el, out); }
        Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => collect_declared(b, out),
        Stmt::Switch(_, _, arms, otherwise) => { for (_, _, b) in arms { collect_declared(b, out); } if let Some((_, b)) = otherwise { collect_declared(b, out); } }
        Stmt::Try(_, body, catch, finally) => {
            collect_declared(body, out);
            if let Some((var, b)) = catch { if let Some(id) = var { out.insert(id.clone()); } collect_declared(b, out); }
            if let Some(b) = finally { collect_declared(b, out); }
        }
        _ => {}
    }
}
}
