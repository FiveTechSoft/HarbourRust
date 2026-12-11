// cg_foreach_obj, extracted from hbc.rs in round 208
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-207: the code moved verbatim. This is the whole
// top-level function (222 lines) plus its ten-line header
// comment and #[allow] line, which move with it. It emits
// the object FOR EACH enumeration protocol: fully-custom
// (__enumStart/__enumSkip/__enumStop, stop on every exit)
// or Harbour's default DATA enumerator (declaration order,
// DESCEND reversed, a custom __enumStart gates the loop, a
// custom __enumStop runs on exit), with the loop variable
// retyped to a hidden slot so the pre-loop value survives
// and x:__enumindex() reads the hidden 0-based counter.
// FREE NAMES: types CgFrame, CgLocal, Expr, Sig, Stmt,
// Target, Ty; fns cg_expr, cg_stmts, fresh_lbl,
// method_lookup; thread-locals CLASSES, ENUM_OBJ_EMIT,
// ENUM_SYNTH_SEND; and the already-extracted sibling
// modules cg_dyn_clone_if_str, cg_dyn_free_old, expr_ty
// (qualified at the use sites). All resolve via `super::`
// (a child module may use a private item of its parent).
// cg_stmts is mutually recursive with this fn, which is
// fine across modules. Fourteen closures (|v| x7, |c| x7)
// capture only parameters, body locals and the
// thread-locals; they move verbatim inside the fn. No
// return/break/continue in code (the word "return" occurs
// once in a body comment).
// NAME SHARING: the module is named the same as the fn, so
// the single call site qualifies to the module path
// (round-200 precedent): cg_foreach_obj::cg_foreach_obj
// in cg_stmts in hbc.rs.

use super::{
    cg_dyn_clone_if_str, cg_dyn_free_old, cg_expr, cg_stmts, expr_ty, fresh_lbl,
    method_lookup, CgFrame, CgLocal, Expr, Sig, Stmt, Target, Ty, CLASSES,
    ENUM_OBJ_EMIT, ENUM_SYNTH_SEND,
};

// Object FOR EACH (S12a; own probes fe1-fe5, oracle 694428e1): Harbour's
// enumeration protocol. The class keeps the iteration state; the loop is
//   ok := o:__enumStart(@x, lDescend)
//   WHILE ok: <body> ; ok := o:__enumSkip(@x, lDescend) ; idx++ ; END
//   o:__enumStop()
// __enumStop runs on EVERY exit (natural, `exit`, .F.-start; fe2); the
// pre-loop value of x survives because the loop variable is RETYPED to a
// hidden slot for the loop (the outer slot is never written; fe1);
// x:__enumindex() is the hidden 0-based counter (fe1/fe5). Hidden slot
// reservation is in lockstep with the layout_locals ForEach arm.
#[allow(clippy::too_many_arguments)]
pub(crate) fn cg_foreach_obj(n: usize, var: &str, coll: &Expr, body: &[Stmt], desc: bool, id: usize, env: &mut Vec<CgLocal>, frame: &mut usize, sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target, fname: &str, label: &mut usize, flow: &[CgFrame], slots: &[(usize, u8)], dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>) {
    let _ = n;
    let _ = label;
    *frame += 16;
    let xh_off = *frame;
    *frame += 16;
    let ok_off = *frame;
    *frame += 8;
    let idx_off = *frame;
    let mark = env.len();
    let kl = env.iter().position(|v| v.name == *var).expect("checker found the local");
    let saved_lv = (env[kl].ty.clone(), env[kl].off);
    let outer_off = saved_lv.1;
    let coll_name = if let Expr::Var(cn) = coll { cn.clone() } else { unreachable!("checker: object `for each` iterates a variable") };
    let ci = match env.iter().rev().find(|v| v.name == coll_name).map(|v| v.ty) {
        Some(Ty::Obj(ci)) => ci,
        _ => unreachable!("checker: object collection is object-typed"),
    };
    // S12c (own probes d10-d18): without a custom __enumSkip the class
    // gets Harbour's DEFAULT enumerator: DATA casillas in declaration
    // order (inherited first), 1-based counter, DESCEND reversed; a
    // custom __enumStart gates the loop but its value is replaced by the
    // DATA load; a custom __enumStop runs on every exit except BREAK.
    let has_start = method_lookup(ci, "__enumstart").is_some();
    let has_skip = method_lookup(ci, "__enumskip").is_some();
    let has_stop = method_lookup(ci, "__enumstop").is_some();
    let ndatas = CLASSES.with(|c| c.borrow()[ci as usize].ndatas) as i64;
    // Fresh hidden cells (a statement inside an enclosing loop re-runs).
    out.push_str(&format!("    movq $0, -{}(%rbp)
    movq $0, -{}(%rbp)
    movq $0, -{}(%rbp)
    movq $0, -{}(%rbp)
    movq $0, -{}(%rbp)
", xh_off, xh_off - 8, ok_off, ok_off - 8, idx_off));
    // Save the pre-loop value into the hidden slot: the same convention
    // as a Dyn-to-Dyn variable copy (clone a string payload, keep heap
    // floats, reject an owned scalar-cell array with the named error).
    out.push_str(&format!("    mov -{}(%rbp), %rax
    mov -{}(%rbp), %rdx
", outer_off, outer_off - 8));
    cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
    let ksh = fresh_lbl();
    // S12b: a pre-loop array (tag 8) is cloned into the hidden slot (own
    // probe p8: the oracle restores it; the outer slot keeps the original
    // reference, the hidden slot's clone is freed on every exit).
    out.push_str(&format!("    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@
    je .Lfosarr{}
    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@
    jne .Lfosarr{}
    mov %rdx, %rdi
    call hbc_darrclone
    mov %rax, %rdx
    mov $8, %eax
.Lfosarr{}:
", ksh, ksh, ksh));
    out.push_str(&format!("    mov %rax, -{}(%rbp)
    mov %rdx, -{}(%rbp)
", xh_off, xh_off - 8));
    // The loop variable resolves to the hidden slot for the whole loop.
    env[kl].ty = Ty::Dyn;
    env[kl].off = xh_off;
    let send_start = Expr::Send(Box::new(Expr::Var(coll_name.clone())), "__enumstart".to_string(), vec![Expr::ByRef(var.to_string()), Expr::Log(desc)]);
    let send_skip = Expr::Send(Box::new(Expr::Var(coll_name.clone())), "__enumskip".to_string(), vec![Expr::ByRef(var.to_string()), Expr::Log(desc)]);
    let send_stop = Expr::Send(Box::new(Expr::Var(coll_name.clone())), "__enumstop".to_string(), Vec::new());
    let coll_off = env.iter().rev().find(|v| v.name == coll_name).map(|v| v.off).expect("collection local");
    if has_skip {
        if !has_start { unreachable!("checker: __enumSkip without __enumStart is rejected by name"); }
        // Fully-custom protocol (S12a): ok := o:__enumStart(@x, lDescend);
        // the result coerces to a plain {3, b} casilla (a non-logical
        // raises the named type error, like a Harbour WHILE condition).
        let start_rty = expr_ty::expr_ty(&send_start, env, sigs);
        ENUM_SYNTH_SEND.with(|c| c.set(true));
        cg_expr(&send_start, env, sigs, strs, out, target);
        ENUM_SYNTH_SEND.with(|c| c.set(false));
        match start_rty {
            Ty::Bool => {},
            Ty::Dyn => out.push_str("    call hbc_dyn_to_log
"),
            _ => out.push_str("    call hbc_type_error
"),
        }
        out.push_str(&format!("    movq $3, -{}(%rbp)
    mov %rax, -{}(%rbp)
", ok_off, ok_off - 8));
        out.push_str(&format!(".Lfec_{}_{}:
", fname, id));
        out.push_str(&format!("    mov -{}(%rbp), %rax
    test %rax, %rax
    je .Lfee_{}_{}
", ok_off - 8, fname, id));
    } else {
        // Default enumerator: counter 1..ndatas (DESCEND reversed).
        out.push_str(&format!("    movq ${}, -{}(%rbp)
", if desc { ndatas } else { 1 }, idx_off));
        if has_start {
            // A custom __enumStart still runs (side effects; its return
            // gates the loop) but its value is replaced by the DATA load
            // below (own probes d12/d13/d13b).
            let start_rty = expr_ty::expr_ty(&send_start, env, sigs);
            ENUM_SYNTH_SEND.with(|c| c.set(true));
            cg_expr(&send_start, env, sigs, strs, out, target);
            ENUM_SYNTH_SEND.with(|c| c.set(false));
            match start_rty {
                Ty::Bool => {},
                Ty::Dyn => out.push_str("    call hbc_dyn_to_log
"),
                _ => out.push_str("    call hbc_type_error
"),
            }
            out.push_str(&format!("    movq $3, -{}(%rbp)
    mov %rax, -{}(%rbp)
", ok_off, ok_off - 8));
        } else {
            out.push_str(&format!("    movq $3, -{}(%rbp)
    movq ${}, -{}(%rbp)
", ok_off, if ndatas > 0 { 1 } else { 0 }, ok_off - 8));
        }
        out.push_str(&format!(".Lfec_{}_{}:
", fname, id));
        out.push_str(&format!("    mov -{}(%rbp), %rax
    test %rax, %rax
    je .Lfee_{}_{}
", ok_off - 8, fname, id));
        // Range gate (a custom start returning .T. on an empty object
        // must not read DATA out of bounds), then x := DATA[counter] as
        // an OWNED clone (the cell stays the object's own).
        out.push_str(&format!("    mov -{}(%rbp), %rax
    cmp $1, %rax
    jl .Lfee_{}_{}
    cmp ${}, %rax
    jg .Lfee_{}_{}
", idx_off, fname, id, ndatas, fname, id));
        out.push_str(&format!("    mov -{}(%rbp), %r11
    mov -{}(%rbp), %rax
    dec %rax
    shl $4, %rax
    lea 16(%r11,%rax), %r11
    mov (%r11), %rax
    mov 8(%r11), %rdx
", coll_off, idx_off));
        cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
        let kd = fresh_lbl();
        out.push_str(&format!("    @HBC_TAG_KIND@cmp $16, %rax@HBC_TAG_END@
    je .Lfdarr{}
    @HBC_TAG_KIND@cmp $8, %rax@HBC_TAG_END@
    jne .Lfdarr{}
    mov %rdx, %rdi
    call hbc_darrclone
    mov %rax, %rdx
    mov $8, %eax
.Lfdarr{}:
", kd, kd, kd));
        out.push_str("    sub $16, %rsp
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
");
        cg_dyn_free_old::cg_dyn_free_old(out, xh_off);
        out.push_str(&format!("    mov (%rsp), %rax
    mov 8(%rsp), %rdx
    add $16, %rsp
    mov %rax, -{}(%rbp)
    mov %rdx, -{}(%rbp)
", xh_off, xh_off - 8));
    }
    let mut inner = flow.to_vec();
    inner.push(CgFrame::Loop(format!(".Lfes_{}_{}", fname, id), format!(".Lfee_{}_{}", fname, id), None));
    ENUM_OBJ_EMIT.with(|v|v.borrow_mut().push((var.to_string(), idx_off, xh_off, !has_skip, coll_name.clone(), ndatas, desc)));
    cg_stmts(body, env, frame, sigs, strs, out, target, fname, label, &inner, slots, dyn_names, byref_names);
    ENUM_OBJ_EMIT.with(|v|{v.borrow_mut().pop();});
    env.truncate(mark);
    out.push_str(&format!(".Lfes_{}_{}:
", fname, id));
    if has_skip {
        let skip_rty = expr_ty::expr_ty(&send_skip, env, sigs);
        ENUM_SYNTH_SEND.with(|c| c.set(true));
        cg_expr(&send_skip, env, sigs, strs, out, target);
        ENUM_SYNTH_SEND.with(|c| c.set(false));
        match skip_rty {
            Ty::Bool => {},
            Ty::Dyn => out.push_str("    call hbc_dyn_to_log
"),
            _ => out.push_str("    call hbc_type_error
"),
        }
        out.push_str(&format!("    movq $3, -{}(%rbp)
    mov %rax, -{}(%rbp)
", ok_off, ok_off - 8));
        out.push_str(&format!("    incq -{}(%rbp)
    jmp .Lfec_{}_{}
", idx_off, fname, id));
    } else {
        out.push_str(&format!("    {} -{}(%rbp)
", if desc { "decq" } else { "incq" }, idx_off));
        out.push_str(&format!("    movq $3, -{}(%rbp)
    mov -{}(%rbp), %rax
    cmp $1, %rax
    jl 90f
    cmp ${}, %rax
    jle 91f
90:
    xor %eax, %eax
    jmp 92f
91:
    mov $1, %eax
92:
    mov %rax, -{}(%rbp)
", ok_off, idx_off, ndatas, ok_off - 8));
        out.push_str(&format!("    jmp .Lfec_{}_{}
", fname, id));
    }
    out.push_str(&format!(".Lfee_{}_{}:
", fname, id));
    if has_stop {
        cg_expr(&send_stop, env, sigs, strs, out, target);
    }
    cg_dyn_free_old::cg_dyn_free_old(out, xh_off);
    out.push_str(&format!("    movq $0, -{}(%rbp)
    movq $0, -{}(%rbp)
", xh_off, xh_off - 8));
    env[kl].ty = saved_lv.0;
    env[kl].off = saved_lv.1;
}
