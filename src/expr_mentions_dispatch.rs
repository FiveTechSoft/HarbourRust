// expr_mentions_dispatch,
// extracted from hbc.rs in round 352
// (2026-12-17). Split of src/hbc.rs,
// same method as rounds 14-351: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the
// whole body of expr_mentions, one
// level shallower here). The inverse
// check in move352.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body.
//
// SIXTH round of batch 347-356,
// accumulated uncommitted on 6ce6eb56
// plus rounds 347-351 (arg_consumes_var,
// foreach_string_asc_evidence,
// bare_local_is_for_counter,
// expr_uses_dbf, aview_array_evidence).
// Push preparation comes at batch
// close, after round 356.
//
// Re-measured on that tree (hbc.rs
// 9,795 lines; census352.log in
// ~/workspace/hr-gate352/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// expr_mentions at 26, data_store_check
// and alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, free_vars,
// cg_num and cg_f64_operand tie at 21,
// unify_ret and cg_dyn_minmax tie at
// 20, main_params_as_nil_locals and
// cg_val_discard_arg tie at 19, and
// macro_helpers, expr_has_call and
// aview_candidates tie at 18.
//
// expr_mentions goes next as the
// smaller blast radius: compute_int_only
// writes four thread-locals the checker
// reads program-wide and dereferences
// raw pointers under unsafe, while this
// predicate is pure -- it reads only
// the expression tree and the name,
// writes no shared state, emits
// nothing and calls nothing but
// itself. Its many call sites across
// checker and codegen keep calling the
// hbc.rs wrapper with name and
// signature exact, so no caller
// changes. data_store_check writes the
// DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO; the
// finalize_threads pair rewrites the
// whole emitted assembly for threaded
// programs, and its Windows leg is
// only reached on the Windows target;
// receiver_pin_class reads the CLASSES
// table; main is the process entry
// point; the cg_* candidates emit
// assembly; unify_ret reads three
// thread-locals; main_params_as_nil_
// locals rewrites the main AST and
// writes two thread-locals;
// macro_helpers assembles the macro
// shim text for every program that
// reaches finalize_trace; expr_has_call
// is called from six codegen modules
// plus module_static; and
// aview_candidates runs the greatest-
// fixed-point iteration over every
// signature, mutating its table.
//
// What it does: answer whether an
// expression mentions a variable name
// anywhere -- Seq elements; Var, Inc,
// ByRef and RefEval name equality; Bin,
// Cmp, LAnd and LOr sides; the LNot
// operand; Call arguments (the callee
// name is ignored); Index, Index2,
// Index3 and Index4 base-name equality
// or subscript recursion; IdxCompound
// base, subscript or RHS; Set target
// equality or RHS; ArrLit elements;
// HashLit keys and values; BlockLit
// body expressions; Send receiver or
// arguments (the message name is
// ignored); and the leaf forms FloatV,
// Float, Int, Str, DArrNew, SelfObj,
// SelfGet, Nil, Log and FuncRef answer
// false. Measured quirks, kept as they
// are: block parameter shadowing is
// deliberately ignored, so a block
// parameter with the same name still
// counts as a mention -- a spurious
// mention is conservative, a missed
// one is unsound, as the moved comment
// says.
//
// AUDIT: the return type is bool; the
// single tail match moves whole with
// the body, so the wrapper tail call
// returns exactly what the original
// returned on every path. No return,
// break or continue anywhere. The
// recursive calls keep the name
// expr_mentions and resolve via super::
// to the hbc.rs wrapper, in the same
// order and number of calls as before,
// short-circuiting identically (any()
// and || unchanged). The closures
// capture nothing beyond their
// parameters and the shared name
// reference. No thread-local or static
// is read or written and no declaration
// moves. Free names via super:: the
// expr_mentions wrapper and the Expr
// type. Every call site keeps calling
// the hbc.rs wrapper with name and
// signature exact, so all callers are
// unchanged.
//
// DESIGN (whole body as one helper):
// the match arms are one decision over
// one expression and one name;
// splitting arms would publish partial
// scans for no gain. The whole-body
// input is already exactly the
// callers': the expression and name
// in, the mention verdict out.
//
// EQUIVALENCE: the same expression
// shapes are examined in the same
// order, the same recursive calls are
// made with the same short-circuiting,
// and the same bool is returned to
// every caller, exactly as before.

use super::{expr_mentions, Expr};

pub(crate) fn expr_mentions_dispatch(e: &Expr, name: &str) -> bool {
match e {
    Expr::Seq(es) => es.iter().any(|e| expr_mentions(e, name)),
    Expr::Var(v) | Expr::Inc(v, _, _) => v == name,
    Expr::ByRef(v) | Expr::RefEval(v) => v == name,
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => expr_mentions(a, name) || expr_mentions(b, name),
    Expr::LNot(a) => expr_mentions(a, name),
    Expr::Call(_, args) => args.iter().any(|a| expr_mentions(a, name)),
    Expr::Index(id, i) => id == name || expr_mentions(i, name),
    Expr::IdxCompound(id, i, _, r) => id == name || expr_mentions(i, name) || expr_mentions(r, name),
    Expr::Set(v, r) => *v == name || expr_mentions(r, name),
    Expr::Index2(id, i, j) => id == name || expr_mentions(i, name) || expr_mentions(j, name),
    Expr::Index3(id, i, j, k) => id == name || expr_mentions(i, name) || expr_mentions(j, name) || expr_mentions(k, name),
    Expr::Index4(id, i, j, k, l) => id == name || expr_mentions(i, name) || expr_mentions(j, name) || expr_mentions(k, name) || expr_mentions(l, name),
    Expr::ArrLit(es) => es.iter().any(|e| expr_mentions(e, name)),
    // Hash literals, code blocks and message sends also carry expressions
    // (and Dyn values). Block parameter shadowing is deliberately ignored:
    // a spurious mention is conservative, a missed one is unsound.
    Expr::HashLit(ps) => ps.iter().any(|(k, v)| expr_mentions(k, name) || expr_mentions(v, name)),
    Expr::BlockLit(_, _, es) => es.iter().any(|e| expr_mentions(e, name)),
    Expr::Send(o, _, args) => expr_mentions(o, name) || args.iter().any(|a| expr_mentions(a, name)),
    // Leaf forms: no sub-expression and no variable name.
    Expr::FloatV(..) | Expr::Float(..) | Expr::Int(_) | Expr::Str(_) | Expr::DArrNew
    | Expr::SelfObj | Expr::SelfGet(_) | Expr::Nil | Expr::Log(_) | Expr::FuncRef(_) => false,
}
}
