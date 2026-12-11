// cg_stmt_for, extracted from hbc.rs in round 210
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-209: the code moved verbatim (uniform four-space
// dedent, as the match sits one level shallower here; the
// inverse check in move210.py re-indents and compares
// 0 lines different, before writing hbc.rs).
// Second arm extraction from cg_stmts, the statement
// dispatcher: the Stmt::For arm (76 lines). The variant is
// disjoint from every other arm, so a single replacement
// arm where the For arm stood preserves match order and
// exhaustiveness exactly (a handles guard would break
// exhaustiveness: cg_stmts has no wildcard arm, round-209
// lesson). The arm evaluates START once into a reused or
// fresh counter slot (a Dyn counter is freed and re-tagged),
// re-evaluates TO at every condition (a numeric Dyn TO
// compares through hbc_dynxcmp_n, otherwise a plain cmp
// whose sense follows the STEP sign, re-observed per
// iteration for a non-literal STEP via the forneg/forbody
// labels), pushes a loop flow frame (forn/fore targets plus
// the optional arena mark), rewinds/clears arena members at
// NEXT, and advances the counter with an overflow exit to
// the fore label. It takes the next label id.
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns arena_loop_members, cg_i64_tagged,
// cg_stmts, size_of; sibling modules cg_dyn_free_old,
// cg_value, expr_ty and method_arrays (qualified at the use
// sites). All resolve via super::. cg_stmts is mutually
// recursive with this fn, fine across modules.
// No return/break/continue; five closures (counter lookup
// x2, offset map, arena-frame tag, arena-member find)
// capture only arm parameters/locals.
// NAME SHARING: module and fn share the name, so the one
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    arena_loop_members, cg_dyn_free_old, cg_i64_tagged, cg_stmts, cg_value,
    expr_ty, method_arrays, size_of, CgFrame, CgLocal, Expr, Sig, Stmt, Target, Ty,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_for(s: &Stmt, env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, fname: &str, label: &mut usize, flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::For(n, var, start, end, step, body) => {
            let id = *label;
            *label += 1;
            let amem = arena_loop_members(*n);
            let mark = env.len();
            // START runs once. TO runs at every condition, including
            // the final failed comparison (fresh Harbour differential).
            // Dynamic STEP is observed after TO and again at NEXT.
            // Reuse (hk323): an already-visible integer slot is the
            // counter; otherwise a fresh slot.
            let dyn_counter=env.iter().rev().any(|v|v.name==*var&&v.ty==Ty::Dyn);
            let reuse_off = env.iter().rev().find(|v| v.name == *var && matches!(v.ty,Ty::I64|Ty::Dyn)).map(|v| v.off);
            cg_value::cg_value(start, env, sigs, strs, out, target);
            if method_arrays::active() && expr_ty::expr_ty(start,env,sigs)==Ty::Dyn{method_arrays::integer(start,out);}
            let i_off = if let Some(o) = reuse_off { o } else { *frame += size_of(Ty::I64); *frame };
            if dyn_counter {
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                cg_dyn_free_old::cg_dyn_free_old(out,i_off);
                out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
                cg_i64_tagged(out);
            }
            out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", i_off,i_off-8));
            *frame += 8;
            let end_off = *frame;
            if reuse_off.is_none() {
                env.push(CgLocal { name: var.clone(), ty: Ty::I64, off: i_off });
            }
            out.push_str(&format!(".Lforc_{}_{}:\n", fname, id));
            cg_value::cg_value(end, env, sigs, strs, out, target);
            let numeric_dyn_to = expr_ty::expr_ty(end,env,sigs)==Ty::Dyn && !method_arrays::active();
            if numeric_dyn_to {
                let positive=matches!(step,Expr::Int(v) if v.parse::<i64>().expect("checked")>0);
                out.push_str(&format!("    mov %rax, %rcx\n    mov %rdx, %r8\n    xor %eax, %eax\n    mov -{}(%rbp), %rdx\n    mov ${}, %r9d\n    call hbc_dynxcmp_n\n    test %rax, %rax\n    {} .Lfore_{}_{}\n",if dyn_counter{i_off-8}else{i_off},if positive{2}else{1},if positive{"jg"}else{"js"},fname,id));
            } else {
            if method_arrays::active() && expr_ty::expr_ty(end,env,sigs)==Ty::Dyn{method_arrays::integer(end,out);}
            out.push_str(&format!("    mov %rax, -{}(%rbp)\n", end_off));
            out.push_str(&format!("    mov -{}(%rbp), %rax\n", if dyn_counter{i_off-8}else{i_off}));
            out.push_str(&format!("    cmp -{}(%rbp), %rax\n", end_off));
            if let Expr::Int(v)=step {
                out.push_str(&format!("    {} .Lfore_{}_{}\n",if v.parse::<i64>().expect("checked")>0{"jg"}else{"jl"},fname,id));
            } else {
                cg_value::cg_value(step,env,sigs,strs,out,target);
                out.push_str(&format!("    test %rax, %rax\n    js .Lforneg_{fname}_{id}\n    mov -{counter}(%rbp), %rax\n    cmp -{end_off}(%rbp), %rax\n    jg .Lfore_{fname}_{id}\n    jmp .Lforbody_{fname}_{id}\n.Lforneg_{fname}_{id}:\n    mov -{counter}(%rbp), %rax\n    cmp -{end_off}(%rbp), %rax\n    jl .Lfore_{fname}_{id}\n.Lforbody_{fname}_{id}:\n",counter=if dyn_counter{i_off-8}else{i_off}));
            }
            }
            if amem.is_some() { out.push_str("    call hbc_arena_mark\n"); }
            let mut inner = flow.to_vec();
            inner.push(CgFrame::Loop(format!(".Lforn_{}_{}", fname, id), format!(".Lfore_{}_{}", fname, id), amem.as_ref().map(|_| (*n, true))));
            cg_stmts(body, env, frame, sigs, strs, out, target, fname, label, &inner, slots, dyn_names, byref_names);
            out.push_str(&format!(".Lforn_{}_{}:\n", fname, id));
            if let Some(mems) = &amem {
                out.push_str("    call hbc_arena_rewind\n");
                for m in mems {
                    if let Some(v) = env.iter().rev().find(|v| v.name == *m) {
                        out.push_str(&format!("    movq $0, -{}(%rbp)\n", v.off));
                    }
                }
            }
            env.truncate(mark);
            out.push_str(&format!("    mov -{}(%rbp), %rax\n", if dyn_counter{i_off-8}else{i_off}));
            if let Expr::Int(v)=step {out.push_str(&format!("    add ${}, %rax\n",v));}
            else {
                cg_value::cg_value(step,env,sigs,strs,out,target);
                out.push_str(&format!("    add -{}(%rbp), %rax\n",if dyn_counter{i_off-8}else{i_off}));
            }
            // Advancing past the i64 range would wrap the counter and
            // the loop would not terminate: overflow ends the loop.
            out.push_str(&format!("    jo .Lfore_{}_{}\n", fname, id));
            if dyn_counter {
                out.push_str(&format!("    mov %rax, -{}(%rbp)\n    movq $0, -{}(%rbp)\n",i_off-8,i_off));
            } else {
                out.push_str(&format!("    mov %rax, -{}(%rbp)\n    movq $0, -{}(%rbp)\n", i_off,i_off-8));
            }
            out.push_str(&format!("    jmp .Lforc_{}_{}\n", fname, id));
            out.push_str(&format!(".Lfore_{}_{}:\n", fname, id));
        }
        _ => unreachable!("cg_stmt_for: only For reaches here"),
    }
}
