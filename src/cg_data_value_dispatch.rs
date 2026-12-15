// cg_data_value_dispatch,
// extracted from hbc.rs in round
// 318 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-317: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// cg_data_value, one level
// shallower here). The inverse
// check in move318.py re-indents
// and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Re-measured on the tree with
// round 317 accumulated locally
// on 48f759d1 (push-prep9;
// rounds 307-316 confirmed
// pushed as remote main
// 0d5839d, tree identical):
// below the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// (447-line span to its
// column-0 close), cg_data_value
// at 32 lines is the largest
// remaining whole body, then
// lift_thread_blocks at 31.
// It was deferred in rounds 316
// and 317 for its blast radius;
// now it is the chain's next
// piece and moves whole.
// What it does: it emits the
// tagged DATA-slot value pair
// (tag in eax, payload in rdx)
// for a scalar expression,
// dispatching on its checked
// type. Integers are tagged in
// place; floats are boxed with
// hbc_float_new; strings are
// copied with hbc_strcpy so
// DATA owns an independent
// copy, disposing of a fresh
// owned temporary after the
// copy; logicals and dates get
// their tags; a Dyn value is
// cloned if it holds a string
// (unless already owned) and
// screened when method arrays
// are active; an object is
// retained unless fresh, and
// an empty object payload stays
// NIL instead of taking the
// object tag. Any other type
// is unreachable: the checker
// admits scalar DATA only.
// AUDIT: no return, break or
// continue in the body; the
// function returns unit, so
// the wrapper tail call is
// exact. No closures or nested
// fn items. No direct
// thread-local or static
// access: shared state is
// touched only inside the
// callees (fresh_lbl's label
// counter in the Obj arm,
// method_arrays' active flag
// and screen in the Dyn arm,
// and whatever the value
// emitters touch), called the
// same number of times in the
// same order, and their
// declarations stay where they
// were. Free names, all via
// super:: -- types Expr, CgLocal,
// Sig, Target and Ty; modules
// expr_ty, cg_value,
// dyn_expr_owned,
// cg_dyn_clone_if_str,
// method_arrays and obj_fresh;
// fns cg_i64_tagged,
// cg_f64_load, cg_expr and
// fresh_lbl. Every call site,
// in hbc.rs and in the modules
// that import cg_data_value
// via super::, keeps calling
// the hbc.rs wrapper with name
// and signature exact.
// DESIGN (whole body as one
// helper): the per-type arms
// are one dispatch on one
// checked type; splitting an
// arm out would publish the
// tag/payload convention for
// no gain. The whole-body
// input is already exactly the
// callers': expression,
// environment, signatures,
// string table, output and
// target in, assembly out.
// EQUIVALENCE: the same type
// dispatch, the same emitted
// assembly in the same order,
// the same fresh labels and
// the same shared-state
// touches, as before.

use super::{
    cg_dyn_clone_if_str, cg_expr, cg_f64_load, cg_i64_tagged, cg_value,
    dyn_expr_owned, expr_ty, fresh_lbl, method_arrays, obj_fresh, CgLocal,
    Expr, Sig, Target, Ty,
};

pub(crate) fn cg_data_value_dispatch(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
match expr_ty::expr_ty(e, env, sigs) {
    Ty::I64 => { cg_value::cg_value(e, env, sigs, strs, out, target); cg_i64_tagged(out); }
    Ty::F64 => {
        cg_f64_load(e, env, sigs, strs, out, target);
        out.push_str("    mov %rdi, %rsi\n    movq %xmm0, %rdi\n    call hbc_float_new\n");
    }
    Ty::Str | Ty::StrOwn => {
        cg_value::cg_value(e, env, sigs, strs, out, target);
        let fresh_owned = expr_ty::expr_ty(e,env,sigs)==Ty::StrOwn && !matches!(e,Expr::Var(_));
        // DATA owns its independent copy. A computed owned source has
        // no source slot to clean it up later; dispose of that temporary
        // after copying, preserving the new DATA payload across free.
        if fresh_owned {out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n");}
        out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
        if fresh_owned {out.push_str("    mov %rax, 8(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 8(%rsp), %rax\n    add $32, %rsp\n");}
        out.push_str("    mov %rax, %rdx\n    mov $4, %eax\n");
    }
    Ty::Bool => { cg_value::cg_value(e, env, sigs, strs, out, target); out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n"); }
    Ty::Date => { cg_value::cg_value(e, env, sigs, strs, out, target); out.push_str("    mov %rax, %rdx\n    mov $11, %eax\n"); }
    Ty::Dyn => { cg_expr(e, env, sigs, strs, out, target); if !dyn_expr_owned::dyn_expr_owned(e) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); } if method_arrays::active(){method_arrays::screen_data(out);} }
    Ty::Obj(_) => {
        cg_value::cg_value(e, env, sigs, strs, out, target);
        // An empty object slot reads as payload 0: it stays NIL (tag 1) and is
        // never retained, so `::b := ::a` with `a` empty writes a NIL slot.
        let k = fresh_lbl();
        if !obj_fresh::obj_fresh(e, env, sigs) { out.push_str(&format!("    test %rax, %rax\n    je .Lobjnp{k}\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    call hrobj_retain\n    mov (%rsp), %rax\n    add $16, %rsp\n.Lobjnp{k}:\n")); }
        out.push_str(&format!("    mov %rax, %rdx\n    mov $13, %eax\n    test %rdx, %rdx\n    jne .Lobjnt{k}\n    mov $1, %eax\n.Lobjnt{k}:\n"));
    }
    _ => unreachable!("checked: scalar DATA only"),
}
}
