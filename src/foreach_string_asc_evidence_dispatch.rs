// foreach_string_asc_evidence_dispatch,
// extracted from hbc.rs in round
// 348 (2026-12-17). Split of
// src/hbc.rs, same method as
// rounds 14-347: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// foreach_string_asc_evidence, one
// level shallower here). The
// inverse check in move348.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// SECOND round of batch 347-356,
// accumulated uncommitted on
// 6ce6eb56 plus round 347
// (arg_consumes_var). Push
// preparation comes at batch
// close, after round 356.
// Re-measured on that tree (hbc.rs
// 9,855 lines; census348.log in
// ~/workspace/hr-gate348/): below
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
// cg_f64_operand tie at 21,
// unify_ret, expr_uses_dbf and
// cg_dyn_minmax tie at 20, and
// main_params_as_nil_locals,
// foreach_string_asc_evidence,
// cg_val_discard_arg and
// bare_local_is_for_counter tie
// at 19.
// foreach_string_asc_evidence goes
// next as the smaller blast
// radius: compute_int_only writes
// four thread-locals the checker
// reads program-wide and
// dereferences raw pointers under
// unsafe; expr_mentions is called
// from all over the checker and
// codegen; data_store_check writes
// the DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO;
// the finalize_threads pair
// rewrites the whole emitted
// assembly for threaded programs,
// and its Windows leg is only
// reached on the Windows target;
// receiver_pin_class reads the
// CLASSES table and is called from
// the checker, the pin pass and
// method-results; method_lookup
// also reads CLASSES and is called
// from checker, codegen and
// method-results; main is the
// process entry point with the
// borrow-retry child-process
// dance; free_vars is called from
// the checker and block-body
// analysis; cg_num, cg_f64_operand
// and cg_dyn_minmax emit assembly
// (fresh labels, numeric-local
// lowering) from codegen call
// sites; unify_ret reads three
// thread-locals and the
// method-results state from four
// checker return sites;
// expr_uses_dbf is the
// DBF-detection predicate behind
// stmts_use_dbf, whose answer
// gates the DBF runtime for the
// whole program;
// main_params_as_nil_locals
// rewrites the main AST and writes
// two thread-locals;
// cg_val_discard_arg emits
// assembly from three codegen
// modules; and
// bare_local_is_for_counter reads
// the shared-local state and the
// mention predicates from four
// call sites. This predicate has
// two call sites (the pin pass in
// pin_params.rs and
// string_iterator_observer in
// hbc.rs) and only ever reads the
// statements and loop-variable
// name it is handed: no
// thread-locals, no statics, no
// assembly, no mutation.
// What it does: answer whether a
// FOR EACH body observes
// Asc(loopvar), the evidence that
// the collection is a string of
// one-byte characters. True only
// through Print items or If
// condition/branches (recursing),
// where the inner ex() finds a
// Call to the asc builtin with
// exactly the bare loop variable,
// or recurses Call arguments and
// Bin/Cmp/LAnd/LOr/LNot operands.
// False otherwise: Asc of another
// variable, Asc(loopvar + ""),
// Len(loopvar), a bare loop
// variable, and Asc hidden in an
// assignment or a While body (not
// Print/If). The pin pass then
// pins the collection parameter
// to Str, or StrOwn when
// string_iterator_observer also
// accepts the body, so an
// incompatible caller rejects
// with "must be a string";
// without evidence the checker
// rejects the foreach itself.
// AUDIT: no return, break or
// continue in the body (one
// iterator expression over a
// nested fn ex); closures only as
// iterator predicates (any) with
// no captured mutation; recursion
// is direct self-recursion on If
// branches, kept verbatim through
// the hbc.rs wrapper imported as
// super::foreach_string_asc_evidence,
// same order and number of calls;
// no thread-locals or statics
// read or written; the names the
// body needs from hbc.rs are
// Expr, Stmt, is_builtin and the
// wrapper itself. Both call sites
// keep calling the hbc.rs wrapper
// with name and signature exact,
// so the callers are unchanged.
// DESIGN (whole body as one
// helper): every arm answers the
// same Asc-evidence question for
// a sub-statement or
// sub-expression; splitting an
// arm out would publish a partial
// gate for no gain. The whole-body
// input is already exactly the
// callers': the body statements
// and loop-variable name in, the
// evidence answer out.
// EQUIVALENCE: the same bodies
// answer evidence and the same
// ones answer false, exactly as
// before, so the same collection
// parameters pin to Str/StrOwn
// and the same callers reject.

use super::{foreach_string_asc_evidence, is_builtin, Expr, Stmt};

pub(crate) fn foreach_string_asc_evidence_dispatch(stmts: &[Stmt], lv: &str) -> bool {
fn ex(e: &Expr, lv: &str) -> bool {
    match e {
        Expr::Call(id, args) => (is_builtin(id, "asc")
            && matches!(args.as_slice(), [Expr::Var(v)] if v == lv))
            || args.iter().any(|e| ex(e, lv)),
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b)
            | Expr::LAnd(a, b) | Expr::LOr(a, b) => ex(a, lv) || ex(b, lv),
        Expr::LNot(e) => ex(e, lv),
        _ => false,
    }
}
stmts.iter().any(|s| match s {
    Stmt::Print(_, es, _) => es.iter().any(|e| ex(e, lv)),
    Stmt::If(_, c, a, b) => ex(c, lv) || foreach_string_asc_evidence(a, lv)
        || foreach_string_asc_evidence(b, lv),
    _ => false,
})
}
