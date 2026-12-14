// cg_sarr_index_dispatch,
// extracted from hbc.rs in round
// 312 (2026-12-14). Split of
// src/hbc.rs, same method as
// rounds 14-311: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of cg_sarr_index,
// one level shallower here). The
// inverse check in move312.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank, exempt,
// backslash-ending or raw-string
// lines in the body.
// Re-measured on the tree after
// round 311 (validate_persistent
// split, uncommitted on f1f1a1be
// with rounds 307-311; remote
// main 906d01f7): below the
// pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main (447-line span to its
// column-0 close), this fn is the
// largest whole body at 35 lines,
// no tie, then mark_stod_argv,
// fd2_scan_float_assigns and
// eval_hints_fn tied at 33.
// What it does: the S4 shared
// module array multi-level read.
// The indices evaluate left to
// right, each once with its
// effects (a Dyn index converted
// through hbc_dyn_to_i64), the
// leading ones pushed below the
// last; then the root loads with
// its tag-16 guard (cg_sarr_root:
// the module static's shared
// .data label, or the local
// alias slot), each level bounds-
// checks against the object
// length before moving down and
// guards the child cell's tag 16,
// and the final cell's borrowed
// pair is left in rax/rdx. Out
// of range at any level is the
// clean bound error (numeric
// labels 81/82, each user emits
// its own); a non-array child is
// the type error.
// AUDIT: no return, break or
// continue; the two for loops
// over the index slice and the
// register table move whole. No
// closures, no nested fns, no
// recursion. No thread-local or
// static is touched directly:
// the shared state (the root
// binding, Dyn-ness of indices)
// is reached through the same
// helper calls (cg_sarr_root,
// expr_ty::expr_ty, cg_expr), in
// the same order and number,
// whose declarations stay in
// hbc.rs. Five production call
// sites keep calling the hbc.rs
// wrapper with name and
// signature exact, so the callers
// are unchanged: the Index2,
// Index3 and Index4 shared-array
// arms in cg_index_builtins, and
// the AClone/ATail shared-local
// cell arms in cg_array_builtins
// (one to four index levels).
// DESIGN (whole body as one
// helper): the index evaluation,
// the register pop order and the
// level walk share n, the
// register table and the stack
// layout; splitting them would
// publish that layout for no
// gain. The whole-body input is
// already exactly the callers':
// the root id and offset, the
// index expressions and the
// codegen context in, the
// emitted read out.
// EQUIVALENCE: the same indices
// evaluate in the same order
// with the same Dyn conversions,
// the same root load and tag-16
// guards run, the same bounds
// checks fire in the same order,
// and the same borrowed pair is
// left in rax/rdx; nothing is
// evaluated in the caller beyond
// passing the same arguments.
// Free names via super::: the
// types Expr, CgLocal, Sig,
// Target and Ty; the module
// expr_ty; and the fns cg_expr
// and cg_sarr_root (their
// declarations / re-exports stay
// in hbc.rs).

use super::{
    cg_expr, cg_sarr_root, expr_ty, CgLocal, Expr, Sig, Target, Ty,
};

pub(crate) fn cg_sarr_index_dispatch(id: &str, var_off: usize, ies: &[&Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
let n = ies.len();
for x in &ies[..n-1] {
    if expr_ty::expr_ty(x, env, sigs) == Ty::Dyn {
        cg_expr(x, env, sigs, strs, out, target);
        out.push_str("    call hbc_dyn_to_i64\n");
    } else {
        cg_expr(x, env, sigs, strs, out, target);
    }
    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
}
let last = ies[n-1];
if expr_ty::expr_ty(last, env, sigs) == Ty::Dyn {
    cg_expr(last, env, sigs, strs, out, target);
    out.push_str("    call hbc_dyn_to_i64\n");
} else {
    cg_expr(last, env, sigs, strs, out, target);
}
// pop indices 1..n-1 into rcx, rdx, rsi (in order); rax = last index
let regs = ["%rcx", "%rdx", "%rsi"];
for (k, r) in regs.iter().enumerate().take(n-1) {
    out.push_str(&format!("    mov {}(%rsp), {}\n", 16*(n-2-k), r));
}
if n > 1 { out.push_str(&format!("    add ${}, %rsp\n", 16*(n-1))); }
// root: guard tag 16, then walk
cg_sarr_root(id, var_off, "%r11", out);
for r in regs.iter().take(n-1) {
    out.push_str(&format!("    cmp $1, {}\n    jl 81f\n    cmp (%r11), {}\n    jg 81f\n", r, r));
    out.push_str(&format!("    mov 24(%r11), %r11\n    dec {}\n    shl $4, {}\n    add %r11, {}\n", r, r, r));
    out.push_str(&format!("    @HBC_TAG_KIND@cmpq $16, ({})@HBC_TAG_END@\n    jne hbc_type_error\n    mov 8({}), %r11\n", r, r));
}
out.push_str("    cmp $1, %rax\n    jl 81f\n    cmp (%r11), %rax\n    jg 81f\n");
out.push_str("    mov 24(%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %r11\n    mov 8(%rax), %rdx\n    mov %r11, %rax\n    jmp 82f\n");
out.push_str("81:\n    call hbc_bound_error\n82:\n");
}
