// cg_stmt_aadd, extracted from hbc.rs in round 233
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-232: the code moved verbatim, modulo a
// four-space dedent of the 128 arm lines (the match sits
// one level shallower here) and the single
// continue-to-return rewrite below. The span has no
// blank lines and no multiline-string continuations.
// The inverse check in move233.py re-indents, maps the
// return back to continue and compares 0 lines
// different, before writing hbc.rs.
// Fourteenth arm extraction from cg_stmts, the
// statement dispatcher (1022 lines after round 232).
// The AAdd arm (128 lines, one arm, no guard) moved
// alone, preferred over SendStmt..Local (356 lines, 7
// continues, stmts/si lookahead parameters) and Assign
// (504 lines, 19 continues) as the smallest separable
// run left inline. A single replacement arm where AAdd
// stood; match order and exhaustiveness are preserved
// exactly (a handles guard would break exhaustiveness:
// cg_stmts has no wildcard arm, round-209 lesson).
// CONTINUE EQUIVALENCE, re-verified for this arm: the
// only code continue is at the end of the mutable-AView
// branch. In cg_stmts the match is the last statement
// of the for-loop body (nothing follows it in the
// iteration; the overflow entry is closed at the top
// of the next iteration via the open flag, which this
// arm never touches - no `open` reference in the span),
// so continue there is exactly "arm finished", which
// is return from this dispatcher. Both also skip the
// DArrU pinning block at the arm tail identically.
// That one token is rewritten continue->return. No
// break and no other return in code.
// The arm appends one element: mutable AView (tag-8
// guard, hbc_aadd on the borrowed root); Dyn shared
// (sarr) root via hbc_sarr_aadd with aux-stack
// screening; string element (rodata copied, owned
// moved and source nulled, {tag 2, ptr} pair); nested
// dynamic array (literal materialized, dynamic var
// moved and nulled, static array var copied cell by
// cell); scalar element tagged into the {tag, payload}
// pair (i64/bool/date tags, borrowed-Dyn boundary
// clone, dbf scalar container). Borrowed-middle
// DArrRef/DArrRef2 feed the child cell address to
// hbc_aadd so growth reallocates through the owner.
// The tail replicates the checker pinning of an
// unpinned DArrU (to DArr2/DArrS/DArr by element type).
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns cg_data_value, cg_expr, cg_i64_tagged,
// cg_sarr_root, fresh_lbl, is_sarr; sibling modules
// cg_dbf_scalar_container, cg_dyn_clone_if_str,
// cg_value, dyn_expr_owned, expr_ty, optional_empty,
// shared_local, timestamp, vas. All resolve via super::.
// Closures capture only arm parameters and locals
// (env lookups by name). NAME SHARING: module and fn
// share the name, so the replacement arm qualifies to
// the module path (round-200 precedent).

use super::{
    cg_data_value, cg_dbf_scalar_container,
    cg_dyn_clone_if_str, cg_expr, cg_i64_tagged,
    cg_sarr_root, cg_value, dyn_expr_owned, expr_ty,
    fresh_lbl, is_sarr, optional_empty, shared_local,
    timestamp, vas, CgFrame, CgLocal, Expr, Sig, Stmt,
    Target, Ty,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_aadd(s: &Stmt, env: &mut Vec<CgLocal>, _frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, _flow: &[CgFrame], _slots: &[(usize, u8)], _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::AAdd(_, id, e) => {
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            // A1: an exclusive local object array owns one reference per cell.
            // hbc_oarr_append retains the input; drop the temporary owner
            // after success, but never release a borrowed expression here.
            let object_ci = if let Ty::DArrObj(ci) = v.ty { Some(ci) }
                else if v.ty == Ty::DArrU {
                    if let Ty::Obj(ci) = expr_ty::expr_ty(e, env, sigs) { Some(ci) } else { None }
                } else { None };
            if let Some(ci) = object_ci {
                let fresh = super::obj_fresh::obj_fresh(e, env, sigs);
                cg_value::cg_value(e, env, sigs, strs, out, target);
                out.push_str(&format!("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rsi\n    lea -{}(%rbp), %rdi\n    call hbc_oarr_append\n", v.off));
                let k = fresh_lbl();
                out.push_str(&format!("    test %eax, %eax\n    jne .Loarrappend_ok{k}\n    add $16, %rsp\n    call hbc_type_error\n.Loarrappend_ok{k}:\n"));
                if fresh { out.push_str("    mov (%rsp), %rdi\n    call hrobj_release\n"); }
                out.push_str("    add $16, %rsp\n");
                if v.ty == Ty::DArrU {
                    env.iter_mut().rev().find(|x| x.name == *id).expect("checked").ty = Ty::DArrObj(ci);
                }
                return;
            }
            if v.ty==Ty::AView && optional_empty::mutable_current(){
                cg_expr(e,env,sigs,strs,out,target);
                if expr_ty::expr_ty(e,env,sigs)==Ty::I64{cg_i64_tagged(out);}
                if expr_ty::expr_ty(e,env,sigs)==Ty::Bool{out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");}
                out.push_str(&format!("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov -{}(%rbp), %rdi\n    cmpq $8, (%rdi)\n    jne hbc_type_error\n    mov 8(%rdi), %rdi\n    mov %rsp, %rdx\n    mov $16, %esi\n    call hbc_aadd\n    add $16, %rsp\n",v.off));return;
            }
            if v.ty == Ty::Dyn && is_sarr(id) {
                // S4 shared module array: value first (tagged; a
                // string cloned to owned tag-4, a borrowed Dyn
                // boundary-cloned, a tag-16 array value stored as a
                // REFERENCE - `AAdd(a, a)` builds a cycle, p22),
                // then the root's tag-16 guard and the append.
                cg_data_value(e,env,sigs,strs,out,target);
                shared_local::screen_value(out);
                let k=fresh_lbl();
                if shared_local::active(){out.push_str(&format!("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 16(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lsaaguard{k}\n    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_aux_push\n    movq $1, 16(%rsp)\n.Lsaaguard{k}:\n"));}
                cg_sarr_root(id, v.off, "%rdi", out);
                if shared_local::active(){out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n");}
                out.push_str("    call hbc_sarr_aadd\n");
                if shared_local::active(){out.push_str(&format!("    cmpq $0, 16(%rsp)\n    je .Lsaapop{k}\n    call hbc_aux_pop\n.Lsaapop{k}:\n    add $32, %rsp\n"));}
            } else {
            let vt = expr_ty::expr_ty(e, env, sigs);
            let descriptor=super::mixed_row_cg(e,env,sigs);
            // DArrRef (borrowed middle array): the slot holds the child
            // cell's ADDRESS - feed THAT to hbc_aadd exactly like the
            // middle arm does, so growth reallocates through the
            // owner's cell (oracle hk78).
            let aptr = if v.ty == Ty::DArrRef || v.ty == Ty::DArrRef2 { format!("mov -{}(%rbp), %rdi", v.off) } else { format!("lea -{}(%rbp), %rdi", v.off) };
            if timestamp::flat_mixed() && v.ty==Ty::DArr && matches!(vt,Ty::Str|Ty::StrOwn){
                cg_data_value(e,env,sigs,strs,out,target);
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                vas::emit_flat(out,&format!("    mov %rsp, %rdx\n    mov $16, %esi\n    {}\n    call hbc_aadd\n    add $16, %rsp\n",aptr));
            }else if v.ty == Ty::DArrS || (v.ty == Ty::DArrU && matches!(vt, Ty::Str | Ty::StrOwn)) {
                // String element: a rodata value is copied (the array
                // owns the copy); an owned value moves in (its source
                // slot is nulled). The appended pair is {tag 2, ptr}.
                cg_value::cg_value(e, env, sigs, strs, out, target);
                if vt == Ty::Str {
                    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                }
                if let Expr::Var(src) = e {
                    if let Some(sv) = env.iter().rev().find(|x| x.name == *src && x.ty == Ty::StrOwn) {
                        out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", sv.off, sv.off - 8));
                    }
                }
                out.push_str("    mov %rax, %r11\n    sub $16, %rsp\n    movq $2, (%rsp)\n    mov %r11, 8(%rsp)\n");
                out.push_str(&format!("    mov %rsp, %rdx\n    mov $16, %esi\n    {}\n    call hbc_aadd\n    add $16, %rsp\n", aptr));
            } else if v.ty == Ty::DArr2 || v.ty == Ty::DArrRef2 || (v.ty == Ty::DArrU && (descriptor || matches!(vt, Ty::DArr | Ty::DArrU))) {
                // Insert a dynamic array: the value MOVES into the
                // parent (null the source right after the load). A
                // static literal materializes as a dynamic child
                // (header + tagged cells, the same shape as the
                // middle arm's materialization - oracle hk94).
                if let Expr::ArrLit(inner) = e {
                    let m = inner.len();
                    out.push_str("    sub $16, %rsp\n");
                    out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
                    out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, (%rsp)\n", m));
                    for (p, xe) in inner.iter().enumerate() {
                        super::cg_darr2_literal::emit_cell(xe,env,sigs,strs,out,target);
                        if expr_ty::expr_ty(xe, env, sigs) == Ty::I64 {
                            cg_i64_tagged(out);
                        }
                        if expr_ty::expr_ty(xe, env, sigs) == Ty::Bool {
                            out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                        }
                        out.push_str(&format!("    mov (%rsp), %r11\n    mov %rax, {}(%r11)\n    mov %rdx, {}(%r11)\n", p * 16, p * 16 + 8));
                    }
                    out.push_str(&format!("    mov (%rsp), %rax\n    mov ${}, %edx\n    add $16, %rsp\n", m));
                } else if let Expr::Var(src) = e {
                    if let Some(sv) = env.iter().rev().find(|x| x.name == *src).cloned() {
                        if let Ty::Arr(m) = sv.ty {
                            // Static array VARIABLE: COPY its cells
                            // into a fresh dynamic child (the static
                            // source keeps its values - the copy
                            // contract of 33l/33m; Harbour SHARES,
                            // hk116, registered D5/D7 difference).
                            out.push_str("    sub $16, %rsp\n");
                            out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
                            out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, (%rsp)\n", m));
                            for p in 0..m {
                                out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov %rax, %rdx\n    xor %eax, %eax\n", sv.off - 8 * p));
                                out.push_str(&format!("    mov (%rsp), %r11\n    mov %rax, {}(%r11)\n    mov %rdx, {}(%r11)\n", p * 16, p * 16 + 8));
                            }
                            out.push_str(&format!("    mov (%rsp), %rax\n    mov ${}, %edx\n    add $16, %rsp\n", m));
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
                out.push_str(&format!("    mov %rsp, %rdx\n    mov $16, %esi\n    {}\n    call hbc_aadd\n    add $16, %rsp\n", aptr));
            } else {
                // Scalar element: tag it into the {tag, payload} pair
                // (i64 -> {0, v}, NIL/Dyn -> copied pair).
                cg_expr(e, env, sigs, strs, out, target);
                cg_dbf_scalar_container::cg_dbf_scalar_container(e,env,sigs,out);
                // Boundary clone for a borrowed Dyn value: floats AND
                // strings (tag 2/4) - the appended cell must own an
                // exclusive copy (the flat destructor frees tag 4).
                if expr_ty::expr_ty(e,env,sigs)==Ty::Dyn && !dyn_expr_owned::dyn_expr_owned(e) {cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);}
                if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
                    cg_i64_tagged(out);
                }
                if expr_ty::expr_ty(e, env, sigs) == Ty::Bool {
                    out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                }
                // Date is a non-owning scalar cell, not a heap pointer.
                if expr_ty::expr_ty(e,env,sigs)==Ty::Date {out.push_str("    mov %rax, %rdx\n    mov $11, %eax\n");}
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                vas::emit_flat(out, &format!("    mov %rsp, %rdx\n    mov $16, %esi\n    {}\n    call hbc_aadd\n    add $16, %rsp\n", aptr));
            }
            // Replicate the checker's pinning of `{}`.
            if let Some(x) = env.iter_mut().find(|x| x.name == *id) {
                if x.ty == Ty::DArrU {
                    x.ty = if descriptor || matches!(vt, Ty::DArr | Ty::DArrU) { Ty::DArr2 } else if matches!(vt, Ty::Str | Ty::StrOwn) { Ty::DArrS } else { Ty::DArr };
                }
            }
            }
        }
        _ => unreachable!("cg_stmt_aadd: only AAdd reaches here"),
    }
}
