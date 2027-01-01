// The four inline arms at the top of `cg_expr_inner`, extracted
// from hbc.rs in round 147 (2026-12-09). Split of src/hbc.rs, same
// method as rounds 14-146: the code moved verbatim. These are the
// arms Seq L15486-L15518 (33 lines), Set L15519-L15597 (79 lines),
// SelfObj L15598-L15601 (4 lines) and SelfGet L15602-L15622 (21
// lines) pre-move, confirmed by ~/workspace/hr-gate147/audit147.py.
// The four arms are NOT collapsed into one dispatcher (rounds
// 144/146 precedent): collapsing would restructure branches into
// if/else and break the purely-verbatim inverse check. Four
// dispatch arms in one module, in the original order, preserve
// semantics exactly: Seq is the FIRST arm of the match, Set
// follows it, then SelfObj, then SelfGet, then the Call /
// cg_dynchain dispatch arm.
// Separability audit (before touching anything; audit147.py):
// each arm is a single contiguous run among the top arms of
// `cg_expr_inner`, found by exact pattern text restricted to the
// cg_expr_inner span -- each pattern hits ONCE. Braces 11/11
// (Seq), 34/34 (Set), 2/2 (SelfObj), 9/9 (SelfGet), raw `{`/`}`
// counts INCLUDING format `{}` pairs (round-139 lesson).
// `return` / `break` / `continue` by word-boundary regex
// (round-119 lesson): Seq 0/0/0, Set return=1 (Dyn scalar
// branch), SelfObj 0/0/0, SelfGet return=2 (SETGET route, Obj
// branch); 0 break / 0 continue in all four. The returns are
// equivalent from the dispatcher because the match closes as the
// last statement of cg_expr_inner (round-74/77/120 precedent,
// re-verified from the function tail). Closures (round-120
// lesson): Seq has none; Set has `|v|` in
// `env.iter().find(|v| v.name == *id)` (free {id}, a dispatcher
// parameter); SelfObj has `|x|` (free {}); SelfGet has `|x|`
// (free {}), `|c|` in `CUR_METHOD_CLASS.with(|c| c.get())`
// (free {}) and `DISPATCH_SLOT.with(|c| c.set(slot as i64))`
// (free {slot}, a body local). All move verbatim. Parameter use
// (script counts): Seq body uses es 4, env 3, sigs 3, strs 4,
// out 9, target 2 (loop var `e` is a body local, not whole `e`);
// Set uses id 1, rhs 4, env 4, sigs 3, strs 4, out 33, target 3;
// SelfObj uses env 2, out 1; SelfGet uses name 4, whole `e` 1
// (`expr_ty(e, ...)`), env 4, sigs 2, strs 1, out 4, target 1.
// Free names beyond the parameters, all imported by name via
// `use super::{...}` (cg_send.rs:68 already imports
// cg_expr_inner, cg_obj_slot_read, data_lookup, method_lookup,
// virtual_lookup, DISPATCH_SLOT, cg_expr, cg_value,
// dyn_expr_owned, expr_ty, fresh_lbl, cg_dyn_clone_if_str,
// cg_dyn_free_old; cg_bin_expr.rs:50 imports cg_f64_load):
// Seq: expr_ty, cg_f64_load, cg_value, cg_dyn_stack_release,
// dyn_expr_owned, Ty. Set: expr_ty, cg_expr, cg_value,
// cg_dyn_clone_if_str, cg_dyn_free_old, cg_i64_tagged,
// i64_meta_ref, dyn_expr_owned, fresh_lbl, Ty. SelfObj: none.
// SelfGet: CUR_METHOD_CLASS, virtual_lookup, method_lookup,
// DISPATCH_SLOT, cg_expr_inner, data_lookup, cg_obj_slot_read,
// expr_ty, Ty. `CgLocal`, `Expr`, `Sig`, `Target`, `Ty` type
// the parameters.
// Forced deviations from the usual dispatcher shape:
// (a) exhaustivity (E0004, round-137 lesson): all four patterns
// are unguarded in the original, so a plain dispatch arm keeps
// exhaustivity -- but the dispatcher shape used in rounds
// 137-146 carries `if cg_x::handles()` (always true) on the
// dispatch arm, and guards do not count, so EACH dispatch arm
// needs its own catch-all after it (`Expr::Seq(_) =>
// unreachable!("seq handled by cg_seq_set_self"),` and the same
// for Set / SelfObj / SelfGet). Really unreachable:
// handles_*() is always true and comes first. No later arm
// matches any of the four variants.
// (b) the four `handles_*` functions are distinct names in one
// module (handles_seq / handles_set / handles_selfobj /
// handles_selfget); `handles()` alone would collide four
// times. Precedent: cg_blocklit has handles_closure +
// handles, cg_var has handles_memvar + handles.
// (c) `id: &String` (cg_inc.rs:93 precedent: `*id` derefs in
// the body); `rhs: &Box<Expr>` (cg_lnot_dyn precedent `a:
// &Box<Expr>`); `name: &String` (SelfGet:
// `&name.to_lowercase()` deref-coerces as in the original arm).
// (d) the Set arm's RefI64 branch is unreachable from any
// accepted program in this increment -- the checker rejects
// inline `:=` through a by-reference parameter (hbc.rs:5976)
// -- so no probe exercises it; the branch moves verbatim and
// may become reachable if the checker later allows it. Also
// pre-existing: the original tests/setget/sg_selfrw.prg does
// NOT compile on the before binary either (FD1: `+` on DATA
// member `v` in `::v := ::v + 1`), so the SelfGet SETGET probe
// uses the GetV shape instead.
// Markers: `.Lsetscalar` occurs 3 times in src/*.rs -- all 3
// inside the one Set-arm format string (jbe + je + label), so
// one Dyn Set site emits 3 in the .s. The SelfGet flat-DATA
// sequence (`call hbc_float_clone` + `jne 83f`) is ALSO emitted
// by cg_send.rs:388 (Send DATA read, round-123 lesson), so the
// SelfGet probes contain NO `o:data` Send reads.
// Coverage note: probes in ~/workspace/hr-gate147/probes/, all
// verified mode-stable on the before binary (probe147.py, 0
// failures): seq_int, seq_f64, seq_str, seq_dyn, set_int,
// set_dyn (two Dyn-Dyn sites, `.Lsetscalar` x6), set_str,
// set_dyn_neg (rc=1, Limit line), selfobj, selfget_data,
// selfget_setget, selfget_obj. The next arm after the splice is
// printed by move147.py.
use super::{CUR_METHOD_CLASS, DISPATCH_SLOT, cg_dyn_clone_if_str, cg_dyn_free_old, cg_dyn_stack_release, cg_expr, cg_expr_inner, cg_f64_load, cg_i64_tagged, cg_obj_slot_read, cg_value, data_lookup, dyn_expr_owned, expr_ty, fresh_lbl, i64_meta_ref, method_lookup, virtual_lookup, CgLocal, Expr, Sig, Target, Ty};

/// True always -- the original Seq pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the Seq
/// arm stood (first arm of the `cg_expr_inner` match, before
/// the Set dispatch arm).
pub(crate) fn handles_seq() -> bool {
    true
}

/// Codegen for a sequence `(a, b, ...)`: evaluate the elements in
/// order, keep the last element's value. The moved arm, verbatim.
pub(crate) fn cg_seq_builtin(es: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    for (i,e) in es.iter().enumerate() {
        let t = expr_ty::expr_ty(e, env, sigs);
        if i+1<es.len() && matches!(t,Ty::Obj(_) | Ty::Dyn) && matches!(e,Expr::Call(..)|Expr::Send(..)) {
            super::cg_round_discard_arg(e,t,env,sigs,strs,out,target);
            continue;
        }
        if t == Ty::F64 {
            cg_f64_load(e, env, sigs, strs, out, target);
        } else if let Expr::Str(s) = e {
            // String literal elements intern like every other
            // emitter (cg_expr's Str arm is unreachable by
            // design); the pair is consumed only when this is the
            // last element, discarded otherwise.
            let idx = strs.len();
            strs.push(s.clone());
            out.push_str(&format!("    lea .Lstr{}(%rip), %rax\n", idx));
            out.push_str(&format!("    mov ${}, %edx\n", s.as_bytes().len()));
        } else { cg_value::cg_value(e, env, sigs, strs, out, target); }
        // A sequence owns a fresh final string, including a variable
        // borrowed from a local/static slot. Consumers may release it
        // without invalidating that slot; inner calls still consume
        // their own arguments under the ordinary move rules.
        if t == Ty::StrOwn {
            if i+1 < es.len() && !matches!(e, Expr::Var(_)) {
                out.push_str("    mov %rax, %rdi\n    call hbc_freestr\n");
            } else if i+1 == es.len() && matches!(e, Expr::Var(_)) {
                out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
            }
        }
        if i+1<es.len() && t==Ty::Dyn && dyn_expr_owned::dyn_expr_owned(e) {
            out.push_str("    sub $16,%rsp\n    mov %rax,(%rsp)\n    mov %rdx,8(%rsp)\n");
            cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
            out.push_str("    add $16,%rsp\n");
        }
    }
}

/// True always -- the original Set pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the Set
/// arm stood (after the Seq dispatch arm, before the SelfObj
/// dispatch arm).
pub(crate) fn handles_set() -> bool {
    true
}

/// Codegen for inline assignment `(x := rhs)`: evaluate the right
/// side, store it into the variable's slot, and leave the NEW
/// content in rax as the expression's value. The moved arm,
/// verbatim.
pub(crate) fn cg_set_builtin(id: &String, rhs: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Inline assignment (parexpr): evaluate the right side, store
    // it into the variable's slot, and leave the NEW content in
    // rax as the expression's value. The checker restricts the
    // target to plain I64/Bool/Date locals and Dyn slots. The bounded
    // scalar Dyn branch below owns both slot and result; static
    // float/string and by-reference stores remain excluded.
    let v = env.iter().find(|v| v.name == *id).expect("checked");
    let off = v.off;
    let lty = v.ty;
    let rt = expr_ty::expr_ty(rhs, env, sigs);
    if lty==Ty::Dyn && rt==Ty::Dyn {
        cg_expr(rhs,env,sigs,strs,out,target);
        let k=fresh_lbl();
        let message="Limit: inline Dyn assignment supports scalar values only in this increment\n";
        let si=strs.len();strs.push(message.to_string());
        out.push_str(&format!("    cmpb $5, %al\n    jbe .Lsetscalar{k}\n    cmpb $9, %al\n    je .Lsetscalar{k}\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Lsetscalar{k}:\n",message.len()));
        // The slot and the expression result need independent owners.
        // Clone a borrowed RHS before the old slot can be released.
        if !dyn_expr_owned::dyn_expr_owned(rhs) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); }
        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        cg_dyn_free_old::cg_dyn_free_old(out,off);
        out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",off,off-8));
        cg_dyn_clone_if_str::cg_dyn_clone_if_str(out);
        return;
    }
    cg_value::cg_value(rhs, env, sigs, strs, out, target);
    if lty == Ty::Dyn {
        // Dyn slot: tag the scalar in (mirror of the statement
        // Dyn re-tag, probe n2); a live tag-4 payload is released
        // first. The expression's value is the scalar itself.
        out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        cg_dyn_free_old::cg_dyn_free_old(out, off);
        out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n");
        if rt==Ty::I64 {cg_i64_tagged(out);}else{out.push_str("    mov %rax, %rdx\n    mov $3, %eax\n");}
        out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n",off,off-8));
        out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
    } else if lty == Ty::RefI64 {
        out.push_str(&format!("    mov -{}(%rbp), %r11\n    mov %rax, (%r11)\n", off));
        if i64_meta_ref(v) {out.push_str("    mov %rdx, 8(%r11)\n");}
    } else if lty == Ty::Str && matches!(rt, Ty::Str | Ty::StrOwn) {
        // Inline string assignment into a borrowed slot (a local
        // initialized from a non-empty literal stays Ty::Str).
        // The old buffer is never freed - it is rodata or owned
        // elsewhere, exactly as the statement Assign Str store.
        // A literal RHS moves in borrowed; an owned RHS is cloned
        // so the expression value keeps the original owner. The
        // value channel is always an owned copy (StrOwn).
        if rt == Ty::Str {
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            out.push_str(&format!("    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
            out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_strcpy\n    mov -8(%rax), %rdx\n    add $16, %rsp\n");
        } else {
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
            out.push_str(&format!("    mov -8(%rax), %rdx\n    mov %rax, -{}(%rbp)\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
            out.push_str("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $16, %rsp\n");
        }
    } else if lty == Ty::StrOwn && matches!(rt, Ty::Str | Ty::StrOwn) {
        // Inline string assignment (checked: RHS is never a bare
        // variable). Two independent copies: the slot keeps one
        // (the old buffer is freed first) and the expression
        // value is the other, so a consumer of the expression
        // frees its own (Harbour value semantics). A fresh-owned
        // RHS (concatenation, call) is released after the copies.
        out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    mov %rax, 16(%rsp)\n");
        out.push_str(&format!("    mov -{}(%rbp), %rdi\n    test %rdi, %rdi\n    je 86f\n    call hbc_freestr\n86:\n", off));
        out.push_str(&format!("    mov 16(%rsp), %rax\n    mov %rax, -{}(%rbp)\n    mov -8(%rax), %rdx\n    mov %rdx, -{}(%rbp)\n", off, off - 8));
        out.push_str("    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_strcpy\n    mov %rax, 24(%rsp)\n");
        if rt == Ty::StrOwn {
            out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");
        }
        out.push_str("    mov 24(%rsp), %rax\n    mov -8(%rax), %rdx\n    add $32, %rsp\n");
    } else {
        out.push_str(&format!("    mov %rax, -{}(%rbp)\n", off));
        if lty==Ty::I64 {out.push_str(&format!("    mov %rdx, -{}(%rbp)\n",off-8));}
    }
}

/// True always -- the original SelfObj pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the
/// SelfObj arm stood (after the Set dispatch arm, before the
/// SelfGet dispatch arm).
pub(crate) fn handles_selfobj() -> bool {
    true
}

/// Codegen for `Self` in value position: load the Self slot. The
/// moved arm, verbatim.
pub(crate) fn cg_selfobj_builtin(env: &[CgLocal], out: &mut String) {
    let sv = env.iter().rev().find(|x| x.name == "Self").expect("method env has Self");
    out.push_str(&format!("    mov -{}(%rbp), %rax\n", sv.off));
}

/// True always -- the original SelfGet pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the
/// SelfGet arm stood (after the SelfObj dispatch arm, before the
/// Call / cg_dynchain dispatch arm).
pub(crate) fn handles_selfget() -> bool {
    true
}

/// Codegen for a `::name` DATA read: compile-time flat offset off
/// Self, routed to the getter message for SETGET members, with an
/// object-slot read when the member's type is an object. The
/// moved arm, verbatim.
pub(crate) fn cg_selfget_builtin(name: &String, e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // ::name DATA read: compile-time flat offset off Self.
    let ci = CUR_METHOD_CLASS.with(|c| c.get());
    let ci = if ci >= 0 { ci as u32 } else { unreachable!("checked") };
    if let Some((Some(g), _)) = virtual_lookup(ci, &name.to_lowercase()) {
        // SETGET: route the read to the getter message (oracle sg_selfrw).
        let (slot, fname) = method_lookup(ci, &g).expect("validated at class build");
        DISPATCH_SLOT.with(|c| c.set(slot as i64));
        cg_expr_inner(&Expr::Call(fname, vec![Expr::SelfObj]), env, sigs, strs, out, target);
        DISPATCH_SLOT.with(|c| c.set(-1));
        return;
    }
    let off = data_lookup(ci, &name.to_lowercase()).expect("checked");
    let sv = env.iter().rev().find(|x| x.name == "Self").expect("method env has Self");
    if matches!(expr_ty::expr_ty(e, env, sigs), Ty::Obj(_)) {
        out.push_str(&format!("    mov -{}(%rbp), %rax\n", sv.off));
        cg_obj_slot_read(out, off);
        return;
    }
    out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov {}(%rax), %rdx\n    mov {}(%rax), %rax\n    call hbc_float_clone\n\n    cmp $4, %rax\n    jne 83f\n    mov %rdx, %rdi\n    mov -8(%rdx), %rsi\n    call hbc_strcpy\n    mov %rax, %rdx\n    mov $4, %eax\n83:\n", sv.off, 16 + off * 16 + 8, 16 + off * 16));
}
