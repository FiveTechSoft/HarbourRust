// cg_stmt_assign, extracted from hbc.rs in round 235
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-234: the code moved verbatim, modulo a
// four-space dedent of the arm lines (the match sits
// one level shallower here), the nineteen
// continue-to-return rewrites below, and the 40
// multiline-string continuation lines in the object
// FOR EACH RefDyn block, which keep their exact bytes
// (their leading spaces are string content, i.e.
// emitted assembler). The span has 3 blank lines,
// kept as-is. The inverse check in move235.py
// re-indents, maps the returns back to continues and
// compares 0 lines different, before writing hbc.rs.
// Sixteenth arm extraction from cg_stmts, the
// statement dispatcher (540 lines after round 234).
// The Assign arm (504 lines, one arm, no guard) moved
// alone; it was the last large inline arm of cg_stmts.
// A single replacement arm where Assign stood, order
// preserved; match order and exhaustiveness are
// preserved exactly (a handles guard would break
// exhaustiveness: cg_stmts has no wildcard arm,
// round-209 lesson). Signature is the standard
// dispatcher one; frame/fname/label/flow/slots/
// dyn_names/byref_names are unused by the arm (the
// `label` hits are a shadowing local) and underscored.
// CONTINUE EQUIVALENCE, re-verified for each of the 19
// code continues (module-static object store, memvar
// put, shared-array rebuild, FOR EACH RefDyn
// array-literal write, FOR EACH RefDyn scalar write,
// persistent RefDyn store, i64 store, string grow,
// f64 store, RefI64 store, RefStrOwn self-assign,
// RefStrOwn store, object NIL, object share,
// object-into-Dyn, hash-literal reassign, NumLocal
// store, Dyn array-literal store, Dyn self-assign):
// in cg_stmts the match is the last statement of the
// for-loop body (nothing follows it in the iteration;
// the overflow entry is closed at the top of the next
// iteration via the open flag, which this arm never
// touches - no `open` reference in the span), so
// continue there is exactly "arm finished", which is
// return from this dispatcher. Each continue also
// skips the same arm tail under both shapes (the
// generic type match and the DArrU pinning block are
// reached only by falling through, identically). The
// Dyn self-assign continue sits inside the nested
// type match; return skips only the closing braces
// after it, as continue did. Those 19 tokens are
// rewritten continue->return. No break and no other
// return in code. Braces 225/225.
// The arm stores an assignment by destination class:
// module-static object casilla (retain fresh-checked,
// release old), memvar put, shared-array rebuild via
// descriptor (canonical .data casilla updated for a
// module binding), object FOR EACH RefDyn write
// through the frame slot (array-literal payload or
// scalar normalized to an owned Dyn pair, old payload
// freed by tag), persistent RefDyn store, then the
// typed local stores: i64 (incl. i64-meta RefI64),
// move-LHS string grow, f64 with decimal metadata
// (module-static aware), RefI64/RefStrOwn through the
// borrow pointer (self-assign no-op, old freed after
// the RHS exists), object NIL/share and object into
// Dyn (tag 13), hash-literal reassign, NumLocal, Dyn
// array-literal (tag 8), and the generic type match
// (NumLocal/f64/array value, then bool/i64/block/
// date, DBF string into StrOwn, Dyn into i64, Dyn
// clone-on-borrow with self-assign no-op and tag-8
// fence, rodata/owned string into Dyn or StrOwn,
// array/hash move with old-value free by current slot
// type and DArrU pinning replicated).
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns arena_routed, cg_expr, cg_f64_load,
// cg_i64_tagged, cg_memvar_put, cg_num,
// emit_sarr_desc, expr_has_call, expr_mentions,
// fresh_lbl, i64_meta_ref, is_sarr; sibling modules
// cg_array_value, cg_darrdyn_literal,
// cg_dbf_scalar_container, cg_dyn_clone_if_str,
// cg_dyn_free_old, cg_dyn_stack_release,
// cg_persistent_store, cg_value, dyn_expr_owned,
// expr_ty, method_results, module_static, obj_fresh,
// vas; thread-locals CG_ARENA_ROOT, CLASSES, CUR_FN,
// FE_FRAME_REFDYN. All resolve via super::; the
// thread-locals stay defined in hbc.rs (shared, not
// moved). Closures capture only arm parameters and
// locals (env lookups by name, thread-local cells).
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    arena_routed, cg_array_value, cg_darrdyn_literal,
    cg_dbf_scalar_container, cg_dyn_clone_if_str,
    cg_dyn_free_old, cg_dyn_stack_release, cg_expr,
    cg_f64_load, cg_i64_tagged, cg_memvar_put, cg_num,
    cg_persistent_store, cg_value, dyn_expr_owned,
    emit_sarr_desc, expr_has_call, expr_mentions,
    expr_ty, fresh_lbl, i64_meta_ref, is_sarr,
    method_results, module_static, obj_fresh, vas,
    CgFrame, CgLocal, Expr, Sig, Stmt, Target, Ty,
    CG_ARENA_ROOT, CLASSES, CUR_FN, FE_FRAME_REFDYN,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_assign(s: &Stmt, env: &mut Vec<CgLocal>, _frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, _flow: &[CgFrame], _slots: &[(usize, u8)], _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::Assign(_, id, e) => {
            if module_static::object(id).is_some() && module_static::is_module_binding(id) {
                let label=module_static::storage(&CUR_FN.with(|c|c.borrow().clone()),id);
                if matches!(e,Expr::Nil){out.push_str("    xor %eax, %eax\n");}
                else {
                    cg_value::cg_value(e,env,sigs,strs,out,target);
                    if !obj_fresh::obj_fresh(e,env,sigs){out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    call hrobj_retain\n    mov (%rsp), %rax\n    add $16, %rsp\n");}
                }
                out.push_str(&format!("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov {}(%rip), %rdi\n    call hrobj_release\n    mov (%rsp), %rax\n    add $16, %rsp\n    mov %rax, {}(%rip)\n",label,label));
                return;
            }

            if env.iter().rev().any(|v|v.name==*id&&v.off==0){cg_memvar_put(id,e,env,sigs,strs,out,target);return;}
            if matches!(e, Expr::ArrLit(..) | Expr::DArrNew) && is_sarr(id) {
                // S4 rebuild: fresh descriptor-built object replaces
                // the slot's tag-16 reference; the old object belongs
                // to the registry (aliases keep it alive), so the
                // slot is overwritten with no release.
                let v = env.iter().rev().find(|v| v.name == *id).expect("checked").clone();
                let desc = emit_sarr_desc(out, strs, e);
                out.push_str(&format!("    lea {}(%rip), %rdi\n    call hbc_sarr_build\n    movq $16, -{}(%rbp)\n    mov %rax, -{}(%rbp)\n", desc, v.off, v.off - 8));
                // The module static's canonical casilla is the shared
                // .data label: a rebuild inside a callee must be
                // visible in every frame (probe p17). A local alias
                // holds its own reference and only its slot changes.
                if module_static::is_module_binding(id) {
                    let owner = CUR_FN.with(|c| c.borrow().clone());
                    let label = module_static::storage(&owner, id);
                    out.push_str(&format!("    movq $16, {}(%rip)\n    mov %rax, {}+8(%rip)\n", label, label));
                }
                return;
            }
            if let Some(v)=env.iter().rev().find(|v|v.name==*id && v.ty==Ty::RefDyn) {
                if FE_FRAME_REFDYN.with(|s| s.borrow().contains(id)) {
                    // Object FOR EACH (S12a): the pointee is an
                    // ordinary frame Dyn slot (the hidden loop
                    // variable). Dyn-to-Dyn write through the
                    // pointer: the RHS normalizes to an owned Dyn
                    // pair by its type (clone a borrowed value,
                    // strcpy a string, tag scalars), the old pointee
                    // payload is freed, then stored. Shapes without
                    // a frame-slot form in this increment (dates,
                    // floats, blocks, objects, array copies) hit the
                    // named type error, as a Dyn-to-Dyn array copy
                    // does.
                    if matches!(e, Expr::ArrLit(es) if !es.is_empty() && es.iter().all(|x| matches!(x, Expr::Int(_) | Expr::Str(_) | Expr::Nil | Expr::Log(_)))) {
                        // S12b: an all-scalar-literal array payload
                        // becomes an owned Dyn-cell array (tag 8), the
                        // same form a bare local's `x := {..}` takes
                        // (ains P2). Indexed reads and writes on the
                        // loop variable and through the by-ref
                        // parameter then use the ordinary Dyn-cell
                        // machinery (own probe p6 vs oracle).
                        cg_darrdyn_literal::cg_darrdyn_literal(match e { Expr::ArrLit(es) => es, _ => unreachable!() }, strs, out);
                        out.push_str("    mov %rax, %rdx
    mov $8, %eax
");
                        out.push_str("    sub $16, %rsp
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
");
                        out.push_str(&format!("    mov -{}(%rbp), %r11
    mov (%r11), %rax
    mov 8(%r11), %rdx
    call hbc_float_release
", v.off));
                        let kw2 = fresh_lbl();
                        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%r11)@HBC_TAG_END@
    jne .Lfrqa{}
    mov 8(%r11), %rdi
    test %rdi, %rdi
    je .Lfrqz{}
    call hbc_freestr
    jmp .Lfrqz{}
.Lfrqa{}:
    @HBC_TAG_KIND@cmpq $8, (%r11)@HBC_TAG_END@
    jne .Lfrqb{}
    mov 8(%r11), %rdi
    test %rdi, %rdi
    je .Lfrqz{}
    mov -8(%rdi), %rsi
    call hbc_dfree
    jmp .Lfrqz{}
.Lfrqb{}:
", kw2, kw2, kw2, kw2, kw2, kw2, kw2, kw2));
                        if CLASSES.with(|c| !c.borrow().is_empty()) {
                            out.push_str(&format!("    @HBC_TAG_KIND@cmpq $13, (%r11)@HBC_TAG_END@
    jne .Lfrqz{}
    mov 8(%r11), %rdi
    test %rdi, %rdi
    je .Lfrqz{}
    call hrobj_release
.Lfrqz{}:
", kw2, kw2, kw2));
                        } else {
                            out.push_str(&format!(".Lfrqz{}:
", kw2));
                        }
                        out.push_str("    mov (%rsp), %rax
    mov 8(%rsp), %rdx
    add $16, %rsp
");
                        out.push_str(&format!("    mov -{}(%rbp), %r11
    mov %rax, (%r11)
    mov %rdx, 8(%r11)
", v.off));
                        return;
                    }
                    let rt = expr_ty::expr_ty(e, env, sigs);
                    match rt {
                        Ty::Dyn => {
                            cg_expr(e, env, sigs, strs, out, target);
                            if !dyn_expr_owned::dyn_expr_owned(e) {
                                // A borrowed object (tag 13) must be
                                // retained before it is stored: the
                                // old-value release and the loop's
                                // end both drop one reference.
                                if CLASSES.with(|c| !c.borrow().is_empty()) && !method_results::active() {
                                    let kr = fresh_lbl();
                                    out.push_str(&format!("    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    jne .Lfrobj{}\n    mov %rdx, %rdi\n    call hrobj_retain\n.Lfrobj{}:\n", kr, kr));
                                }
                                cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
                                let ksh = fresh_lbl();
                                out.push_str(&format!("    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je .Lfrsarr{}\n    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je hbc_type_error\n.Lfrsarr{}:\n", ksh, ksh));
                            }
                        }
                        Ty::Str => {
                            cg_value::cg_value(e, env, sigs, strs, out, target);
                            out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n");
                        }
                        Ty::StrOwn if matches!(e, Expr::Var(_)) => {
                            cg_value::cg_value(e, env, sigs, strs, out, target);
                            out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n");
                        }
                        Ty::StrOwn => {
                            cg_value::cg_value(e, env, sigs, strs, out, target);
                            out.push_str("    mov %rax, %rdx\n    mov $4, %eax\n");
                        }
                        Ty::I64 => {
                            cg_expr(e, env, sigs, strs, out, target);
                            out.push_str("    mov %rax, %rdx\n    xor %eax, %eax\n");
                        }
                        Ty::Bool => {
                            cg_expr(e, env, sigs, strs, out, target);
                            out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                        }
                        Ty::F64 => {
                            cg_f64_load(e, env, sigs, strs, out, target);
                            out.push_str("    mov %rdi, %rsi\n    movq %xmm0, %rdi\n    call hbc_float_new\n");
                        }
                        Ty::Dyn if false => unreachable!(),
                        _ => {
                            out.push_str("    call hbc_type_error\n");
                        }
                    }
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov (%r11), %rax\n    mov 8(%r11), %rdx\n    call hbc_float_release\n", v.off));
                    let kw = fresh_lbl();
                    if CLASSES.with(|c| !c.borrow().is_empty()) {
                        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%r11)@HBC_TAG_END@\n    jne .Lfrwa{}\n    mov 8(%r11), %rdi\n    test %rdi, %rdi\n    je .Lfrwz{}\n    call hbc_freestr\n    jmp .Lfrwz{}\n.Lfrwa{}:\n    @HBC_TAG_KIND@cmpq $13, (%r11)@HBC_TAG_END@\n    jne .Lfrwb{}\n    mov 8(%r11), %rdi\n    test %rdi, %rdi\n    je .Lfrwz{}\n    call hrobj_release\n    jmp .Lfrwz{}\n.Lfrwb{}:\n    @HBC_TAG_KIND@cmpq $8, (%r11)@HBC_TAG_END@\n    jne .Lfrwz{}\n    mov 8(%r11), %rdi\n    test %rdi, %rdi\n    je .Lfrwz{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n.Lfrwz{}:\n", kw, kw, kw, kw, kw, kw, kw, kw, kw, kw, kw));
                    } else {
                        out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, (%r11)@HBC_TAG_END@\n    jne .Lfrwa{}\n    mov 8(%r11), %rdi\n    test %rdi, %rdi\n    je .Lfrwz{}\n    call hbc_freestr\n    jmp .Lfrwz{}\n.Lfrwa{}:\n    @HBC_TAG_KIND@cmpq $8, (%r11)@HBC_TAG_END@\n    jne .Lfrwz{}\n    mov 8(%r11), %rdi\n    test %rdi, %rdi\n    je .Lfrwz{}\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n.Lfrwz{}:\n", kw, kw, kw, kw, kw, kw, kw));
                    }
                    out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov %rax, (%r11)\n    mov %rdx, 8(%r11)\n", v.off));
                    return;
                }
                cg_persistent_store::cg_persistent_store(v,e,env,sigs,strs,out,target);return;
            }

            let t = expr_ty::expr_ty(e, env, sigs);
            let l = env.iter().find(|v| v.name == *id).expect("analysis checked the local exists");
            let off = l.off;
            let lty = l.ty;
            if t==Ty::I64 && (lty==Ty::I64 || (lty==Ty::RefI64 && i64_meta_ref(l))) {
                cg_value::cg_value(e,env,sigs,strs,out,target);
                if lty==Ty::I64 {out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",off,off-8));}
                else {out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov %rax, (%r11)\n    mov %rdx, 8(%r11)\n",off));}
                return;
            }
            // Move-LHS string grow (amortized append, measured by the
            // peak-RSS gate): `s := s + rhs`
            // on a plain owned local appends through hbc_strgrow - in
            // place when the capacity header allows, doubling otherwise.
            // Only when the RHS cannot alias the destination buffer
            // (expr_mentions guard); every other shape keeps hbc_strcat.
            if lty == Ty::StrOwn {
                if let Expr::Bin('+', a, b) = e {
                    if matches!(**a, Expr::Var(ref v) if *v == *id) && matches!(expr_ty::expr_ty(b,env,sigs),Ty::Str|Ty::StrOwn) && !expr_mentions(b, id) && !expr_has_call(b) {
                        cg_value::cg_value(b, env, sigs, strs, out, target);
                        out.push_str(&format!("    mov %rax, %rsi\n    mov -{}(%rbp), %rdi\n    call hbc_strgrow\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off, off - 8));
                        return;
                    }
                }
            }
            if lty == Ty::F64 {
                // Reassignment REPLACES both slots (value and decimal
                // metadata are dynamic): `a := 1.50` then `a := .123`
                // reprints with the new precision.
                cg_f64_load(e, env, sigs, strs, out, target);
                if module_static::current(id)==Some(Ty::F64) {
                    let label=module_static::storage(&CUR_FN.with(|c|c.borrow().clone()),id);
                    out.push_str(&format!("    movsd %xmm0, {}(%rip)\n    mov %rdi, {}+8(%rip)\n",label,label));
                } else {
                    out.push_str(&format!("    movsd %xmm0, -{}(%rbp)\n    mov %rdi, -{}(%rbp)\n", off, off - 8));
                }
                return;
            }
            if lty == Ty::RefI64 {
                // @-borrowed scalar (hk216): store THROUGH the pointer
                // into the owner's slot.
                cg_value::cg_value(e, env, sigs, strs, out, target);
                out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov %rax, (%r11)\n", off));
                return;
            }
            if lty == Ty::RefStrOwn {
                // @-borrowed owned string (hk218). Literal self-
                // assignment `p := p` is a no-op (Harbour-compatible);
                // every other shape was checked to deliver a fresh or
                // moved value, never the borrow itself.
                if let Expr::Var(src) = e { if src == id { return; } }
                cg_value::cg_value(e, env, sigs, strs, out, target);
                if expr_ty::expr_ty(e, env, sigs) == Ty::Str || module_static::string_value(e) {
                    // rodata or persistent RHS: the owner's slot must own a copy.
                    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                }
                if let Expr::Var(src) = e {
                    if let Some(sv) = env.iter().rev().find(|x| x.name == *src && matches!(x.ty, Ty::Str | Ty::StrOwn)) {
                        // the source moved in: null its slot (one owner)
                        out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", sv.off, sv.off - 8));
                    }
                }
                // Free the owner's OLD value through the pointer - only
                // after the RHS fully exists - then store (main's UAF
                // rule: preserve RHS before releasing the old value).
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                out.push_str(&format!("    mov -{}(%rbp), %r11\n", off));
                out.push_str("    mov (%r11), %rdi\n    test %rdi, %rdi\n    je 86f\n    call hbc_freestr\n86:\n");
                out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov -{}(%rbp), %r11\n    mov %rax, (%r11)\n    mov %rdx, 8(%r11)\n", off));
                return;
            }
            if matches!(lty, Ty::Obj(_)) && matches!(e, Expr::Nil) {
                // `o := NIL`: release the reference, store null.
                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    call hrobj_release\n86:\n", off));
                out.push_str(&format!("    movq $0, -{}(%rbp)\n", off));
                return;
            }
            if matches!(lty, Ty::Obj(_)) && matches!(t, Ty::Obj(_)) {
                // Sharing assignment: retain the NEW reference first,
                // then release the old one (`o := o` survives).
                cg_value::cg_value(e, env, sigs, strs, out, target);
                if obj_fresh::obj_fresh(e, env, sigs) {
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                } else {
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    call hrobj_retain\n");
                }
                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    call hrobj_release\n86:\n", off));
                out.push_str(&format!("    mov (%rsp), %rax\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n", off));
                return;
            }
            if lty == Ty::Dyn && matches!(t, Ty::Obj(_)) {
                // Object into a Dyn slot: tag 13, retain (the slot
                // becomes an owner), then release the old slot value.
                cg_value::cg_value(e, env, sigs, strs, out, target);
                if obj_fresh::obj_fresh(e, env, sigs) {
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                } else {
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    call hrobj_retain\n");
                }
                out.push_str("    mov (%rsp), %rdx\n    mov %rdx, 8(%rsp)\n    movq $13, (%rsp)\n");
                cg_dyn_free_old::cg_dyn_free_old(out, off);
                out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                return;
            }
            if t == Ty::Hash {
                if let Expr::HashLit(ps) = e {
                    // Reassign from a literal: the old value goes first
                    // (live len, never capacity), the slot is zeroed,
                    // then the pairs are inserted in source order.
                    out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 87f\n    mov -{}(%rbp), %rsi\n    call hbc_hfree\n87:\n", off, off - 8));
                    out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", off, off - 8));
                    for (k, v) in ps {
                        cg_value::cg_value(k, env, sigs, strs, out, target);
                        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                        cg_value::cg_value(v, env, sigs, strs, out, target);
                cg_dbf_scalar_container::cg_dbf_scalar_container(v,env,sigs,out);
                        if matches!(v,Expr::Str(_)) { out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n"); }
                        if expr_ty::expr_ty(v, env, sigs) == Ty::I64 {
                            cg_i64_tagged(out);
                        }
                        if expr_ty::expr_ty(v, env, sigs) == Ty::Bool {
                            out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                        }
                        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                        out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    mov %rsp, %rcx\n    call hbc_hput\n", off));
                        if (expr_ty::expr_ty(v,env,sigs)==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(v)) || matches!(v,Expr::Str(_)) { cg_dyn_stack_release::cg_dyn_stack_release(out,0,false); }
                        out.push_str("    add $32, %rsp\n");
                    }
                    return;
                }
            }

            if lty==Ty::NumLocal {
                cg_num(e,env,sigs,strs,out,target);
                out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",off,off-8));return;
            }
            // ains P2 stage 1: an all-scalar-literal array literal
            // into a Dyn slot (bare LOCAL) builds an OWNED Dyn-cell
            // array (checker guarantees the literal-only shape) and
            // installs it under tag 8; the old slot value is released
            // only after the new buffer fully exists.
            if lty == Ty::Dyn {
                if let Expr::ArrLit(es) = e {
                    cg_darrdyn_literal::cg_darrdyn_literal(es, strs, out);
                    out.push_str("    mov %rax, %rdx\n    mov $8, %eax\n");
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    cg_dyn_free_old::cg_dyn_free_old(out, off);
                    out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                    return;
                }
            }
            match t {
                Ty::NumLocal => {
                    cg_num(e,env,sigs,strs,out,target);
                    out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",off,off-8));
                }
                Ty::F64 if lty == Ty::Dyn => {
                    cg_f64_load(e,env,sigs,strs,out,target);
                    out.push_str("    mov %rdi, %rsi\n    movq %xmm0, %rdi\n    call hbc_float_new\n    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    cg_dyn_free_old::cg_dyn_free_old(out,off);
                    out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",off,off-8));
                }
                Ty::F64 => {
                    // Two dynamic slots: value + decimal metadata
                    // (reassignment replaces both; copies carry both).
                    cg_f64_load(e, env, sigs, strs, out, target);
                    out.push_str(&format!("    movsd %xmm0, -{}(%rbp)\n    mov %rdi, -{}(%rbp)\n", off, off - 8));
                }
                Ty::Arr(_) => cg_array_value::cg_array_value(e, off, env, sigs, strs, out, target),
                _ => {
                    // I2: eligible StrOwn reassignment routes the root
                    // allocation (concat arm takes the flag).
                    let arena_stmt = lty == Ty::StrOwn && t == Ty::StrOwn && arena_routed(id);
                    if arena_stmt { CG_ARENA_ROOT.with(|c| c.set(true)); }
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    if module_static::string_value(e) { out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n"); }
                    if arena_stmt { CG_ARENA_ROOT.with(|c| c.set(false)); }
                    // Null a moved-out DArr source AFTER the RHS was
                    // fully evaluated (parent rule: move transfers; the
                    // old slot must not free what it no longer owns).
                    if let Expr::Var(src) = e {
                        if let Some(sv) = env.iter().rev().find(|x| x.name == *src && matches!(x.ty, Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::StrOwn | Ty::Hash | Ty::DArrDyn)) {
                            out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", sv.off, sv.off - 8));
                        }
                    }
                    match t {
                        Ty::Bool if lty == Ty::Dyn => {
                            // Dyn slot, logical value: tag 3 in
                            // (parexpr's `y := .T.`); a live tag-4
                            // payload is released first.
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                            cg_dyn_free_old::cg_dyn_free_old(out, off);
                            out.push_str("    mov (%rsp), %rdx\n    add $16, %rsp\n    mov $3, %eax\n");
                            out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off));
                            out.push_str(&format!("    mov %rdx, -{}(%rbp)\n", off - 8));
                        }
                        Ty::I64 | Ty::Block(..) if lty == Ty::Dyn => {
                            // Dyn slot, i64 value: tag it in (probe n2:
                            // reassignment re-tags a live variable).
                            // A live tag-4 payload is released first.
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                            cg_dyn_free_old::cg_dyn_free_old(out, off);
                            out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
                            if t==Ty::I64 {cg_i64_tagged(out);}else{out.push_str("    mov %rax, %rdx\n    xor %eax, %eax\n");}
                            out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off));
                            out.push_str(&format!("    mov %rdx, -{}(%rbp)\n", off - 8));
                        }
                        Ty::I64 | Ty::Block(..) | Ty::Bool | Ty::Date => out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off)),
                        Ty::Dyn if lty == Ty::StrOwn => {
                            // DBF character field into an owned string
                            // slot (checked: only a has_dbf_read RHS
                            // gets here): tag 4 moves its owned
                            // payload in; free the old value, store.
                            out.push_str("    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne hbc_dbfstr_error\n    mov %rdx, %rax\n    mov -8(%rax), %rdx\n");
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    call hbc_freestr\n86:\n", off));
                            out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                        }
                        Ty::Dyn if lty == Ty::I64 => {
                            // i64 slot receiving a Dyn: the tag is
                            // checked at runtime (NIL -> clean error).
                            out.push_str("    call hbc_dyn_to_i64\n");
                            out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off,off-8));
                        }
                        Ty::Dyn => {
                            // A Var is a borrowed VIEW of its slot: a
                            // string payload is cloned so each slot owns
                            // its own copy (Harbour value semantics). A
                            // non-Var (a call result) is already an
                            // owned temporary: it moves in as-is.
                            // ains P2 stage 1: literal self-assignment
                            // `x := x` on a Dyn slot is an explicit
                            // no-op (a tag-8 payload would otherwise be
                            // freed before the store).
                            if let Expr::Var(src) = e { if src == id { return; } }
                            if !dyn_expr_owned::dyn_expr_owned(e) {
                                cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
                                // ains P2 stage 1: copying a Dyn var
                                // holding an ARRAY (tag 8) would alias
                                // the single owner - registered clean
                                // error until a later stage adds AClone.
                                let ksh = fresh_lbl();
                                out.push_str(&format!("    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je .Lsarrsh{}\n    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je hbc_type_error\n.Lsarrsh{}:\n", ksh, ksh));
                            }
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                            cg_dyn_free_old::cg_dyn_free_old(out, off);
                            out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                        }
                        Ty::Str if lty == Ty::Dyn => {
                            // rodata literal into a Dyn slot: clone to
                            // an owned tag-4 casilla at the boundary.
                            out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                            out.push_str("    mov %rax, %rdx\n    mov $4, %eax\n");
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                            cg_dyn_free_old::cg_dyn_free_old(out, off);
                            out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                        }
                        Ty::StrOwn if lty == Ty::Dyn => {
                            // An owned string MOVES into the Dyn slot
                            // as a tag-4 casilla (a Var source was
                            // already nulled by the generic move block).
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                            cg_dyn_free_old::cg_dyn_free_old(out, off);
                            out.push_str(&format!("    mov $4, %eax\n    mov (%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                        }
                        Ty::Str if lty == Ty::StrOwn => {
                            // rodata into an owned slot (hk225): own a
                            // copy, free the old value after the copy.
                            out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                            out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    call hbc_freestr\n86:\n", off));
                            out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                        }
                        Ty::Str => {
                            out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off));
                            out.push_str(&format!("    mov %rdx, -{}(%rbp)\n", off - 8));
                        }
                        Ty::StrOwn => {
                            // Free the OLD owned copy after the RHS
                            // exists (fresh slots are zero-initialised,
                            // so the guard sees null), then store.
                            // I2: a routed slot's old payload is
                            // arena-owned; the rewind releases it.
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                            if !arena_routed(id) {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    call hbc_freestr\n86:\n", off));
                            }
                            out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                        }
                        Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::Hash | Ty::DArrDyn => {
                            // Free the OLD value after the RHS exists
                            // (self-assignment `a := a` moved through a
                            // temporary: the source was nulled above, so
                            // the free sees null and nothing is dropped
                            // twice). The free kind follows the slot's
                            // CURRENT type (the old value's type).
                            let cur_ty = env.iter().find(|x| x.name == *id).map(|x| x.ty);
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                            if cur_ty == Some(Ty::DArrDyn) || (cur_ty == Some(Ty::DArrU) && t == Ty::DArrDyn) {
                                // cur_ty DArrU + DArrDyn RHS: the flip
                                // store. Straight-line the slot is null
                                // or the empty `{}` block (count 0,
                                // dfree is a plain free); in a LOOP the
                                // same store runs again with a LIVE
                                // DArrDyn from the previous iteration -
                                // the conditional dfree releases its
                                // payloads (verifier leak shape, 31Oct).
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    mov -{}(%rbp), %rsi\n    call hbc_dfree\n86:\n", off, off - 8));
                            } else if cur_ty == Some(Ty::DArrS) {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    mov -{}(%rbp), %rsi\n    call hbc_sfree\n86:\n", off, off - 8));
                            } else if cur_ty == Some(Ty::DArr2) {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    mov -{}(%rbp), %rsi\n    call hbc_free2\n86:\n", off, off - 8));
                            } else if cur_ty == Some(Ty::DArr3) {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    mov -{}(%rbp), %rsi\n    mov $2, %edx\n    call hbc_rfree\n86:\n", off, off - 8));
                            } else if cur_ty == Some(Ty::DArr4) {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    mov -{}(%rbp), %rsi\n    mov $3, %edx\n    call hbc_rfree\n86:\n", off, off - 8));
                            } else if cur_ty == Some(Ty::Hash) {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    mov -{}(%rbp), %rsi\n    call hbc_hfree\n86:\n", off, off - 8));
                            } else {
                                vas::emit_flat(out, &format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    mov -{}(%rbp), %rdx\n    call hbc_float_cells_release\n    mov $16, %esi\n    call hbc_free\n86:\n", off,off-8));
                            }
                            out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                            // Replicate the checker's pinning of `{}`.
                            if let Some(v) = env.iter_mut().find(|x| x.name == *id) {
                                if v.ty == Ty::DArrU && matches!(t, Ty::DArr | Ty::DArr2 | Ty::DArrDyn) {
                                    v.ty = t;
                                }
                            }
                        }
                        _ => unreachable!("booleans rejected in analysis"),
                    }
                }
            }
        }
        _ => unreachable!("cg_stmt_assign: only Assign reaches here"),
    }
}
