// cg_darr2_literal, extracted from hbc.rs in round 155
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-154: the code moved verbatim. This is the whole top-level
// function L15468-L15502 (35 lines) pre-move, with no header
// comment of its own (the comment above cg_darr3_literal
// describes the 3-level literal), confirmed by
// ~/workspace/hr-gate155/audit155.py (AUDIT155 OK).
// Separability audit (before touching anything): the function
// returns () and contains no return / break / continue on code
// lines (word-boundary regex, comments stripped first,
// round-119/149 lesson); no closures (no vertical bar in the
// body); parameter use es 3 / env 4 / sigs 4 / strs 2 / out 14
// / target 3; locals k 4 / j 5 / child 2 / m 4 / inner 3 / p 3
// / ie 4 move with the body. Free names beyond parameters and
// locals: types CgLocal, Expr, Sig, Target, Ty and fns cg_expr,
// cg_i64_tagged, expr_ty, all imported by name via use super
// (the cg_index_builtins precedent imports exactly these
// kinds). Two call sites, both qualified with the module path:
// the cg_value site keeps its `return helper(...)` shape
// (round-152/153 form, guard stays at the call site -- any
// ArrLit|DArrNew child); the darr3 site is a plain statement
// (darr3 itself moves next round, still in hbc.rs).
// Study points the round-154 note demanded, all settled
// inside the body: (1) env is passed to cg_expr (1x) and
// expr_ty (2x) per inner element -- it resolves locals and
// types of each inner element (the darr2_param probe proves
// it: a function parameter is read from its env slot);
// sigs the same (callee signatures for inner calls);
// target is passed to cg_expr per element and kept by the
// trailing `let _ = target;` no-op use, which moves
// verbatim. (2) strs is passed to cg_expr only -- inner Str
// literals would register in the shared table, but the
// checker rejects Str inner elements, so darr2 itself never
// pushes to strs. (3) both pointers ride the stack because
// the cg_expr calls inside the inner loop may clobber
// caller-saved registers: `sub $48, %rsp` on entry,
// (%rsp) = outer ptr, 8(%rsp) = current child ptr, every
// inner store reloads with `mov 8(%rsp), %r11`, every child
// install reloads with `mov (%rsp), %r11`, tail restores
// with `mov (%rsp), %rax` / `mov $k, %edx` / `add $48,
// %rsp`; no register-carried base (`mov %rax, %r11` absent
// from the body -- the occurrences in emitted code are
// cg_i64_tagged's own prologue, one per I64 element).
// (4) the allocs are raw format strings, NOT via vas, so
// they stay `call hbc_alloc` in both modes (no valloc
// rewrite -- round-154 lesson (1), same as darrdyn).
// (5) inner tagging: I64 elements go through cg_i64_tagged
// (tag 9 * rdx: 9 for literals, 0 for index reads -- see the
// darr2_idx probe); Bool elements get tag 3 inline; every
// other type relies on cg_expr leaving (tag, payload) in
// (rax, rdx) itself. The Ty::Bool branch is defensive: the
// checker (hbc.rs L9515) rejects Bool- and Str-typed inner
// elements, so no admissible input fires it (round-151
// lesson: documented, not forced). The `_ => unreachable!`
// arm is pre-checked the same way, by the cg_value guard.
// Coverage note: probes in ~/workspace/hr-gate155/probes/,
// verified mode-stable on the before binary (probe155.py, 0
// failures): darr2_int (4 ints), darr2_nil (NIL elements
// take neither tagging branch), darr2_param (I64 param via
// env, fires in hbc_fn_show), darr2_idx (index-read element,
// tag-0 shape), darr2_ret (fires in hbc_fn_getarr).
use super::{cg_expr, cg_i64_tagged, expr_ty, CgLocal, Expr, Sig, Target, Ty};

pub(crate) fn cg_darr2_literal(es: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let k = es.len();
    out.push_str("    sub $48, %rsp\n"); // (%rsp)=outer ptr, 8(%rsp)=child ptr
    out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + k * 16));
    out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, (%rsp)\n", k));
    for (j, child) in es.iter().enumerate() {
        match child {
            Expr::DArrNew => {
                // An empty child owns a header-only block too (see the
                // DArrNew arm in cg_expr): NIL-grown slots stay (null, 0).
                out.push_str("    mov $8, %rdi\n    call hbc_alloc\n    movq $0, (%rax)\n    add $8, %rax\n");
                out.push_str(&format!("    mov (%rsp), %r11\n    mov %rax, {}(%r11)\n    movq $0, {}(%r11)\n", j * 16, j * 16 + 8));
            }
            Expr::ArrLit(inner) => {
                let m = inner.len();
                out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
                out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, 8(%rsp)\n", m));
                for (p, ie) in inner.iter().enumerate() {
                    emit_cell(ie,env,sigs,strs,out,target);
                    if expr_ty::expr_ty(ie, env, sigs) == Ty::I64 {
                        cg_i64_tagged(out);
                    }
                    if expr_ty::expr_ty(ie, env, sigs) == Ty::Bool {
                        out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                    }
                    out.push_str(&format!("    mov 8(%rsp), %r11\n    mov %rax, {}(%r11)\n    mov %rdx, {}(%r11)\n", p * 16, p * 16 + 8));
                }
                out.push_str(&format!("    mov (%rsp), %r11\n    mov 8(%rsp), %rax\n    mov %rax, {}(%r11)\n    movq ${}, {}(%r11)\n", j * 16, m, j * 16 + 8));
            }
            _ => unreachable!("checked"),
        }
    }
    out.push_str(&format!("    mov (%rsp), %rax\n    mov ${}, %edx\n    add $48, %rsp\n", k));
    let _ = target;
}

// Borrow a length-prefixed literal (tag 2). Its lifetime is the program's.
// No heap allocation or string release on resize, replacement or return.
pub(crate) fn borrow_literal(e: &Expr, out: &mut String) -> bool {
    let Expr::Str(s) = e else { return false };
    let k = super::fresh_lbl();
    let size = (s.len() as u64).to_le_bytes();
    let header = size.iter().map(u8::to_string).collect::<Vec<_>>().join(",");
    let bytes = s.bytes().chain(std::iter::once(0)).map(|b|b.to_string()).collect::<Vec<_>>().join(",");
    out.push_str(&format!("    jmp .Lrowend{k}\n    .byte {header}\n.Lrowstr{k}:\n    .byte {bytes}\n.Lrowend{k}:\n    lea .Lrowstr{k}(%rip), %rdx\n    mov $2, %eax\n"));
    true
}

// Reuse DATA's string ownership boundary. Literal strings stay borrowed
// from static storage; a computed or variable string becomes an owned copy.
pub(crate) fn emit_cell(e:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target){
    if borrow_literal(e,out) { return; }
    if matches!(expr_ty::expr_ty(e,env,sigs),Ty::Str|Ty::StrOwn) {
        super::cg_data_value(e,env,sigs,strs,out,target);
    } else {
        cg_expr(e,env,sigs,strs,out,target);
        // DArr2 owns its scalar string / heap-float cells, even when
        // a descriptor is read from a borrowed Dyn field or array cell.
        if expr_ty::expr_ty(e,env,sigs)==Ty::Dyn && !super::dyn_expr_owned::dyn_expr_owned(e) {
            super::cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
        }
    }
}
