// cg_iif_tagged, extracted from hbc.rs in round 177
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-176: the code moved verbatim. This is the whole top-level
// function L15731-L15752 (22 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate177/audit177.py (AUDIT177 OK,
// 96 checks), plus the 4-line comment L15727-L15730, which moves
// WITH the fn: it sits directly above the fn with no blank
// between and documents exactly this fn's contract (one arm of
// a mixed iif as an owned tagged cell, rax = tag, rdx = payload;
// an owned-string variable MOVES its buffer on the taken path;
// every other string is copied, as DATA does). The 4-line
// "Layout pass" comment L15722-L15725 stays in hbc.rs: it
// documents the layout pass above (object_dyn_slots closes
// L15720; "the codegen walk below rebuilds the exact same
// env, so offsets match"), not this fn. The splice removes
// comment + fn L15727-L15752 (26 lines; there is NO trailing
// blank -- `fn dyn_expr_owned` starts directly at L15753) and
// KEEPS the blank L15726, so exactly one blank remains between
// the Layout comment and `fn dyn_expr_owned`. One `mod` line is
// added after `mod iif_mixed;` (hbc.rs L157):
// `mod cg_iif_tagged;`.
// NAME SHARING: none. No module named cg_iif_tagged exists; the
// existing `cg_iif` module is the iif DISPATCHER, a different
// name, so no `_helper` suffix applies (rounds 159/161/166
// precedent); the fn keeps its name inside
// src/cg_iif_tagged.rs.
// Separability audit (before touching anything): ONE bare
// `return;`, INTERNAL to the fn (round-163 precedent: internal
// returns are fine in a top-level fn) -- it sits inside the Dyn
// `if` block and the `match` that follows is the fn's LAST
// statement, so it can only ever exit this fn; ZERO `break` /
// ZERO `continue`. TWO closures moving verbatim (round-120
// lesson): `|x| x.name == *v && x.ty == Ty::StrOwn` twice (the
// StrOwn guard and the StrOwn find); each captures ONLY `v`,
// bound by the match-arm pattern `Expr::Var(v)` on the line
// directly above, plus `env`, a fn parameter. Free names
// exactly {expr_ty, cg_expr, fresh_lbl, dyn_expr_owned,
// cg_dyn_clone_if_str, cg_value, cg_data_value, Expr, CgLocal,
// Sig, Target, Ty}, so the module needs exactly one `use
// super` statement (see below). `expr_ty` and `cg_value` are
// path ROOTS (expr_ty::expr_ty / cg_value::cg_value), counted
// free by the per-occurrence rule of round 174. expr_ty is the
// already-moved module (mod at hbc.rs:148); cg_value is the
// already-moved module (mod at hbc.rs:146); cg_expr is the
// top-level fn at hbc.rs:14974; cg_data_value at hbc.rs:15107;
// dyn_expr_owned is the module src/dyn_expr_owned.rs (round 178);
// cg_dyn_clone_if_str is now src/cg_dyn_clone_if_str.rs (round 180); fresh_lbl at
// hbc.rs:786; Ty is the enum at hbc.rs:325, Expr at hbc.rs:790.
// Labels: the raw span holds FOUR label occurrences, all inside
// ONE format string (round-160/173 lesson: counted raw, not
// string-stripped) -- the scalar-screen label x3 (two jumps +
// the definition) and the string-table label x1, both fed by
// runtime values (`k` from fresh_lbl(), `si` the string-table
// index), so no static label-collision question arises; the
// templates are covered by the global audit
// (tools/audit_labels.py). The Dyn branch is the ONLY emitter
// of scalar-screen defs in the whole tree. The fn gains
// pub(crate): it is called from 2 sites, both in cg_iif.rs
// (L144, L146).
// Call sites, qualified with the module path (round-160
// lesson (2)): the `use super::{..., cg_iif_tagged, ...}`
// import line in cg_iif.rs stays textually identical -- the
// imported name now denotes the MODULE -- and only the call
// sites qualify to the module path. NO call site in hbc.rs
// itself.
// `mod cg_iif_tagged;` sits at hbc.rs L158, right after
// `mod iif_mixed;`.
// Coverage note: probes in ~/workspace/hr-gate177/probes/,
// verified on the before binary (probe177.py, PROBE177 OK,
// 84 probes x 2 modes): p177-owned-str -- StrOwn var arm
// (`local s := "a" + "b"` is StrOwn; a plain `"ab"` local is
// Str, not StrOwn, and falls to the `_` arm with a copy -- the
// first fixture measured that); segment shows the slot zeroed
// + tag 4, strcpy 0; p177-nil-arm -- literal NIL arm vs I64;
// p177-dyn-memvar -- Dyn arm with dyn_expr_owned TRUE (a
// PRIVATE memvar Dyn), so the clone is SKIPPED: after the
// scalar-screen label comes the join label directly (control:
// borrowed Dyn var p176-mixed-dynvar clones after the screen);
// p177-dyn-owned -- REJECT (a Call-result Dyn arm is not
// admitted by iif_mixed, so the owned-Dyn Call/Send/Seq/Bin
// sub-branch has no admissible probe; covered by gate +
// manifest). Plus the round-176/175/174/173/172/171/170/169
// probes as controls.
use super::{cg_data_value, cg_dyn_clone_if_str, cg_expr, cg_value, dyn_expr_owned, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};

// One arm of a mixed iif as an owned tagged cell (rax = tag, rdx = payload).
// An owned-string variable MOVES its buffer on the taken path (the checker
// already treats an iif owned-string arm as moved); every other string is
// copied, as DATA does.
pub(crate) fn cg_iif_tagged(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if expr_ty::expr_ty(e,env,sigs)==Ty::Dyn && !matches!(e,Expr::Nil) {
        cg_expr(e,env,sigs,strs,out,target);
        let k=fresh_lbl();
        let message="Limit: Dyn IIF arms support scalar values only in this increment\n";
        let si=strs.len();strs.push(message.to_string());
        out.push_str(&format!("    cmpb $5, %al\n    jbe .Liifscalar{k}\n    cmpb $9, %al\n    je .Liifscalar{k}\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Liifscalar{k}:\n",message.len()));
        if !dyn_expr_owned::dyn_expr_owned(e) { cg_dyn_clone_if_str::cg_dyn_clone_if_str(out); }
        return;
    }
    match e {
        Expr::Nil => cg_expr(e, env, sigs, strs, out, target),
        Expr::Var(v) if env.iter().any(|x| x.name == *v && x.ty == Ty::StrOwn) => {
            cg_value::cg_value(e, env, sigs, strs, out, target);
            if let Some(lv) = env.iter().find(|x| x.name == *v && x.ty == Ty::StrOwn) {
                out.push_str(&format!("    movq $0, -{}(%rbp)\n", lv.off));
            }
            out.push_str("    mov %rax, %rdx\n    mov $4, %eax\n");
        }
        _ => cg_data_value(e, env, sigs, strs, out, target),
    }
}
