// fd1_note_store_dispatch, extracted
// from hbc.rs in round 395
// (2026-12-20). Split of src/hbc.rs, same
// method as rounds 14-394: the whole body
// moved verbatim, modulo a uniform
// four-space dedent (the span was the
// whole body of fd1_note_store, one level
// shallower here). The inverse check in
// move395.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank lines and no string-content
// lines are exempt from the dedent:
// there is no string literal in the body,
// and the one comment line moves
// verbatim with it (the round-379 lesson
// checked before moving). The six names
// the body needs from hbc.rs arrive by
// use super:: (FD2_CUR_DEPS,
// INT_ONLY_DATA, Ty, FD2_DEPS, Expr,
// FD1_OPEN), in the same order and number
// of uses (each thread-local once, Ty::
// three times, Expr:: once, plus Ty and
// Expr in the signature). The two
// production call sites (the ::name :=
// SelfSet path through
// data_store_check_dispatch, and the
// o:name := send-set arm of check_stmts)
// keep the wrapper with name and
// signature exact, so no caller changes.
// The four thread-local
// declarations stay in hbc.rs with the
// wrapper; nothing is declared here.
//
// NINTH round of batch 387-396,
// accumulated uncommitted on ff8a6203
// (batch 377-386; push confirmed in
// remote main as dc08a72 over 6a4e48f,
// by ls-remote at the start of this
// round) plus the uncommitted rounds
// 387-394 splits. The batch accumulates
// locally until round 396; push
// preparation (transplant onto the
// then-current remote HEAD plus full
// re-verification, then push in chunks)
// comes at batch close. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs 9,230
// lines; census395.log in
// ~/workspace/hr-gate395/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14,
// trace_location alone at 13, above two
// bodies at 12. fd1_note_store goes next
// as the smaller blast radius of the 12
// tie: no asm emitted, no labels minted,
// two production callers, and its only
// effects are the take of FD2_CUR_DEPS,
// the FD2_DEPS push for a Dyn arithmetic
// store and the FD1_OPEN insert for a
// non-integer typed store. The other 12,
// cg_aview_cell, emits asm (index
// evaluation, stack spill, hbc_aview_get)
// for four callers in dispatch modules
// and allocates scratch through
// aview_scratch; trace_location (13)
// emits asm, writes TRACE_LINE, reads
// four more thread-locals and has seven
// callers; cg_dyn_string_unary (14)
// emits asm with fresh labels;
// compute_int_only (27) writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// store pointers under unsafe.
//
// What it does: notes one typed store
// into DATA member lname (already
// lowercased by both callers) for the
// FD1 covered-LIMIT rule. It first takes
// FD2_CUR_DEPS, which fd2_set_deps set
// just before the call (Some(members
// read) exactly for a +,-,* tree over
// integer leaves and DATA reads, None
// otherwise, and cleared on the
// check_data_value error path of the
// send-set caller, so deps never leak
// into the next store). An INT_ONLY_DATA
// member returns at once, deps
// discarded. A Dyn typed store with deps
// pushes (lname, deps) to FD2_DEPS and
// returns: the member is open only if a
// member it reads is (fd1_final_check
// propagates). Any other store whose
// type is not I64 or Bool and whose
// expression is not literal NIL inserts
// lname into FD1_OPEN. Measured bounds,
// kept as they are: integer, negative
// integer, I64 variable, I64 arithmetic,
// I64 parameter, Bool literal/variable/
// parameter and literal NIL stores (self
// and send, case-variant, inherited, in
// if and in loop, two classes sharing the
// name) stay closed and run under a
// pending Dyn consumer; Dyn +,-,* stores
// over one, two, chained, nested,
// self-cycle and cross-class DATA reads
// stay closed while every member read is
// closed, even never-called or textually
// after the use; float, float variable,
// division, string, date, Dyn parameter,
// Dyn NIL variable, Dyn call result and
// Dyn arithmetic with a Dyn, float, call,
// division, modulo or string leaf open
// the member and reject under the
// pending consumer, as do deps over a
// float-INIT, string-stored or
// Dyn-stored member, one open of two
// reads, an open store in a sibling
// class sharing the name, a method name
// colliding with the DATA name, and deps
// left by an int-only, I64-arithmetic or
// dep store never saving the next Dyn
// store; openness is sticky in either
// store order and after Bool or NIL; an
// open member never pending (printed, or
// under %) runs, as do string and date
// members printed; an object store
// bypasses this note entirely (the slot
// is fixed in data_store_check) and
// runs, while array and codeblock stores
// reject in check_data_value before the
// note; a closed NIL member, a closed
// Bool member under arithmetic and a
// NIL store after an integer store fail
// at run time; windows and macho give
// the same closed/open verdicts.
//
// AUDIT: two return statements (the
// int-only guard and the dep push), no
// break, no continue, no unsafe and no
// recursion; four closures (the four
// thread-local .with calls) move
// verbatim with their captures. One
// comment line and no blank lines in the
// body. FD2_CUR_DEPS is taken once,
// INT_ONLY_DATA read once, FD2_DEPS
// pushed once, FD1_OPEN inserted into
// once, in that order; no other
// thread-local or static is touched.
//
// DESIGN (whole body as one helper): the
// deps take, the int-only return, the
// dep push and the open insert are one
// decision over the same store; splitting
// them would let a store be noted open
// while its deps were still pending, or
// deps be pushed for a member already
// known int-only. The whole-body input
// is already exactly the callers': the
// lowercased name, the stored type and
// the stored expression in, the
// thread-local note out.
//
// EQUIVALENCE: the same deps are taken,
// the same guard returns, the same dep
// pair is pushed and the same name is
// inserted, in the same order, exactly
// as before.

use super::{FD2_CUR_DEPS, INT_ONLY_DATA, Ty, FD2_DEPS, Expr, FD1_OPEN};

pub(crate) fn fd1_note_store_dispatch(lname: &str, t: Ty, e: &Expr) {
let deps = FD2_CUR_DEPS.with(|v| v.borrow_mut().take());
if INT_ONLY_DATA.with(|v| v.borrow().contains(lname)) { return; }
if t == Ty::Dyn {
    if let Some(d) = deps {
        // arithmetic over integers and other DATA reads: the member is open only if one of those is (fd1_final_check)
        FD2_DEPS.with(|v| v.borrow_mut().push((lname.to_string(), d)));
        return;
    }
}
if !matches!(t, Ty::I64 | Ty::Bool) && !matches!(e, Expr::Nil) { FD1_OPEN.with(|v| { v.borrow_mut().insert(lname.to_string()); }); }
}
