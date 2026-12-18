// aview_candidates_dispatch,
// extracted from hbc.rs in round 362
// (2026-12-18). Split of src/hbc.rs,
// same method as rounds 14-361: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// aview_candidates, one level
// shallower here). The inverse check
// in move362.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body; its three
// comment lines move with it, and
// there is no comment block above the
// function in hbc.rs.
//
// SIXTH round of batch 357-366,
// accumulated uncommitted on 5b6e6748
// plus the round-357/358/359/360/361
// patch (batch 347-356; push
// confirmed in remote main as
// 09467ea over ed1a43c). Push
// preparation comes at batch close,
// after round 366.
//
// Re-measured on that tree (hbc.rs
// 9,654 lines; census362.log in
// ~/workspace/hr-gate362/): below the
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
// cg_val_discard_arg tie at 19, and
// aview_candidates stands alone at
// 18.
//
// aview_candidates goes next as the
// smallest remaining span in this
// sweep and the smaller blast radius:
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
// modules; and main_params_as_nil_
// locals rewrites the main AST and
// writes two thread-locals. This
// fixed point is bounded: it clones
// the caller's signature table, sets
// every aview bit, and only ever
// clears bits on that clone; no shared
// state is read or written directly.
// Its two call sites (the strict and
// intent tables in real_main_pass1)
// keep calling the hbc.rs wrapper
// with name and signature exact, so
// no caller changes.
//
// What it does: compute, for every
// function and parameter, whether the
// parameter may receive the read-only
// array-view contract. The table
// starts optimistic (every aview bit
// true) and iterates to the greatest
// fixed point: a bit is cleared when
// aview_stmts_safe rejects that
// parameter's body under the current
// table, so an unsafe leaf clears
// every forwarder that passes its own
// parameter (or a cell of it) into
// that leaf, however deep or cyclic
// the forwarding graph, and definition
// order never matters. cell_len
// parameters are skipped: their
// LEN-only borrow is a separate
// contract and their bit is left as
// seeded. The strict flag is passed
// through unchanged: strict=true is
// the implementable-safety table,
// strict=false the escape/mutation
// intent table, and the caller pins a
// view only where body array evidence
// meets one of the two. Measured
// bounds, kept as they are: a whole-
// parameter ValType read is not
// strict-safe and the shape is
// rejected at the call site, a
// direct print of a view cell is
// rejected, and nested array literals
// must be homogeneous; Windows admits
// the accepted shapes in both modes.
//
// AUDIT: the return type is
// Vec<Vec<bool>>; no return statement
// anywhere, the tail collect() is the
// only exit. One break (the fixed-
// point stability test) and one
// continue (the cell_len skip), both
// inside loops that move whole. Two
// closures: the snapshot map capturing
// nothing beyond its parameter, and
// the final map likewise; both move
// verbatim. No recursion: the calls
// are cell_len::parameter and
// aview_stmts_safe, in the same order
// and number as before, short-
// circuiting identically (the &&
// guard unchanged). No thread-local
// or static is read or written
// directly and no declaration moves;
// no fresh_lbl call, so no label
// order or number changes. Free
// names via super:: aview_stmts_safe,
// the cell_len module, and the Func
// and Sig types only.
//
// DESIGN (whole body as one helper):
// the seeding, the elimination loop
// and the projection to bits are one
// fixed-point computation over one
// table; splitting them would publish
// a partial table for no gain. The
// whole-body input is already exactly
// the caller's: the functions, the
// base signatures and the strict flag
// in, the candidate bits out.
//
// EQUIVALENCE: the same bits are
// seeded, the same aview_stmts_safe
// judgements run in the same order
// over the same cloned table, the
// same bits are cleared, and the same
// candidate table is returned for the
// caller's pin decision, exactly as
// before.

use super::{aview_stmts_safe, cell_len, Func, Sig};

pub(crate) fn aview_candidates_dispatch(funcs: &[Func], base: &[Sig], strict: bool) -> Vec<Vec<bool>> {
let mut tab = base.to_vec();
// Greatest fixed point for safety of read-only forwarding, including
// mutually recursive SCCs. Only body array evidence activates a view
// below; these provisional bits are not execution flags.
for s in &mut tab { s.aview.fill(true); }
loop {
    let old: Vec<Vec<bool>> = tab.iter().map(|s| s.aview.clone()).collect();
    for (fi,f) in funcs.iter().enumerate() {
        for (pi,p) in f.params.iter().enumerate() {
            if cell_len::parameter(&f.name,pi){continue;}
            if old[fi][pi] && !aview_stmts_safe(&f.stmts,p,&tab,strict) { tab[fi].aview[pi] = false; }
        }
    }
    if tab.iter().zip(&old).all(|(s,b)| s.aview == *b) { break; }
}
tab.into_iter().map(|s| s.aview).collect()
}
