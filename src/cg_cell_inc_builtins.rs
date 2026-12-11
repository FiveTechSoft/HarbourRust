// INTERNAL_CELL_INC arm of `cg_expr_inner`, extracted from hbc.rs in
// round 74 (2026-12-08). Split of src/hbc.rs, same method as rounds
// 14-73: the code moved verbatim, comments included. This is the single
// arm right after the round-73 eval/pcount/hb_pvalue run, lines
// 17619-17639 of the old hbc.rs: one match arm, one internal name,
// 21 lines.
//
// Separability audit (before touching anything): the run is a single
// contiguous arm, so one dispatch arm placed exactly where it stood
// preserves match order exactly. `INTERNAL_CELL_INC` occurs exactly
// once in `cg_expr_inner`, in its own guard (checked by program over
// the 85 top-level `Expr::Call` arms; ~/workspace/hr-gate74/audit74.py),
// and no earlier dispatcher `handles` disjunction includes it (no
// `cg_*` module mentions the name). Free helpers are `cg_expr`,
// `cg_sarr_root`, `expr_shape::cell_path`, `fresh_lbl`, `ovf_jump` and
// `shared_local::active` / `shared_local::current` (all via `super::`),
// plus the thread-local `CHECKED_I64` and the types `Expr`, `Ty`.
// The guard is not parenthesised, so no `unused_parens` tweak was
// needed (unlike round 55), and every line keeps its own trailing
// newline (round-60 lesson).
//
// The one `return;` (shared-local branch, old line 17629) is
// equivalent in the dispatcher: the match IS the last statement of
// `cg_expr_inner` (its tail closes the match at old line 18623 and
// then the function at 18624, nothing follows), so returning from the
// dispatcher ends the arm and returns from `cg_expr_inner` at exactly
// the same point as the original `return;`, and `cg_expr` then runs
// its trailing match in both versions. Belt and braces:
// `operr_builtin_code` returns `None` for this id (its table holds
// only abs/int/max/round/val/len/upper), so that trailing match is a
// no-op for a cell increment either way. No `break`/`continue` in the
// span. The chain and the function are both closed (round-67 lesson);
// brace balance of this module is verified ignoring braces inside
// comments and string literals (round-68 lesson).
use super::{cg_expr, cg_sarr_root, expr_shape, fresh_lbl, ovf_jump, shared_local, CHECKED_I64, INTERNAL_CELL_INC, CgLocal, Expr, Sig, Target, Ty};

/// True when `id` is the internal cell-increment call handled here.
pub(crate) fn handles(id: &str) -> bool {
    id == INTERNAL_CELL_INC
}

/// Codegen for the cell increment in `handles`: the moved arm, verbatim.
pub(crate) fn cg_cell_inc_builtin(_id: &str, args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
            if let Some((name,ies))=expr_shape::cell_path(&args[0]){if shared_local::active()&&shared_local::current(name){
                let v=env.iter().rev().find(|x|x.name==name).expect("checked");let l=fresh_lbl();
                for x in &ies {cg_expr(x,env,sigs,strs,out,target);out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");}
                cg_sarr_root(name,v.off,"%r11",out);
                for(k,_)in ies.iter().enumerate(){out.push_str(&format!("    mov {}(%rsp), %rcx\n    cmp $1, %rcx\n    jl .Lscierr{l}\n    cmp (%r11), %rcx\n    jg .Lscierr{l}\n    mov 24(%r11), %r11\n    dec %rcx\n    shl $4, %rcx\n    add %rcx, %r11\n",16*(ies.len()-1-k)));
                    if k+1<ies.len(){out.push_str("    cmpq $16, (%r11)\n    jne hbc_type_error\n    mov 8(%r11), %r11\n");}
                }
                out.push_str(&format!("    add ${}, %rsp\n    mov (%r11), %rax\n    cmp $0, %rax\n    je .Lscinum{l}\n    cmp $9, %rax\n    jne hbc_type_error\n.Lscinum{l}:\n    mov 8(%r11), %rax\n    mov %rax, %rcx\n",16*ies.len()));
                let delta=if matches!(&args[1],Expr::Int(t)if t=="1"){1}else{-1};out.push_str(&format!("    add ${delta}, %rcx\n    jo hbc_type_error\n    mov %rcx, 8(%r11)\n"));if matches!(args[2],Expr::Log(true)){out.push_str("    mov %rcx, %rax\n");}
                out.push_str(&format!("    jmp .Lscidone{l}\n.Lscierr{l}:\n    call hbc_bound_error\n.Lscidone{l}:\n"));return;
            }}
            let Expr::Index(name,idx)=&args[0]else{unreachable!()};
            let v=env.iter().rev().find(|x|x.name==*name).expect("checked");let Ty::Arr(k)=v.ty else{unreachable!()};
            let delta=if matches!(&args[1],Expr::Int(t)if t=="1"){1}else{-1};let pre=matches!(args[2],Expr::Log(true));let l=fresh_lbl();
            cg_expr(idx,env,sigs,strs,out,target);
            out.push_str(&format!("    cmp $1, %rax\n    jl .Lcierr{l}\n    cmp ${k}, %rax\n    jg .Lcierr{l}\n    lea -{}(%rbp), %r11\n    lea -8(%r11,%rax,8), %r11\n    mov (%r11), %rax\n    mov %rax, %rcx\n    add ${delta}, %rcx\n",v.off));
            if CHECKED_I64.with(|v|v.get()){out.push_str(&ovf_jump::ovf_jump());}else{out.push_str("    jo hbc_type_error\n");}
            out.push_str("    mov %rcx, (%r11)\n");if pre{out.push_str("    mov %rcx, %rax\n");}
            out.push_str(&format!("    jmp .Lcidone{l}\n.Lcierr{l}:\n    call hbc_bound_error\n.Lcidone{l}:\n"));
}
