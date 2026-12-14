// cg_round_discard_arg_dispatch,
// extracted from hbc.rs in round 306
// (2026-12-13). Split of src/hbc.rs,
// same method as rounds 14-305: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// cg_round_discard_arg, one level
// shallower here). No exempt lines:
// no blank, column-0, backslash-
// ending, odd-quote or raw-string
// lines. The inverse check in
// move306.py re-indents and compares
// 0 lines different, before writing
// hbc.rs. Re-measured on the
// push-prep6 tree (1ae914e plus the
// uncommitted rounds 297-305 patch;
// rounds 292-296 already in remote as
// 184447a, tree identical to
// 1ae914e): the largest whole body
// below the pending giants real_main
// 407, check_stmts 970 and
// emit_asm_inner 3,379 is
// cg_round_discard_arg at 39 lines,
// then fd1_floaty 38. Deferred in
// round 305 behind the tied cg_hb_at
// as the less clean body; taken now
// as the largest remaining. It is
// separable: the signature returns
// unit, so its three early returns
// (literal no-op, F64 load, Dyn-owned
// release) return from the dispatch
// fn equivalently; no break or
// continue, no nested fn, no
// recursion. The two CLASSES
// thread-local reads stay in the
// same order and number, via super::
// (declaration stays in hbc.rs); the
// only closures are the two CLASSES
// accessors, unchanged. fresh_lbl
// keeps its atomic counter in
// hbc.rs, called once per Dyn-owned
// discard, in the same order. The
// whole-body pattern makes it
// mechanical: hbc.rs keeps a 3-line
// wrapper with the signature intact,
// so the 3 external call sites (the
// invalid-args and extras arms in
// cg_mod_chr_round_builtins, and
// cg_val_discard_arg in hbc.rs) keep
// calling the wrapper unchanged. The
// effect is directly probeable:
// evaluate a discarded argument for
// its effects and release any owned
// temporary -- literals do nothing,
// F64 loads, an owned Dyn temporary
// goes through the full-kind
// protocol (heap float, tag-4 string,
// tag-8 Dyn array, tag-13 object
// only when classes are in the
// program, the .Lrdisca/b/z label
// shape), and raw owned temporaries
// of every other admitted type get
// their per-type release (StrOwn,
// DArrU, DArr, DArrDyn, DArrS, DArr2,
// DArr3, DArr4, Hash, Obj), while
// borrowed Vars never release.
// DESIGN (whole body as one helper):
// the literal/F64/Dyn-owned/raw
// dispatch shares one argument, one
// type and one release contract;
// splitting by type would duplicate
// the borrowed-Var guard.
// EQUIVALENCE: every expression is
// evaluated in the original order
// with the same short-circuiting;
// nothing is evaluated in the caller
// beyond passing the same arguments.
// Free names via super::: types
// Expr, Ty, CgLocal, Sig and Target,
// fns cg_f64_load, cg_expr and
// fresh_lbl, thread-local CLASSES,
// and modules cg_value,
// dyn_expr_owned and vas.

use super::{cg_expr, cg_f64_load, cg_value, dyn_expr_owned, fresh_lbl, vas, CgLocal, Expr, Sig, Target, Ty, CLASSES};

pub(crate) fn cg_round_discard_arg_dispatch(a: &Expr, t: Ty, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
// Literals have no effects; nothing to perform.
if matches!(a, Expr::Str(_) | Expr::Int(_) | Expr::Log(_) | Expr::Nil
    | Expr::Float(..) | Expr::FloatV(..)) { return; }
if t == Ty::F64 { cg_f64_load(a, env, sigs, strs, out, target); return; }
if t == Ty::Dyn && dyn_expr_owned::dyn_expr_owned(a) {
    cg_value::cg_value(a, env, sigs, strs, out, target);
    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
    out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    call hbc_float_release\n");
    let k = fresh_lbl();
    if CLASSES.with(|c| !c.borrow().is_empty()) {
        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Lrdisca{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    call hbc_freestr\n    jmp .Lrdiscz{}\n.Lrdisca{}:\n    @HBC_TAG_KIND@cmpq $8, (%rsp)@HBC_TAG_END@\n    jne .Lrdiscb{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n    jmp .Lrdiscz{}\n.Lrdiscb{}:\n    @HBC_TAG_KIND@cmpq $13, (%rsp)@HBC_TAG_END@\n    jne .Lrdiscz{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    call hrobj_release\n.Lrdiscz{}:\n", k, k, k, k, k, k, k, k, k, k, k));
    } else {
        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Lrdisca{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    call hbc_freestr\n    jmp .Lrdiscz{}\n.Lrdisca{}:\n    @HBC_TAG_KIND@cmpq $8, (%rsp)@HBC_TAG_END@\n    jne .Lrdiscz{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    je .Lrdiscz{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n.Lrdiscz{}:\n", k, k, k, k, k, k, k));
    }
    out.push_str("    add $32, %rsp\n");
    return;
}
cg_expr(a, env, sigs, strs, out, target);
if !matches!(a, Expr::Var(_)) {
    match t {
        Ty::StrOwn => out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n"),
        Ty::DArrU => vas::emit_flat(out, "    mov %rax, %rdi\n    mov $16, %esi\n    call hbc_free\n"),
        Ty::DArr => vas::emit_flat(out, "    mov %rax, %rdi\n    call hbc_float_cells_release\n    mov $16, %esi\n    call hbc_free\n"),
        Ty::DArrDyn => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_dfree\n"),
        Ty::DArrS => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_sfree\n"),
        Ty::DArr2 => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_free2\n"),
        Ty::DArr3 => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $2, %edx\n    call hbc_rfree\n"),
        Ty::DArr4 => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    mov $3, %edx\n    call hbc_rfree\n"),
        Ty::Hash => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_hfree\n"),
        Ty::Obj(_) => {
            if CLASSES.with(|c| !c.borrow().is_empty()) {
                out.push_str("    mov %rax, %rdi\n    test %rdi, %rdi\n    je 97f\n    call hrobj_release\n97:\n");
            }
        }
        _ => {}
    }
}
}
