// aview_array_evidence_dispatch,
// extracted from hbc.rs in round 351
// (2026-12-17). Split of src/hbc.rs,
// same method as rounds 14-350: the
// code moved verbatim, modulo a uniform
// four-space dedent (the span was the
// whole body of aview_array_evidence,
// one level shallower here). The
// inverse check in move351.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank or
// exempt lines in the body.
//
// FIFTH round of batch 347-356,
// accumulated uncommitted on 6ce6eb56
// plus rounds 347-350 (arg_consumes_var,
// foreach_string_asc_evidence,
// bare_local_is_for_counter,
// expr_uses_dbf). Push preparation
// comes at batch close, after round
// 356.
//
// Re-measured on that tree (hbc.rs
// 9,809 lines; census351.log in
// ~/workspace/hr-gate351/): below the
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
// macro_helpers, expr_has_call,
// aview_candidates and
// aview_array_evidence tie at 18.
//
// aview_array_evidence goes next as the
// smaller blast radius: compute_int_only
// writes four thread-locals the checker
// reads program-wide and dereferences
// raw pointers under unsafe;
// expr_mentions is called from all over
// the checker and codegen;
// data_store_check writes the DATA_OBJ
// thread-local and alias_prepare writes
// ALIAS_INFO; the finalize_threads pair
// rewrites the whole emitted assembly
// for threaded programs, and its
// Windows leg is only reached on the
// Windows target; receiver_pin_class
// reads the CLASSES table and is called
// from the checker, the pin pass and
// method-results; method_lookup also
// reads CLASSES and is called from
// checker, codegen and method-results;
// main is the process entry point with
// the borrow-retry child-process dance;
// free_vars is called from the checker
// and block-body analysis; cg_num,
// cg_f64_operand and cg_dyn_minmax emit
// assembly (fresh labels, numeric-local
// lowering) from codegen call sites;
// unify_ret reads three thread-locals
// and the method-results state from
// four checker return sites;
// main_params_as_nil_locals rewrites
// the main AST and writes two
// thread-locals; cg_val_discard_arg
// emits assembly from three codegen
// modules; macro_helpers assembles the
// macro shim text (target and DBF
// variants) for every program that
// reaches finalize_trace; expr_has_call
// is called from six codegen modules
// plus module_static; and
// aview_candidates runs the greatest-
// fixed-point iteration over every
// signature, mutating its table. This
// predicate has exactly one caller, the
// real_main_pass1 pin loop, reads and
// writes no shared state of its own,
// and emits nothing.
//
// What it does: decide whether a
// parameter carries array-cell
// evidence, by answering true when a
// ValType, HB_IsNumeric, HB_IsArray or
// HB_NToS call takes p[..] as its first
// argument, or a cell_len LEN-borrow
// call takes p[..] at a borrowed
// position, in a scanned position --
// Local, Static, Assign, CallStmt and
// Ret expressions, Print items, If
// condition and branches, While
// condition and body, For bounds and
// body, recursing into statement lists.
// Inside expressions the nested ex()
// recurses through Index subscripts
// (the base name is ignored), Call
// arguments, Seq and ArrLit elements,
// Bin, Cmp, LAnd and LOr sides, and
// LNot and Set operands; every other
// shape answers false. The caller pins
// the parameter to the read-only AView
// contract when evidence meets a safe
// or escaping body, so the caller must
// pass an array variable or element and
// the body may not mutate or escape it,
// which the probes pin through a helper
// H(p) called from Main. Measured
// quirks, kept as they are: a bare
// p[1] read is not evidence, ValType(p)
// is not, ValType of another array's
// cell is not, and evidence inside a
// hash value or a block body is not
// scanned.
//
// AUDIT: the return type is bool; the
// single tail any() over the statement
// list moves whole with the body, so
// the wrapper tail call returns exactly
// what the original returned on every
// path. No return, break or continue
// anywhere. The nested fn ex() moves
// whole inside the body and keeps its
// name and signature. The recursive
// calls keep the name
// aview_array_evidence and resolve via
// super:: to the hbc.rs wrapper, in the
// same order and number of calls as
// before, short-circuiting identically
// (any() and || unchanged). The
// closures capture nothing beyond their
// parameters and the shared p reference.
// No thread-local or static is read or
// written by the body itself and no
// declaration moves; is_builtin and
// cell_len::evidence are the helpers
// called, kept verbatim through
// super::, same order and number of
// calls (their own state reads are
// untouched). Free names via super:::
// the aview_array_evidence wrapper,
// is_builtin, the cell_len module, and
// the Expr and Stmt types. The one
// call site keeps calling the hbc.rs
// wrapper with name and signature
// exact, so the caller is unchanged.
//
// DESIGN (whole body as one helper):
// the statement arms and the nested
// expression scan are one decision over
// one parameter; splitting arms would
// publish partial scans for no gain.
// The whole-body input is already
// exactly the caller's: the statement
// list and parameter name in, the
// evidence verdict out.
//
// EQUIVALENCE: the same statement and
// expression shapes are examined in the
// same order, the same is_builtin and
// cell_len::evidence calls are made,
// the same nested statement lists are
// recursed into, and the same bool is
// returned for the caller's AView pin
// decision, exactly as before.

use super::{aview_array_evidence, cell_len, is_builtin, Expr, Stmt};

pub(crate) fn aview_array_evidence_dispatch(ss: &[Stmt], p: &str) -> bool {
fn ex(e: &Expr,p: &str) -> bool { match e {
    Expr::Index(_,i) => ex(i,p),
    Expr::Call(id,aa) => cell_len::evidence(id,aa,p) || (["valtype","hb_isnumeric","hb_isarray","hb_ntos"].iter().any(|b|is_builtin(id,b)) && matches!(aa.first(),Some(Expr::Index(v,_)) if v == p)) || aa.iter().any(|a|ex(a,p)),
    Expr::Seq(aa) | Expr::ArrLit(aa) => aa.iter().any(|a|ex(a,p)),
    Expr::Bin(_,a,b) | Expr::Cmp(_,a,b) | Expr::LAnd(a,b) | Expr::LOr(a,b) => ex(a,p)||ex(b,p),
    Expr::LNot(a) | Expr::Set(_,a) => ex(a,p),
    _ => false,
}}
ss.iter().any(|st| match st {
    Stmt::Local(_,_,e) | Stmt::Static(_,_,e)|Stmt::Assign(_,_,e)|Stmt::CallStmt(_,e)|Stmt::Ret(_,Some(e)) => ex(e,p),
    Stmt::Print(_,es,_) => es.iter().any(|a|ex(a,p)),
    Stmt::If(_,c,a,b) => ex(c,p)||aview_array_evidence(a,p)||aview_array_evidence(b,p),
    Stmt::While(_,c,b) => ex(c,p)||aview_array_evidence(b,p),
    Stmt::For(_,_,a,b,c,ss) => ex(a,p)||ex(b,p)||ex(c,p)||aview_array_evidence(ss,p),
    _ => false,
})
}
