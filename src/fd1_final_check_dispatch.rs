// fd1_final_check_dispatch, extracted
// from hbc.rs in round 389 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-388: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// fd1_final_check, one level shallower
// here). The inverse check in move389.py
// re-indents and compares 0 lines
// different, before writing hbc.rs. No
// blank lines, no comment lines and no
// string-content lines are exempt from
// the dedent: the only literal is the
// one-line rejection message, so no
// literal spans lines (the round-379
// lesson checked before moving). The
// three names the body needs from hbc.rs
// arrive by use super:: (FD2_DEPS,
// FD1_OPEN, FD1_PENDING), in the same
// order and number of uses (FD1_OPEN
// twice, the others once); the one
// production call site (in real_main,
// after pass1) keeps the wrapper with
// name and signature exact, so no caller
// changes.
//
// THIRD round of batch 387-396,
// accumulated uncommitted on ff8a6203
// (batch 377-386; push confirmed in
// remote main as dc08a72 over 6a4e48f,
// by ls-remote at the start of this
// round) plus the uncommitted rounds
// 387-388 splits. The batch accumulates
// locally until round 396; push
// preparation (transplant onto the
// then-current remote HEAD plus full
// re-verification, then push in chunks)
// comes at batch close. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs 9,281
// lines; census389.log in
// ~/workspace/hr-gate389/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14, above
// four bodies at 13. fd1_final_check
// goes next as the smallest blast
// radius of the 13 tie: no arguments, no
// labels minted and no asm emitted of
// its own, one production caller, and
// its only effects are the fixpoint
// write to FD1_OPEN and the
// Ok/Err verdict over the three
// thread-locals it reads. compute_int_only
// writes four thread-locals the checker
// reads program-wide (FD1_OPEN,
// FD1_PENDING, FD2_DEPS, INT_ONLY_DATA)
// and dereferences raw store pointers
// under unsafe; cg_dyn_string_unary
// emits asm with fresh labels. Of the
// other 13s: trace_location and
// cg_dyn_substr emit asm (trace_location
// also writes TRACE_LINE and reads three
// more thread-locals, with seven
// production callers); first_nested_counter
// is indented one space, not four, so
// the uniform dedent does not apply
// verbatim.
//
// What it does: closes the FD1
// covered-LIMIT rule after inference.
// FD1_OPEN arrives seeded by
// compute_int_only (non-integer INIT,
// method names) and by fd1_note_store
// (non-integer typed stores that are not
// Dyn +,-,* over DATA reads); FD2_DEPS
// holds (name, members read) for those
// Dyn arithmetic stores; FD1_PENDING
// holds deduplicated (line, op, name)
// for non-int-only members read on a
// +,-,* Dyn side outside a Dyn-aware
// consumer. The body propagates
// openness through FD2_DEPS to a
// fixpoint, sorts the pending tuples by
// (line, op, name) and returns Err
// naming the first pending member that
// is open, else Ok; the caller prints
// the error and exits 1. Measured
// bounds, kept as they are: openness
// travels one, two and three dep hops,
// in either store order, through
// diamonds, cycles with an open seed and
// cross-class Send stores, and a dep
// store in a never-called method still
// propagates, as does a direct open
// store after the use, inside an IF or
// a loop; a closed dep chain or cycle
// with no open seed runs, as do pending
// members whose only stores are integer
// typed; an open member that is never
// pending (printed, or under %) passes;
// the reported entry is the first open
// one in (line, op, name) order, so an
// earlier line beats a smaller name, a
// closed pending entry is skipped, and
// statements separated by ';' are
// attributed successive lines, so the
// first attributed line wins whatever
// the op; the member name is reported
// lowercased; a string INIT rejects with
// no float source anywhere; a NIL
// member with no INIT is closed by
// syntax and fails at run time, as does
// a closed dep chain over one.
//
// AUDIT: five closures (the four
// thread-local with() calls and the
// any() predicate), one return (the Err
// arm), one break (the fixpoint loop),
// no continue, no unsafe and no
// recursion; nothing else is read from
// or written to any thread-local or
// static by the body itself.
//
// DESIGN (whole body as one helper): the
// fixpoint propagation and the sorted
// pending verdict are one decision over
// the same three thread-locals;
// splitting them would publish a
// propagation whose caller could no
// longer tell a closed pending member
// from an unpropagated one. The
// whole-body input is already exactly
// the caller's: no arguments in, the
// Ok/Err verdict out.
//
// EQUIVALENCE: the same deps are folded
// into the same open set to the same
// fixpoint, the same pending tuples are
// sorted the same way, and the same
// first open entry yields the same Err
// text, exactly as before.

use super::{FD2_DEPS, FD1_OPEN, FD1_PENDING};

pub(crate) fn fd1_final_check_dispatch() -> Result<(), String> {
let deps = FD2_DEPS.with(|v| v.borrow().clone());
FD1_OPEN.with(|o| { let mut o = o.borrow_mut(); loop { let mut ch = false; for (nm, d) in &deps { if !o.contains(nm) && d.iter().any(|x| o.contains(x)) { o.insert(nm.clone()); ch = true; } } if !ch { break; } } });
let open = FD1_OPEN.with(|v| v.borrow().clone());
let mut pend = FD1_PENDING.with(|v| v.borrow().clone());
pend.sort();
for (n, op, nm) in pend {
    if open.contains(&nm) {
        return Err(format!("line {}: `{}` on the DATA member `{}` outside a Dyn-aware consumer is a covered LIMIT (FD1): the member can hold a float at run time (a non-integer value is stored into it), Harbour computes it by kind and this increment would fail with a type error; assign the result to a LOCAL declared without a value first, or print it directly", n, op, nm));
    }
}
Ok(())
}
