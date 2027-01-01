// cg_stmt_arrset, extracted from hbc.rs in round 220
// (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-219: the code moved verbatim, modulo a
// four-space dedent of the 407 code lines (the match
// sits one level shallower here); the one blank line
// moves as-is and the span carries no multiline-string
// continuations, so the emitted assembler is unchanged.
// The inverse check in move220.py re-indents and
// compares 0 lines different, before writing hbc.rs.
// Twelfth and last arm extraction from cg_stmts, the
// statement dispatcher: the ArrSet family ArrSet,
// ArrSet2, ArrSet3, ArrSet4, four contiguous arms moved
// together. No arm carries a guard. A single or-pattern
// replacement arm where ArrSet stood; match order and
// exhaustiveness are preserved exactly (a handles guard
// would break exhaustiveness: cg_stmts has no wildcard
// arm, round-209 lesson). After this extraction only
// the Assign and AAdd arms remain inline in cg_stmts;
// both carry continue statements targeting the cg_stmts
// loop, so neither is separable whole verbatim.
// ArrSet covers child overwrite on an array of dynamic
// arrays (literal child built fresh, variable child
// copied or moved, old child freed once after the new
// value exists), element overwrite on an array of
// strings (value first, rodata copied, owned moved, old
// owned copy freed once), the shared module array cell
// store (RHS first, then index, then the tag guard and
// bounds; root loaded after both), the scalar store
// into a Dyn-held array (RHS tagged first, tag guard
// before the count word, old owned payload freed once),
// the hash store h[k] := v (value first, then key, both
// waiting across the hput call, owned temporaries freed
// after), and the dynamic array write (value first,
// bounds from the slot word, borrowed Dyn values cloned
// at the boundary, the owned pair guarded across the
// index evaluation). ArrSet2, ArrSet3 and ArrSet4 walk
// two, three and four index levels with a bounds check
// per level, the innermost store landing in the owner's
// cell; out of range at any level is the clean bound
// error.
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns cg_dyn_int_trunc, cg_expr,
// cg_hash_key, cg_i64_tagged, cg_loaded_int_trunc,
// cg_sarr_store, fresh_lbl, is_sarr; thread-locals
// CURDIR_LINUX_NATIVE, ENUM_ARRBASE_USED; sibling
// modules cg_dbf_scalar_container, cg_dyn_clone_if_str,
// cg_dyn_stack_release, cg_persistent_scalar, cg_value,
// dyn_expr_owned, expr_ty, module_static. All resolve
// via super::.
// No return/break/continue in code; 11 closures capture
// only arm parameters and locals.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    cg_dbf_scalar_container, cg_dyn_clone_if_str,
    cg_dyn_int_trunc, cg_dyn_stack_release, cg_expr,
    cg_hash_key, cg_i64_tagged, cg_loaded_int_trunc,
    cg_persistent_scalar, cg_sarr_store, cg_value,
    dyn_expr_owned, expr_ty, fresh_lbl, is_sarr,
    module_static, CgFrame, CgLocal, Expr, Sig, Stmt,
    Target, Ty, CURDIR_LINUX_NATIVE, ENUM_ARRBASE_USED,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_arrset(s: &Stmt, env: &mut Vec<CgLocal>, _frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, _flow: &[CgFrame], _slots: &[(usize, u8)], _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::ArrSet(_, id, ie, e) => {
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            if v.ty == Ty::DArr2 {
                // Child overwrite: RHS (a dynamic array) moves in; the
                // OLD child is freed once, AFTER the new value exists
                // and the source was nulled (no double free).
                if let Expr::ArrLit(inner) = e {
                    // i64 literal -> Dyn-element child (same shape as
                    // nested-literal children; oracle n3).
                    let m = inner.len();
                    out.push_str("    sub $16, %rsp\n");
                    out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
                    out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, (%rsp)\n", m));
                    for (p2, ie2) in inner.iter().enumerate() {
                        cg_expr(ie2, env, sigs, strs, out, target);
                        if expr_ty::expr_ty(ie2, env, sigs) == Ty::I64 {
                            cg_i64_tagged(out);
                        }
                        if expr_ty::expr_ty(ie2, env, sigs) == Ty::Bool {
                            out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                        }
                        out.push_str(&format!("    mov (%rsp), %r11\n    mov %rax, {}(%r11)\n    mov %rdx, {}(%r11)\n", p2 * 16, p2 * 16 + 8));
                    }
                    out.push_str(&format!("    mov (%rsp), %rax\n    add $16, %rsp\n    mov ${}, %rdx\n", m));
                } else if let Expr::Var(src) = e {
                    if let Some(sv) = env.iter().rev().find(|x| x.name == *src).cloned() {
                        if let Ty::Arr(m) = sv.ty {
                            // Static array variable: COPY into a
                            // fresh child (hk116; source keeps its
                            // values; D5/D7).
                            out.push_str("    sub $16, %rsp\n");
                            out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
                            out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, (%rsp)\n", m));
                            for p in 0..m {
                                out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov %rax, %rdx\n    xor %eax, %eax\n", sv.off - 8 * p));
                                out.push_str(&format!("    mov (%rsp), %r11\n    mov %rax, {}(%r11)\n    mov %rdx, {}(%r11)\n", p * 16, p * 16 + 8));
                            }
                            out.push_str(&format!("    mov (%rsp), %rax\n    mov ${}, %rdx\n    add $16, %rsp\n", m));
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
                cg_expr(ie, env, sigs, strs, out, target);
                out.push_str("    mov %rax, %rcx\n");
                out.push_str(&format!("    cmp $1, %rcx\n    jl 89f\n    cmp -{}(%rbp), %rcx\n    jg 89f\n", v.off - 8));
                out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
                out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                // free the old child and its owned scalar payloads
                out.push_str("    mov (%r10), %rdi\n    test %rdi, %rdi\n    je 85f\n    mov $16, %esi\n    sub $16, %rsp\n    mov %r10, (%rsp)\n    mov 8(%r10), %rdx\n    call hbc_float_cells_release\n    call hbc_free\n    mov (%rsp), %r10\n    add $16, %rsp\n85:\n");
                out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    mov %rax, (%r10)\n    mov %rdx, 8(%r10)\n    add $16, %rsp\n    jmp 86f\n89:\n    call hbc_bound_error\n86:\n");
            } else if v.ty == Ty::DArrS {
                // Element overwrite on an array of strings: the value
                // evaluates FIRST (probe adv2's order), a rodata value
                // is copied and an owned one moves in; the OLD owned
                // copy is freed once, after the new one exists.
                cg_value::cg_value(e, env, sigs, strs, out, target);
                if expr_ty::expr_ty(e, env, sigs) == Ty::Str {
                    out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
                }
                if let Expr::Var(src) = e {
                    if let Some(sv) = env.iter().rev().find(|x| x.name == *src && x.ty == Ty::StrOwn) {
                        out.push_str(&format!("    movq $0, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", sv.off, sv.off - 8));
                    }
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(ie, env, sigs, strs, out, target);
                out.push_str("    mov %rax, %rcx\n");
                out.push_str(&format!("    cmp $1, %rcx\n    jl 89f\n    cmp -{}(%rbp), %rcx\n    jg 89f\n", v.off - 8));
                out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
                out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                // free the old owned copy (payload at 8(entry); a
                // NIL casilla from ASize growth has a null payload,
                // skipped here and RETAGGED to a string below - hk14)
                out.push_str("    mov 8(%r10), %rdi\n    test %rdi, %rdi\n    je 85f\n    sub $16, %rsp\n    mov %r10, (%rsp)\n    call hbc_freestr\n    mov (%rsp), %r10\n    add $16, %rsp\n85:\n");
                out.push_str("    mov (%rsp), %rax\n    movq $2, (%r10)\n    mov %rax, 8(%r10)\n    add $16, %rsp\n    jmp 86f\n89:\n    call hbc_bound_error\n86:\n");
            } else if v.ty == Ty::Dyn && is_sarr(id) {
                // S4 shared module array cell store. Order is the
                // measured Harbour order (probes p14/p15): the RHS
                // evaluates FIRST, then the index expression, then
                // the tag-16 guard and the bounds check; the root is
                // loaded AFTER both, so a RHS that grows (p16) or
                // replaces (p17) the array is seen by the store.
                // The old cell payload is released (float, then an
                // owned tag-4 string; a tag-16 shared reference is
                // owned by the registry, never freed here).
                cg_sarr_store(id,v.off,&[ie],e,env,sigs,strs,out,target);
            } else if matches!(v.ty, Ty::Dyn|Ty::RefDyn) {
                // ains P2 stage 1: a[i] := scalar on a Dyn-held array
                // (checker: I64/Bool/Str/NIL RHS). The RHS is tagged
                // FIRST (rodata strings cloned to owned tag-4 cells),
                // then the tag-8 guard BEFORE dereferencing the count
                // word, bounds, the old tag-4 cell payload is freed
                // once, and the new pair is stored. .L labels only.
                let kw = fresh_lbl();
                let rt = expr_ty::expr_ty(e, env, sigs);
                if v.ty == Ty::RefDyn {
                    cg_persistent_scalar::cg_persistent_scalar(e, env, sigs, strs, out, target);
                } else {
                    cg_value::cg_value(e, env, sigs, strs, out, target);
                    match rt {
                        Ty::I64 => cg_i64_tagged(out),
                        Ty::Bool => out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n"),
                        Ty::Str => out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n"),
                        Ty::Dyn => {},
                        _ => unreachable!("checked"),
                    }
                }
                out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                if v.ty == Ty::RefDyn {
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, (%r11)@HBC_TAG_END@\n    jne hbc_type_error\n    mov 8(%r11), %r11\n    addq $1, -16(%r11)\n    jc hbc_oom\n    mov %r11, 24(%rsp)\n", v.off));
                }
                if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(ie, env, sigs, strs, out, target);
                }
                out.push_str("    mov %rax, %rcx\n");
                if v.ty==Ty::RefDyn {
                    out.push_str(&format!("    mov 24(%rsp), %r11\n    cmp $1, %rcx\n    jl .Lwbnd{}\n    cmp -8(%r11), %rcx\n    jg .Lwbnd{}\n",kw,kw));
                }else{
                let ab = if ENUM_ARRBASE_USED.with(|v2|v2.get()) { format!("    @HBC_TAG_KIND@cmpq $18, -{}(%rbp)@HBC_TAG_END@\n    je .Lwt18{}\n    @HBC_TAG_KIND@cmpq $19, -{}(%rbp)@HBC_TAG_END@\n    je .Lwt19{}\n", v.off, kw, v.off, kw) } else { String::new() };
                out.push_str(&format!("    mov -{}(%rbp), %r11\n    @HBC_TAG_KIND@cmpq $8, -{}(%rbp)@HBC_TAG_END@\n    je .Lwt8{}\n{ab}    @HBC_TAG_KIND@cmpq $16, -{}(%rbp)@HBC_TAG_END@\n    jne hbc_type_error\n    cmp $1, %rcx\n    jl .Lwbnd{}\n    cmp (%r11), %rcx\n    jg .Lwbnd{}\n    mov 24(%r11), %r11\n    jmp .Lwt9{}\n.Lwt8{}:\n    cmp $1, %rcx\n    jl .Lwbnd{}\n    cmp -8(%r11), %rcx\n    jg .Lwbnd{}\n.Lwt9{}:\n", v.off - 8, v.off, kw, v.off, kw, kw, kw, kw, kw, kw, kw));                    }

                out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
                out.push_str(&format!("    mov %r10, 16(%rsp)\n    @HBC_TAG_KIND@cmpq $4, (%r10)@HBC_TAG_END@\n    jne .Lwnf{}\n    mov 8(%r10), %rdi\n    test %rdi, %rdi\n    jz .Lwnf{}\n    call hbc_freestr\n.Lwnf{}:\n    mov 16(%rsp), %r10\n    mov (%rsp), %rax\n    mov %rax, (%r10)\n    mov 8(%rsp), %rax\n    mov %rax, 8(%r10)\n{}    add $32, %rsp\n    jmp .Lwdone{}\n{wt18}{wt19}.Lwbnd{}:\n    call hbc_bound_error\n.Lwdone{}:\n", kw, kw, kw, if v.ty == Ty::RefDyn { "    mov 24(%rsp), %rdi\n    call hbc_persistent_payload_release\n" } else { "" }, kw, kw, kw, wt18 = if ENUM_ARRBASE_USED.with(|v2|v2.get()) { format!(".Lwt18{}:\n    cmp $1, %rcx\n    jl .Lwbnd{}\n    cmp 8(%r11), %rcx\n    jg .Lwbnd{}\n    mov (%r11), %r11\n    jmp .Lwt9{}\n", kw, kw, kw, kw) } else { String::new() }, wt19 = if ENUM_ARRBASE_USED.with(|v2|v2.get()) { format!(".Lwt19{}:\n    cmp $1, %rcx\n    jl .Lwbnd{}\n    cmp -8(%r11), %rcx\n    jg .Lwbnd{}\n    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne hbc_type_error\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n    mov %r10, 16(%rsp)\n    mov 8(%r10), %rdi\n    test %rdi, %rdi\n    jz .Lw19s{}\n    call hbc_freestr\n.Lw19s{}:\n    mov 16(%rsp), %r10\n    movq $2, (%r10)\n    mov 8(%rsp), %rax\n    mov %rax, 8(%r10)\n    add $32, %rsp\n    jmp .Lwdone{}\n", kw, kw, kw, kw, kw, kw) } else { String::new() }));
            } else if v.ty == Ty::Hash {
                // h[k] := v: value FIRST, then the key (probe h4).
                // Both wait on the stack across hbc_hput, which copies
                // the key bytes and the value - the hash owns copies,
                // the temporaries stay owned here.
                cg_value::cg_value(e, env, sigs, strs, out, target);
                cg_dbf_scalar_container::cg_dbf_scalar_container(e,env,sigs,out);
                if matches!(e,Expr::Str(_)) { out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n"); }
            if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
                    cg_i64_tagged(out);
                }
                if expr_ty::expr_ty(e, env, sigs) == Ty::Bool {
                    out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                cg_hash_key(ie, env, sigs, strs, out, target);
                out.push_str("    mov %rax, %rsi\n");
                let temp_key = expr_ty::expr_ty(ie, env, sigs) == Ty::StrOwn && !matches!(ie, Expr::Var(_));
                if temp_key {
                    // Owned key copy (h[keys[i]] := v): hbc_hput copies
                    // the bytes, so the temporary is freed right after.
                    out.push_str("    sub $16, %rsp\n    mov %rsi, (%rsp)\n");
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    lea 16(%rsp), %rcx\n    call hbc_hput\n    mov (%rsp), %rdi\n    call hbc_freestr\n    add $16, %rsp\n", v.off));
                    if (expr_ty::expr_ty(e,env,sigs)==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(e)) || matches!(e,Expr::Str(_)) { cg_dyn_stack_release::cg_dyn_stack_release(out,0,false); }
                    out.push_str("    add $16, %rsp\n");
                } else {
                    out.push_str(&format!("    lea -{}(%rbp), %rdi\n    mov %rsp, %rcx\n    call hbc_hput\n", v.off));
                    if (expr_ty::expr_ty(e,env,sigs)==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(e)) || matches!(e,Expr::Str(_)) { cg_dyn_stack_release::cg_dyn_stack_release(out,0,false); }
                    out.push_str("    add $16, %rsp\n");
                }
            } else if v.ty == Ty::DArr || v.ty == Ty::DArrRef {
                // Dynamic array write: same value-first order; bounds
                // 1..=len from the slot word. Elements are {tag,
                // payload} pairs. Borrows `a` - never nulls.
                // DArrRef (a borrowed middle array): the slot holds the
                // child cell's ADDRESS; bounds and base load through it
                // so the write lands in the owner's cell (oracle hk86).
                cg_expr(e, env, sigs, strs, out, target);
                cg_dbf_scalar_container::cg_dbf_scalar_container(e,env,sigs,out);
                if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
                    cg_i64_tagged(out);
                }
                if expr_ty::expr_ty(e, env, sigs) == Ty::Bool {
                    out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");
                }
                let dyn_value = expr_ty::expr_ty(e,env,sigs)==Ty::Dyn;
                // Boundary clone for a borrowed Dyn value: floats AND
                // strings (tag 2/4) - the written cell must own an
                // exclusive copy (the flat destructor frees tag 4).
                if dyn_value && !dyn_expr_owned::dyn_expr_owned(e) {cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);}
                let wk = fresh_lbl();
                if dyn_value {
                    // The owned pair waits across the index evaluation
                    // in a 64-byte frame guarded by the aux stack (own
                    // 256-entry counter, no TRY pad consumed): the index
                    // may call, and that call may raise under the user's
                    // TRY; hbc_seq_unwind drains the guard and releases
                    // the pair. An out-of-range index releases it on the
                    // error path before the bound error.
                    out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 16(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lwsg{}\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_aux_push\n    movq $1, 16(%rsp)\n.Lwsg{}:\n", wk,wk));
                } else {
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                }
                if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn && v.ty==Ty::DArr && CURDIR_LINUX_NATIVE.with(|v|v.get()) {
                    // Exact admitted cell-read indexes have a leaf inner
                    // index. Truncate that numeric Dyn as well, without
                    // changing the general read or arithmetic helpers.
                    if let Expr::Index(root,i)=ie {
                        let src=env.iter().rev().find(|v|v.name==*root).expect("checked");
                        if expr_ty::expr_ty(i,env,sigs)==Ty::Dyn {cg_dyn_int_trunc(i,env,sigs,strs,out,target);}
                        else {cg_expr(i,env,sigs,strs,out,target);}
                        let k=fresh_lbl();
                        out.push_str(&format!("    cmp $1, %rax\n    jl .Lcellidxbad{k}\n    cmp -{}(%rbp), %rax\n    jg .Lcellidxbad{k}\n    mov -{}(%rbp), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov 8(%rax), %rdx\n    mov (%rax), %rax\n    jmp .Lcellidxok{k}\n.Lcellidxbad{k}:\n    call hbc_bound_error\n.Lcellidxok{k}:\n",src.off-8,src.off));
                        cg_loaded_int_trunc(false,out);
                    } else {cg_dyn_int_trunc(ie,env,sigs,strs,out,target);}
                } else if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                    cg_expr(ie, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(ie, env, sigs, strs, out, target);
                }
                if dyn_value {
                    out.push_str(&format!("    mov %rax, 24(%rsp)\n    cmpq $0, 16(%rsp)\n    je .Lwsn{}\n    call hbc_aux_pop\n.Lwsn{}:\n    mov 24(%rsp), %rcx\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n", wk,wk));
                    if v.ty == Ty::DArrRef {
                        out.push_str(&format!("    mov -{}(%rbp), %r11\n    cmp $1, %rcx\n    jl .Lwsbnd{}\n    cmp 8(%r11), %rcx\n    jg .Lwsbnd{}\n", v.off,wk,wk));
                        out.push_str("    mov (%r11), %r11\n");
                    } else {
                        out.push_str(&format!("    cmp $1, %rcx\n    jl .Lwsbnd{}\n    cmp -{}(%rbp), %rcx\n    jg .Lwsbnd{}\n", wk, v.off - 8, wk));
                        out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
                    }
                    // The overwritten casilla can hold an owned tag-4
                    // string: free it (and any marked float) BEFORE the
                    // new pair lands. freestr clobbers rcx, so the cell
                    // address waits in the frame.
                    out.push_str(&format!("    dec %rcx\n    shl $4, %rcx\n    add %r11, %rcx\n    mov %rcx, 24(%rsp)\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    @HBC_TAG_KIND@cmpq $4, (%rcx)@HBC_TAG_END@\n    jne .Lwof{}\n    mov 8(%rcx), %rdi\n    test %rdi, %rdi\n    jz .Lwof{}\n    call hbc_freestr\n.Lwof{}:\n    mov 24(%rsp), %rcx\n    mov (%rcx), %rax\n    mov 8(%rcx), %rdx\n    call hbc_float_release\n    mov 24(%rsp), %rcx\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    mov %rax, (%rcx)\n    mov %rdx, 8(%rcx)\n    add $64, %rsp\n    jmp .Lwsdone{}\n", wk,wk,wk,wk));
                    out.push_str(&format!(".Lwsbnd{}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    call hbc_float_release\n    @HBC_TAG_KIND@cmpq $4, (%rsp)@HBC_TAG_END@\n    jne .Lwsnf{}\n    mov 8(%rsp), %rdi\n    test %rdi, %rdi\n    jz .Lwsnf{}\n    call hbc_freestr\n.Lwsnf{}:\n    add $64, %rsp\n    call hbc_bound_error\n", wk,wk,wk,wk));
                    out.push_str(&format!(".Lwsdone{}:\n", wk));
                } else {
                    out.push_str("    mov %rax, %rcx\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
                    if v.ty == Ty::DArrRef {
                        out.push_str(&format!("    mov -{}(%rbp), %r11\n    cmp $1, %rcx\n    jl 83f\n    cmp 8(%r11), %rcx\n    jg 83f\n", v.off));
                        out.push_str("    mov (%r11), %r11\n");
                    } else {
                        out.push_str(&format!("    cmp $1, %rcx\n    jl 83f\n    cmp -{}(%rbp), %rcx\n    jg 83f\n", v.off - 8));
                        out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
                    }
                    // The overwritten casilla can hold an owned tag-4
                    // string (a previous Dyn write): free it before the
                    // scalar lands, then release any marked float.
                    out.push_str(&format!("    dec %rcx\n    shl $4, %rcx\n    add %r11, %rcx\n    sub $32,%rsp\n    mov %rax,(%rsp)\n    mov %rdx,8(%rsp)\n    mov %rcx,16(%rsp)\n    @HBC_TAG_KIND@cmpq $4, (%rcx)@HBC_TAG_END@\n    jne .Lwof{}\n    mov 8(%rcx), %rdi\n    test %rdi, %rdi\n    jz .Lwof{}\n    call hbc_freestr\n.Lwof{}:\n    mov 16(%rsp), %rcx\n    mov (%rcx),%rax\n    mov 8(%rcx),%rdx\n    call hbc_float_release\n    mov (%rsp),%rax\n    mov 8(%rsp),%rdx\n    mov 16(%rsp),%rcx\n    add $32,%rsp\n    mov %rax, (%rcx)\n    mov %rdx, 8(%rcx)\n    jmp 84f\n", wk,wk,wk));
                    out.push_str("83:\n    call hbc_bound_error\n84:\n");
                }
            } else {
            let k = match v.ty { Ty::Arr(k) => k, _ => unreachable!("checked") };
            // Value FIRST, then the index: both Harbour (probe adv2,
            // `a[idx()] := give()` prints give's side effect first)
            // and Rust (`a[i] = v` evaluates the RHS before the place)
            // use this order. The value waits in a 16-byte stack slot
            // (keeps rsp 16-aligned for the Win64 ABI if the index
            // expression calls; the Linux side is our own freestanding
            // syscall convention - it imposes no external ABI, but we
            // claim no general System V compliance either).
            cg_expr(e, env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            cg_expr(ie, env, sigs, strs, out, target);
            out.push_str("    mov %rax, %rcx\n    mov (%rsp), %rax\n    add $16, %rsp\n");
            out.push_str(&format!("    cmp $1, %rcx\n    jl 83f\n    cmp ${}, %rcx\n    jg 83f\n", k));
            match module_static::array_base(id) {
                Some(label) => out.push_str(&format!("    lea {}(%rip), %r11\n    mov %rax, -8(%r11,%rcx,8)\n    jmp 84f\n", label)),
                None => out.push_str(&format!("    lea -{}(%rbp), %r11\n    mov %rax, -8(%r11,%rcx,8)\n    jmp 84f\n", v.off)),
            }
            out.push_str("83:\n    call hbc_bound_error\n84:\n");
            }
        }
        Stmt::ArrSet2(_, id, ie, ie2, e) => {
            // a[i][j] := v: value first, then outer index, then inner
            // index (probe m7); both bounds checked; transient borrows.
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            if v.ty == Ty::Dyn {
                cg_sarr_store(id, v.off, &[ie, ie2], e, env, sigs, strs, out, target);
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
            if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                cg_expr(ie, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie, env, sigs, strs, out, target);
            }
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            if expr_ty::expr_ty(ie2, env, sigs) == Ty::Dyn {
                cg_expr(ie2, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie2, env, sigs, strs, out, target);
            }
            out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n");
            // rax = value(sp), rcx = i, then j in rax below
            out.push_str("    mov %rax, %r9\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
            // rax = value tag, rdx = payload, rcx = i, r9 = j
            if v.ty == Ty::DArrRef2 {
                // p[i][j] := v through the borrowed middle of a
                // three-level array (hk95): root bounds and base load
                // through the owner's cell address, the write lands
                // in the owner's innermost cell.
                out.push_str(&format!("    mov -{}(%rbp), %r11\n    cmp $1, %rcx\n    jl 90f\n    cmp 8(%r11), %rcx\n    jg 90f\n", v.off));
                out.push_str("    mov (%r11), %r11\n    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            } else {
            out.push_str(&format!("    cmp $1, %rcx\n    jl 90f\n    cmp -{}(%rbp), %rcx\n    jg 90f\n", v.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
            out.push_str("    mov %rcx, %r10\n    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            }
            out.push_str("    cmp $1, %r9\n    jl 90f\n    cmp 8(%r10), %r9\n    jg 90f\n");
            out.push_str("    mov (%r10), %r11\n    dec %r9\n    shl $4, %r9\n    add %r11, %r9\n    cmpq $4, (%r9)\n    jne 93f\n    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %r9, 16(%rsp)\n    mov %r9, %rdi\n    mov $1, %edx\n    call hbc_float_cells_release\n    mov 16(%rsp), %r9\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $32, %rsp\n93:\n    mov %rax, (%r9)\n    mov %rdx, 8(%r9)\n    jmp 92f\n90:\n    call hbc_bound_error\n92:\n");
            }
        }
        Stmt::ArrSet3(_, id, ie, ie2, ie3, e) => {
            // a[i][j][k] := v: value first, then the indices left to
            // right (probe m7 order); every level bounds checked; a
            // null child pointer is a bound error (same as reads).
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            if v.ty == Ty::Dyn {
                cg_sarr_store(id, v.off, &[ie, ie2, ie3], e, env, sigs, strs, out, target);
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
            for iex in [ie, ie2] {
                if expr_ty::expr_ty(iex, env, sigs) == Ty::Dyn {
                    cg_expr(iex, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(iex, env, sigs, strs, out, target);
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            }
            if expr_ty::expr_ty(ie3, env, sigs) == Ty::Dyn {
                cg_expr(ie3, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie3, env, sigs, strs, out, target);
            }
            // rax = k; pop j -> rcx, i -> r10, value -> rax(tag)/rdx(payload)
            out.push_str("    mov %rax, %r9\n    mov (%rsp), %rcx\n    add $16, %rsp\n    mov (%rsp), %r10\n    add $16, %rsp\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
            // level 1: i in r10 against the outer length
            out.push_str(&format!("    cmp $1, %r10\n    jl 90f\n    cmp -{}(%rbp), %r10\n    jg 90f\n", v.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
            out.push_str("    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            // level 2: j in rcx against the child length
            out.push_str("    cmp $1, %rcx\n    jl 90f\n    cmp 8(%r10), %rcx\n    jg 90f\n    mov (%r10), %r11\n    test %r11, %r11\n    jz 90f\n    dec %rcx\n    shl $4, %rcx\n    add %r11, %rcx\n");
            // level 3: k in r9 against the innermost length
            out.push_str("    cmp $1, %r9\n    jl 90f\n    cmp 8(%rcx), %r9\n    jg 90f\n    mov (%rcx), %r11\n    test %r11, %r11\n    jz 90f\n    dec %r9\n    shl $4, %r9\n    add %r11, %r9\n    cmpq $4, (%r9)\n    jne 93f\n    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    mov %r9, 16(%rsp)\n    mov %r9, %rdi\n    mov $1, %edx\n    call hbc_float_cells_release\n    mov 16(%rsp), %r9\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $32, %rsp\n93:\n    mov %rax, (%r9)\n    mov %rdx, 8(%r9)\n    jmp 92f\n90:\n    call hbc_bound_error\n92:\n");
            }
        }
        Stmt::ArrSet4(_, id, ie, ie2, ie3, ie4, e) => {
            // a[i][j][k][l] := v: value first, then the indices left to
            // right (hk104); every level bounds checked; a null child
            // pointer is a bound error (same as reads).
            let v = env.iter().find(|v| v.name == *id).expect("checked").clone();
            if v.ty == Ty::Dyn {
                cg_sarr_store(id, v.off, &[ie, ie2, ie3, ie4], e, env, sigs, strs, out, target);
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
            for iex in [ie, ie2, ie3] {
                if expr_ty::expr_ty(iex, env, sigs) == Ty::Dyn {
                    cg_expr(iex, env, sigs, strs, out, target);
                    out.push_str("    call hbc_dyn_to_i64\n");
                } else {
                    cg_expr(iex, env, sigs, strs, out, target);
                }
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
            }
            if expr_ty::expr_ty(ie4, env, sigs) == Ty::Dyn {
                cg_expr(ie4, env, sigs, strs, out, target);
                out.push_str("    call hbc_dyn_to_i64\n");
            } else {
                cg_expr(ie4, env, sigs, strs, out, target);
            }
            // rax = l -> r8; pop k -> r9, j -> rcx, i -> r10, value -> rax/rdx
            out.push_str("    mov %rax, %r8\n    mov (%rsp), %r9\n    add $16, %rsp\n    mov (%rsp), %rcx\n    add $16, %rsp\n    mov (%rsp), %r10\n    add $16, %rsp\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
            // level 1: i in r10 against the outer length
            out.push_str(&format!("    cmp $1, %r10\n    jl 90f\n    cmp -{}(%rbp), %r10\n    jg 90f\n", v.off - 8));
            out.push_str(&format!("    mov -{}(%rbp), %r11\n", v.off));
            out.push_str("    dec %r10\n    shl $4, %r10\n    add %r11, %r10\n");
            // level 2: j in rcx
            out.push_str("    cmp $1, %rcx\n    jl 90f\n    cmp 8(%r10), %rcx\n    jg 90f\n    mov (%r10), %r11\n    test %r11, %r11\n    jz 90f\n    dec %rcx\n    shl $4, %rcx\n    add %r11, %rcx\n");
            // level 3: k in r9
            out.push_str("    cmp $1, %r9\n    jl 90f\n    cmp 8(%rcx), %r9\n    jg 90f\n    mov (%rcx), %r11\n    test %r11, %r11\n    jz 90f\n    dec %r9\n    shl $4, %r9\n    add %r11, %r9\n");
            // level 4: l in r8 against the innermost length
            out.push_str("    cmp $1, %r8\n    jl 90f\n    cmp 8(%r9), %r8\n    jg 90f\n    mov (%r9), %r11\n    test %r11, %r11\n    jz 90f\n    dec %r8\n    shl $4, %r8\n    add %r11, %r8\n    mov %rax, (%r8)\n    mov %rdx, 8(%r8)\n    jmp 92f\n90:\n    call hbc_bound_error\n92:\n");
            }
        }
        _ => unreachable!("cg_stmt_arrset: only ArrSet..ArrSet4 arms reach here"),
    }
}
