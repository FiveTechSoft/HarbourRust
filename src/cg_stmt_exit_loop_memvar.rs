// cg_stmt_exit_loop_memvar, extracted from hbc.rs in
// round 215 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-214: the code moved verbatim,
// modulo a uniform four-space dedent (the match sits
// one level shallower here; all 42 lines are code
// lines, no multiline-string continuations). The
// inverse check in move215.py re-indents and compares
// 0 lines different, before writing hbc.rs.
// Seventh arm extraction from cg_stmts, the statement
// dispatcher: the contiguous Stmt::Exit (13 lines),
// Stmt::Loop (18), Stmt::MemvarUse (5) and
// Stmt::MemvarDecl/MemvarSet (6) arms, moved together.
// The variants are disjoint from every other arm, so a
// single or-pattern replacement arm where Exit stood
// preserves match order and exhaustiveness exactly (a
// handles guard would break exhaustiveness: cg_stmts
// has no wildcard arm, round-209 lesson). Exit jumps
// to the innermost loop end (rewinding the iteration
// arena mark inline when one is pending) or out of a
// switch. Loop jumps to the innermost loop continue
// label, rewinding and clearing arena members inline
// for a while head. MemvarUse only registers the slot
// in env. MemvarDecl/MemvarSet register the slot,
// declare the memvar (private/public) and, for Set,
// store the initial value.
// FREE NAMES: types CgFrame, CgLocal, Sig, Stmt,
// Target, Ty; fns arena_loop_members,
// cg_memvar_context, cg_memvar_put. All resolve via
// super::.
// No return/break/continue in code; 4 closures capture
// only arm parameters/locals.
// NAME SHARING: module and fn share the name, so the
// one replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    arena_loop_members, cg_memvar_context, cg_memvar_put,
    CgFrame, CgLocal, Sig, Stmt, Target, Ty,
};

#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_stmt_exit_loop_memvar(s: &Stmt, env: &mut Vec<CgLocal>, _frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, _fname: &str, _label: &mut usize, flow: &[CgFrame], _slots: &[(usize, u8)], _dyn_names: &std::collections::HashSet<String>, _byref_names: &std::collections::HashSet<String>) {
    match s {
        Stmt::Exit(_) => {
            match flow.last() {
                Some(CgFrame::Loop(_, e, al)) => {
                    // Leaving the loop abandons the iteration's pending
                    // mark; the condition-fail path to the same end
                    // label carries none, so the rewind is inline here.
                    if al.is_some() { out.push_str("    call hbc_arena_rewind\n"); }
                    out.push_str(&format!("    jmp {}\n", e));
                }
                Some(CgFrame::Switch(e)) => out.push_str(&format!("    jmp {}\n", e)),
                None => unreachable!("analysis checked `exit` is inside a loop or switch"),
            }
        }
        Stmt::Loop(_) => {
            let (c, al) = flow.iter().rev().find_map(|f| match f { CgFrame::Loop(c, _, al) => Some((c, al)), _ => None }).expect("analysis checked `loop` is inside a loop");
            // A for/foreach continue lands on the step label, which
            // already rewinds and clears; a while continue jumps to
            // the head, so the iteration's mark is rewound inline and
            // the slots cleared for the fresh iteration.
            if let Some((line, false)) = al {
                out.push_str("    call hbc_arena_rewind\n");
                if let Some(mems) = arena_loop_members(*line) {
                    for m in mems {
                        if let Some(v) = env.iter().rev().find(|v| v.name == *m) {
                            out.push_str(&format!("    movq $0, -{}(%rbp)\n", v.off));
                        }
                    }
                }
            }
            out.push_str(&format!("    jmp {}\n", c));
        }
        Stmt::MemvarUse(_,id)=>{
            // Slot registration only - no hrmacro_declare, nothing is
            // created (oracle mm6/ma1).
            if !env.iter().any(|v|v.name==*id){env.push(CgLocal{name:id.clone(),ty:Ty::Dyn,off:0});}
        }
        Stmt::MemvarDecl(_,private,id)|Stmt::MemvarSet(_,private,id,_)=>{
            if !env.iter().any(|v|v.name==*id){env.push(CgLocal{name:id.clone(),ty:Ty::Dyn,off:0});}
            let ix=strs.len();strs.push(id.clone());cg_memvar_context(out);
            out.push_str(&format!("    mov ${}, %esi\n    lea .Lstr{}(%rip), %rdx\n    mov ${}, %ecx\n    call hrmacro_declare\n",if *private{1}else{0},ix,id.len()));
            if let Stmt::MemvarSet(_,_,_,e)=s {cg_memvar_put(id,e,env,sigs,strs,out,target);}
        }
        _ => unreachable!("cg_stmt_exit_loop_memvar: only Exit/Loop/MemvarUse/MemvarDecl/MemvarSet reach here"),
    }
}
