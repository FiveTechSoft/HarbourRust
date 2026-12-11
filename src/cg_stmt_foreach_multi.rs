// cg_stmt_foreach_multi, extracted from hbc.rs in round
// 212 (2026-12-11). Split of src/hbc.rs, same method as
// rounds 14-211: the code moved verbatim, modulo a uniform
// four-space dedent (the match sits one level shallower
// here; all 126 lines are code at indent 12 or more, no
// multiline-string continuations, unlike round 211). The
// inverse check in move212.py re-indents and compares 0
// lines different, before writing hbc.rs.
// Fourth arm extraction from cg_stmts, the statement
// dispatcher: the Stmt::ForEachMulti arm (126 lines), the
// lockstep multi-enumeration sibling of the ForEach arm
// moved in round 211. The variant is disjoint from every
// other arm, so a single replacement arm where the
// ForEachMulti arm stood preserves match order and
// exhaustiveness exactly (a handles guard would break
// exhaustiveness: cg_stmts has no wildcard arm, round-209
// lesson). One hidden pair per collection (all plain
// variables, per the checker; a fixed-size stack array is
// iterated in place via its static length), one bound slot
// holding the shortest length, one shared 1-based index
// (DESCEND runs it from the bound down to 1), one element
// slot per variable (retyped Dyn/Str, saved slot restored
// after), the element rebuilt per iteration from array
// cells, hash value words, string bytes or static cells,
// the enum key/end/index/value emitters armed around the
// body, and NEXT rewinds arena members and steps the index
// toward the condition. It takes the next label id.
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns arena_loop_members, cg_stmts, fresh_lbl,
// stmt_line, trace_location; thread-locals ENUM_KEY_EMIT,
// ENUM_END_EMIT, ENUM_INDEX_EMIT, ENUM_VALUE_EMIT; sibling
// modules cg_value and expr_ty (qualified at the use
// sites). All resolve via super::. cg_stmts is mutually
// recursive with this fn, fine across modules.
// No return/break/continue in code; 17 closures capture
// only arm parameters/locals and the thread-locals.
// NAME SHARING: module and fn share the name, so the one
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    arena_loop_members, cg_stmts, cg_value, expr_ty, fresh_lbl, stmt_line,
    trace_location, CgFrame, CgLocal, Expr, Sig, Stmt, Target, Ty,
    ENUM_END_EMIT, ENUM_INDEX_EMIT, ENUM_KEY_EMIT, ENUM_VALUE_EMIT,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_foreach_multi(s: &Stmt, env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, fname: &str, label: &mut usize, flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::ForEachMulti(n, vars, colls, body, ref desc) => {
            // Lockstep multi-enumeration (own probes m_*): one hidden
            // pair per collection, one bound slot holding the
            // SHORTEST length, one shared 1-based index, one element
            // slot per variable. DESCEND runs the shared index from
            // the bound down to 1. All collections are plain
            // variables (checker), so nothing owned is taken here.
            let id = *label;
            *label += 1;
            let amem = arena_loop_members(*n);
            let mark = env.len();
            let mut coll_offs = Vec::with_capacity(colls.len());
            let mut static_lens = Vec::with_capacity(colls.len());
            for coll in colls.iter() {
                let sa = matches!(coll, Expr::Var(ref cn) if matches!(env.iter().rev().find(|v| v.name == *cn).map(|v| v.ty), Some(Ty::Arr(_))));
                if sa {
                    static_lens.push(match env.iter().rev().find(|v| match coll { Expr::Var(cn) => v.name == *cn, _ => false }).map(|v| v.ty) { Some(Ty::Arr(k)) => k, _ => unreachable!("static_arr") });
                } else {
                    static_lens.push(0);
                }
                *frame += 16;
                let co = if sa {
                    match coll { Expr::Var(cn) => env.iter().rev().find(|v| v.name == *cn).expect("checked").off, _ => unreachable!("static_arr") }
                } else { *frame };
                coll_offs.push(co);
                if !sa {
                    cg_value::cg_value(coll, env, sigs, strs, out, target);
                    out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", co, co - 8));
                }
            }
            *frame += 8;
            let bound_off = *frame;
            for i in 0..colls.len() {
                if static_lens[i] > 0 {
                    out.push_str(&format!("    mov ${}, %rax\n", static_lens[i]));
                } else {
                    out.push_str(&format!("    mov -{}(%rbp), %rax\n", coll_offs[i] - 8));
                }
                if i == 0 {
                    out.push_str(&format!("    mov %rax, -{}(%rbp)\n", bound_off));
                } else {
                    let k = fresh_lbl();
                    out.push_str(&format!("    cmp -{}(%rbp), %rax\n    jge .Lfem{}\n    mov %rax, -{}(%rbp)\n.Lfem{}:\n", bound_off, k, bound_off, k));
                }
            }
            *frame += 8;
            let idx_off = *frame;
            if *desc {
                out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov %rax, -{}(%rbp)\n", bound_off, idx_off));
            } else {
                out.push_str(&format!("    movq $1, -{}(%rbp)\n", idx_off));
            }
            let mut lv_offs = Vec::with_capacity(vars.len());
            let mut saved_lv = Vec::with_capacity(vars.len());
            for (var, coll) in vars.iter().zip(colls.iter()) {
                *frame += 16;
                lv_offs.push(*frame);
                let ct = expr_ty::expr_ty(coll, env, sigs);
                let kl = env.iter().position(|v| v.name == *var).expect("checker found the local");
                saved_lv.push((env[kl].ty.clone(), env[kl].off));
                env[kl].ty = if matches!(ct, Ty::Str | Ty::StrOwn) { Ty::Str } else { Ty::Dyn };
                env[kl].off = *frame;
            }
            out.push_str(&format!(".Lfec_{}_{}:\n", fname, id));
            trace_location(fname.split("__br").next().unwrap_or(fname), stmt_line(s), strs, out);
            if *desc {
                out.push_str(&format!("    mov -{}(%rbp), %rax\n    cmp $1, %rax\n    jl .Lfee_{}_{}\n", idx_off, fname, id));
            } else {
                out.push_str(&format!("    mov -{}(%rbp), %rax\n    cmp -{}(%rbp), %rax\n    jg .Lfee_{}_{}\n", idx_off, bound_off, fname, id));
            }
            if amem.is_some() { out.push_str("    call hbc_arena_mark\n"); }
            for i in 0..vars.len() {
                let co = coll_offs[i];
                let lo = lv_offs[i];
                if static_lens[i] > 0 {
                    out.push_str(&format!("    mov -{}(%rbp), %rax\n    dec %rax\n    shl $3, %rax\n    lea -{}(%rbp), %r11\n    add %r11, %rax\n    mov (%rax), %rdx\n    xor %eax, %eax\n", idx_off, co));
                } else {
                    let ct = expr_ty::expr_ty(&colls[i], env, sigs);
                    out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov -{}(%rbp), %rax\n    dec %rax\n", co, idx_off));
                    match ct {
                        Ty::Str | Ty::StrOwn => out.push_str("    add %r11, %rax\n    mov $1, %edx\n"),
                        Ty::Hash => out.push_str("    shl $5, %rax\n    add %r11, %rax\n    mov 16(%rax), %rcx\n    mov 24(%rax), %rdx\n    mov %rcx, %rax\n"),
                        _ => out.push_str("    shl $4, %rax\n    add %r11, %rax\n    mov (%rax), %rcx\n    mov 8(%rax), %rdx\n    mov %rcx, %rax\n"),
                    }
                }
                out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", lo, lo - 8));
            }
            let mut inner = flow.to_vec();
            inner.push(CgFrame::Loop(format!(".Lfen_{}_{}", fname, id), format!(".Lfee_{}_{}", fname, id), amem.as_ref().map(|_| (*n, true))));
            for i in 0..vars.len() {
                let ct = expr_ty::expr_ty(&colls[i], env, sigs);
                ENUM_KEY_EMIT.with(|v|v.borrow_mut().push((vars[i].clone(),coll_offs[i],idx_off,ct==Ty::Hash)));
                ENUM_END_EMIT.with(|v|v.borrow_mut().push((vars[i].clone(),idx_off,static_lens[i]>0,if static_lens[i]>0 {static_lens[i]} else {coll_offs[i]-8})));
                ENUM_INDEX_EMIT.with(|v|v.borrow_mut().push((vars[i].clone(),idx_off)));
                if matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash) && static_lens[i] == 0 { ENUM_VALUE_EMIT.with(|v|v.borrow_mut().push((vars[i].clone(),coll_offs[i],idx_off,if ct==Ty::Hash { 1 } else if matches!(ct, Ty::DArrS | Ty::DArrU) { 2 } else { 0 }))); }
            }
            cg_stmts(body, env, frame, sigs, strs, out, target, fname, label, &inner, slots, dyn_names, byref_names);
            for i in 0..vars.len() {
                let ct = expr_ty::expr_ty(&colls[i], env, sigs);
                if matches!(ct, Ty::DArr | Ty::DArrU | Ty::DArrS | Ty::Hash) && static_lens[i] == 0 { ENUM_VALUE_EMIT.with(|v|{v.borrow_mut().pop();}); }
                ENUM_INDEX_EMIT.with(|v|{v.borrow_mut().pop();});
                ENUM_KEY_EMIT.with(|v|{v.borrow_mut().pop();});
                ENUM_END_EMIT.with(|v|{v.borrow_mut().pop();});
            }
            for (var, sv) in vars.iter().zip(saved_lv.into_iter()) {
                let kl = env.iter().position(|v| v.name == *var).expect("checker found the local");
                env[kl].ty = sv.0;
                env[kl].off = sv.1;
            }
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
                out.push_str(&format!("    decq -{}(%rbp)\n    jmp .Lfec_{}_{}\n", idx_off, fname, id));
            } else {
                out.push_str(&format!("    incq -{}(%rbp)\n    jmp .Lfec_{}_{}\n", idx_off, fname, id));
            }
            out.push_str(&format!(".Lfee_{}_{}:\n", fname, id));
        }
        _ => unreachable!("cg_stmt_foreach_multi: only ForEachMulti reaches here"),
    }
}
