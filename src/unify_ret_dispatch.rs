// unify_ret_dispatch, extracted from
// hbc.rs in round 365 (2026-12-18).
// Split of src/hbc.rs, same method
// as rounds 14-364: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of unify_ret, one
// level shallower here). The inverse
// check in move365.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body; the two-line
// comment inside the body moves
// with it.
//
// NINTH round of batch 357-366,
// accumulated uncommitted on 5b6e6748
// plus the round-357/358/359/360/361/
// 362/363/364 patch (batch 347-356;
// push confirmed in remote main as
// 09467ea over ed1a43c). Push
// preparation comes at batch close,
// after round 366.
//
// Re-measured on that tree (hbc.rs
// 9,610 lines; census365.log in
// ~/workspace/hr-gate365/): below the
// pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, data_store_check
// and alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, cg_num and
// cg_f64_operand tie at 21, and
// unify_ret and cg_dyn_minmax tie at
// 20, the smallest remaining span in
// this sweep.
//
// unify_ret goes next as the smaller
// blast radius of that tie, deferred
// in earlier rounds only while a
// smaller span existed: the larger
// spans above it write program-wide
// thread-locals (compute_int_only
// with four of them plus unsafe raw
// pointers, data_store_check,
// alias_prepare), rewrite the whole
// emitted assembly (finalize_threads
// pair, whose Windows leg is only
// reached on the Windows target),
// read the CLASSES table
// (receiver_pin_class, method_lookup),
// are the process entry point (main),
// or emit assembly over more operand
// shapes (cg_num, cg_f64_operand);
// and cg_dyn_minmax, its tie partner,
// emits assembly with fresh_lbl
// labels, sequence catch frames and
// snapshot calls. This body is one
// checker decision over two types,
// with four call sites in
// check_stmt_ret_for, which keeps
// calling the hbc.rs wrapper with
// name and signature exact, so no
// caller changes.
//
// What it does: unifies the return
// type seen so far with a new return
// type. None takes the new type;
// equal types agree; I64/F64 with Dyn
// unify to Dyn in either order;
// Str/StrOwn/Bool with Dyn unify to
// Dyn only under DECIMAL_LOCAL_PROFILE
// without MACRO_CONTEXT (ordinary
// Linux, no threads or PRIVATE/PUBLIC/
// macro context), else the named
// rejection, and a mixed return from
// CATCH with FINALLY is rejected
// there too; Str with StrOwn unifies
// to StrOwn; anything else is the
// return-type-mismatch rejection.
// Under method_results (B1) inside a
// method (CUR_METHOD_CLASS >= 0),
// differing scalar kinds (I64, Bool,
// Date, Str, StrOwn, F64, Dyn, Obj)
// unify to Dyn, with the B1 mixed
// CATCH+FINALLY rejection. Measured
// bounds, kept as they are: Date
// with Dyn mismatches outside B1,
// I64 with F64 mismatches, a function
// without a closing return is
// rejected by the caller, and the
// numeric CATCH+FINALLY return still
// passes (the FINALLY omission is
// only rejected on the string/logical
// and B1 arms).
//
// AUDIT: the return type is
// Result<Ty, String>; the match is
// the tail expression, with early
// returns only inside the B1 arm
// (the CATCH+FINALLY error and the
// Dyn result) and the string/logical
// arm (its two errors); no break or
// continue. Closures: the scalar
// predicate and the three thread-local
// .with readers, all moved with the
// body and capturing the same locals.
// No recursion and no self-call. The
// only other call is
// method_results::active() once, first,
// in the same order as before.
// Thread-locals CUR_METHOD_CLASS,
// DECIMAL_LOCAL_PROFILE and
// MACRO_CONTEXT stay declared in
// hbc.rs and are read through super::
// in the same order and number
// (CUR_METHOD_CLASS only when B1 is
// active, the other two only on the
// string/logical Dyn arm, short-
// circuit preserved); no static is
// written and no declaration moves.
// No fresh_lbl call, so no label
// order or number changes. Free
// names via super:: method_results,
// CUR_METHOD_CLASS,
// DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT
// and the Ty type only.
//
// DESIGN (whole body as one helper):
// the B1 pre-check and the match are
// one unification decision; splitting
// the B1 arm from the match would
// publish a half-decided return type
// for no gain. The whole-body input
// is already exactly the caller's:
// the type so far, the new type, the
// line and the mixed-finally line in,
// the unified type or the error out.
//
// EQUIVALENCE: the same B1 check
// fires first, the same thread-locals
// are read in the same order and
// number, the same match arm is taken
// and the same type or error string
// is returned, exactly as before.

use super::{method_results, Ty, CUR_METHOD_CLASS, DECIMAL_LOCAL_PROFILE, MACRO_CONTEXT};

pub(crate) fn unify_ret_dispatch(ret: Option<Ty>, t: Ty, n: usize, mixed_finally_line: Option<usize>) -> Result<Ty, String> {
if method_results::active() && CUR_METHOD_CLASS.with(|v|v.get()>=0) {
    let scalar=|t|matches!(t,Ty::I64|Ty::Bool|Ty::Date|Ty::Str|Ty::StrOwn|Ty::F64|Ty::Dyn|Ty::Obj(_));
    if let Some(p)=ret {if p!=t&&scalar(p)&&scalar(t){if let Some(line)=mixed_finally_line{return Err(format!("line {}: B1 mixed return in CATCH with FINALLY is outside scope",line));}return Ok(Ty::Dyn);}}
}
match (ret, t) {
    (None, t) => Ok(t),
    (Some(p), t) if p == t => Ok(t),
    (Some(Ty::I64|Ty::F64), Ty::Dyn) | (Some(Ty::Dyn), Ty::I64|Ty::F64) => Ok(Ty::Dyn),
    (Some(Ty::Str|Ty::StrOwn|Ty::Bool),Ty::Dyn) | (Some(Ty::Dyn),Ty::Str|Ty::StrOwn|Ty::Bool) => {
        if !DECIMAL_LOCAL_PROFILE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get()) {return Err(format!("line {}: mixed string/logical Dyn returns require ordinary Linux without threads or PRIVATE/PUBLIC/macro context",n));}
        if let Some(line)=mixed_finally_line {return Err(format!("line {}: mixed string/logical Dyn return from CATCH with FINALLY is not in this increment (pending FINALLY return unwind)",line));}
        Ok(Ty::Dyn)
    },
    // A rodata string and an owned string unify to owned (the caller
    // always owns the result; a rodata return point emits a copy).
    (Some(Ty::Str), Ty::StrOwn) | (Some(Ty::StrOwn), Ty::Str) => Ok(Ty::StrOwn),
    (Some(p), _) => Err(format!("line {}: return type mismatch (this function already returns {:?} elsewhere; all returns must agree)", n, p)),
}
}
