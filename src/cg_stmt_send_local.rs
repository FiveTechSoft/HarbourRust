// cg_stmt_send_local, extracted from hbc.rs in round
// 234 (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-233: the code moved verbatim, modulo a
// four-space dedent of the arm lines (the match sits
// one level shallower here), the seven
// continue-to-return rewrites below, and the 15
// multiline-string continuation lines in the CallStmt
// discard match, which keep their exact bytes (their
// leading spaces are string content, i.e. emitted
// assembler). The span has no blank lines. The inverse
// check in move234.py re-indents, maps the returns back
// to continues and compares 0 lines different, before
// writing hbc.rs.
// Fifteenth arm extraction from cg_stmts, the statement
// dispatcher (895 lines after round 233). The
// contiguous SendStmt, SelfSet, SendSet, CallStmt,
// Static, Local run (356 lines, 6 arms, no guards)
// moved together, preferred over Assign (504 lines, 19
// continues) as the smaller separable run left inline.
// A single or-pattern replacement arm where SendStmt
// stood, order preserved; match order and
// exhaustiveness are preserved exactly (a handles guard
// would break exhaustiveness: cg_stmts has no wildcard
// arm, round-209 lesson).
// SIGNATURE: the standard dispatcher parameters plus
// stmts/si in front, for the Local arm's bare-local
// lookaheads (bare_local_is_for_counter /
// _fresh_array / _tokens / _hkeys / _hvalues /
// _nested_i64_array and concat_assigned_in(stmts)).
// Those lookaheads only read stmts from si onward;
// nothing here mutates them.
// CONTINUE EQUIVALENCE, re-verified for each of the 7
// code continues (SelfSet setter, SendSet RefEval,
// SendSet setter, CallStmt Var, CallStmt F64, Local
// bare-slot, Local hash-literal): in cg_stmts the
// match is the last statement of the for-loop body
// (nothing follows it in the iteration; the overflow
// entry is closed at the top of the next iteration via
// the open flag, which none of these arms touches - no
// `open` reference in the span), so continue there is
// exactly "arm finished", which is return from this
// dispatcher. Each continue also skips the same arm
// tail under both shapes (data store after a setter
// send, the CallStmt discard match, the Local type
// match and env push after the bare/hash pushes, which
// already happened). Those 7 tokens are rewritten
// continue->return. No break and no other return in
// code (the two `return` hits are comments).
// SendStmt discards a send result; SelfSet/SendSet
// route ACCESS/ASSIGN writes to the setter message
// (discarded, result released by type) or store into
// the data casilla releasing the old value, with the
// nil-receiver guard and owned-temporary receiver
// release on SendSet; CallStmt runs a call and releases
// the discarded owned return by type (Var and F64 are
// no-ops); Static allocates the frame slot and loads /
// aliases the module-static storage by type; Local
// widens the slot type (mixed numeric, i64-to-Dyn
// prescan, byref/empty-literal string, bare-local
// for-counter / fresh-array / tokens / hkeys / hvalues
// / nested lookaheads, object Dyn-slot widening and
// narrowing handoff), zeroes bare slots, inserts
// hash-literal pairs, and stores the initializer by
// type, freeing any previous loop-redeclared value by
// slot class.
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns arena_routed,
// bare_local_is_for_counter, bare_local_is_fresh_array,
// bare_local_is_hkeys, bare_local_is_hvalues,
// bare_local_is_nested_i64_array, bare_local_is_tokens,
// cg_data_value, cg_f64_load, cg_i64_tagged, cg_num,
// data_lookup, fresh_lbl, hkeys_result_ty, mixed_local,
// size_of, static_dyn, virtual_lookup; sibling modules
// cg_array_value, cg_concat_drop,
// cg_dbf_scalar_container, cg_dyn_clone_if_str,
// cg_dyn_stack_release, cg_send_discard, cg_value,
// concat_assigned_in, dyn_expr_owned, expr_ty,
// method_results, module_static, obj_fresh, vas;
// thread-locals CG_ARENA_ROOT, CUR_FN,
// CUR_METHOD_CLASS, DATA_OBJ, OBJ_DYN_SLOTS,
// OBJ_NARROW. All resolve via super::; the
// thread-locals stay defined in hbc.rs (shared, not
// moved). Closures capture only arm parameters and
// locals (env/slots lookups, thread-local cells).
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    arena_routed, bare_local_is_for_counter,
    bare_local_is_fresh_array, bare_local_is_hkeys,
    bare_local_is_hvalues, bare_local_is_nested_i64_array,
    bare_local_is_tokens, cg_array_value, cg_concat_drop,
    cg_data_value, cg_dbf_scalar_container,
    cg_dyn_clone_if_str, cg_dyn_stack_release, cg_f64_load,
    cg_i64_tagged, cg_num, cg_send_discard, cg_value,
    concat_assigned_in, data_lookup, dyn_expr_owned,
    expr_ty, fresh_lbl, hkeys_result_ty, method_results,
    mixed_local, module_static, obj_fresh, size_of,
    static_dyn, vas, virtual_lookup, CgFrame, CgLocal,
    Expr, Sig, Stmt, Target, Ty, CG_ARENA_ROOT, CUR_FN,
    CUR_METHOD_CLASS, DATA_OBJ, OBJ_DYN_SLOTS, OBJ_NARROW,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_send_local(stmts: &[Stmt], si: usize, s: &Stmt, env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, _flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::SendStmt(_, e) => { cg_send_discard::cg_send_discard(e, env, sigs, strs, out, target); }
        Stmt::SelfSet(_, name, e) => {
            let ci = CUR_METHOD_CLASS.with(|c| c.get());
            let ci = if ci >= 0 { ci as u32 } else { unreachable!("checked") };
            if let Some((_, Some(setter))) = virtual_lookup(ci, &name.to_lowercase()) {
                // SETGET: route the write to the setter message,
                // discarded like any send statement (oracle sg_selfrw).
                let send = Expr::Send(Box::new(Expr::SelfObj), setter, vec![e.clone()]);
                cg_value::cg_value(&send, env, sigs, strs, out, target);
                match expr_ty::expr_ty(&send, env, sigs) {
                    Ty::Dyn => {
                        if dyn_expr_owned::dyn_expr_owned(&send) {
                            out.push_str("    call hbc_float_release\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne 82f\n    mov %rdx, %rdi\n    call hbc_freestr\n    jmp 81f\n82:\n    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    jne 81f\n    mov %rdx, %rdi\n    call hrobj_release\n81:\n");
                        }
                    }
                    Ty::Obj(_) => out.push_str("    mov %rax, %rdi\n    call hrobj_release\n"),
                    Ty::StrOwn => out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n"),
                    _ => {}
                }
                return;
            }
            let off = data_lookup(ci, &name.to_lowercase()).expect("checked");
            let sv = env.iter().rev().find(|x| x.name == "Self").expect("method env has Self").off;
            cg_data_value(e, env, sigs, strs, out, target);
            out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov %rax, 16(%rsp)\n", sv));
            // Release the old casilla value (tag 4 owned string only;
            // tag 13 impossible in this increment).
            out.push_str(&format!("    mov {}(%rax), %rdx\n    mov {}(%rax), %rax\n    call hbc_float_release\n    mov 16(%rsp), %rax\n",16+off*16+8,16+off*16));
            out.push_str(&format!("    cmpq $4, {}(%rax)\n    jne 84f\n    mov {}(%rax), %rdi\n    test %rdi, %rdi\n    je 84f\n    call hbc_freestr\n84:\n", 16 + off * 16, 16 + off * 16 + 8));
            if DATA_OBJ.with(|m| !m.borrow().is_empty()) {
                out.push_str(&format!("    mov 16(%rsp), %rax\n    cmpq $13, {}(%rax)\n    jne 85f\n    mov {}(%rax), %rdi\n    call hrobj_release\n85:\n", 16 + off * 16, 16 + off * 16 + 8));
            }
            out.push_str(&format!("    mov 16(%rsp), %rax\n    mov (%rsp), %rcx\n    mov %rcx, {}(%rax)\n    mov 8(%rsp), %rcx\n    mov %rcx, {}(%rax)\n    add $32, %rsp\n", 16 + off * 16, 16 + off * 16 + 8));
        }
        Stmt::SendSet(_, recv, name, e) => {
            if matches!(recv, Expr::RefEval(_)) {
                // checked: `(@o):name := e` raises at runtime (oracle
                // f4); hbc_type_error does not return.
                out.push_str("    call hbc_type_error\n");
                return;
            }
            let ci = match expr_ty::expr_ty(recv, env, sigs) { Ty::Obj(ci) => ci, _ => unreachable!("checked") };
            if let Some((_, Some(setter))) = virtual_lookup(ci, &name.to_lowercase()) {
                // SETGET: route the write to the setter message,
                // discarded like any send statement (oracle sg_*).
                let send = Expr::Send(Box::new(recv.clone()), setter, vec![e.clone()]);
                cg_value::cg_value(&send, env, sigs, strs, out, target);
                match expr_ty::expr_ty(&send, env, sigs) {
                    Ty::Dyn => {
                        if dyn_expr_owned::dyn_expr_owned(&send) {
                            out.push_str("    call hbc_float_release\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne 82f\n    mov %rdx, %rdi\n    call hbc_freestr\n    jmp 81f\n82:\n    @HBC_TAG_KIND@cmp $13, %rax@HBC_TAG_END@\n    jne 81f\n    mov %rdx, %rdi\n    call hrobj_release\n81:\n");
                        }
                    }
                    Ty::Obj(_) => out.push_str("    mov %rax, %rdi\n    call hrobj_release\n"),
                    Ty::StrOwn => out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n"),
                    _ => {}
                }
                return;
            }
            let off = data_lookup(ci, &name.to_lowercase()).expect("checked");
            cg_value::cg_value(recv, env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            cg_data_value(e, env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            if module_static::has_objects(){
                let k=fresh_lbl();
                out.push_str(&format!("    cmpq $0, 16(%rsp)\n    jne .Lobjwriteok{k}\n"));
                cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
                out.push_str(&format!("    call hbc_objnil_error\n.Lobjwriteok{k}:\n"));
            }
            out.push_str(&format!("    mov 16(%rsp), %rax\n    mov {}(%rax), %rdx\n    mov {}(%rax), %rax\n    call hbc_float_release\n",16+off*16+8,16+off*16));
            out.push_str(&format!("    mov 16(%rsp), %rax\n    cmpq $4, {}(%rax)\n    jne 84f\n    mov {}(%rax), %rdi\n    test %rdi, %rdi\n    je 84f\n    call hbc_freestr\n84:\n", 16 + off * 16, 16 + off * 16 + 8));
            out.push_str(&format!("    mov 16(%rsp), %rax\n    mov (%rsp), %rcx\n    mov %rcx, {}(%rax)\n    mov 8(%rsp), %rcx\n    mov %rcx, {}(%rax)\n", 16 + off * 16, 16 + off * 16 + 8));
            // A call-result receiver is an OWNED temporary (S14 review):
            // release it exactly once after the store.
            if obj_fresh::obj_fresh(recv, env, sigs) {
                out.push_str("    mov 16(%rsp), %rdi\n    call hrobj_release\n");
            }
            out.push_str("    add $32, %rsp\n");
        }
        Stmt::CallStmt(_, e) => {
            if let Expr::Call(id, args) = e {
                if id == super::builtin_names::INTERNAL_MEMVAR_WRITE {
                    let [Expr::Str(name), rhs] = args.as_slice() else { unreachable!("checked MEMVAR write") };
                    super::cg_memvar_put(name, rhs, env, sigs, strs, out, target);
                    return;
                }
            }
            if matches!(e, Expr::Var(_)) { return; } // no owned result
            if expr_ty::expr_ty(e, env, sigs) == Ty::F64 {
                cg_f64_load(e, env, sigs, strs, out, target);
                return;
            }
            // Run the call, then release the discarded owned return
            // with the same helper the epilogue would use on a slot
            // of that type (oracle hk256: the discard is legal).
            cg_value::cg_value(e, env, sigs, strs, out, target);
            match expr_ty::expr_ty(e, env, sigs) {
                Ty::StrOwn => out.push_str("    mov %rax, %rdi
    call hbc_freestr
"),
                Ty::DArr => vas::emit_flat(out, "    mov %rax, %rdi
    call hbc_float_cells_release
    mov $16, %esi
    call hbc_free
"),
                Ty::DArrDyn => out.push_str("    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_dfree
"),
                Ty::DArrS => out.push_str("    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_sfree
"),
                Ty::DArr2 => out.push_str("    mov %rax, %rdi
    mov %rdx, %rsi
    call hbc_free2
"),
                Ty::Dyn if method_results::active()=>{out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");cg_concat_drop::cg_concat_drop(out,0);out.push_str("    add $16, %rsp\n");},
                Ty::Dyn => out.push_str("    call hbc_float_release\n    @HBC_TAG_KIND@cmp $4, %rax@HBC_TAG_END@\n    jne 95f\n    mov %rdx, %rdi\n    test %rdi, %rdi\n    je 95f\n    call hbc_freestr\n95:\n"),
                _ => {}
            }
        }
        Stmt::Static(_, id, _) => {
            *frame += if matches!(module_static::current(id),Some(Ty::Dyn|Ty::F64)) { 16 } else { 8 };
            let off = *frame;
            let owner = CUR_FN.with(|c| c.borrow().clone());
            let arr_ty = module_static::current(id);
            if matches!(arr_ty,Some(Ty::Obj(_))) {
                out.push_str(&format!("    movq $0, -{}(%rbp)\n",off));
            } else if arr_ty == Some(Ty::Dyn) {
                // Dynamic shared-reference array: load the canonical Dyn
                // casilla {tag 16, object pointer} into the local slot.
                let label = module_static::storage(&owner, id);
                out.push_str(&format!("    mov {}(%rip), %rax\n    mov %rax, -{}(%rbp)\n    mov {}+8(%rip), %rax\n    mov %rax, -{}(%rbp)\n", label, off, label, off - 8));
            } else if !matches!(arr_ty, Some(Ty::Arr(_))) {
                out.push_str(&format!("    lea {}(%rip), %rax\n    mov %rax, -{}(%rbp)\n", module_static::storage(&owner, id), off));
            }
            let ty = match arr_ty {
                Some(t @ Ty::Obj(_)) => t,
                Some(Ty::Arr(n)) => Ty::Arr(n),
                Some(Ty::F64) => Ty::F64,
                Some(Ty::StrOwn) => Ty::RefStrOwn,
                Some(Ty::Dyn) => Ty::Dyn,
                _ => if static_dyn(id) {Ty::RefDyn}else{Ty::RefI64},
            };
            env.push(CgLocal { name: id.clone(), ty, off });
        }
        Stmt::Local(dl, id, e) => {
            let mut t = expr_ty::expr_ty(e, env, sigs);
            if mixed_local(id) && matches!(t,Ty::I64|Ty::F64|Ty::NumLocal) { t=Ty::NumLocal; }
            // Prescan widening (probe n2): an i64 initializer whose
            // local later receives a Dyn value gets the 16-byte slot;
            // the i64 initializer is tagged in as {0, payload}.
            let i64_init = t == Ty::I64 && dyn_names.contains(id);
            if i64_init { t = Ty::Dyn; }
            // `@s` widening (hk218): a local passed by reference needs an
            // owned-capable slot from the start (the callee frees and
            // re-stores through the pointer), so a rodata literal
            // initializer is copied into an owned buffer.
            // Empty-literal accumulator: the checker pins StrOwn
            // (710a3cb); codegen must copy the literal into an owned
            // buffer at init, or the first reassignment frees rodata.
            let empty_lit_str = t == Ty::Str && matches!(e, Expr::Str(s) if s.is_empty());
            let byref_str = t == Ty::Str && (byref_names.contains(id) || (matches!(e, Expr::Str(_)) && concat_assigned_in::concat_assigned_in(stmts).contains(id)));
            if byref_str || empty_lit_str { t = Ty::StrOwn; }
            // Bare-local FOR counter (hk336): i64 slot, in lockstep
            // with the checker and layout through the one shared
            // predicate. The NIL the slot would hold before the FOR
            // is unobservable (mention-clean rule); it starts at 0
            // and the FOR writes it.
            let bare_cnt = t == Ty::Dyn && matches!(e, Expr::Nil) && !byref_names.contains(id) && bare_local_is_for_counter(stmts, si, id);
            if bare_cnt { t = Ty::I64; }
            let bare_arr=t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && (bare_local_is_fresh_array(stmts,si,id)||bare_local_is_hvalues(stmts,si,id));
            if bare_arr {t=Ty::DArr;}
            let bare_tokens=t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && bare_local_is_tokens(stmts,si,id);
            if bare_tokens {t=Ty::DArrS;}
            let bare_hkeys=t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && bare_local_is_hkeys(stmts,si,id);
            if bare_hkeys {t=hkeys_result_ty();}
            let bare_nested=t==Ty::Dyn&&matches!(e,Expr::Nil)&&!byref_names.contains(id)&&bare_local_is_nested_i64_array(stmts,si,id);
            if bare_nested{t=Ty::DArr2;}
            // Front (b) DYNSEND2: same KEEP_DYN widening as the
            // checker and layout_locals (pre-scanned unrelated
            // classes; never by-ref).
            if matches!(t, Ty::Obj(_)) && !byref_names.contains(id) && OBJ_DYN_SLOTS.with(|s| s.borrow().contains(&(id.clone(), *dl))) { t = Ty::Dyn; }
            // Same object-narrowing handoff as layout_locals.
            if let Some(ci) = OBJ_NARROW.with(|m| m.borrow().get(&(CUR_FN.with(|c| c.borrow().clone()), id.clone())).copied()) { t = Ty::Obj(ci); }
            *frame += size_of(t);
            let off = *frame;
            // Layout discovers whether {} eventually becomes an object
            // array. Repeated execution of LOCAL must release its cells
            // before resetting the slot, even before the AAdd type pin.
            if slots.iter().any(|(o, class)| *o == off && *class == 11) {
                debug_assert!(matches!(e, Expr::ArrLit(es) if es.is_empty()) || matches!(e, Expr::DArrNew));
                out.push_str(&format!("    lea -{}(%rbp), %rdi\n    call hbc_oarr_clear\n", off));
                env.push(CgLocal { name: id.clone(), ty: t, off });
                return;
            }
            if bare_cnt || bare_arr || bare_tokens || bare_hkeys || bare_nested {
                if bare_nested{out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 84f\n    mov -{}(%rbp), %rsi\n    call hbc_free2\n84:\n",off,off-8));}
                if bare_arr {
                    // AFill's delayed LOCAL has the same repeated-entry
                    // lifetime as the token-array slot below.
                    vas::emit_flat(out,&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov -{}(%rbp), %rdx\n    call hbc_float_cells_release\n    mov $16, %esi\n    call hbc_free\n85:\n",off,off-8));
                }
                if bare_hkeys && t==Ty::DArrDyn {
                    let k=fresh_lbl();
                    out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je .Lbarehkeys_empty{k}\n    mov -{}(%rbp), %rsi\n    call hbc_dfree\n.Lbarehkeys_empty{k}:\n",off,off-8));
                }
                if bare_tokens || (bare_hkeys && t==Ty::DArrS) {
                    // LOCAL executes again on every loop entry. The slot
                    // is zeroed by the prologue only once, not per entry.
                    let k=fresh_lbl();
                    out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je .Lbaretoken_empty{k}\n    mov -{}(%rbp), %rsi\n    call hbc_sfree\n.Lbaretoken_empty{k}:\n",off,off-8));
                }
                out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", off,off-8));
                env.push(CgLocal { name: id.clone(), ty: t, off });
                return;
            }
            if t == Ty::Hash {
                if let Expr::HashLit(ps) = e {
                    // The slot starts zeroed by the prologue. Pairs are
                    // inserted in source order, key first then value
                    // (probe h9); hbc_hput copies the key bytes and the
                    // 16-byte value, so the temporaries stay owned here.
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
                    env.push(CgLocal { name: id.clone(), ty: t, off });
                    return;
                }
            }
            match t {
                Ty::I64 => {
                    if bare_cnt {out.push_str("    xor %eax, %eax\n    xor %edx, %edx\n");}else{cg_value::cg_value(e,env,sigs,strs,out,target);}
                    out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",off,off-8));
                }
                Ty::NumLocal => {
                    cg_num(e,env,sigs,strs,out,target);
                    out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",off,off-8));
                }
                Ty::F64 => {
                    // Two dynamic slots: value + decimal metadata
                    // (reassignment replaces both; copies carry both).
                    cg_f64_load(e, env, sigs, strs, out, target);
                    out.push_str(&format!("    movsd %xmm0, -{}(%rbp)\n    mov %rdi, -{}(%rbp)\n", off, off - 8));
                }
                Ty::Arr(_) => cg_array_value::cg_array_value(e, off, env, sigs, strs, out, target),
                Ty::AView => {cg_value::cg_value(e,env,sigs,strs,out,target);out.push_str(&format!("    mov %rax, -{}(%rbp)\n",off));},
                Ty::Obj(_) => {
                    if matches!(e, Expr::Nil) {
                        // Bare local (possibly checker-narrowed): the
                        // slot starts as a null pointer.
                        out.push_str(&format!("    movq $0, -{}(%rbp)\n", off));
                    } else {
                        // 8-byte slot. A fresh reference (instantiation)
                        // moves in; any other source is shared -> retain
                        // (registered sharing semantics).
                        cg_value::cg_value(e, env, sigs, strs, out, target);
                        if !obj_fresh::obj_fresh(e, env, sigs) {
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rax, %rdi\n    call hrobj_retain\n    mov (%rsp), %rax\n    add $16, %rsp\n");
                        }
                        if matches!(e, Expr::Index(..)) && obj_fresh::obj_fresh(e, env, sigs) {
                            // A1 read-local inside a loop may execute repeatedly.
                            // Keep the new owned reference alive while dropping
                            // the previous slot owner; it may be the same object.
                            let k = fresh_lbl();
                            out.push_str(&format!("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je .Loarrlocal_empty{k}\n    call hrobj_release\n.Loarrlocal_empty{k}:\n    mov (%rsp), %rax\n    add $16, %rsp\n", off));
                        }
                        out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off));
                    }
                }
                _ => {
                    let arena_stmt = t == Ty::StrOwn && arena_routed(id);
                    if arena_stmt { CG_ARENA_ROOT.with(|c| c.set(true)); }
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    if module_static::string_value(e) { out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n"); }
                    if arena_stmt { CG_ARENA_ROOT.with(|c| c.set(false)); }
                    // Front (b) DYNSEND2: object initializer of a widened
                    // slot becomes a tag-13 pair (same shape as the
                    // Assign arm): retain unless fresh.
                    if t == Ty::Dyn && matches!(expr_ty::expr_ty(e, env, sigs), Ty::Obj(_)) {
                        if !obj_fresh::obj_fresh(e, env, sigs) { out.push_str("    push %rax\n    sub $8, %rsp\n    mov %rax, %rdi\n    call hrobj_retain\n    add $8, %rsp\n    pop %rax\n"); }
                        out.push_str("    mov %rax, %rdx\n    mov $13, %eax\n");
                    }
                    if i64_init {
                        cg_i64_tagged(out);
                    }
                    if byref_str || empty_lit_str {
                        // rodata -> owned copy (hbc_strcpy), or the
                        // epilogue / a `@` callee would free rodata.
                        out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                    }
                    // A moved-out DArr SOURCE slot is nulled right after
                    // the load: every allocation keeps exactly one owner.
                    if let Expr::Var(src) = e {
                        if let Some(sv) = env.iter().rev().find(|x| x.name == *src && matches!(x.ty, Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::StrOwn | Ty::Hash | Ty::DArrDyn)) {
                            out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", sv.off, sv.off - 8));
                        }
                    }
                    match t {
                        Ty::I64 | Ty::Block(..) | Ty::Bool | Ty::Date => out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off)),
                        Ty::Str => {
                            out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off));
                            out.push_str(&format!("    mov %rdx, -{}(%rbp)\n", off - 8));
                        }
                        Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::StrOwn | Ty::Hash | Ty::Dyn | Ty::DArrDyn => {
                            // A Dyn initialized FROM A VAR borrows its
                            // pair: clone any string payload so the new
                            // slot owns its own copy (the same boundary
                            // rule as Dyn-to-Dyn assignment).
                            if t == Ty::Dyn && !dyn_expr_owned::dyn_expr_owned(e) {
                                cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
                                // ains P2 stage 1: a tag-8 (array) copy
                                // would alias the owner - clean error.
                                let ksh = fresh_lbl();
                out.push_str(&format!("    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@\n    je .Lsarrsh{}\n    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@\n    je hbc_type_error\n.Lsarrsh{}:\n", ksh, ksh));
                            }
                            // The slot can hold a live value when a
                            // `local` re-declares inside a loop body:
                            // free the old allocation first (null-safe).
                            // The new value waits on the stack: hbc_free
                            // clobbers caller-saved registers (syscall).
                            let class = slots.iter().find(|(o, _)| *o == off).map(|(_, c)| *c).unwrap_or(0);
                            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                            if class == 1 {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov -{}(%rbp), %rsi\n    call hbc_free2\n85:\n", off, off - 8));
                            } else if class == 3 {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov -{}(%rbp), %rsi\n    mov $2, %edx\n    call hbc_rfree\n85:\n", off, off - 8));
                            } else if class == 6 {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov -{}(%rbp), %rsi\n    mov $3, %edx\n    call hbc_rfree\n85:\n", off, off - 8));
                            } else if class == 2 {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov -{}(%rbp), %rsi\n    call hbc_hfree\n85:\n", off, off - 8));
                            } else if class == 4 {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov -{}(%rbp), %rsi\n    call hbc_sfree\n85:\n", off, off - 8));
                            } else if class == 5 {
                                // I2: arena-owned payload; the rewind
                                // releases it, hbc_freestr would munmap
                                // arena memory (hbc_os_bad).
                                if !arena_routed(id) {
                                    out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    call hbc_freestr\n85:\n", off));
                                }
                            } else if class == 8 {
                                out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov -{}(%rbp), %rsi\n    call hbc_dfree\n85:\n", off, off - 8));
                            } else if class == 7 {
                                if method_results::active(){let k=fresh_lbl();out.push_str(&format!("    cmpq $13, -{}(%rbp)\n    jne .Llocobj{k}\n    mov -{}(%rbp), %rdi\n    call hrobj_release\n.Llocobj{k}:\n",off,off-8));}
                                // ains P2 stage 1: tag-8 payload freed
                                // with hbc_dfree verbatim (as the
                                // epilogue); .L labels (numeric locals
                                // could hijack a neighboring snippet).
                                out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n    call hbc_float_release\n",off,off-8));
                                let k8 = fresh_lbl();
                                out.push_str(&format!("    @HBC_TAG_KIND@cmpq $4, -{}(%rbp)@HBC_TAG_END@\n    jne .Ll8a{}\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    call hbc_freestr\n    jmp 85f\n.Ll8a{}:\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    jne 85f\n    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov -8(%rdi), %rsi\n    call hbc_dfree\n85:\n", off, k8, off - 8, k8, off, off - 8));
                            } else {
                                vas::emit_flat(out, &format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov -{}(%rbp), %rdx\n    call hbc_float_cells_release\n    mov $16, %esi\n    call hbc_free\n85:\n", off,off-8));
                            }
                            out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
                        }
                        _ => unreachable!("booleans rejected in analysis"),
                    }
                }
            }
            env.push(CgLocal { name: id.clone(), ty: t, off });
        }
        _ => unreachable!("cg_stmt_send_local: only SendStmt..Local reaches here"),
    }
}
