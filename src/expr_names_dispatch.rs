// expr_names_dispatch, extracted
// from hbc.rs in round 355
// (2026-12-17). Split of src/hbc.rs,
// same method as rounds 14-354: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of expr_names,
// one level shallower here). The
// inverse check in move355.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// No blank or exempt lines in the
// body.
//
// NINTH round of batch 347-356,
// accumulated uncommitted on 6ce6eb56
// plus rounds 347-354
// (arg_consumes_var,
// foreach_string_asc_evidence,
// bare_local_is_for_counter,
// expr_uses_dbf, aview_array_evidence,
// expr_mentions, free_vars,
// expr_has_call). Push preparation
// comes at batch close, after
// round 356.
//
// Re-measured on that tree (hbc.rs
// 9,742 lines; census355.log in
// ~/workspace/hr-gate355/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// data_store_check and alias_prepare
// tie at 25, finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, cg_num and
// cg_f64_operand tie at 21, unify_ret
// and cg_dyn_minmax tie at 20,
// main_params_as_nil_locals and
// cg_val_discard_arg tie at 19,
// macro_helpers and aview_candidates
// tie at 18, and expr_names and
// check_iif_out_rawdyn tie at 17.
//
// expr_names goes next as the smaller
// blast radius: compute_int_only
// writes four thread-locals the
// checker reads program-wide and
// dereferences raw pointers under
// unsafe; data_store_check writes the
// DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO; the
// finalize_threads pair rewrites the
// whole emitted assembly for threaded
// programs, and its Windows leg is
// only reached on the Windows target;
// receiver_pin_class and method_lookup
// read the CLASSES table (the former
// also builds the ambiguity error);
// main is the process entry point with
// the borrow-retry child-process
// dance; cg_num and cg_f64_operand
// emit assembly from codegen call
// sites; unify_ret reads three
// thread-locals and the
// method-results state; cg_dyn_minmax
// and cg_val_discard_arg emit
// assembly from codegen modules;
// main_params_as_nil_locals rewrites
// the main AST and writes two
// thread-locals; macro_helpers
// assembles the macro shim text
// (target and DBF variants) for every
// program that reaches finalize_trace;
// aview_candidates runs the
// greatest-fixed-point iteration over
// every signature, mutating its
// table; and check_iif_out_rawdyn,
// the same span, calls type_expr
// three times over mutable checker
// state (env and sigs) and builds its
// own rejection. This collector is
// pure apart from its output vector:
// it reads only the expression tree,
// writes no shared state, emits
// nothing and calls nothing but
// itself. Its two call sites
// (compute_param_mut scanning
// codeblock bodies for parameter
// names, lift_thread_blocks deciding
// whether an hb_threadStart block
// captures only its parameters) keep
// calling the hbc.rs wrapper with
// name and signature exact, so no
// caller changes.
//
// What it does: collect every
// variable name an expression touches
// -- reads, writes, array roots and
// by-reference -- deduplicated into
// the output vector in first-touch
// order, answering false when the
// expression needs an enclosing
// context it cannot carry to another
// function (a nested codeblock, Self
// or a Self data read). Var, Inc and
// ByRef push their name; Set and
// Index push then recurse into the
// value or subscript; Index2 and
// IdxCompound, Index3 and Index4
// push then recurse into every
// subscript and the compound RHS;
// Seq, ArrLit and Call recurse into
// every element or argument; Bin,
// Cmp, LAnd and LOr into both sides;
// LNot into its operand; Send into
// receiver and arguments; HashLit
// into keys and values; and every
// other shape (literals and leaves)
// collects nothing and answers true.
// Measured quirks, kept as they are:
// the short-circuit operators stop
// collecting at the first false arm,
// so names after a nested block or
// Self read are never pushed; the
// Call callee name is not collected,
// only its arguments; and the push
// closure deduplicates by exact
// string, so differently-cased
// spellings of one name both land in
// the vector (callers compare
// case-insensitively).
//
// AUDIT: the return type is bool; the
// single tail match moves whole with
// the body, so the wrapper tail call
// returns exactly what the original
// returned on every path. No return,
// break or continue anywhere. The one
// closure, the deduplicating push
// helper, moves whole and captures
// nothing. The recursive calls keep
// the name expr_names and resolve via
// super:: to the hbc.rs wrapper, in
// the same order and number of calls
// as before, short-circuit operators
// and iterator all() included. No
// thread-local or static is read or
// written and no declaration moves.
// Free names via super:: the
// expr_names wrapper and the Expr
// type. Every call site keeps calling
// the hbc.rs wrapper with name and
// signature exact, so all callers are
// unchanged.
//
// DESIGN (whole body as one helper):
// the match arms are one decision
// over one expression; splitting arms
// would publish partial scans for no
// gain. The whole-body input is
// already exactly the callers': the
// expression and the name vector in,
// the verdict out.
//
// EQUIVALENCE: the same expression
// shapes are examined in the same
// order, the same names are pushed in
// the same order, the same recursive
// calls are made, and the same bool
// is returned to every caller,
// exactly as before.

use super::{expr_names, Expr};

pub(crate) fn expr_names_dispatch(e: &Expr, out: &mut Vec<String>) -> bool {
let push = |n: &String, out: &mut Vec<String>| if !out.contains(n) { out.push(n.clone()); };
match e {
    Expr::Var(n) | Expr::Inc(n, _, _) | Expr::ByRef(n) => { push(n, out); true }
    Expr::Set(n, a) | Expr::Index(n, a) => { push(n, out); expr_names(a, out) }
    Expr::Index2(n, a, b) | Expr::IdxCompound(n, a, _, b) => { push(n, out); expr_names(a, out) && expr_names(b, out) }
    Expr::Index3(n, a, b, c) => { push(n, out); expr_names(a, out) && expr_names(b, out) && expr_names(c, out) }
    Expr::Index4(n, a, b, c, d) => { push(n, out); expr_names(a, out) && expr_names(b, out) && expr_names(c, out) && expr_names(d, out) }
    Expr::Seq(v) | Expr::ArrLit(v) | Expr::Call(_, v) => v.iter().all(|x| expr_names(x, out)),
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => expr_names(a, out) && expr_names(b, out),
    Expr::LNot(a) => expr_names(a, out),
    Expr::Send(r, _, args) => expr_names(r, out) && args.iter().all(|x| expr_names(x, out)),
    Expr::HashLit(kv) => kv.iter().all(|(k, v)| expr_names(k, out) && expr_names(v, out)),
    Expr::BlockLit(..) | Expr::SelfObj | Expr::SelfGet(_) => false,
    _ => true,
}
}
