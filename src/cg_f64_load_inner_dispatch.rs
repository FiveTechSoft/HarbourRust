// cg_f64_load_inner_dispatch, extracted
// from hbc.rs in round 384 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-383: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// cg_f64_load_inner, one level shallower
// here). The inverse check in move384.py
// re-indents and compares 0 lines
// different, before writing hbc.rs. One
// blank line in the body is exempt from
// the dedent (counted in the inverse
// check); no comment lines move and the
// only string literals are the two
// single-line unreachable! messages, so
// no string-content line is exempt (the
// round-379 lesson checked before
// moving).
//
// EIGHTH round of batch 377-386,
// accumulated uncommitted on c3b9df8e
// (batch 367-376; push confirmed in
// remote main as 6a4e48f over f5b9cdf,
// by ls-remote at the start of this
// round). Rounds accumulate locally in
// this batch; push preparation comes at
// batch close, after round 386:
// transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs
// 9,326 lines; census384.log in
// ~/workspace/hr-gate384/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14, above
// nine bodies at 13. cg_f64_load_inner
// goes next as the smallest blast radius
// of the 13 tie: it is a pure dispatch
// match delegating every arm to the
// already-extracted cg_f64_seq_calls,
// cg_f64_scalars and cg_f64_bin modules,
// emits no asm itself, mints no labels,
// reads no thread-local and mutates
// nothing of its own; its single caller
// cg_f64_load keeps the wrapper with
// name and signature exact, so no caller
// changes. compute_int_only writes four
// thread-locals the checker reads
// program-wide (FD1_OPEN, FD1_PENDING,
// FD2_DEPS, INT_ONLY_DATA) and
// dereferences raw store pointers under
// unsafe; cg_dyn_string_unary emits asm
// with fresh labels. Of the other 13s:
// trace_location and cg_dyn_substr emit
// asm (trace_location also writes
// TRACE_LINE); fd1_final_check writes
// FD1_OPEN; fd1_data_read calls
// type_expr, which mutates env/sigs;
// concat_operand_vars and
// collect_concat_operands recurse and
// push into the caller's Vec;
// hrobj_blob_object_slots rewrites the
// object runtime blob text and asserts
// its anchors; first_nested_counter is
// indented one space, not four, so the
// uniform dedent does not apply
// verbatim.
//
// What it does: load a float expression
// into %xmm0 with its dec metadata,
// dispatching by shape -- Seq, Float,
// FloatV (a negated literal), Var, Bin
// and Call|Send each go to their
// extracted arm module; an inline `:=`
// (Set) and any other shape are
// unreachable, the checker having
// restricted float loads to those forms.
// Measured bounds, kept as they are:
// inline `:=` of a float in an
// expression is rejected; float mixed
// with a string or logical is rejected;
// a float array literal is rejected; a
// method multiplying a float DATA member
// is rejected (Dyn payload not unpacked
// by kind), while a method returning a
// float literal composes; NIL plus a
// float compiles on the Dyn path and
// fails at run time; division by 0.0
// fails at run time.
//
// AUDIT: no closures, no return, break,
// continue, recursion or unsafe in the
// body; the match is the whole body and
// moves whole, arm order and guards
// exact. The delegated modules and the
// types Expr, CgLocal, Sig and Target
// stay declared in hbc.rs and are read
// here via super::. Nothing is written
// anywhere by the dispatch itself.
//
// DESIGN (whole body as one helper): the
// shape dispatch is one verdict over one
// expression; splitting arms further
// would publish partial loads whose
// caller could no longer tell which
// shapes are reachable. The whole-body
// input is already exactly the caller's:
// the expression and codegen state in,
// the load emitted to out.
//
// EQUIVALENCE: the same expression takes
// the same arm by the same match in the
// same order, delegating to the same
// modules with the same arguments, so
// the same asm is emitted, exactly as
// before.

use super::{cg_f64_bin, cg_f64_scalars, cg_f64_seq_calls, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_f64_load_inner_dispatch(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
match e {
    Expr::Set(..) => unreachable!("inline `:=` is restricted to integer/logical values in this increment (checked)"),
    Expr::Seq(es) if cg_f64_seq_calls::handles_f64_seq() => { cg_f64_seq_calls::cg_f64_seq_builtin(es, env, sigs, strs, out, target); }

    Expr::Float(txt, dec) if cg_f64_scalars::handles_float() => { cg_f64_scalars::cg_float_builtin(txt, dec, out); }
    Expr::FloatV(bits, dec) if cg_f64_scalars::handles_floatv() => { cg_f64_scalars::cg_floatv_builtin(bits, dec, out); }
    Expr::Var(v) if cg_f64_scalars::handles_f64_var() => { cg_f64_scalars::cg_f64_var_builtin(v, env, out); }
    Expr::Bin(op, a, b) if cg_f64_bin::handles_f64_bin() => { cg_f64_bin::cg_f64_bin_builtin(op, a, b, env, sigs, strs, out, target); }
    Expr::Call(..) | Expr::Send(..) if cg_f64_seq_calls::handles_f64_call_send() => { cg_f64_seq_calls::cg_f64_call_send_builtin(e, env, sigs, strs, out, target); }
    _ => unreachable!("float expressions are literals, locals, calls or checked +,-,*,/ arithmetic"),
}
}
