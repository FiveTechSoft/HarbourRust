// cg_sarr_store_dispatch, extracted
// from hbc.rs in round 294 (2026-12-13).
// Split of src/hbc.rs, same method as
// rounds 14-293: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// cg_sarr_store, one level shallower
// here). No blank lines, no column-0
// lines, no line ending with a backslash
// (so no backslash continuation can be
// touched), no odd-quote lines and no
// raw or multiline string literals. The
// inverse check in move294.py re-indents
// and compares 0 lines different, before
// writing hbc.rs.
// Re-measured on the push-prep6 tree
// (197e71f plus the uncommitted rounds
// 292-293; rounds 278-291 already in
// remote as 4fd2940): cg_sarr_store is
// 46 lines (one-line signature, 44-line
// body, closing brace), the round-293
// candidate; real_main 407, check_stmts
// 970 and emit_asm_inner 3,379 remain
// pending, and collect_blocks_stmts 44
// is the next whole-body candidate seen.
// Four production call sites, all in
// cg_stmt_arrset (the ArrSet, ArrSet2,
// ArrSet3 and ArrSet4 shared-array arms,
// one to four index levels), which keeps
// calling the hbc.rs wrapper with name
// and signature exact, so the caller is
// unchanged. No unit test calls it
// directly and the body does not
// recurse.
// The span is the S4 shared module array
// multi-level store: the label counter
// advances once (fresh_lbl, first), the
// RHS evaluates first (tagged, strings
// cloned to owned tag-4, a borrowed Dyn
// boundary-cloned, screened for the
// shared-local path), then the leading
// indices left to right (Dyn indices
// converted) and the last index, then
// the root is loaded, so a RHS that
// grows or replaces the array is seen
// by the store. Every level bounds
// checks against the count word and
// guards the child cell's tag 16; the
// final cell's old payload is released
// (float, then an owned tag-4 string; a
// tag-16 payload is registry-owned and
// never freed here) and the new pair
// lands; out of range at any level is
// the clean bound error. When the
// shared-local path is active the value
// pair is guarded across the index
// evaluation (aux push/pop).
// DESIGN (whole body as one helper): the
// frame layout arithmetic (value pair,
// scratch pair, leading indices below)
// is shared by every level count, so
// splitting by level would scatter one
// layout across files. The whole-body
// inputs are already exactly the
// caller's: id, var_off, the index
// slice, the RHS, env, sigs, strs, out
// and target.
// EQUIVALENCE: every statement runs in
// the original order exactly once;
// nothing is evaluated in the caller
// beyond passing the same references.
// fresh_lbl is called exactly once, in
// the same position (first), so label
// allocation order and numbering are
// unchanged. There is no return, break
// or continue, and no closure. No
// thread-local or static is touched
// directly; shared_local::screen_value
// and the two shared_local::active
// reads run in the same order and
// number as before, through the same
// sibling module.
// Free names via super::: types CgLocal,
// Expr, Sig, Target and Ty, fns
// cg_data_value, cg_expr, cg_sarr_root
// and fresh_lbl, sibling modules
// expr_ty and shared_local.
// NAME SHARING: module and fn share the
// name, so the wrapper qualifies to the
// module path (round-200 precedent).

use super::{
    cg_data_value, cg_expr, cg_sarr_root, expr_ty,
    fresh_lbl, shared_local, CgLocal, Expr, Sig,
    Target, Ty,
};

pub(crate) fn cg_sarr_store_dispatch(id: &str, var_off: usize, ies: &[&Expr], e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
let kw = fresh_lbl();
cg_data_value(e,env,sigs,strs,out,target);
shared_local::screen_value(out);
// Frame: value pair at (%rsp)/8(%rsp), a 16-byte scratch pair at
// 16(%rsp)/24(%rsp) for saving the cell address across calls; the
// n-1 leading indices push below the value (16 bytes each), so at
// walk time index k sits at 16*(n-2-k)(%rsp), the value pair at
// 16*(n-1)(%rsp) and the scratch pair at 16*(n-1)+16(%rsp).
out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
if shared_local::active(){out.push_str("    movq $0, 32(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je 87f\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_aux_push\n    movq $1, 32(%rsp)\n87:\n");}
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
let regs = ["%rcx", "%rdx", "%rsi"];
for (k, r) in regs.iter().enumerate().take(n-1) {
    out.push_str(&format!("    mov {}(%rsp), {}\n", 16*(n-2-k), r));
}
cg_sarr_root(id, var_off, "%r11", out);
for r in regs.iter().take(n-1) {
    out.push_str(&format!("    cmp $1, {}\n    jl .Lsb{}\n    cmp (%r11), {}\n    jg .Lsb{}\n", r, kw, r, kw));
    out.push_str(&format!("    mov 24(%r11), %r11\n    dec {}\n    shl $4, {}\n    add %r11, {}\n", r, r, r));
    out.push_str(&format!("    @HBC_TAG_KIND@cmpq $16, ({})@HBC_TAG_END@\n    jne hbc_type_error\n    mov 8({}), %r11\n", r, r));
}
out.push_str(&format!("    cmp $1, %rax\n    jl .Lsb{}\n    cmp (%r11), %rax\n    jg .Lsb{}\n", kw, kw));
out.push_str("    mov 24(%r11), %r11\n    dec %rax\n    shl $4, %rax\n    add %rax, %r11\n");
let v = 16*(n-1);
let sc = v + 16;
out.push_str(&format!("    mov (%r11), %rax\n    mov 8(%r11), %rdx\n    mov %r11, {}(%rsp)\n    call hbc_float_release\n    mov {}(%rsp), %r11\n    @HBC_TAG_KIND@cmpq $4, (%r11)@HBC_TAG_END@\n    jne .Lsnf{}\n    mov 8(%r11), %rdi\n    test %rdi, %rdi\n    jz .Lsnf{}\n    call hbc_freestr\n.Lsnf{}:\n", sc, sc, kw, kw, kw));
if shared_local::active(){out.push_str(&format!("    cmpq $0, {}(%rsp)\n    je 88f\n    call hbc_aux_pop\n88:\n",v+32));}
out.push_str(&format!("    mov {}(%rsp), %r11\n    mov {}(%rsp), %rax\n    mov %rax, (%r11)\n    mov {}(%rsp), %rax\n    mov %rax, 8(%r11)\n    add ${}, %rsp\n    jmp .Lsd{}\n.Lsb{}:\n    call hbc_bound_error\n.Lsd{}:\n", sc, v, v+8, 48+16*(n-1), kw, kw, kw));
}
