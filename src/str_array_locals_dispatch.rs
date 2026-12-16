// str_array_locals_dispatch,
// extracted from hbc.rs in round
// 345 (2026-12-16). Split of
// src/hbc.rs, same method as
// rounds 14-344: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// str_array_locals, one level
// shallower here). The inverse
// check in move345.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// NINTH round of batch 337-346,
// accumulated uncommitted on
// e2cfbbc9 plus the rounds
// 337-344 patch (push-prep11;
// rounds 327-336 confirmed pushed
// as remote main cb68eac, tree
// identical to e2cfbbc9). Push
// preparation comes at batch
// close, after round 346.
// Re-measured on that tree (hbc.rs
// 9,902 lines; census345.log in
// ~/workspace/hr-gate345/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, expr_mentions
// at 26, data_store_check and
// alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at
// 24, receiver_pin_class stands
// alone at 23, method_lookup, main,
// free_vars, cg_num and
// cg_f64_operand tie at 21, and
// unify_ret, str_array_locals,
// expr_uses_dbf, dyn_for_reads_only
// and cg_dyn_minmax tie at 20.
// str_array_locals goes next as the
// smaller blast radius:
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
// checker, codegen and method-
// results; main is the process entry
// point with the borrow-retry child-
// process dance; free_vars is called
// from the checker and block-body
// analysis; cg_num, cg_f64_operand
// and cg_dyn_minmax emit assembly
// (fresh labels, numeric-local
// lowering) from codegen call sites;
// unify_ret reads three thread-
// locals and the method-results
// state; expr_uses_dbf is the DBF-
// detection predicate behind
// stmts_use_dbf, whose answer gates
// the DBF runtime for the whole
// program; dyn_for_reads_only calls
// expr_mentions and stmt_mentions
// inside the checker's dynamic-for
// lowering. This pass has one
// external call site
// (parse_units_dispatch, once per
// program) and only ever rewrites
// the call name of a top-level
// one-argument Array local decl in
// the funcs vector the caller hands
// it.
// What it does: for each function,
// collect the names whose ArrSet
// value is stringish - a string
// literal, a '+' with a stringish
// side, or a call to one of 17
// string builtins (replicate,
// hb_ntos, space, chr, upper, lower,
// left, right, substr, padl, padr,
// padc, alltrim, trim, ltrim,
// rtrim, str) - walking statements
// with visit_stmts_ref; then, for
// each collected name declared at
// top level as LOCAL name :=
// Array(n) with exactly one
// argument and not already the
// internal decl-array, rewrite the
// call name to the internal
// str-array so the local types as
// DArrS instead of DArr. A function
// with no stringish ArrSet is left
// untouched.
// AUDIT: the return type is unit
// and there is no return or break
// in the body; the one continue is
// local to the per-function for
// loop and moves with it, so the
// wrapper tail call is exact on
// every path. The nested fn
// stringish moves inside the body,
// recursive exactly as before, and
// the two closures passed to
// visit_stmts_ref move with it: the
// first captures the names set
// mutably and calls stringish, the
// second captures nothing. No
// recursion into str_array_locals
// itself. No thread-local or static
// is read or written and no
// declaration moves. Free names via
// super::: the types Expr, Stmt and
// Func, the fns visit_stmts_ref and
// is_builtin, and the constants
// INTERNAL_DECL_ARRAY and
// INTERNAL_STR_ARRAY. funcs is
// mutated in place through the same
// rewrites in the same order. The
// one external call site keeps
// calling the hbc.rs wrapper with
// name and signature exact, so the
// caller is unchanged.
// DESIGN (whole body as one
// helper): the stringish test, the
// name collection and the decl
// rewrite share one per-function
// names set and one traversal
// order; splitting an arm out would
// publish a partial pass for no
// gain. The whole-body input is
// already exactly the caller's: the
// funcs vector in, its string-array
// decls rewritten in place.
// EQUIVALENCE: the same locals are
// rewritten to the internal
// str-array under the same
// stringish evidence, and the same
// decls are left alone, exactly as
// before.

use super::{is_builtin, visit_stmts_ref, Expr, Func, Stmt, INTERNAL_DECL_ARRAY, INTERNAL_STR_ARRAY};

pub(crate) fn str_array_locals_dispatch(funcs: &mut Vec<Func>) {
fn stringish(e: &Expr) -> bool {
    match e {
        Expr::Str(_) => true,
        Expr::Bin('+', a, b) => stringish(a) || stringish(b),
        Expr::Call(id, _) => ["replicate", "hb_ntos", "space", "chr", "upper", "lower", "left", "right", "substr", "padl", "padr", "padc", "alltrim", "trim", "ltrim", "rtrim", "str"].iter().any(|n| is_builtin(id, n)),
        _ => false,
    }
}
for f in funcs.iter_mut() {
    let mut names: std::collections::HashSet<String> = std::collections::HashSet::new();
    visit_stmts_ref(&f.stmts, &mut |st| { if let Stmt::ArrSet(_, id, _, v) = st { if stringish(v) { names.insert(id.clone()); } } }, &mut |_| {});
    if names.is_empty() { continue; }
    for st in f.stmts.iter_mut() {
        if let Stmt::Local(_, v, Expr::Call(cn, args)) = st {
            if names.contains(v.as_str()) && args.len() == 1 && is_builtin(cn, "array") && cn != INTERNAL_DECL_ARRAY { *cn = INTERNAL_STR_ARRAY.to_string(); }
        }
    }
}
}
