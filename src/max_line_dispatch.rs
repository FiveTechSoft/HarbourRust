// max_line_dispatch, extracted from
// hbc.rs in round 357 (2026-12-17).
// Split of src/hbc.rs, same method as
// rounds 14-356: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was the
// whole body of max_line, one level
// shallower here). The inverse check
// in move357.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body.
//
// FIRST round of batch 357-366,
// accumulated uncommitted on 5b6e6748
// (batch 347-356; push confirmed in
// remote main as 09467ea over
// ed1a43c). Push preparation comes at
// batch close, after round 366.
//
// Re-measured on that tree (hbc.rs
// 9,717 lines; census357.log in
// ~/workspace/hr-gate357/): below the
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
// tie at 18, check_iif_out_rawdyn
// stands alone at 17, and max_line,
// cg_dyn_string_slice and
// cg_div_operand tie at 16.
//
// max_line goes next as the smaller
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
// thread-locals and the method-results
// state; cg_dyn_minmax and
// cg_val_discard_arg emit assembly
// from codegen modules;
// main_params_as_nil_locals rewrites
// the main AST and writes two
// thread-locals; macro_helpers
// assembles the macro shim text
// (target and DBF variants) for every
// program that reaches finalize_trace;
// aview_candidates runs the
// greatest-fixed-point iteration over
// every signature, mutating its
// table; check_iif_out_rawdyn calls
// type_expr three times over mutable
// checker state (env and sigs) and
// builds its own rejection; and of
// the same-span three,
// cg_dyn_string_slice and
// cg_div_operand emit assembly with
// label allocation. This walk is pure:
// it reads only the statement slice,
// writes no shared state, emits
// nothing and calls only stmt_line
// and itself. Its four call sites
// (EligW::walk, one per loop kind)
// keep calling the hbc.rs wrapper
// with name and signature exact, so
// no caller changes.
//
// What it does: answer the greatest
// statement line in a statement list,
// recursing into If then/else,
// While/For/ForEach/ForEachMulti
// bodies and Switch arms and
// otherwise, so the caller can record
// a loop frame's end line for arena
// eligibility (a loop-local used past
// that line is not loop-routed). An
// empty list answers 0. Measured
// quirks, kept as they are: every
// other statement, Try included,
// counts only its own line, so a use
// inside a Try at a loop tail sits
// past the computed end line; and
// blank or comment lines shift
// physical lines without adding a
// statement, so they never raise the
// answer by themselves.
//
// AUDIT: the return type is usize;
// the tail expression moves whole
// with the body, so the wrapper tail
// call returns exactly what the
// original returned. No early return,
// break or continue; the for loop
// over the statements and the inner
// for over Switch arms move whole.
// No closure. Direct recursion keeps
// the name max_line, imported from
// super, so recursive calls go
// through the hbc.rs wrapper exactly
// as the four call sites do, in the
// same order and number. No
// thread-local or static is read or
// written and no declaration moves.
// Free names via super:: max_line
// (recursion), stmt_line and the Stmt
// type only.
//
// DESIGN (whole body as one helper):
// the line scan and the recursion
// shape are one judgement over one
// statement list; splitting them
// would publish a partial walk for
// no gain. The whole-body input is
// already exactly the caller's: the
// statements in, the greatest line
// out.
//
// EQUIVALENCE: the same statements
// are visited in the same order, the
// same recursion is taken, and the
// same greatest line is returned to
// the caller, exactly as before.

use super::{max_line, stmt_line, Stmt};

pub(crate) fn max_line_dispatch(stmts: &[Stmt]) -> usize {
let mut m = 0;
for s in stmts {
    m = m.max(stmt_line(s));
    match s {
        Stmt::If(_, _, t, el) => { m = m.max(max_line(t)); m = m.max(max_line(el)); }
        Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => { m = m.max(max_line(b)); }
        Stmt::Switch(_, _, arms, oth) => {
            for (_, _, b) in arms { m = m.max(max_line(b)); }
            if let Some((_, b)) = oth { m = m.max(max_line(b)); }
        }
        _ => {}
    }
}
m
}
