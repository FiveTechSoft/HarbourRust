// cg_default_setter_dispatch,
// extracted from hbc.rs in round
// 340 (2026-12-16). Split of
// src/hbc.rs, same method as
// rounds 14-339: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// cg_default_setter, one level
// shallower here). The inverse
// check in move340.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// FOURTH round of batch 337-346,
// accumulated uncommitted on
// e2cfbbc9 plus the rounds
// 337-339 patch (push-prep11;
// rounds 327-336 confirmed pushed
// as remote main cb68eac, tree
// identical to e2cfbbc9). Push
// preparation comes at batch
// close, after round 346.
// Re-measured on that tree (hbc.rs
// 9,992 lines; census340.log in
// ~/workspace/hr-gate340/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, expr_mentions
// at 26, data_store_check and
// alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at
// 24, and receiver_pin_class and
// cg_default_setter tie at 23.
// cg_default_setter goes next as
// the smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences
// raw pointers under unsafe;
// expr_mentions is called from all
// over the checker and codegen;
// data_store_check writes the
// DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO;
// the finalize_threads pair
// rewrites the whole emitted
// assembly for threaded programs,
// and its Windows leg is only
// reached on the Windows target;
// receiver_pin_class reads the
// CLASSES table and is called from
// the checker, the pin pass and
// method-results. This emitter has
// exactly one call site (the
// setter arm in cg_default_builtins)
// and runs only for a checked
// __defaultNIL / hb_default on
// ordinary Linux.
// What it does: emit the assembly
// for the scalar default setters.
// It evaluates and owns the
// fallback first (cg_data_value),
// snapshots the current Dyn slot,
// validates both tags (scalar only,
// else the .Lds_limit panic), then
// stores the fallback only when
// __defaultNIL sees a NIL slot or
// hb_default sees a different kind
// -- I64/F64 normalize to number,
// Str/StrOwn to character --
// releasing the losing snapshot,
// and leaves NIL as the expression
// result, not the selected value.
// AUDIT: the return type is unit
// and the body has no return,
// break or continue, so the
// wrapper tail call is exact on
// every path. No closure and no
// nested fn moves; the only loops
// are the two fixed tag/kind scans
// over [0, 16]. No recursion. No
// thread-local or static is read
// or written directly and no
// declaration moves; fresh_lbl is
// called exactly once, in the same
// place, so the .Lds_* label
// numbers are unchanged, and the
// limit message is pushed onto
// strs exactly once, in the same
// place. Free names via super::
// the module cg_dyn_stack_release,
// the fns cg_data_value, fresh_lbl
// and is_builtin, and the types
// Expr, CgLocal, Sig and Target.
// strs and out are mutated through
// the same calls in the same
// order. The one call site keeps
// calling the hbc.rs wrapper with
// name and signature exact, so the
// caller is unchanged.
// DESIGN (whole body as one
// helper): fallback snapshot, tag
// validation, kind decision and
// the store/keep/limit exits share
// one stack frame and one label
// set; splitting the kind scan out
// would publish a partial setter
// for no gain. The whole-body
// input is already exactly the
// caller's: id, the @slot and
// fallback expressions, env, sigs,
// strs, out and target in,
// assembly appended.
// EQUIVALENCE: the same fallback
// is evaluated and owned, the same
// label is taken, the same tags
// are validated, the same kind
// decision stores or keeps, the
// same snapshot is released, and
// the same bytes are appended to
// out in the same order, exactly
// as before.

use super::{cg_data_value, cg_dyn_stack_release, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_default_setter_dispatch(id:&str,a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
let name=if let Expr::ByRef(name)=a {name}else{unreachable!("checked")};
let v=env.iter().rev().find(|v|v.name==*name).expect("checked");let off=v.off;let k=fresh_lbl();
cg_data_value(b,env,sigs,strs,out,target);
out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
out.push_str(&format!("    lea -{}(%rbp), %r11\n",off));
out.push_str("    mov %r11, 32(%rsp)\n    mov (%r11), %rax\n    mov 8(%r11), %rdx\n    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");
for o in [0,16] {out.push_str(&format!("    mov {o}(%rsp), %rax\n    and $255, %eax\n    cmp $5, %eax\n    jbe .Lds_valid{o}_{k}\n    cmp $9, %eax\n    jne .Lds_limit{k}\n.Lds_valid{o}_{k}:\n"));}
if is_builtin(id,"__defaultnil") {out.push_str(&format!("    cmpb $1, 16(%rsp)\n    je .Lds_store{k}\n    jmp .Lds_keep{k}\n"));}
else {
    for (o,reg) in [(0,"%ecx"),(16,"%r8d")] {
        out.push_str(&format!("    mov {o}(%rsp), %rax\n    and $255, %eax\n    cmp $9, %eax\n    je .Lds_num{o}_{k}\n    cmp $5, %eax\n    je .Lds_num{o}_{k}\n    cmp $4, %eax\n    jne .Lds_kind{o}_{k}\n    mov $2, %eax\n    jmp .Lds_kind{o}_{k}\n.Lds_num{o}_{k}:\n    xor %eax, %eax\n.Lds_kind{o}_{k}:\n    mov %eax, {reg}\n"));
    }
    out.push_str(&format!("    cmp %ecx, %r8d\n    je .Lds_keep{k}\n"));
}
out.push_str(&format!(".Lds_store{k}:\n"));cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
out.push_str(&format!("    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    mov 32(%rsp), %r11\n    mov %rax, (%r11)\n    mov %rdx, 8(%r11)\n    jmp .Lds_done{k}\n.Lds_keep{k}:\n",));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
out.push_str(&format!(".Lds_done{k}:\n    add $48, %rsp\n    mov $1, %eax\n    xor %edx, %edx\n    jmp .Lds_end{k}\n.Lds_limit{k}:\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
let msg="Limit: default setter supports scalar values only in this increment\n";let si=strs.len();strs.push(msg.to_string());
out.push_str(&format!("    add $48, %rsp\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Lds_end{k}:\n",msg.len()));
}
