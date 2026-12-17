// expr_uses_dbf_dispatch, extracted from
// hbc.rs in round 350 (2026-12-17).
// Split of src/hbc.rs, same method as
// rounds 14-349: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// expr_uses_dbf, one level shallower
// here). The inverse check in move350.py
// re-indents and compares 0 lines
// different, before writing hbc.rs. No
// blank or exempt lines in the body.
//
// FOURTH round of batch 347-356,
// accumulated uncommitted on 6ce6eb56
// plus rounds 347-349 (arg_consumes_var,
// foreach_string_asc_evidence,
// bare_local_is_for_counter). Push
// preparation comes at batch close,
// after round 356.
//
// Re-measured on that tree (hbc.rs 9,825
// lines; census350.log in
// ~/workspace/hr-gate350/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// expr_mentions at 26, data_store_check
// and alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at 23,
// method_lookup, main, free_vars, cg_num
// and cg_f64_operand tie at 21,
// unify_ret, expr_uses_dbf and
// cg_dyn_minmax tie at 20, and
// main_params_as_nil_locals and
// cg_val_discard_arg tie at 19.
//
// expr_uses_dbf goes next as the smaller
// blast radius: compute_int_only writes
// four thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe; expr_mentions
// is called from all over the checker
// and codegen; data_store_check writes
// the DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO; the
// finalize_threads pair rewrites the
// whole emitted assembly for threaded
// programs, and its Windows leg is only
// reached on the Windows target;
// receiver_pin_class reads the CLASSES
// table and is called from the checker,
// the pin pass and method-results;
// method_lookup also reads CLASSES and
// is called from checker, codegen and
// method-results; main is the process
// entry point with the borrow-retry
// child-process dance; free_vars is
// called from the checker and block-body
// analysis; cg_num, cg_f64_operand and
// cg_dyn_minmax emit assembly (fresh
// labels, numeric-local lowering) from
// codegen call sites; unify_ret reads
// three thread-locals and the method-
// results state from four checker return
// sites; main_params_as_nil_locals
// rewrites the main AST and writes two
// thread-locals; and cg_val_discard_arg
// emits assembly from three codegen
// modules. This predicate has exactly
// one caller, the stmts_use_dbf dispatch
// module (round 337), reads and writes
// no shared state of its own, and emits
// nothing.
//
// What it does: decide whether an
// expression uses DBF, by answering true
// when a dbf_result call (RecNo, EOF,
// LastRec and kin) appears in a scanned
// position -- the call itself or its
// arguments, Seq/ArrLit elements,
// Bin/Cmp/LAnd/LOr sides, the LNot
// operand, Index/Index2/Index3/Index4
// subscripts, IdxCompound subscript or
// right-hand side, the Set right-hand
// side, HashLit keys and values,
// BlockLit bodies, and Send object and
// arguments. Leaf forms (FloatV, Float,
// Int, Str, Var, Inc, ByRef, RefEval,
// FuncRef, DArrNew, SelfObj, SelfGet,
// Nil, Log) answer false. The caller,
// stmts_use_dbf, feeds the program-wide
// decision in real_main_prepare to
// rewrite bare undeclared identifiers to
// DBF field references, so a bare field
// read compiles exactly when a DBF call
// sits in a scanned position somewhere
// in the program (or a FIELD declaration
// exists). Measured quirks, kept as they
// are: the scan is purely syntactic, so
// a DBF call in a never-called helper or
// a dead branch still turns the field
// rewrite on program-wide, and a DBF
// name inside a string literal does not.
//
// AUDIT: the return type is bool; the
// single tail match moves whole with the
// body, so the wrapper tail call returns
// exactly what the original returned on
// every path. No return, break or
// continue anywhere. The recursive calls
// keep the name expr_uses_dbf and
// resolve via super:: to the hbc.rs
// wrapper, in the same order and number
// of calls as before, short-circuiting
// identically (any() and || unchanged).
// The closures capture nothing beyond
// their parameters. No thread-local or
// static is read or written by the body
// itself and no declaration moves;
// dbf_result is the one helper called,
// kept verbatim through super::, same
// order and number of calls (its own
// EXTERNS and hb_rdd reads are
// untouched). Free names via super:::
// the expr_uses_dbf wrapper, dbf_result
// and the Expr type. The one call site
// keeps calling the hbc.rs wrapper with
// name and signature exact, so the
// caller is unchanged.
//
// DESIGN (whole body as one helper): the
// expression arms are one decision over
// one expression; splitting arms would
// publish partial scans for no gain. The
// whole-body input is already exactly
// the caller's: the expression in, the
// DBF-use verdict out.
//
// EQUIVALENCE: the same expression
// shapes are examined in the same order,
// the same dbf_result calls are made,
// the same nested expressions are
// recursed into, and the same bool is
// returned for the caller's field-
// rewrite decision, exactly as before.

use super::{dbf_result, expr_uses_dbf, Expr};

pub(crate) fn expr_uses_dbf_dispatch(e: &Expr) -> bool {
match e {
    Expr::Call(id, args) => dbf_result(id).is_some() || args.iter().any(expr_uses_dbf),
    Expr::Seq(es) | Expr::ArrLit(es) => es.iter().any(expr_uses_dbf),
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => expr_uses_dbf(a) || expr_uses_dbf(b),
    Expr::LNot(a) => expr_uses_dbf(a),
    Expr::Index(_, a) => expr_uses_dbf(a),
    Expr::Index2(_, a, b) => expr_uses_dbf(a) || expr_uses_dbf(b),
    Expr::Index3(_, a, b, c) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c),
    Expr::Index4(_, a, b, c, d) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c) || expr_uses_dbf(d),
    Expr::IdxCompound(_, a, _, r) => expr_uses_dbf(a) || expr_uses_dbf(r),
    Expr::Set(_, r) => expr_uses_dbf(r),
    Expr::HashLit(ps) => ps.iter().any(|(k, v)| expr_uses_dbf(k) || expr_uses_dbf(v)),
    Expr::BlockLit(_, _, es) => es.iter().any(expr_uses_dbf),
    Expr::Send(o, _, args) => expr_uses_dbf(o) || args.iter().any(expr_uses_dbf),
    Expr::FloatV(..) | Expr::Float(..) | Expr::Int(_) | Expr::Str(_) | Expr::Var(_) | Expr::Inc(..)
    | Expr::ByRef(_) | Expr::RefEval(_) | Expr::FuncRef(_) | Expr::DArrNew | Expr::SelfObj | Expr::SelfGet(_)
    | Expr::Nil | Expr::Log(_) => false,
}
}
