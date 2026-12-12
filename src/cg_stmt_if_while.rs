// cg_stmt_if_while, extracted from hbc.rs in round 209
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-208: the code moved verbatim (uniform four-space
// dedent, as the match sits one level shallower here; the
// inverse check in move209.py re-indents and compares
// 0 lines different, before writing hbc.rs).
// This is the first arm extraction from cg_stmts, the
// statement dispatcher: the contiguous If arm (15 lines)
// and While arm (31 lines), 46 lines in all. The variants
// are disjoint from every other arm, so a single
// or-pattern replacement arm where the If arm stood
// preserves match order and exhaustiveness exactly (a
// handles guard would break exhaustiveness: cg_stmts has
// no wildcard arm). The If arm emits the then/else/end
// label triple around recursive cg_stmts calls with env
// truncation; the While arm emits the while/body/endw
// triple, re-traces a raising or non-Bool header per
// iteration, pushes a loop flow frame (exit/loop targets
// plus the optional arena mark), and rewinds/clears arena
// members after the body. Both take the next label id.
// FREE NAMES: types CgFrame, CgLocal, Sig, Stmt, Target,
// Ty; fns arena_loop_members, cg_cond_jump, cg_stmts,
// stmt_line, trace_location; sibling modules
// expr_may_raise_or_call and expr_ty (qualified at the
// use sites). All resolve via super::. cg_stmts is
// mutually recursive with this fn, fine across modules.
// No return/break/continue; two closures (one ignoring
// its argument for the arena frame, one finding an arena
// member in env) capture only arm parameters/locals.
// NAME SHARING: module and fn share the name, so the one
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    arena_loop_members, cg_cond_jump, cg_stmts, expr_may_raise_or_call, expr_ty,
    stmt_line, trace_location, CgFrame, CgLocal, Sig, Stmt, Target, Ty,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_if_while(s: &Stmt, env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, fname: &str, label: &mut usize, flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::If(_, cond, then_s, else_s) => {
            let id = *label;
            *label += 1;
            cg_cond_jump::cg_cond_jump(cond, env, sigs, strs, out, target, &format!(".Lthen_{}_{}", fname, id));
            out.push_str(&format!("    jmp .Lelse_{}_{}\n", fname, id));
            out.push_str(&format!(".Lthen_{}_{}:\n", fname, id));
            let mark = env.len();
            cg_stmts(then_s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names);
            env.truncate(mark);
            out.push_str(&format!("    jmp .Lend_{}_{}\n", fname, id));
            out.push_str(&format!(".Lelse_{}_{}:\n", fname, id));
            cg_stmts(else_s, env, frame, sigs, strs, out, target, fname, label, flow, slots, dyn_names, byref_names);
            env.truncate(mark);
            out.push_str(&format!(".Lend_{}_{}:\n", fname, id));
        }
        Stmt::While(n, cond, body) => {
            let id = *label;
            *label += 1;
            let amem = arena_loop_members(*n);
            out.push_str(&format!(".Lwhile_{}_{}:\n", fname, id));
            // The While header re-emits per iteration under the same
            // contextual rule as the statement gate above: a non-Bool
            // condition coerces through hbc_dyn_to_log and can raise.
            if expr_may_raise_or_call::expr_may_raise_or_call(cond, env, sigs) || expr_ty::expr_ty(cond, env, sigs) != Ty::Bool {
                trace_location(fname.split("__br").next().unwrap_or(fname), stmt_line(s), strs, out);
            }
            cg_cond_jump::cg_cond_jump(cond, env, sigs, strs, out, target, &format!(".Lbody_{}_{}", fname, id));
            out.push_str(&format!("    jmp .Lendw_{}_{}\n", fname, id));
            out.push_str(&format!(".Lbody_{}_{}:\n", fname, id));
            if amem.is_some() { out.push_str("    call hbc_arena_mark\n"); }
            let mark = env.len();
            let mut inner = flow.to_vec();
            inner.push(CgFrame::Loop(format!(".Lwhile_{}_{}", fname, id), format!(".Lendw_{}_{}", fname, id), amem.as_ref().map(|_| (*n, false))));
            cg_stmts(body, env, frame, sigs, strs, out, target, fname, label, &inner, slots, dyn_names, byref_names);
            if let Some(mems) = &amem {
                out.push_str("    call hbc_arena_rewind\n");
                for m in mems {
                    if let Some(v) = env.iter().rev().find(|v| v.name == *m) {
                        out.push_str(&format!("    movq $0, -{}(%rbp)\n", v.off));
                    }
                }
            }
            env.truncate(mark);
            out.push_str(&format!("    jmp .Lwhile_{}_{}\n", fname, id));
            out.push_str(&format!(".Lendw_{}_{}:\n", fname, id));
        }
        _ => unreachable!("cg_stmt_if_while: only If/While reach here"),
    }
}
