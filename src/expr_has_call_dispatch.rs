// expr_has_call_dispatch, extracted
// from hbc.rs in round 354
// (2026-12-17). Split of src/hbc.rs,
// same method as rounds 14-353: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of expr_has_call,
// one level shallower here). The
// inverse check in move354.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// No blank or exempt lines in the
// body.
//
// EIGHTH round of batch 347-356,
// accumulated uncommitted on 6ce6eb56
// plus rounds 347-353
// (arg_consumes_var,
// foreach_string_asc_evidence,
// bare_local_is_for_counter,
// expr_uses_dbf, aview_array_evidence,
// expr_mentions, free_vars). Push
// preparation comes at batch close,
// after round 356.
//
// Re-measured on that tree (hbc.rs
// 9,756 lines; census354.log in
// ~/workspace/hr-gate354/): below the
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
// cg_val_discard_arg tie at 19, and
// macro_helpers, expr_has_call and
// aview_candidates tie at 18.
//
// expr_has_call goes next as the
// smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe;
// data_store_check writes the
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
// and aview_candidates runs the
// greatest-fixed-point iteration over
// every signature, mutating its
// table. This predicate is pure -- it
// reads only the expression tree,
// writes no shared state, emits
// nothing and calls nothing but
// itself. Its call sites (the
// in-place string-growth guards in
// cg_stmt_assign and hbc.rs, the
// cg_padr width snapshot, the
// argument snapshots in
// cg_str_builtin_helper,
// cg_str_transform_builtins and
// cg_strtran_space_builtins, the
// cg_substr no-snapshot scan and the
// module_static format-concat guard,
// including two sites passing it as a
// function pointer) keep calling the
// hbc.rs wrapper with name and
// signature exact, so no caller
// changes.
//
// What it does: answer whether an
// expression contains a call, or an
// effectful or unjustified shape the
// move-LHS grow guard must exclude --
// Seq, Set and Call are true; Bin and
// Cmp recurse into both sides; Var,
// Str, Int and Log are false; LNot
// and Index recurse into the operand
// or subscript; IdxCompound recurses
// into subscript and RHS; LAnd and
// LOr recurse into both sides; and
// every other shape is true. Measured
// quirks, kept as they are: the
// Index base name is never examined
// (only the subscript), Seq and Set
// count as calls even with no call
// inside, and shapes like ArrLit,
// Send, Inc and BlockLit fall into
// the catch-all true arm rather than
// being scanned.
//
// AUDIT: the return type is bool; the
// single tail match moves whole with
// the body, so the wrapper tail call
// returns exactly what the original
// returned on every path. No return,
// break or continue anywhere and no
// closures. The recursive calls keep
// the name expr_has_call and resolve
// via super:: to the hbc.rs wrapper,
// in the same order and number of
// calls as before, short-circuit
// operators included. No thread-local
// or static is read or written and no
// declaration moves. Free names via
// super:: the expr_has_call wrapper
// and the Expr type. Every call site
// keeps calling the hbc.rs wrapper
// with name and signature exact, so
// all callers are unchanged.
//
// DESIGN (whole body as one helper):
// the match arms are one decision
// over one expression; splitting arms
// would publish partial scans for no
// gain. The whole-body input is
// already exactly the callers': the
// expression in, the verdict out.
//
// EQUIVALENCE: the same expression
// shapes are examined in the same
// order, the same recursive calls are
// made, and the same bool is returned
// to every caller, exactly as before.

use super::{expr_has_call, Expr};

pub(crate) fn expr_has_call_dispatch(e: &Expr) -> bool {
// Any function call in the expression. The move-LHS grow guard excludes
// these wholesale: a callee's effects on the destination through shapes
// we have not probed (nested @ pass-on chains, future globals) are not
// reconciled, so only call-free RHS forms are justified for in-place
// growth (main's rule: reject or exclude unjustified forms).
match e {
    Expr::Seq(_) => true, // effectful form excluded from in-place growth
    Expr::Set(..) => true, // effectful form excluded from in-place growth (like Seq)
    Expr::Call(_, _) => true,
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => expr_has_call(a) || expr_has_call(b),
    Expr::Var(_) | Expr::Str(_) | Expr::Int(_) | Expr::Log(_) => false,
    Expr::LNot(a) | Expr::Index(_, a) => expr_has_call(a),
    Expr::IdxCompound(_, a, _, b) => expr_has_call(a) || expr_has_call(b),
    Expr::LAnd(a, b) | Expr::LOr(a, b) => expr_has_call(a) || expr_has_call(b),
    _ => true, // any other shape: not justified - exclude
}
}
