// cg_f64_operand_dispatch, extracted
// from hbc.rs in round 368
// (2026-12-18). Split of src/hbc.rs,
// same method as rounds 14-367: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// cg_f64_operand, one level shallower
// here). The inverse check in
// move368.py re-indents and compares
// 0 lines different, before writing
// hbc.rs. No blank or exempt lines
// in the body; its five comment
// lines (the D5 payload note) move
// with it.
//
// SECOND round of batch 367-376,
// accumulated uncommitted on
// ac29ab17 plus the round-367 patch
// (batch 357-366; push confirmed in
// remote main as e825730 over
// 09467ea). Rounds accumulate
// locally in this batch; push
// preparation comes at batch close:
// transplant onto the then-current
// remote HEAD plus full
// re-verification, then push in
// chunks.
//
// Re-measured on that tree (hbc.rs
// 9,561 lines; census368.log in
// ~/workspace/hr-gate368/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, data_store_
// check and alias_prepare tie at 25,
// finalize_threads and finalize_
// threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, and main, cg_num and
// cg_f64_operand tie at 21, the
// smallest remaining span in this
// sweep.
//
// cg_f64_operand goes next of the
// 21 tie as the smaller radius: it
// is one four-way dispatch on the
// operand type with no recursion,
// while cg_num is mutually
// recursive with num_temps (each
// calls the other) over more shapes
// and main is the process entry
// point with its borrow-retry child
// process. The larger spans above
// write program-wide thread-locals
// (compute_int_only with four of
// them plus unsafe raw pointers,
// data_store_check, alias_prepare),
// rewrite the whole emitted
// assembly (finalize_threads pair,
// whose Windows leg is only reached
// on the Windows target), or read
// CLASSES with a wider judgement
// (receiver_pin_class). Every call
// site (16, in seven codegen
// modules, none in hbc.rs itself)
// keeps calling the hbc.rs wrapper
// with name and signature exact, so
// no caller changes.
//
// What it does: lower one float
// operand to the double in %xmm0
// and its dec metadata in %ecx,
// dispatching on expr_ty. A NumLocal
// goes through cg_num (payload in
// %rax, kind/format in %rdx) and
// then splits on that kind under
// .Lnopfloat/.Lnopdone: integer
// kinds convert with cvtsi2sd and
// dec 0, float kinds move the
// payload bits to %xmm0 and take
// dec from %dx. An F64 goes through
// cg_f64_load and takes dec from
// the packed word in %rdi. A Dyn
// goes through cg_dyn_f64, which
// unpacks by kind and raises the
// clean type error on a NIL or
// other non-numeric payload. Any
// other type (the checked I64 case)
// goes through cg_expr and converts
// with cvtsi2sd, dec 0. Measured
// bounds, kept as they are: a
// NumLocal cannot reach Abs or ^
// (checker rejections), Dyn
// comparisons and Dyn + float do
// not reach this lowering at all
// (no branch marker), while Dyn
// sqrt/exp/log do, and sqrt of a
// NIL or string Dyn is the runtime
// type error, not a rejection.
//
// AUDIT: the return type is ();
// there is no early return, no
// break or continue, no closure and
// no recursion; the if/else chain
// moves whole. No thread-local or
// static is read or written
// directly and no declaration
// moves; the two fresh_lbl calls in
// the NumLocal branch (none in the
// other three) keep their order and
// number relative to cg_num, and
// expr_ty is consulted in the same
// order and number of times per
// branch. Free names via super::
// cg_dyn_f64, cg_expr, cg_f64_load,
// cg_num, expr_ty, fresh_lbl and
// the types CgLocal, Expr, Sig,
// Target, Ty.
//
// DESIGN (whole body as one
// helper): the four operand kinds
// are one judgement over one
// expression type; splitting them
// would publish partial lowerings
// for no gain. The whole-body input
// is already exactly the callers':
// the expression, env, sigs, strs,
// out and target in, the emitted
// assembly appended to out.
//
// EQUIVALENCE: the same type
// dispatch chooses the same branch,
// the same helper lowers the same
// operand, the same labels are
// minted in the same order, and the
// same dec word lands in %ecx,
// exactly as before.

use super::{cg_dyn_f64, cg_expr, cg_f64_load, cg_num, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};

pub(crate) fn cg_f64_operand_dispatch(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
if expr_ty::expr_ty(e,env,sigs)==Ty::NumLocal {
    cg_num(e,env,sigs,strs,out,target);
    let l=fresh_lbl();let d=fresh_lbl();
    out.push_str(&format!("    cmp $1, %rdx\n    ja .Lnopfloat{}\n    cvtsi2sd %rax, %xmm0\n    xor %ecx, %ecx\n    jmp .Lnopdone{}\n.Lnopfloat{}:\n    movq %rax, %xmm0\n    movzwl %dx, %ecx\n.Lnopdone{}:\n",l,d,l,d));
} else if expr_ty::expr_ty(e, env, sigs) == Ty::F64 {
    cg_f64_load(e, env, sigs, strs, out, target);
    out.push_str("    mov %rdi, %rcx\n    movzwl %cx, %ecx\n");
} else if expr_ty::expr_ty(e, env, sigs) == Ty::Dyn {
    cg_dyn_f64(e, env, sigs, strs, out, target);
} else {
    cg_expr(e, env, sigs, strs, out, target);
    // D5 fix: a Dyn casilla carries the tag in %rax and the PAYLOAD in
    // %rdx; without the extraction the conversion read the tag (9 for
    // an integer casilla) as the value - `local x` / `x := 100` /
    // `? x ^ 2` printed 81.00 instead of 10000.00 ( Harbour runs the
    // payload; regression t1675). NIL payload -> clean type error,
    // Harbour's dialog is the registered difference.
    out.push_str("    cvtsi2sd %rax, %xmm0\n    xor %ecx, %ecx\n");
}
}
