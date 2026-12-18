// check_iif_out_rawdyn_dispatch,
// extracted from hbc.rs in round 361
// (2026-12-18). Split of src/hbc.rs,
// same method as rounds 14-360: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// check_iif_out_rawdyn, one level
// shallower here). The inverse check
// in move361.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank, comment
// or exempt lines in the body; the
// comment block above the function
// stays in hbc.rs above the wrapper.
//
// FIFTH round of batch 357-366,
// accumulated uncommitted on 5b6e6748
// plus the round-357/358/359/360
// patch (batch 347-356; push
// confirmed in remote main as
// 09467ea over ed1a43c). Push
// preparation comes at batch close,
// after round 366.
//
// Re-measured on that tree (hbc.rs
// 9,667 lines; census361.log in
// ~/workspace/hr-gate361/): below the
// pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, data_store_check
// and alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, cg_num and
// cg_f64_operand tie at 21, unify_ret
// and cg_dyn_minmax tie at 20,
// main_params_as_nil_locals and
// cg_val_discard_arg tie at 19,
// aview_candidates stands alone at
// 18, and check_iif_out_rawdyn stands
// alone at 17.
//
// check_iif_out_rawdyn goes next as
// the smallest remaining span and the
// smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe;
// data_store_check writes the DATA_OBJ
// thread-local and alias_prepare
// writes ALIAS_INFO; the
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
// sites and dispatch on more operand
// shapes; unify_ret reads three
// thread-locals and the method-results
// state; cg_dyn_minmax emits assembly
// with sequence catch frames;
// cg_val_discard_arg recurses over
// literal arguments from codegen
// modules; main_params_as_nil_locals
// rewrites the main AST and writes
// two thread-locals; and
// aview_candidates runs the
// greatest-fixed-point iteration over
// every signature, mutating its
// table. This checker gate is
// bounded: one output item, exactly
// one raw-cell arm, one owned-string
// arm, one logical condition, no
// shared state read or written
// directly. Its one call site (the
// output-item loop in check_stmts)
// keeps calling the hbc.rs wrapper
// with name and signature exact, so
// no caller changes.
//
// What it does: decide whether an
// output item is iif(cond, ownedStr,
// rawCell) in either orientation,
// consumed immediately by the output
// verb. Exactly one arm must be an
// Index into an AView or DArrDyn
// local (the borrowed Dyn cell, never
// freed); the other arm must not be a
// plain Var and must type as StrOwn
// (the owned string, freed after
// printing); the cell must type as
// Dyn; and the condition must type as
// Bool, else this fn's own "`iif`
// condition must be logical" error.
// The three type_expr calls run in
// cell, owned, condition order over
// the caller's mutable env and sigs,
// exactly as before. Every other
// shape returns Ok(false) and falls
// through to the generic output-item
// typing. Measured bounds, kept as
// they are: a literal or Var owned
// arm, two cell arms, a wrong arity,
// and store/return positions are not
// admitted here, and a local Dyn
// array root is not a cell root (the
// generic iif branch typing rejects
// those shapes); Windows admits the
// accepted shape in both modes.
//
// AUDIT: the return type is
// Result<bool, String>; seven early
// returns (the let-else non-call, the
// non-iif/arity guard, the
// orientation else, the Var owned
// arm, the non-Dyn cell, the
// non-StrOwn owned arm, and the
// non-Bool condition error) plus the
// tail Ok(true), all returns of this
// fn itself, moving whole. No break
// or continue. Two closures: cell_arm
// capturing only env, and the inner
// any closure capturing only the
// index root name; both move
// verbatim, and cell_arm's last use
// precedes the mutable type_expr
// calls as before. No recursion. No
// thread-local or static is read or
// written directly and no declaration
// moves; no fresh_lbl call, so no
// label order or number changes.
// Free names via super:: is_builtin,
// type_expr and the Expr, Local, Sig
// and Ty types only.
//
// DESIGN (whole body as one helper):
// the orientation choice, the three
// type judgements and the condition
// error are one gate over one output
// item; splitting them would publish
// a partial classification for no
// gain. The whole-body input is
// already exactly the caller's: the
// item expression and checker state
// in, the admit-or-fall-through
// verdict out.
//
// EQUIVALENCE: the same shapes are
// admitted, the same type_expr calls
// run in the same order over the same
// mutable state, the same error is
// built for a non-logical condition,
// and every other shape falls through
// exactly as before.

use super::{is_builtin, type_expr, Expr, Local, Sig, Ty};

pub(crate) fn check_iif_out_rawdyn_dispatch(a: &Expr, env: &mut Vec<Local>, sigs: &mut Vec<Sig>, n: usize) -> Result<bool, String> {
let Expr::Call(id, args) = a else { return Ok(false) };
if !is_builtin(id, "iif") || args.len() != 3 { return Ok(false); }
let cell_arm = |e: &Expr| matches!(e, Expr::Index(v, _) if env.iter().any(|x| x.name == *v && matches!(x.ty, Ty::AView | Ty::DArrDyn)));
let (owned, cell) = if cell_arm(&args[2]) && !cell_arm(&args[1]) { (&args[1], &args[2]) }
    else if cell_arm(&args[1]) && !cell_arm(&args[2]) { (&args[2], &args[1]) }
    else { return Ok(false) };
if matches!(owned, Expr::Var(_)) { return Ok(false); }
let tc = type_expr(cell, env, sigs, n)?;
if tc != Ty::Dyn { return Ok(false); }
let to = type_expr(owned, env, sigs, n)?;
if to != Ty::StrOwn { return Ok(false); }
if type_expr(&args[0], env, sigs, n)? != Ty::Bool {
    return Err(format!("line {}: `iif` condition must be logical", n));
}
Ok(true)
}
