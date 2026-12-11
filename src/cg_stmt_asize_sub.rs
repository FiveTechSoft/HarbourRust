// cg_stmt_asize_sub, extracted from hbc.rs in round 218
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-217: the code moved verbatim, modulo a
// uniform four-space dedent of all 235 lines (the match
// sits one level shallower here; the span has no
// multiline-string continuations). The inverse check in
// move218.py re-indents and compares 0 lines different,
// before writing hbc.rs.
// Tenth arm extraction from cg_stmts, the statement
// dispatcher: the unguarded Stmt::ASize arm plus the
// AAddSub/ASizeSub family (AAddSub, ASizeSub, AAddSub2,
// ASizeSub2, AAddSub3, ASizeSub3), seven contiguous arms
// moved together. No arm carries a guard (the Dyn-guarded
// ASize arm moved in round 216 and stays above). A single
// or-pattern replacement arm where ASize stood; match
// order and exhaustiveness are preserved exactly (a
// handles guard would break exhaustiveness: cg_stmts has
// no wildcard arm, round-209 lesson).
// ASize on a typed array (kind by element type: flat,
// arrays, strings, three levels; DArrRef by owner-cell
// address) and AAdd/ASize on a subarray at one, two and
// three index levels: index first, then the value/size,
// bounds-checked pair walks, a NIL casilla is the clean
// aadd/asize error, and the DArr3 middle level
// materializes a static literal or copies/moves a
// variable child.
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns cg_expr, cg_i64_tagged; sibling
// modules cg_dbf_scalar_container, cg_value, expr_ty,
// vas. All resolve via super::.
// No return/break/continue in code; 8 closures capture
// only arm parameters and locals.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    cg_dbf_scalar_container, cg_expr, cg_i64_tagged, cg_value,
    expr_ty, vas, CgFrame, CgLocal, Expr, Sig, Stmt, Target, Ty,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_asize_sub(s: &Stmt, env: &mut Vec<CgLocal>, _frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, _flow: &[CgFrame], _slots: &[(usize, u8)], _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::ASize(_, id, e) => {
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            // kind 0: flat (grow NIL). kind 1: arrays (grow the empty
            // child; shrink frees children). kind 2: strings (shrink
            // frees the copies; grow is a clean runtime error here -
            // Harbour grows with NIL, oracle hk13).
            // kind 3: three levels (grow NIL casillas like kind 1;
            // shrink frees each removed DArr2 child with hbc_free2 -
            // their DArr1 children are released by that helper).
            let kind = if v.ty == Ty::DArr2 || v.ty == Ty::DArrRef2 { 1 } else if v.ty == Ty::DArrS { 2 } else if v.ty == Ty::DArr3 { 3 } else { 0 };
            // DArrRef: address of the owner's cell, like AAdd (hk87).
            let aptr = if v.ty == Ty::DArrRef || v.ty == Ty::DArrRef2 { format!("mov -{}(%rbp), %rdi", v.off) } else { format!("lea -{}(%rbp), %rdi", v.off) };
            cg_expr(e, env, sigs, strs, out, target);
            vas::emit_flat(out, &format!("    mov %rax, %rsi\n    mov $16, %edx\n    mov ${}, %ecx\n    {}\n    call hbc_asize\n",
                kind, aptr));
        }
        Stmt::AAddSub(_, id, ie, e) => {
            // AAdd(a[i], x): index FIRST, then the value (probe m7;
            // same order at the middle level, hk67).
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                cg_expr(ie, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie, env, sigs, strs, out, target);
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            if v.ty == Ty::DArr3 {
                // Array element: a static literal materializes as a
                // dynamic child (header + tagged cells, same shape as
                // cg_darr2_literal's inner block); a call result or a
                // variable MOVES in (source nulled right after the
                // load - the move contract of root AAdd, NOT Harbour
                // sharing; D5/D7 registered).
                if let Expr::ArrLit(inner) = e {
                    let m = inner.len();
                    out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
                    out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, 8(%rsp)\n", m));
                    for (p, xe) in inner.iter().enumerate() {
                        cg_expr(xe, env, sigs, strs, out, target);
                        if expr_ty::expr_ty(xe, env, sigs) == Ty::I64 {
                            cg_i64_tagged(out);
                        }
                        if expr_ty::expr_ty(xe, env, sigs) == Ty::Bool {
                            out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                        }
                        out.push_str(&format!("    mov 8(%rsp), %r11\n    mov %rax, {}(%r11)\n    mov %rdx, {}(%r11)\n", p * 16, p * 16 + 8));
                    }
                    out.push_str(&format!("    mov 8(%rsp), %rax\n    mov ${}, %edx\n", m));
                } else if let Expr::Var(src) = e {
                    if let Some(sv) = env.iter().rev().find(|x| x.name == *src).cloned() {
                        if let Ty::Arr(m) = sv.ty {
                            // Static array variable: COPY (hk116;
                            // source keeps its values; D5/D7).
                            out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
                            out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, 8(%rsp)\n", m));
                            for p in 0..m {
                                out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov %rax, %rdx\n    xor %eax, %eax\n", sv.off - 8 * p));
                                out.push_str(&format!("    mov 8(%rsp), %r11\n    mov %rax, {}(%r11)\n    mov %rdx, {}(%r11)\n", p * 16, p * 16 + 8));
                            }
                            out.push_str(&format!("    mov 8(%rsp), %rax\n    mov ${}, %edx\n", m));
                        } else {
                            cg_value::cg_value(e, env, sigs, strs, out, target);
                            if matches!(sv.ty, Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3) {
                                out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", sv.off, sv.off - 8));
                            }
                        }
                    } else {
                        cg_value::cg_value(e, env, sigs, strs, out, target);
                    }
                } else {
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            } else {
            cg_expr(e, env, sigs, strs, out, target);
                cg_dbf_scalar_container::cg_dbf_scalar_container(e,env,sigs,out);
            if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
                cg_i64_tagged(out);
            }
            if expr_ty::expr_ty(e, env, sigs) == Ty::Bool {
                out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            }
            out.push_str("    mov 16(%rsp), %rcx\n");
            out.push_str(&format!("    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", v.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r11, %rdi\n");
            // A NIL casilla (fresh ASize growth) is Harbour's
            // BASE/1123 (hangs headless, oracle n6): clean error.
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_aadd_error\n");
            out.push_str("    mov %rsp, %rdx\n    mov $16, %esi\n    call hbc_aadd\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
            out.push_str("    add $32, %rsp\n");
        }
        Stmt::ASizeSub(_, id, ie, e) => {
            // ASize(a[i], n): index first, then the size (probe m7).
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            cg_expr(ie, env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            cg_expr(e, env, sigs, strs, out, target);
            out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n");
            out.push_str(&format!("    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", v.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r11, %rdi\n");
            // A NIL casilla is Harbour's BASE/2023 (hangs headless,
            // oracle n7): clean error.
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_asize_error\n");
            // DArr3 root: the middle child owns innermost arrays,
            // so its shrink frees them (kind 1); a DArr2 subarray is
            // flat (kind 0).
            let kind = if v.ty == Ty::DArr3 { 1 } else { 0 };
            out.push_str(&format!("    mov %rax, %rsi\n    mov $16, %edx\n    mov ${}, %ecx\n    call hbc_asize\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n", kind));
        }
        Stmt::AAddSub2(_, id, ie, ie2, e) => {
            // AAdd(a[i][j], x): i first, then j, then the value
            // (oracle pr8). Two bounds-checked pair walks; a null
            // child at either level is the clean AAdd error.
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            for iex in [ie, ie2] {
                if expr_ty::expr_ty(iex, env, sigs) == Ty::Dyn {
                    cg_expr(iex, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(iex, env, sigs, strs, out, target);
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            }
            cg_expr(e, env, sigs, strs, out, target);
                cg_dbf_scalar_container::cg_dbf_scalar_container(e,env,sigs,out);
            if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
                cg_i64_tagged(out);
            }
            if expr_ty::expr_ty(e, env, sigs) == Ty::Bool {
                out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            // stack: [value 16][j 16][i 16]
            out.push_str("    mov 32(%rsp), %rcx\n");
            out.push_str(&format!("    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", v.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r11, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_aadd_error\n");
            out.push_str("    mov 16(%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%rdi), %rcx\n    jg 87f\n");
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r10, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_aadd_error\n");
            out.push_str("    mov %rsp, %rdx\n    mov $16, %esi\n    call hbc_aadd\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
            out.push_str("    add $48, %rsp\n");
        }
        Stmt::ASizeSub2(_, id, ie, ie2, e) => {
            // ASize(a[i][j], n): i first, then j, then the size
            // (oracle pr8). Grow zero-fills fresh slots (they read
            // NIL via the Dyn tag, probe pr8); shrink frees.
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            cg_expr(ie, env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            cg_expr(ie2, env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            cg_expr(e, env, sigs, strs, out, target);
            // rax = size; stack: [j 16][i 16]
            out.push_str("    mov 16(%rsp), %rcx\n");
            out.push_str(&format!("    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", v.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r11, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_asize_error\n");
            out.push_str("    mov (%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%rdi), %rcx\n    jg 87f\n");
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r10, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_asize_error\n");
            out.push_str("    mov %rax, %rsi\n    mov $16, %edx\n    xor %ecx, %ecx\n    call hbc_asize\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
            out.push_str("    add $32, %rsp\n");
        }
        Stmt::AAddSub3(_, id, ie, ie2, ie3, e) => {
            // AAdd(a[i][j][k], x): i, then j, then k, then the value
            // (hk108). Three bounds-checked pair walks; a null child
            // at any level is the clean AAdd error.
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            for iex in [ie, ie2, ie3] {
                if expr_ty::expr_ty(iex, env, sigs) == Ty::Dyn {
                    cg_expr(iex, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(iex, env, sigs, strs, out, target);
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            }
            cg_expr(e, env, sigs, strs, out, target);
                cg_dbf_scalar_container::cg_dbf_scalar_container(e,env,sigs,out);
            if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
                cg_i64_tagged(out);
            }
            if expr_ty::expr_ty(e, env, sigs) == Ty::Bool {
                out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            // stack: [value 16][k 16][j 16][i 16]
            out.push_str("    mov 48(%rsp), %rcx\n");
            out.push_str(&format!("    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", v.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r11, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_aadd_error\n");
            out.push_str("    mov 32(%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%rdi), %rcx\n    jg 87f\n");
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r10, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_aadd_error\n");
            out.push_str("    mov 16(%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%rdi), %rcx\n    jg 87f\n");
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r10, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_aadd_error\n");
            out.push_str("    mov %rsp, %rdx\n    mov $16, %esi\n    call hbc_aadd\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
            out.push_str("    add $64, %rsp\n");
        }
        Stmt::ASizeSub3(_, id, ie, ie2, ie3, e) => {
            // ASize(a[i][j][k], n): i, then j, then k, then the size
            // (hk105). Grow zero-fills fresh slots; shrink frees.
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            cg_expr(ie, env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            cg_expr(ie2, env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            cg_expr(ie3, env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            cg_expr(e, env, sigs, strs, out, target);
            // rax = size; stack: [k 16][j 16][i 16]
            out.push_str("    mov 32(%rsp), %rcx\n");
            out.push_str(&format!("    cmp $1, %rcx\n    jl 87f\n    cmp -{}(%rbp), %rcx\n    jg 87f\n", v.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r11, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_asize_error\n");
            out.push_str("    mov 16(%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%rdi), %rcx\n    jg 87f\n");
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r10, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_asize_error\n");
            out.push_str("    mov (%rsp), %rcx\n    cmp $1, %rcx\n    jl 87f\n    cmp 8(%rdi), %rcx\n    jg 87f\n");
            out.push_str("    mov %rcx, %rdi\n    dec %rdi\n    shl $4, %rdi\n    add %r10, %rdi\n");
            out.push_str("    mov (%rdi), %r10\n    test %r10, %r10\n    jz hbc_asize_error\n");
            out.push_str("    mov %rax, %rsi\n    mov $16, %edx\n    xor %ecx, %ecx\n    call hbc_asize\n    jmp 88f\n87:\n    call hbc_bound_error\n88:\n");
            out.push_str("    add $48, %rsp\n");
        }
        _ => unreachable!("cg_stmt_asize_sub: only ASize/AAddSub/ASizeSub family reaches here"),
    }
}
