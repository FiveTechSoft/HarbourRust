// arg_consumes_var_dispatch,
// extracted from hbc.rs in round
// 347 (2026-12-16). Split of
// src/hbc.rs, same method as
// rounds 14-346: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// arg_consumes_var, one level
// shallower here). The inverse
// check in move347.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// FIRST round of batch 347-356,
// accumulated uncommitted on
// 6ce6eb56 (batch 337-346, push
// confirmed in remote main as
// ed1a43c over cb68eac). Push
// preparation comes at batch
// close, after round 356.
// Re-measured on that tree (hbc.rs
// 9,870 lines; census347.log in
// ~/workspace/hr-gate347/): below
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
// cg_val_discard_arg,
// bare_local_is_for_counter and
// arg_consumes_var tie at 19.
// arg_consumes_var goes next as
// the smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences
// raw pointers under unsafe;
// expr_mentions is called from all
// over the checker and codegen;
// data_store_check writes the
// DATA_OBJ thread-local and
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
// foreach_string_asc_evidence is
// called from the pin pass and
// hbc.rs and gates string-iterator
// pinning; cg_val_discard_arg
// emits assembly; and
// bare_local_is_for_counter reads
// the shared-local state and the
// mention predicates. This
// predicate has ONE external call
// site (the hb_ATokens
// borrowed-string gate in
// type_expr_call_sqrtatokens) and
// only ever reads the name and
// expression it is handed: no
// thread-locals, no statics, no
// assembly, no mutation.
// What it does: answer whether
// evaluating a later hb_ATokens
// argument would move, free or
// rebind a borrowed string
// variable. True when the name is
// assigned (Set), incremented
// (Inc), borrowed by reference
// (ByRef), passed as a direct Var
// argument to a Call or Send (a
// pure observer such as Len(s)
// trips it too), or nested inside
// Seq/ArrLit/HashLit/Bin/Cmp/
// LAnd/LOr/LNot, or is the root
// of an Index/Index2/Index3/
// Index4/IdxCompound or consumed
// in their index/value parts.
// False otherwise: a bare Var
// read, a Bin read such as s+"!",
// and BlockLit bodies are not
// scanned (a block is created, not
// run, at argument evaluation
// time). The checker then rejects
// a consuming later argument with
// "may consume or rebind the
// borrowed string" (conservative
// aliasing limit). Some arms are
// preempted by earlier checker
// errors through this sole caller
// (ByRef form, Inc on a string,
// Send of an object argument,
// Index root on a string,
// Index2-Index4 dynamic result);
// the probes pin those exact
// stderrs too.
// AUDIT: no return, break or
// continue in the body (one match
// expression); closures only as
// iterator predicates (any) with
// no captured mutation; recursion
// is direct self-recursion, kept
// verbatim through the hbc.rs
// wrapper imported as
// super::arg_consumes_var, same
// order and number of calls; no
// thread-locals or statics read
// or written; the only names the
// body needs from hbc.rs are Expr
// and the wrapper itself. The one
// external call site keeps calling
// the hbc.rs wrapper with name
// and signature exact, so the
// caller is unchanged.
// DESIGN (whole body as one
// helper): every arm answers the
// same consume question for a
// sub-expression; splitting an
// arm out would publish a partial
// gate for no gain. The whole-body
// input is already exactly the
// caller's: the borrowed name and
// the later argument expression
// in, the consumes answer out.
// EQUIVALENCE: the same later
// arguments answer consumes and
// the same reads answer false,
// exactly as before, so the same
// hb_ATokens calls are rejected
// and the same ones compile.

use super::{arg_consumes_var, Expr};

pub(crate) fn arg_consumes_var_dispatch(nm: &str, e: &Expr) -> bool {
match e {
    Expr::Set(v, x) => v == nm || arg_consumes_var(nm, x),
    Expr::Inc(v, _, _) => v == nm,
    Expr::ByRef(v) => v == nm,
    Expr::Call(_, xs) => xs.iter().any(|a| matches!(a, Expr::Var(v) if v == nm) || arg_consumes_var(nm, a)),
    Expr::Send(o, _, xs) => arg_consumes_var(nm, o) || xs.iter().any(|a| matches!(a, Expr::Var(v) if v == nm) || arg_consumes_var(nm, a)),
    Expr::Seq(es) | Expr::ArrLit(es) => es.iter().any(|x| arg_consumes_var(nm, x)),
    Expr::HashLit(kvs) => kvs.iter().any(|(k, v)| arg_consumes_var(nm, k) || arg_consumes_var(nm, v)),
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => arg_consumes_var(nm, a) || arg_consumes_var(nm, b),
    Expr::LNot(a) => arg_consumes_var(nm, a),
    Expr::Index(v, i) => v == nm || arg_consumes_var(nm, i),
    Expr::Index2(v, a, b) => v == nm || arg_consumes_var(nm, a) || arg_consumes_var(nm, b),
    Expr::Index3(v, a, b, c) => v == nm || arg_consumes_var(nm, a) || arg_consumes_var(nm, b) || arg_consumes_var(nm, c),
    Expr::Index4(v, a, b, c, d) => v == nm || arg_consumes_var(nm, a) || arg_consumes_var(nm, b) || arg_consumes_var(nm, c) || arg_consumes_var(nm, d),
    Expr::IdxCompound(v, i, _, x) => v == nm || arg_consumes_var(nm, i) || arg_consumes_var(nm, x),
    _ => false,
}
}
