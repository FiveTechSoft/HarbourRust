// cg_stmt_foreach, extracted from hbc.rs in round 211
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-210: the code moved verbatim. Unlike the If/While and
// For arms, this arm carries multiline string literals whose
// continuation lines sit at indent 0/4 (152 of 369 lines);
// those move byte-verbatim, and only the 217 code lines
// dedent by four spaces (the match sits one level shallower
// here). The inverse check in move211.py re-indents code
// lines (module indent >= 8, string lines <= 4, so the split
// is unambiguous) and compares 0 lines different, before
// writing hbc.rs.
// Third arm extraction from cg_stmts, the statement
// dispatcher: the Stmt::ForEach arm (369 lines). The variant
// is disjoint from every other arm, so a single replacement
// arm where the ForEach arm stood preserves match order and
// exhaustiveness exactly (a handles guard would break
// exhaustiveness: cg_stmts has no wildcard arm, round-209
// lesson). Object collections delegate whole to
// cg_foreach_obj; otherwise the collection is evaluated once
// into a hidden pair (a variable borrowed, a call result an
// owned temporary freed before re-evaluation, an indexed
// child of a nested array borrowed with bounds checks, a
// fixed-size stack array iterated in place), the 1-based
// index and the loop variable get hidden slots (the variable
// retyped Dyn/Str/DArrRef, its saved slot restored after),
// the element is rebuilt per iteration from array cells,
// hash value words, string bytes or static cells, the enum
// key/end/index/value emitters are armed around the body,
// and NEXT (the fen label) rewinds arena members and steps
// the index toward the fec condition, DESCEND included. It
// takes the next label id.
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns arena_loop_members, cg_expr, cg_stmts,
// foreach_strarr_has_assign, foreach_string_body_safe_m,
// fresh_lbl, stmt_line, trace_location; thread-locals
// ENUM_KEY_EMIT, ENUM_END_EMIT, ENUM_INDEX_EMIT,
// ENUM_VALUE_EMIT; sibling modules cg_foreach_obj, cg_value,
// expr_ty and vas (qualified at the use sites). All resolve
// via super::. cg_stmts is mutually recursive with this fn,
// fine across modules.
// No return/break/continue in code (the word return occurs
// once in a body comment); 29 closures capture only arm
// parameters/locals and the thread-locals.
// NAME SHARING: module and fn share the name, so the one
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    arena_loop_members, cg_expr, cg_foreach_obj, cg_stmts, cg_value, expr_ty,
    foreach_strarr_has_assign, foreach_string_body_safe_m, fresh_lbl, stmt_line,
    trace_location, vas, CgFrame, CgLocal, Expr, Sig, Stmt, Target, Ty,
    ENUM_END_EMIT, ENUM_INDEX_EMIT, ENUM_KEY_EMIT, ENUM_VALUE_EMIT,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_foreach(s: &Stmt, env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, fname: &str, label: &mut usize, flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::ForEach(n, var, coll, body, ref desc) => {
            let id = *label;
            *label += 1;
            // Object collection (S12a; own probes fe1-fe5): the whole
            // protocol loop is self-contained in cg_foreach_obj; the
            // array/hash/string machinery below is untouched.
            if matches!(coll, Expr::Var(ref cn) if matches!(env.iter().rev().find(|v| v.name == *cn).map(|v| &v.ty), Some(Ty::Obj(_)))) {
                cg_foreach_obj::cg_foreach_obj(*n, var, coll, body, *desc, id, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names);
            } else {
            let amem = arena_loop_members(*n);
            let mark = env.len();
            // The collection is evaluated ONCE into a hidden pair.
            // A VARIABLE is borrowed (never freed here); a CALL
            // RESULT is an owned temporary in a registered slot:
            // the prologue zeroed it and the epilogue frees it on
            // every exit path (natural, `exit`, `return`), so a
            // statement that runs again (an enclosing loop) must
            // free the previous temporary first. The index is
            // 1-based like Harbour. The current element is rebuilt
            // as a Dyn pair on every iteration: {tag, payload}
            // directly from the 16-byte array cells, the value
            // words of the 32-byte hash entries, or a tag-0 pair
            // for static i64 arrays.
            // A fixed-size stack array iterates in place: the cells
            // are the OWNER's own frame slot (no snapshot copy; the
            // length is the static k, patched into the loop-end test).
            let static_arr = matches!(coll, Expr::Var(ref cn) if matches!(env.iter().rev().find(|v| v.name == *cn).map(|v| v.ty), Some(Ty::Arr(_))));
            let static_len = if static_arr {
                match env.iter().rev().find(|v| match coll { Expr::Var(cn) => v.name == *cn, _ => false }).map(|v| v.ty) { Some(Ty::Arr(k)) => k, _ => unreachable!("static_arr") }
            } else { 0 };
            // Keep hidden slot reservation in lockstep with layout_locals,
            // even when static iteration uses the owner's inline cells.
            *frame += 16;
            let coll_off = if static_arr {
                match coll { Expr::Var(cn) => env.iter().rev().find(|v| v.name == *cn).expect("checked").off, _ => unreachable!("static_arr") }
            } else {
                *frame
            };
            if matches!(coll, Expr::Call(..)) {
                let fl = fresh_lbl();
                match expr_ty::expr_ty(coll, env, sigs) {
                    Ty::Hash => out.push_str(&format!("    mov -{}(%rbp), %rdi
    test %rdi, %rdi
    je .Lfetf{}
    mov -{}(%rbp), %rsi
    call hbc_hfree
.Lfetf{}:
    movq $0, -{}(%rbp)
", coll_off, fl, coll_off - 8, fl, coll_off)),
                    Ty::DArrS => out.push_str(&format!("    mov -{}(%rbp), %rdi
    test %rdi, %rdi
    je .Lfetf{}
    mov -{}(%rbp), %rsi
    call hbc_sfree
.Lfetf{}:
    movq $0, -{}(%rbp)
", coll_off, fl, coll_off - 8, fl, coll_off)),
                    _ => vas::emit_flat(out, &format!("    mov -{}(%rbp), %rdi
    test %rdi, %rdi
    je .Lfetf{}
    mov -{}(%rbp), %rdx
    call hbc_float_cells_release
    mov $16, %esi
    call hbc_free
.Lfetf{}:
    movq $0, -{}(%rbp)
", coll_off, fl,coll_off-8, fl, coll_off)),
                }
            }
            if let Expr::Index(id, ie) = coll {
                if matches!(env.iter().rev().find(|v| v.name == *id).map(|v| v.ty), Some(Ty::DArr2)) {
                    // Borrow the child (ptr, len) from the root's
                    // cell: the index evaluates ONCE and is
                    // bounds-checked; a NIL casilla (null child)
                    // is Harbour's BASE/1068 condition (hk58) -
                    // hbc_arracc_error, a clean named exit 1,
                    // registered failure mode. Nothing owned here.
                    let v = env.iter().rev().find(|v| v.name == *id).expect("checked");
                    if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                        cg_expr(ie, env, sigs, strs, out, target);
                        out.push_str("    call hbc_dyn_to_i64\n");
                    } else {
                        cg_expr(ie, env, sigs, strs, out, target);
                    }
                    let fl2 = fresh_lbl();
                    out.push_str(&format!("    cmp $1, %rax\n    jl .Lfeb{}\n    cmp -{}(%rbp), %rax\n    jg .Lfeb{}\n", fl2, v.off - 8, fl2));
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n    dec %rax\n    shl $4, %rax\n    add %r11, %rax\n    mov 8(%rax), %rdx\n    mov (%rax), %rcx\n    test %rcx, %rcx\n    je .Lfen{}\n    mov %rcx, %rax\n    jmp .Lfeo{}\n.Lfeb{}:\n    call hbc_bound_error\n.Lfen{}:\n    call hbc_arracc_error\n.Lfeo{}:\n", v.off, fl2, fl2, fl2, fl2, fl2));
                } else {
                    cg_value::cg_value(coll, env, sigs, strs, out, target);
                }
            } else if let Expr::Index2(id, ie, ie2) = coll {
                if matches!(env.iter().rev().find(|v| v.name == *id).map(|v| v.ty), Some(Ty::DArr3) | Some(Ty::DArr4)) {
                    // Depth-3 borrow (hk60-hk64; the same two-level
                    // walk borrows a[i][j] of a FOUR-level root for
                    // the borrowed-array loop variable, hk118):
                    // evaluate each index
                    // ONCE, bounds-check each level, load the level-2
                    // then the level-1 cell; a NIL casilla at either
                    // level is the BASE/1068 failure mode
                    // (hbc_arracc_error). Nothing owned here.
                    let v = env.iter().rev().find(|v| v.name == *id).expect("checked");
                    if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                        cg_expr(ie, env, sigs, strs, out, target);
                        out.push_str("    call hbc_dyn_to_i64
");
                    } else {
                        cg_expr(ie, env, sigs, strs, out, target);
                    }
                    let fl2 = fresh_lbl();
                    out.push_str(&format!("    cmp $1, %rax
    jl .Lfeb{}
    cmp -{}(%rbp), %rax
    jg .Lfeb{}
", fl2, v.off - 8, fl2));
                    out.push_str(&format!("    mov -{}(%rbp), %r11
    dec %rax
    shl $4, %rax
    add %r11, %rax
    mov 8(%rax), %rdx
    mov (%rax), %rcx
    test %rcx, %rcx
    je .Lfen{}
    push %rcx
    push %rdx
", v.off, fl2));
                    if expr_ty::expr_ty(ie2, env, sigs) == Ty::Dyn {
                        cg_expr(ie2, env, sigs, strs, out, target);
                        out.push_str("    call hbc_dyn_to_i64
");
                    } else {
                        cg_expr(ie2, env, sigs, strs, out, target);
                    }
                    out.push_str(&format!("    pop %rdx
    pop %rcx
    cmp $1, %rax
    jl .Lfeb{}
    cmp %rdx, %rax
    jg .Lfeb{}
    dec %rax
    shl $4, %rax
    add %rcx, %rax
    mov 8(%rax), %rdx
    mov (%rax), %rcx
    test %rcx, %rcx
    je .Lfen{}
    mov %rcx, %rax
    jmp .Lfeo{}
.Lfeb{}:
    call hbc_bound_error
.Lfen{}:
    call hbc_arracc_error
.Lfeo{}:
", fl2, fl2, fl2, fl2, fl2, fl2, fl2));
                } else {
                    cg_value::cg_value(coll, env, sigs, strs, out, target);
                }
            } else if let Expr::Index3(id, ie, ie2, ie3) = coll {
                if matches!(env.iter().rev().find(|v| v.name == *id).map(|v| v.ty), Some(Ty::DArr4)) {
                    // Depth-4 borrow (hk109/hk110): evaluate each
                    // index ONCE, left to right, bounds-check each
                    // level, walk to the level-3 child; a NIL
                    // casilla at any level is the BASE/1068 failure
                    // mode (hbc_arracc_error). Nothing owned here.
                    let v = env.iter().rev().find(|v| v.name == *id).expect("checked");
                    if expr_ty::expr_ty(ie, env, sigs) == Ty::Dyn {
                        cg_expr(ie, env, sigs, strs, out, target);
                        out.push_str("    call hbc_dyn_to_i64
");
                    } else {
                        cg_expr(ie, env, sigs, strs, out, target);
                    }
                    let fl2 = fresh_lbl();
                    out.push_str(&format!("    cmp $1, %rax
    jl .Lfeb{}
    cmp -{}(%rbp), %rax
    jg .Lfeb{}
    mov -{}(%rbp), %r11
    dec %rax
    shl $4, %rax
    add %r11, %rax
    mov 8(%rax), %rdx
    mov (%rax), %rcx
    test %rcx, %rcx
    je .Lfen{}
    push %rcx
    push %rdx
", fl2, v.off - 8, fl2, v.off, fl2));
                    if expr_ty::expr_ty(ie2, env, sigs) == Ty::Dyn {
                        cg_expr(ie2, env, sigs, strs, out, target);
                        out.push_str("    call hbc_dyn_to_i64
");
                    } else {
                        cg_expr(ie2, env, sigs, strs, out, target);
                    }
                    out.push_str(&format!("    pop %rdx
    pop %rcx
    cmp $1, %rax
    jl .Lfeb{}
    cmp %rdx, %rax
    jg .Lfeb{}
    dec %rax
    shl $4, %rax
    add %rcx, %rax
    mov 8(%rax), %rdx
    mov (%rax), %rcx
    test %rcx, %rcx
    je .Lfen{}
    push %rcx
    push %rdx
", fl2, fl2, fl2));
                    if expr_ty::expr_ty(ie3, env, sigs) == Ty::Dyn {
                        cg_expr(ie3, env, sigs, strs, out, target);
                        out.push_str("    call hbc_dyn_to_i64
");
                    } else {
                        cg_expr(ie3, env, sigs, strs, out, target);
                    }
                    out.push_str(&format!("    pop %rdx
    pop %rcx
    cmp $1, %rax
    jl .Lfeb{}
    cmp %rdx, %rax
    jg .Lfeb{}
    dec %rax
    shl $4, %rax
    add %rcx, %rax
    mov 8(%rax), %rdx
    mov (%rax), %rcx
    test %rcx, %rcx
    je .Lfen{}
    mov %rcx, %rax
    jmp .Lfeo{}
.Lfeb{}:
    call hbc_bound_error
.Lfen{}:
    call hbc_arracc_error
.Lfeo{}:
", fl2, fl2, fl2, fl2, fl2, fl2, fl2));
                } else {
                    cg_value::cg_value(coll, env, sigs, strs, out, target);
                }
            } else if !static_arr {
                cg_value::cg_value(coll, env, sigs, strs, out, target);
            }
            if !static_arr {
                out.push_str(&format!("    mov %rax, -{}(%rbp)
    mov %rdx, -{}(%rbp)
", coll_off, coll_off - 8));
            }
            *frame += 8;
            let idx_off = *frame;
            if *desc {
                if static_arr {
                    out.push_str(&format!("    movq ${}, -{}(%rbp)\n", static_len, idx_off));
                } else {
                    out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov %rax, -{}(%rbp)\n", coll_off - 8, idx_off));
                }
            } else {
            out.push_str(&format!("    movq $1, -{}(%rbp)
", idx_off));
            }
            *frame += 16;
            let lv_off = *frame;
            let ct = expr_ty::expr_ty(coll, env, sigs);
            let kl = env.iter().position(|v| v.name == *var).expect("checker found the local");
            let saved_lv = (env[kl].ty, env[kl].off);
            // a[i][j] of a four-level root (hk118/hk119): the loop
            // variable is a borrowed FLAT child array - its slot
            // holds the ADDRESS of the current {ptr, len} casilla
            // (the DArrRef param layout), so reads, writes and
            // len go through the shared memory.
            let lv_borrow = matches!(coll, Expr::Index2(id2, _, _) if matches!(env.iter().rev().find(|v| v.name == *id2).map(|v| v.ty), Some(Ty::DArr4)));
            let strarr_iter = ct == Ty::DArrS && matches!(coll, Expr::Var(_)) && foreach_strarr_has_assign(body) && foreach_string_body_safe_m(body, var, true);
            env[kl].ty = if lv_borrow { Ty::DArrRef } else if matches!(ct, Ty::Str | Ty::StrOwn) || strarr_iter { Ty::Str } else { Ty::Dyn };
            env[kl].off = lv_off;
            out.push_str(&format!(".Lfec_{}_{}:
", fname, id));
            trace_location(fname.split("__br").next().unwrap_or(fname), stmt_line(s), strs, out);
            if *desc {
                out.push_str(&format!("    mov -{}(%rbp), %rax
    cmp $1, %rax
    jl .Lfee_{}_{}
", idx_off, fname, id));
            } else if static_arr {
                out.push_str(&format!("    mov -{}(%rbp), %rax
    cmp ${}, %rax
    jg .Lfee_{}_{}
", idx_off, static_len, fname, id));
            } else {
                out.push_str(&format!("    mov -{}(%rbp), %rax
    cmp -{}(%rbp), %rax
    jg .Lfee_{}_{}
", idx_off, coll_off - 8, fname, id));
            }
            if amem.is_some() { out.push_str("    call hbc_arena_mark\n"); }
            out.push_str(&format!("    mov -{}(%rbp), %r11
    mov -{}(%rbp), %rax
    dec %rax
", coll_off, idx_off));
            if lv_borrow {
                // The slot holds the casilla ADDRESS (single word).
                out.push_str("    shl $4, %rax
    add %r11, %rax
");
                out.push_str(&format!("    mov %rax, -{}(%rbp)
", lv_off));
            } else {
            match ct {
                Ty::Str | Ty::StrOwn => out.push_str("    add %r11, %rax\n    mov $1, %edx\n"),
                Ty::DArrS if strarr_iter => { let fl = fresh_lbl(); out.push_str(&format!("    shl $4, %rax\n    add %r11, %rax\n    @HBC_TAG_KIND@cmpq $2, (%rax)@HBC_TAG_END@\n    jne .Lfsn{}\n    mov 8(%rax), %rax\n    mov -8(%rax), %rdx\n    jmp .Lfso{}\n.Lfsn{}:\n    call hbc_arracc_error\n.Lfso{}:\n", fl, fl, fl, fl)); }
                Ty::Arr(_) => out.push_str(&format!("    shl $3, %rax
    lea -{}(%rbp), %r11
    add %r11, %rax
    mov (%rax), %rdx
    xor %eax, %eax
", coll_off)),
                Ty::Hash => out.push_str("    shl $5, %rax
    add %r11, %rax
    mov 16(%rax), %rcx
    mov 24(%rax), %rdx
    mov %rcx, %rax
"),
                _ => out.push_str("    shl $4, %rax
    add %r11, %rax
    mov (%rax), %rcx
    mov 8(%rax), %rdx
    mov %rcx, %rax
"),
            }
            out.push_str(&format!("    mov %rax, -{}(%rbp)
    mov %rdx, -{}(%rbp)
", lv_off, lv_off - 8));
            }
            let mut inner = flow.to_vec();
            inner.push(CgFrame::Loop(format!(".Lfen_{}_{}", fname, id), format!(".Lfee_{}_{}", fname, id), amem.as_ref().map(|_| (*n, true))));
            ENUM_KEY_EMIT.with(|v|v.borrow_mut().push((var.clone(),coll_off,idx_off,ct==Ty::Hash)));
            ENUM_END_EMIT.with(|v|v.borrow_mut().push((var.clone(),idx_off,static_arr,if static_arr {static_len} else {coll_off-8})));
            ENUM_INDEX_EMIT.with(|v|v.borrow_mut().push((var.clone(),idx_off)));
            if matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash) && !lv_borrow && !static_arr { ENUM_VALUE_EMIT.with(|v|v.borrow_mut().push((var.clone(),coll_off,idx_off,if ct==Ty::Hash { 1 } else if matches!(ct, Ty::DArrS | Ty::DArrU) { 2 } else { 0 }))); }
            cg_stmts(body, env, frame, sigs, strs, out, target, fname, label, &inner, slots, dyn_names, byref_names);
            if matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash) && !lv_borrow && !static_arr { ENUM_VALUE_EMIT.with(|v|{v.borrow_mut().pop();}); }
            ENUM_INDEX_EMIT.with(|v|{v.borrow_mut().pop();});
            ENUM_KEY_EMIT.with(|v|{v.borrow_mut().pop();});
            ENUM_END_EMIT.with(|v|{v.borrow_mut().pop();});
            env[kl].ty = saved_lv.0;
            env[kl].off = saved_lv.1;
            out.push_str(&format!(".Lfen_{}_{}:\n", fname, id));
            if let Some(mems) = &amem {
                out.push_str("    call hbc_arena_rewind\n");
                for m in mems {
                    if let Some(v) = env.iter().rev().find(|v| v.name == *m) {
                        out.push_str(&format!("    movq $0, -{}(%rbp)\n", v.off));
                    }
                }
            }
            env.truncate(mark);
            if *desc {
                out.push_str(&format!("    decq -{}(%rbp)
    jmp .Lfec_{}_{}
", idx_off, fname, id));
            } else {
                out.push_str(&format!("    incq -{}(%rbp)
    jmp .Lfec_{}_{}
", idx_off, fname, id));
            }
            out.push_str(&format!(".Lfee_{}_{}:
", fname, id));
            }
        }
        _ => unreachable!("cg_stmt_foreach: only ForEach reaches here"),
    }
}
