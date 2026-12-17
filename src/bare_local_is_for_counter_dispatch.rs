// bare_local_is_for_counter_dispatch,
// extracted from hbc.rs in round
// 349 (2026-12-17). Split of
// src/hbc.rs, same method as
// rounds 14-348: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// bare_local_is_for_counter, one
// level shallower here). The
// inverse check in move349.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// THIRD round of batch 347-356,
// accumulated uncommitted on
// 6ce6eb56 plus rounds 347-348
// (arg_consumes_var,
// foreach_string_asc_evidence).
// Push preparation comes at
// batch close, after round 356.
// Re-measured on that tree (hbc.rs
// 9,840 lines; census349.log in
// ~/workspace/hr-gate349/): below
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
// cg_val_discard_arg and
// bare_local_is_for_counter tie
// at 19.
// bare_local_is_for_counter goes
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
// two thread-locals; and
// cg_val_discard_arg emits
// assembly from three codegen
// modules. This predicate only
// ever reads the statements, the
// declaration index and the name
// it is handed: no thread-locals
// or statics of its own, no
// assembly, no mutation. Its five
// call sites (the checker in
// hbc.rs, layout_locals_dispatch,
// cg_stmt_send_local,
// prescan_numeric_dispatch and
// llvm_scalar) all ask the same
// question about a bare Nil local.
// What it does: answer whether a
// bare LOCAL is really a FOR
// counter, so the call sites type
// its slot I64 from declaration
// instead of Dyn. It scans the
// statements after the
// declaration: true when the
// first statement mentioning the
// name is a FOR with the name as
// loop variable whose start and
// end do not mention the name
// (the step is not checked), or,
// under shared_local::active(),
// an outer literal-bounds FOR
// with a nonempty literal range
// whose body mentions the name
// and first_nested_counter
// accepts the nested counter.
// Any other mentioning statement
// first, or no mention at all,
// is false and the slot stays
// Dyn/NIL.
// AUDIT: returns only (three,
// each answering the predicate);
// no break or continue; closures
// only as iterator predicates
// (zip/map_or and the step parse)
// with no captured mutation; no
// recursion; no thread-locals or
// statics read or written by the
// body itself (shared_local::
// active() is the one shared-state
// read, kept verbatim through
// super::shared_local, same order
// and number of calls); the names
// the body needs from hbc.rs are
// Expr, Stmt, expr_mentions,
// stmt_mentions, stmts_mention,
// first_nested_counter and the
// shared_local module. All five
// call sites keep calling the
// hbc.rs wrapper with name and
// signature exact, so the callers
// are unchanged.
// DESIGN (whole body as one
// helper): every arm answers the
// same counter question for the
// next mentioning statement;
// splitting an arm out would
// publish a partial gate for no
// gain. The whole-body input is
// already exactly the callers':
// the statements, the index and
// the name in, the answer out.
// EQUIVALENCE: the same bare
// locals answer counter and the
// same ones answer false, exactly
// as before, so the same slots
// type I64 and the same programs
// reject.

use super::{expr_mentions, first_nested_counter, shared_local, stmt_mentions, stmts_mention, Expr, Stmt};

pub(crate) fn bare_local_is_for_counter_dispatch(stmts: &[Stmt], idx: usize, name: &str) -> bool {
for s in &stmts[idx + 1..] {
    match s {
        Stmt::For(_, lv, start, end, _, _) if lv == name => {
            return !expr_mentions(start, name) && !expr_mentions(end, name);
        }
        Stmt::For(_,outer,Expr::Int(start),Expr::Int(end),step,body)
            if matches!(step,Expr::Int(_))&&shared_local::active()&&outer!=name&&start.parse::<i64>().ok().zip(end.parse::<i64>().ok()).map_or(false,|(a,b)|if matches!(step,Expr::Int(v)if v.parse::<i64>().map_or(false,|s|s>0)){a<=b}else{a>=b}) => {
            if stmts_mention(body,name){return first_nested_counter(body,name);}
        }
        _ => {
            if stmt_mentions(s, name) {
                return false;
            }
        }
    }
}
false
}
