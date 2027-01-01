// layout_locals_dispatch, extracted from hbc.rs
// in round 267 (2026-12-12). Split of src/hbc.rs,
// same method as rounds 14-266: the code moved
// verbatim, modulo a uniform four-space dedent
// (the span was the whole body of layout_locals,
// one level shallower here). No exempt lines:
// no blank lines, no column-0 lines, no line
// ending with a backslash (so no backslash
// continuation can be touched), no odd-quote
// lines and no raw or multiline string
// literals; the multiline guards and closures
// are plain code lines whose relative
// indentation the uniform dedent preserves.
// The inverse check in move267.py re-indents
// and compares 0 lines different, before
// writing hbc.rs.
// Re-measured after round 266: layout_locals
// is 240 lines (body 238) with twelve recursive
// call lines inside the span and one external
// call line, in cg_func_dispatch (which imports
// layout_locals via super:: and keeps resolving
// to the wrapper below); no other callers. The
// span is the whole layout pass: memvar slots,
// STATIC/module-static binding widths, LOCAL
// typing and widenings (mixed numeric, prescan
// Dyn, byref/empty-string StrOwn, bare-local
// FOR-counter / fresh-array / tokens / hkeys /
// hvalues / nested-array slots, object Dyn-slot
// and narrowing handoffs), darr_slots free-class
// registration, AAdd/Assign element-type
// re-pinning flips, and the recursive branch
// walks for If/While/For/Switch/Try/ForEach/
// ForEachMulti with their hidden slots and env
// truncation/restoration in lockstep with the
// codegen walk.
// Alternatives studied and left: real_main
// (393) still needs a non-self-referential span
// (pos borrows args / default_output);
// check_stmts (935) still needs the
// enum-observe design for its post-match
// observe; build_class_table (156) and
// cg_expr_inner (141) are clean whole-body
// candidates but smaller. layout_locals goes
// now because it is the largest remaining clean
// whole-body candidate, like type_expr (round
// 261), apply_moves (round 262), cg_func (round
// 263), finalize_trace (round 264), parse_stmts
// (round 265) and parse_units (round 266).
// DESIGN (whole body as one helper): the arm
// order and the hidden-slot reservations are
// the lockstep contract with cg_stmts, so
// splitting the match would scatter that
// contract across files. The whole body is 238
// lines and its inputs and output are already
// exactly the caller's: stmts, env, sigs,
// frame, darr_slots, dyn_names, byref_names
// and slot_names in, unit out. The caller keeps
// the fn name and type the cg_func_dispatch
// call line uses and one delegating line. The
// twelve recursive calls inside the span keep
// the bare name layout_locals, imported via
// super::, so they resolve to the wrapper in
// hbc.rs and re-enter this helper exactly as
// they re-entered the original fn.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references. There is no return and no
// break in the span; its two continues keep
// their targets (the for-over-stmts loop: the
// empty-SWITCH no-op and the object-ForEach
// arm), the same loop shape as the original
// fn. Side effects are the same env/frame/
// darr_slots/slot_names mutations and the same
// thread-local reads (CUR_FN, OBJ_DYN_SLOTS,
// OBJ_NARROW), each exactly as before inside
// the helper. Closures in the span capture
// only locals of the span itself, as before.
// FREE NAMES: types CgLocal, Expr, Sig, Stmt,
// Ty; fns bare_local_is_for_counter,
// bare_local_is_fresh_array,
// bare_local_is_hkeys, bare_local_is_hvalues,
// bare_local_is_nested_i64_array,
// bare_local_is_tokens, hkeys_result_ty,
// layout_locals, mixed_local, size_of,
// static_dyn; modules concat_assigned_in,
// expr_ty, module_static, optional_empty;
// thread-locals CUR_FN, OBJ_DYN_SLOTS,
// OBJ_NARROW. All resolve via super::. NAME
// SHARING: module and fn share the name, so
// the caller qualifies to the module path
// (round-200 precedent).

use super::{
    bare_local_is_for_counter,
    bare_local_is_fresh_array, bare_local_is_hkeys,
    bare_local_is_hvalues,
    bare_local_is_nested_i64_array,
    bare_local_is_tokens, concat_assigned_in,
    expr_ty, hkeys_result_ty, layout_locals,
    mixed_local, module_static, optional_empty,
    size_of, static_dyn, CgLocal, Expr, Sig, Stmt,
    Ty, CUR_FN, OBJ_DYN_SLOTS, OBJ_NARROW,
};

pub(crate) fn layout_locals_dispatch(stmts: &[Stmt], env: &mut Vec<CgLocal>, sigs: &[Sig], frame: &mut usize, darr_slots: &mut Vec<(usize, u8)>, dyn_names: &std::collections::HashSet<String>, byref_names: &std::collections::HashSet<String>, slot_names: &mut std::collections::HashMap<usize, String>) {
for (si, s) in stmts.iter().enumerate() {
    match s {
        Stmt::MemvarDecl(_,_,id)|Stmt::MemvarSet(_,_,id,_)|Stmt::MemvarUse(_,id)=>{
            if !env.iter().any(|v|v.name==*id){env.push(CgLocal{name:id.clone(),ty:Ty::Dyn,off:0});}
        }
        Stmt::Static(_, id, _) => {
            let k = module_static::current(id);
            *frame += if matches!(k,Some(Ty::Dyn|Ty::F64)) { 16 } else { 8 };
            // A module fixed array binds as its arity; the frame slot is
            // reserved but unused, since every cell route goes through
            // the shared .data label (module_static::array_base). A
            // dynamic module array binds as a genuine Dyn local.
            let ty = match k {
                Some(t @ Ty::Obj(_)) => t,
                Some(Ty::Arr(n)) => Ty::Arr(n),
                Some(Ty::F64) => Ty::F64,
                Some(Ty::StrOwn) => Ty::RefStrOwn,
                Some(Ty::Dyn) => Ty::Dyn,
                _ => if static_dyn(id) {Ty::RefDyn}else{Ty::RefI64},
            };
            env.push(CgLocal { name: id.clone(), ty, off: *frame });
        }
        Stmt::Local(dl, id, e) => {
            let mut t = expr_ty::expr_ty(e, env, sigs);
            if mixed_local(id) && matches!(t,Ty::I64|Ty::F64|Ty::NumLocal) { t=Ty::NumLocal; }
            // Same prescan widening as cg_stmts (probe n2): an i64
            // initializer whose local later receives a Dyn value gets
            // the 16-byte slot.
            if t == Ty::I64 && dyn_names.contains(id) { t = Ty::Dyn; }
            // Same `@s` widening as cg_stmts (hk218): owned-capable slot.
            // Empty-literal accumulator (`local c := ""`): the checker
            // pins StrOwn so owned concatenations land; the slot must be
            // laid out owned too, or the epilogue never frees it.
            if t == Ty::Str && (byref_names.contains(id) || matches!(e, Expr::Str(s) if s.is_empty() || concat_assigned_in::concat_assigned_in(stmts).contains(id))) { t = Ty::StrOwn; }
            // Bare-local FOR counter (hk336): i64 slot from
            // declaration, in lockstep with the checker through the
            // one shared predicate.
            if t == Ty::Dyn && matches!(e, Expr::Nil) && !byref_names.contains(id) && bare_local_is_for_counter(stmts, si, id) { t = Ty::I64; }
            if t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && bare_local_is_fresh_array(stmts,si,id) {t=Ty::DArr;}
            if t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && bare_local_is_tokens(stmts,si,id){t=Ty::DArrS;}
            if t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && bare_local_is_hkeys(stmts,si,id){t=hkeys_result_ty();}
            if t==Ty::Dyn && matches!(e,Expr::Nil) && !byref_names.contains(id) && bare_local_is_hvalues(stmts,si,id) {t=Ty::DArr;}
            if t==Ty::Dyn&&matches!(e,Expr::Nil)&&!byref_names.contains(id)&&bare_local_is_nested_i64_array(stmts,si,id){t=Ty::DArr2;}
            // Front (b) DYNSEND2: in lockstep with the checker, a
            // pre-scanned unrelated-classes local keeps the tagged
            // 16-byte slot (the handoff below has no entry for it).
            if matches!(t, Ty::Obj(_)) && !byref_names.contains(id) && OBJ_DYN_SLOTS.with(|s| s.borrow().contains(&(id.clone(), *dl))) { t = Ty::Dyn; }
            // Object narrowing handoff (see OBJ_NARROW): the slot is
            // the 8-byte object casilla the checker settled on.
            if let Some(ci) = OBJ_NARROW.with(|m| m.borrow().get(&(CUR_FN.with(|c| c.borrow().clone()), id.clone())).copied()) { t = Ty::Obj(ci); }
            *frame += size_of(t);
            env.push(CgLocal { name: id.clone(), ty: t, off: *frame });
            if t==Ty::AView && optional_empty::selected_local(&CUR_FN.with(|c|c.borrow().clone()),id,stmts){darr_slots.push((*frame,10));}
            if matches!(t, Ty::DArr | Ty::DArrU | Ty::DArr2 | Ty::DArr3 | Ty::DArr4 | Ty::DArrS | Ty::StrOwn | Ty::Hash | Ty::Dyn | Ty::DArrDyn | Ty::DArrObj(_) | Ty::Obj(_)) {
                darr_slots.push((*frame, if t == Ty::Dyn { 7 } else if t == Ty::Hash { 2 } else if t == Ty::DArr3 { 3 } else if t == Ty::DArr4 { 6 } else if t == Ty::DArrS { 4 } else if t == Ty::StrOwn { 5 } else if t == Ty::DArrDyn { 8 } else if matches!(t, Ty::DArrObj(_)) { 11 } else if matches!(t, Ty::Obj(_)) { 9 } else { (t == Ty::DArr2) as u8 }));
                slot_names.insert(*frame, id.clone());
            }
        }
        Stmt::AAdd(_, id, e) => {
            // Replicate the checker's element-type pinning so later
            // expr_ty lookups and the epilogue agree with it.
            let vt = expr_ty::expr_ty(e, env, sigs);
            let descriptor=super::mixed_row_cg(e,env,sigs);
            let mut flip = None;
            if let Some(v) = env.iter_mut().find(|v| v.name == *id) {
                if v.ty == Ty::DArrU {
                    v.ty = if let Ty::Obj(ci) = vt { Ty::DArrObj(ci) } else if descriptor || matches!(vt, Ty::DArr | Ty::DArrU) { Ty::DArr2 } else if matches!(vt, Ty::Str | Ty::StrOwn) { Ty::DArrS } else { Ty::DArr };
                    flip = Some((v.off, if matches!(v.ty, Ty::DArrObj(_)) { 11 } else if v.ty == Ty::DArr2 { 1 } else if v.ty == Ty::DArrS { 4 } else { 0 }));
                }
            }
            if let Some((off, deep)) = flip {
                if let Some(slot) = darr_slots.iter_mut().find(|(o, _)| *o == off) {
                    slot.1 = deep;
                }
            }
        }
        Stmt::Assign(_, id, e) => {
            let vt = expr_ty::expr_ty(e, env, sigs);
            let mut flip = None;
            if let Some(v) = env.iter_mut().find(|v| v.name == *id) {
                if v.ty == Ty::DArrU && matches!(vt, Ty::DArr | Ty::DArr2 | Ty::DArrDyn) {
                    v.ty = vt;
                    // Free class must track the re-pin: a {} -> mixed
                    // reassign leaked the cell payloads when the class
                    // stayed 0 (verifier empty_mixed_balance, 31Oct).
                    flip = Some((v.off, if v.ty == Ty::DArrDyn { 8 } else { (v.ty == Ty::DArr2) as u8 }));
                }
            }
            if let Some((off, deep)) = flip {
                if let Some(slot) = darr_slots.iter_mut().find(|(o, _)| *o == off) {
                    slot.1 = deep;
                }
            }
        }
        Stmt::If(_, _, then_s, else_s) => {
            let mark = env.len();
            layout_locals(then_s, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
            env.truncate(mark);
            layout_locals(else_s, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
            env.truncate(mark);
        }
        Stmt::While(_, _, body) => {
            let mark = env.len();
            layout_locals(body, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
            env.truncate(mark);
        }
        Stmt::For(_, var, _, _, _, body) => {
            let mark = env.len();
            *frame += 8; // hidden slot holding the evaluated end bound
            // Reuse (hk323): the existing slot is written, no new one.
            if !env.iter().any(|v| v.name == *var) {
                *frame += size_of(Ty::I64);
                env.push(CgLocal { name: var.clone(), ty: Ty::I64, off: *frame });
            }
            layout_locals(body, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
            env.truncate(mark);
        }
        Stmt::Switch(_, sel, arms, otherwise) => {
            let mark = env.len();
            // In lockstep with cg_stmts: an entirely empty SWITCH is a
            // no-op (oracle sw-empty-fx: the selector is not even
            // evaluated) - no hidden slot, no frees.
            if arms.is_empty() && otherwise.is_none() {
                continue;
            }
            // Hidden selector slot, in lockstep with cg_stmts: a
            // non-variable selector lands in a frame slot (i64 one
            // word; string/dyn the two-word pair).
            if !matches!(sel, Expr::Var(_)) {
                match expr_ty::expr_ty(sel, env, sigs) {
                    Ty::I64 => *frame += size_of(Ty::I64),
                    _ => *frame += 16,
                }
            }
            // Fall-through bodies share the growing environment, like
            // cg_stmts: no per-body truncation.
            for (_, _, body) in arms {
                layout_locals(body, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
            }
            if let Some((_, obody)) = otherwise {
                layout_locals(obody, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
            }
            env.truncate(mark);
        }
        Stmt::Try(_, body, catch, finally) => {
            // In lockstep with cg_stmts: the FINALLY body is compiled
            // once as a local subroutine; the auto-declared CATCH
            // variable is a fresh 16-byte Dyn slot visible only while
            // the CATCH body is laid out.
            let mark = env.len();
            layout_locals(body, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
            env.truncate(mark);
            if let Some((var, cbody)) = catch {
                let mark = env.len();
                if let Some(v) = var {
                    if !env.iter().any(|x| x.name == *v) {
                        *frame += 16;
                        env.push(CgLocal { name: v.clone(), ty: Ty::Dyn, off: *frame });
                    }
                }
                layout_locals(cbody, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
                env.truncate(mark);
            }
            if let Some(fbody) = finally {
                let mark = env.len();
                layout_locals(fbody, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
                env.truncate(mark);
            }
        }
        Stmt::CatchBind(..) | Stmt::Break(..) => {}
        Stmt::ForEach(_, var, coll, body, _) => {
            // Object collection (S12a; own probes fe1-fe5): the
            // protocol keeps the iteration state inside the object,
            // so the only hidden cells are the loop variable's body
            // slot (the outer slot is never written, so the pre-loop
            // value restores for free), the ok flag pair and the
            // 0-based index. Lockstep with the codegen arm below.
            if matches!(expr_ty::expr_ty(coll, env, sigs), Ty::Obj(_)) {
                *frame += 16; // loop variable: the current value as a Dyn pair
                let kl = env.iter().position(|v| v.name == *var).expect("checker found the local");
                let saved = (env[kl].ty.clone(), env[kl].off);
                env[kl].ty = Ty::Dyn;
                env[kl].off = *frame;
                *frame += 16; // ok flag pair (the __enumStart/__enumSkip result)
                *frame += 8;  // hidden slot: 0-based __enumindex
                layout_locals(body, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
                env[kl].ty = saved.0;
                env[kl].off = saved.1;
                continue;
            }
            // No shadow push: several codegen lookups take the FIRST
            // name match, so the existing local is RETYPED to Dyn and
            // pointed at the hidden element slot for the body, then
            // restored (the outer slot is never written).
            *frame += 16; // hidden pair: collection (ptr, count)
            if matches!(coll, Expr::Call(..)) {
                // A temporary collection (call result) is OWNED:
                // registered so the prologue zeroes it and the
                // epilogue frees it on every exit path.
                let t = expr_ty::expr_ty(coll, env, sigs);
                let class = if t == Ty::Hash { 2 } else if t == Ty::DArrS { 4 } else if t == Ty::DArrDyn { 8 } else { 0 };
                darr_slots.push((*frame, class));
            }
            *frame += 8; // hidden slot: 1-based iteration index
            *frame += 16; // loop variable: the current element as a Dyn
            let kl = env.iter().position(|v| v.name == *var).expect("checker found the local");
            let saved = (env[kl].ty, env[kl].off);
            env[kl].ty = if matches!(expr_ty::expr_ty(coll, env, sigs), Ty::Str | Ty::StrOwn) { Ty::Str } else { Ty::Dyn };
            env[kl].off = *frame;
            layout_locals(body, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
            env[kl].ty = saved.0;
            env[kl].off = saved.1;
        }
        Stmt::ForEachMulti(_, vars, colls, body, _) => {
            // Lockstep with the codegen arm: one hidden pair per
            // collection (reserved even for static arrays), one
            // bound slot, one shared index slot, one element slot
            // per variable.
            for _ in colls { *frame += 16; }
            *frame += 8; // bound: the shortest collection's length
            *frame += 8; // shared 1-based index
            let mut saved = Vec::with_capacity(vars.len());
            for (var, coll) in vars.iter().zip(colls.iter()) {
                *frame += 16;
                let kl = env.iter().position(|v| v.name == *var).expect("checker found the local");
                saved.push((env[kl].ty.clone(), env[kl].off));
                env[kl].ty = if matches!(expr_ty::expr_ty(coll, env, sigs), Ty::Str | Ty::StrOwn) { Ty::Str } else { Ty::Dyn };
                env[kl].off = *frame;
            }
            layout_locals(body, env, sigs, frame, darr_slots, dyn_names, byref_names, slot_names);
            for (var, sv) in vars.iter().zip(saved.into_iter()) {
                let kl = env.iter().position(|v| v.name == *var).expect("checker found the local");
                env[kl].ty = sv.0;
                env[kl].off = sv.1;
            }
        }
        _ => {}
    }
}
}
