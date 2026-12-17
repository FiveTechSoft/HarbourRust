// free_vars_dispatch, extracted from
// hbc.rs in round 353 (2026-12-17).
// Split of src/hbc.rs, same method as
// rounds 14-352: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was the
// whole body of free_vars, one level
// shallower here). The inverse check
// in move353.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body.
//
// SEVENTH round of batch 347-356,
// accumulated uncommitted on 6ce6eb56
// plus rounds 347-352
// (arg_consumes_var,
// foreach_string_asc_evidence,
// bare_local_is_for_counter,
// expr_uses_dbf, aview_array_evidence,
// expr_mentions). Push preparation
// comes at batch close, after
// round 356.
//
// Re-measured on that tree (hbc.rs
// 9,773 lines; census353.log in
// ~/workspace/hr-gate353/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// data_store_check and alias_prepare
// tie at 25, finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, free_vars,
// cg_num and cg_f64_operand tie at
// 21, unify_ret and cg_dyn_minmax tie
// at 20, main_params_as_nil_locals
// and cg_val_discard_arg tie at 19,
// and macro_helpers, expr_has_call
// and aview_candidates tie at 18.
//
// free_vars goes next as the smaller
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
// sites. This collector is pure apart
// from its out vector -- it reads only
// the expression tree, writes no
// shared state, emits nothing and
// calls nothing but itself. Its call
// sites (concat_operand_vars
// fallback, meta_walk block-capture
// marking, note_expr mentions, and
// the closed-block test in
// check_stmt_ret_for) keep calling
// the hbc.rs wrapper with name and
// signature exact, so no caller
// changes. unify_ret reads three
// thread-locals and the
// method-results state;
// main_params_as_nil_locals rewrites
// the main AST and writes two
// thread-locals; cg_val_discard_arg
// emits assembly from three codegen
// modules; macro_helpers assembles
// the macro shim text (target and DBF
// variants) for every program that
// reaches finalize_trace;
// expr_has_call is called from six
// codegen modules plus module_static;
// and aview_candidates runs the
// greatest-fixed-point iteration over
// every signature, mutating its
// table.
//
// What it does: collect the
// deduplicated variable names an
// expression touches, in first-seen
// order -- Seq elements; Var and Inc
// name; Set target then RHS;
// SelfObj and SelfGet collect
// nothing; Send receiver then
// arguments (the message name is
// ignored); Bin, Cmp, LAnd and LOr
// sides; the LNot operand; Call
// arguments (the callee name is
// ignored); ArrLit elements; Index,
// Index2, Index3 and Index4
// subscripts only; IdxCompound
// subscript then RHS; HashLit keys
// and values; BlockLit collects
// nothing; and leaf forms collect
// nothing. Measured quirks, kept as
// they are: the array base name is
// not collected by the Index family
// or IdxCompound (only subscripts and
// RHS), and a nested BlockLit
// contributes no names at all --
// nested blocks are rejected by the
// integer-body rule, as the moved
// comment says.
//
// AUDIT: the return type is unit; the
// single tail match moves whole with
// the body, so the wrapper tail call
// returns exactly what the original
// returned on every path. No return,
// break or continue anywhere; the
// for loops move whole. The
// recursive calls keep the name
// free_vars and resolve via super::
// to the hbc.rs wrapper, in the same
// order and number of calls as
// before. The closures capture
// nothing beyond their parameters
// and the compared name. No
// thread-local or static is read or
// written and no declaration moves.
// Free names via super:: the
// free_vars wrapper and the Expr
// type. Every call site keeps
// calling the hbc.rs wrapper with
// name and signature exact, so all
// callers are unchanged.
//
// DESIGN (whole body as one helper):
// the match arms are one decision
// over one expression and one out
// vector; splitting arms would
// publish partial scans for no gain.
// The whole-body input is already
// exactly the callers': the
// expression and out vector in, the
// collected names out.
//
// EQUIVALENCE: the same expression
// shapes are examined in the same
// order, the same names are pushed
// with the same deduplication, the
// same recursive calls are made, and
// the same unit is returned to every
// caller, exactly as before.

use super::{free_vars, Expr};

pub(crate) fn free_vars_dispatch(e: &Expr, out: &mut Vec<String>) {
match e {
    Expr::Seq(es) => { for e in es { free_vars(e, out); } }
    Expr::Var(id) | Expr::Inc(id, _, _) => { if !out.iter().any(|x| x == id) { out.push(id.clone()); } }
    Expr::Set(id, r) => { if !out.iter().any(|x| x == id) { out.push(id.clone()); } free_vars(r, out); }
    Expr::SelfObj | Expr::SelfGet(_) => {}
    Expr::Send(o, _, args) => { free_vars(o, out); for a in args { free_vars(a, out); } }
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => { free_vars(a, out); free_vars(b, out); }
    Expr::LNot(a) => free_vars(a, out),
    Expr::Call(_, args) => { for a in args { free_vars(a, out); } }
    Expr::ArrLit(es) => { for e in es { free_vars(e, out); } }
    Expr::Index(_, ie) => free_vars(ie, out),
    Expr::IdxCompound(_, ie, _, re) => { free_vars(ie, out); free_vars(re, out); }
    Expr::Index2(_, ie, ie2) => { free_vars(ie, out); free_vars(ie2, out); }
    Expr::Index3(_, ie, ie2, ie3) => { free_vars(ie, out); free_vars(ie2, out); free_vars(ie3, out); }
    Expr::Index4(_, ie, ie2, ie3, ie4) => { free_vars(ie, out); free_vars(ie2, out); free_vars(ie3, out); free_vars(ie4, out); }
    Expr::HashLit(ps) => { for (k, v) in ps { free_vars(k, out); free_vars(v, out); } }
    Expr::BlockLit(_, _, _) => {} // nested blocks: rejected by the integer-body rule
    _ => {}
}
}
