// cg_div_operand_dispatch, extracted
// from hbc.rs in round 359
// (2026-12-17). Split of src/hbc.rs,
// same method as rounds 14-358: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of cg_div_operand,
// one level shallower here). The
// inverse check in move359.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// No blank or exempt lines in the
// body.
//
// THIRD round of batch 357-366,
// accumulated uncommitted on 5b6e6748
// plus the round-357/358 patch (batch
// 347-356; push confirmed in remote
// main as 09467ea over ed1a43c). Push
// preparation comes at batch close,
// after round 366.
//
// Re-measured on that tree (hbc.rs
// 9,691 lines; census359.log in
// ~/workspace/hr-gate359/): below the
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
// aview_candidates stands alone at 18,
// check_iif_out_rawdyn stands alone
// at 17, and cg_dyn_string_slice and
// cg_div_operand tie at 16.
//
// cg_div_operand goes next as the
// smaller blast radius:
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
// with sequence catch frames and
// cg_val_discard_arg recurses over
// literal arguments from codegen
// modules; main_params_as_nil_locals
// rewrites the main AST and writes two
// thread-locals; aview_candidates runs
// the greatest-fixed-point iteration
// over every signature, mutating its
// table; check_iif_out_rawdyn calls
// type_expr three times over mutable
// checker state (env and sigs) and
// builds its own rejection; and of
// the same-span two,
// cg_dyn_string_slice emits assembly
// with sequence catch frames, a
// strs-pushed limit message and the
// left/right asymmetry. This operand
// lowering is bounded: one operand
// in, one kind dispatch, at most one
// fresh label, no shared state read
// or written directly and no error
// text of its own. Its five call
// sites (cg_dyn_f64 in hbc.rs, both
// operands in cg_f64_bin, the Mod and
// Round arms in cg_mod_chr_round)
// keep calling the hbc.rs wrapper
// with name and signature exact, so
// no caller changes.
//
// What it does: lower one operand of
// a division, %, Mod, Round or
// numeric-builtin expression to a
// double. A non-Dyn operand goes
// through cg_f64_operand and the
// invalid-kind flag in %rax is
// cleared. A Dyn operand is evaluated
// with cg_expr, then dispatched by
// kind under one fresh label: a float
// payload through hbc_float_unpack,
// integer tags converted with
// cvtsi2sd, and any other kind
// (NIL/string/logical/array) zeroing
// %xmm0 with the invalid flag set;
// an owned temporary is released via
// cg_dyn_owned_release32, and the
// flag, the value in %xmm0 and dec 2
// in %ecx are returned to the caller,
// which reports the argument error
// only after both operands have been
// evaluated. Measured quirks, kept as
// they are: Abs of a Dyn local and
// an array-element division do not
// reach this lowering at all (no
// .Ldivfloat site), while a hash
// element, a helper return and a
// memvar do.
//
// AUDIT: the return type is (); the
// one early return is in the non-Dyn
// branch and moves whole with the
// body, so the wrapper tail call
// returns exactly when the original
// returned. No break or continue; the
// if/else shape moves whole. No
// closure, no recursion. No
// thread-local or static is read or
// written directly and no declaration
// moves; the one fresh_lbl call in
// the Dyn branch (none in the non-Dyn
// branch) keeps its order and number
// relative to cg_expr and
// cg_dyn_owned_release32. Free names
// via super:: cg_dyn_owned_release32,
// cg_expr, cg_f64_operand,
// dyn_expr_owned, expr_ty, fresh_lbl
// and the CgLocal, Expr, Sig, Target
// and Ty types only.
//
// DESIGN (whole body as one helper):
// the non-Dyn shortcut, the kind
// dispatch and the deferred-error
// flag are one judgement over one
// operand; splitting them would
// publish a partial lowering for no
// gain. The whole-body input is
// already exactly the caller's: the
// operand and codegen state in, the
// emitted assembly appended to out.
//
// EQUIVALENCE: the same assembly is
// appended in the same order under
// the same conditions, the same
// label is allocated at the same
// point, and the same flag/value/dec
// triple is left for the caller,
// exactly as before.

use super::{cg_dyn_owned_release32, cg_expr, cg_f64_operand, dyn_expr_owned, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};

pub(crate) fn cg_div_operand_dispatch(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
if expr_ty::expr_ty(e, env, sigs) != Ty::Dyn {
    cg_f64_operand(e, env, sigs, strs, out, target);
    out.push_str("    xor %eax, %eax\n");
    return;
}
cg_expr(e, env, sigs, strs, out, target);
let k=fresh_lbl();
let owned=dyn_expr_owned::dyn_expr_owned(e);
out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 24(%rsp)\n");
out.push_str(&format!("    cmp $5, %al\n    je .Ldivfloat{k}\n    test %rax, %rax\n    je .Ldivint{k}\n    cmp $9, %rax\n    je .Ldivint{k}\n    movq $1, 24(%rsp)\n    xorpd %xmm0, %xmm0\n    jmp .Ldivsave{k}\n.Ldivfloat{k}:\n    call hbc_float_unpack\n    jmp .Ldivsave{k}\n.Ldivint{k}:\n    cvtsi2sd %rdx, %xmm0\n.Ldivsave{k}:\n    movsd %xmm0, 16(%rsp)\n"));
cg_dyn_owned_release32(owned, k, out);
// Return invalid-kind flag in RAX, not an early throw: the caller
// must evaluate BOTH operands before reporting the argument error.
out.push_str("    mov 24(%rsp), %rax\n    movsd 16(%rsp), %xmm0\n    add $32, %rsp\n    mov $2, %ecx\n");
}
