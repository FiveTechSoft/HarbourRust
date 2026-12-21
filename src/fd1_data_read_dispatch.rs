// fd1_data_read_dispatch, extracted
// from hbc.rs in round 388 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-387: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// fd1_data_read, one level shallower
// here). The inverse check in move388.py
// re-indents and compares 0 lines
// different, before writing hbc.rs. No
// blank lines, no comment lines and no
// string-content lines are exempt from
// the dedent: the only literal is the
// '@' char in starts_with, on one line,
// so no literal spans lines (the
// round-379 lesson checked before
// moving). The seven names the body and
// signature need from hbc.rs arrive by
// use super:: (data_lookup,
// method_lookup, type_expr, Expr, Local,
// Sig, Ty), in the same order and number
// of uses; the two production call sites
// (both in type_expr_bin_cmp, which
// imports this name from super::) keep
// the wrapper with name and signature
// exact, so no caller changes.
//
// SECOND round of batch 387-396,
// accumulated uncommitted on ff8a6203
// (batch 377-386; push confirmed in
// remote main as dc08a72 over 6a4e48f,
// by ls-remote at the start of this
// round) plus the uncommitted round-387
// split. The batch accumulates locally
// until round 396; push preparation
// (transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks) comes at batch
// close. Nothing is rebased, merged or
// reverted here.
//
// Re-measured on that tree (hbc.rs 9,290
// lines; census388.log in
// ~/workspace/hr-gate388/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14, above
// five bodies at 13. fd1_data_read goes
// next as the smallest blast radius of
// the 13 tie: a match classifier with no
// thread-local, no labels minted and no
// asm emitted of its own, returning an
// Option<String>; its only side effect
// is the type_expr call on the receiver,
// over the caller's env/sigs exactly as
// before, plus the read-only
// data_lookup/method_lookup pair.
// compute_int_only writes four
// thread-locals the checker reads
// program-wide (FD1_OPEN, FD1_PENDING,
// FD2_DEPS, INT_ONLY_DATA) and
// dereferences raw store pointers under
// unsafe; cg_dyn_string_unary emits asm
// with fresh labels. Of the other 13s:
// trace_location and cg_dyn_substr emit
// asm (trace_location also writes
// TRACE_LINE and reads three more
// thread-locals, with seven production
// callers); fd1_final_check writes
// FD1_OPEN and reads
// FD2_DEPS/FD1_PENDING;
// first_nested_counter is indented one
// space, not four, so the uniform dedent
// does not apply verbatim.
//
// What it does: classifies one Dyn side
// of a +,-,* Bin for the FD1
// covered-LIMIT rule. SelfGet(nm) is
// Some(lowercase nm) unconditionally; a
// no-argument Send whose name does not
// start with '@' is Some(lowercase nm)
// only when the receiver types as
// Obj(ci), data_lookup(ci, nm) hits and
// method_lookup(ci, nm) misses; every
// other shape is None. The caller queues
// Some(nm) members that are not
// INT_ONLY_DATA for fd1_final_check, and
// rejects None sides that are a user
// Call, a Send or a float Var when the
// program has a float source. Measured
// bounds, kept as they are: the
// arithmetic must sit outside a
// Dyn-aware consumer (a LOCAL declared
// with the value, an accumulator) for
// the classifier to matter, since print
// items and RETURN run a float member
// by kind; an int-only member runs, an
// open member (float INIT, float or
// division store, inherited, string
// INIT, same name open in another class,
// or opened by dep propagation) is the
// FD1 DATA-member rejection with the
// lowercased name, two open members on
// one line reporting the sorted-first;
// a method send, a send with arguments
// and a user call returning Dyn are the
// immediate Dyn rejection; a Dyn local
// assigned the float member compiles
// and fails at run time, since the Var
// is not a float Var; parameter and
// local receivers infer Obj, so the
// Some arm is taken there, and the '@'
// guard is unreachable from source (the
// parser rejects o:@v first); %, /,
// comparisons, printing and a float
// consumer never consult it; a NIL
// member with no INIT is int-only by
// syntax and fails at run time.
//
// AUDIT: no closures, no return, break,
// continue or unsafe in the body, and no
// recursion; type_expr, data_lookup and
// method_lookup are each called once, on
// the Send arm only; nothing is read
// from or written to any thread-local or
// static by the body itself.
//
// DESIGN (whole body as one helper): the
// SelfGet arm, the guarded Send arm and
// the None fallback are one verdict over
// one operand shape; splitting them
// would publish a partial classifier
// whose caller could no longer tell a
// DATA read from an unscanned shape. The
// whole-body input is already exactly
// the caller's: operand expression, env,
// sigs and line in, member name or None
// out.
//
// EQUIVALENCE: the same operand shape is
// matched by the same arms in the same
// order, calling type_expr and the two
// lookups under the same guard, so the
// same Some/None verdict and the same
// FD1 queueing or rejection are taken,
// exactly as before.

use super::{data_lookup, method_lookup, type_expr, Expr, Local, Sig, Ty};

pub(crate) fn fd1_data_read_dispatch(e: &Expr, env: &mut [Local], sigs: &mut Vec<Sig>, n: usize) -> Option<String> {
match e {
    Expr::SelfGet(nm) => Some(nm.to_lowercase()),
    Expr::Send(r, nm, args) if args.is_empty() && !nm.starts_with('@') => {
        let lname = nm.to_lowercase();
        match type_expr(r, env, sigs, n) {
            Ok(Ty::Obj(ci)) if data_lookup(ci, &lname).is_some() && method_lookup(ci, &lname).is_none() => Some(lname),
            _ => None,
        }
    }
    _ => None,
}
}
