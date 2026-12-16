// cg_strformat_dispatch, extracted
// from hbc.rs in round 339
// (2026-12-16). Split of src/hbc.rs,
// same method as rounds 14-338: the
// code moved verbatim, modulo a
// uniform four-space dedent (the
// span was the whole body of
// cg_strformat, one level shallower
// here). The inverse check in
// move339.py re-indents and compares
// 0 lines different, before writing
// hbc.rs. No blank or exempt lines
// in the body; the three comment
// lines inside it move with it.
// THIRD round of batch 337-346,
// accumulated uncommitted on
// e2cfbbc9 plus the rounds 337-338
// patch (push-prep11; rounds
// 327-336 confirmed pushed as
// remote main cb68eac, tree
// identical to e2cfbbc9). Push
// preparation comes at batch
// close, after round 346.
// Re-measured on that tree (hbc.rs
// 10,012 lines; census339.log in
// ~/workspace/hr-gate339/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, expr_mentions
// at 26, data_store_check and
// alias_prepare tie at 25, and
// three whole bodies tie at 24:
// finalize_threads,
// finalize_threads_windows and
// cg_strformat. cg_strformat goes
// next as the smaller blast
// radius: compute_int_only writes
// four thread-locals the checker
// reads program-wide and
// dereferences raw pointers under
// unsafe; expr_mentions is called
// from all over the checker and
// codegen; data_store_check writes
// the DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO;
// the finalize_threads pair
// rewrites the whole emitted
// assembly for threaded programs,
// and its Windows leg is only
// reached on the Windows target.
// This emitter has exactly one
// call site (the hb_strformat arm
// in cg_str_builtins) and runs
// only for a checked literal
// hb_StrFormat on ordinary Linux.
// What it does: emit the assembly
// for hb_StrFormat with a literal
// format of %s and %% parts and
// one scalar-leaf or hash
// __enumKey argument per %s, the
// shape the checker already
// admitted. It copies the first
// literal part as the accumulator,
// pushes a sequence landing pad
// when the call sits inside a
// BEGIN SEQUENCE, then per
// argument appends it only when
// its type is Str, StrOwn or Dyn
// -- a Dyn value only when its
// runtime tag is a string tag, so
// other Dyn values and the
// integer, logical and NIL leaves
// contribute nothing -- freeing
// a StrOwn non-variable
// temporary (the enumKey getter)
// and releasing an owned Dyn
// slot, and appends the next
// literal part after each
// argument. Variable inputs are
// read-only and borrowed only
// across a non-mutating copy; the
// result is the owned accumulator
// left in rax/rdx, and the catch
// pad frees it and unwinds.
// AUDIT: the return type is unit
// and the body has no return,
// break or continue, so the
// wrapper tail call is exact on
// every path. No closure and no
// nested fn moves; the only loop
// is the for over args[1..]. No
// recursion. No thread-local or
// static is read or written
// directly and no declaration
// moves; fresh_lbl is called
// exactly once, in the same
// place, so the .Lsf_* label
// numbers are unchanged. Free
// names via super::: the modules
// expr_shape, cg_value, expr_ty,
// dyn_expr_owned and
// cg_dyn_stack_release, the fn
// fresh_lbl, and the types Expr,
// Ty, CgLocal, Sig and Target.
// strs and out are mutated through
// the same cg_value and push_str
// calls in the same order. The
// one call site keeps calling the
// hbc.rs wrapper with name and
// signature exact, so the caller
// is unchanged.
// DESIGN (whole body as one
// helper): the accumulator, the
// landing pad and the per-argument
// append are one emission with
// one stack frame; splitting the
// argument loop out would publish
// a partial formatter for no
// gain. The whole-body input is
// already exactly the caller's:
// args, env, sigs, strs, out and
// target in, assembly appended.
// EQUIVALENCE: the same literal
// parts are parsed, the same
// label is taken, the same
// arguments are appended or
// skipped by the same type and
// tag tests, the same temporaries
// are freed and released, and the
// same bytes are appended to out
// in the same order, exactly as
// before.

use super::{cg_dyn_stack_release, cg_value, dyn_expr_owned, expr_shape, expr_ty, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};

pub(crate) fn cg_strformat_dispatch(args:&[Expr],env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
let parts=expr_shape::strformat_parts(&args[0]).expect("checked literal format");
let k=fresh_lbl();
cg_value::cg_value(&Expr::Str(parts[0].clone()),env,sigs,strs,out,target);
out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n    sub $80, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
out.push_str(&format!("    movq $0, 64(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lsf_eval{k}\n    lea .Lsf_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 64(%rsp)\n.Lsf_eval{k}:\n"));
// Inputs are checked leaves: no language call, mutation or capture.
// An internal landing pad also covers resolver errors if present.
// An enumKey getter owns its independent copy.
for (i,a) in args[1..].iter().enumerate() {
    let t=expr_ty::expr_ty(a,env,sigs);
    if matches!(t,Ty::Str|Ty::StrOwn|Ty::Dyn) {
        cg_value::cg_value(a,env,sigs,strs,out,target);
        if t==Ty::Dyn {out.push_str(&format!("    mov %rax, 48(%rsp)\n    mov %rdx, 56(%rsp)\n    cmp $2, %al\n    je .Lsf_string{k}_{i}\n    cmp $4, %al\n    jne .Lsf_skip{k}_{i}\n.Lsf_string{k}_{i}:\n    mov %rdx, %rax\n    mov -8(%rdx), %rdx\n"));}
        out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    mov %rax, %rdx\n    mov 24(%rsp), %rcx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_strcat\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n");
        if t==Ty::StrOwn && !matches!(a,Expr::Var(_)) {out.push_str("    mov 16(%rsp), %rdi\n    call hbc_freestr\n");}
        out.push_str("    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
        if t==Ty::Dyn {out.push_str(&format!(".Lsf_skip{k}_{i}:\n"));if dyn_expr_owned::dyn_expr_owned(a) {cg_dyn_stack_release::cg_dyn_stack_release(out,48,false);}}
    }
    cg_value::cg_value(&Expr::Str(parts[i+1].clone()),env,sigs,strs,out,target);
    out.push_str("    mov %rdx, %rcx\n    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_strcat\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n    mov (%rsp), %rdi\n    call hbc_freestr\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
}
out.push_str(&format!("    cmpq $0, 64(%rsp)\n    je .Lsf_done{k}\n    call hbc_seq_pop\n.Lsf_done{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    add $80, %rsp\n    jmp .Lsf_end{k}\n.Lsf_catch{k}:\n    mov (%rsp), %rdi\n    call hbc_freestr\n    add $80, %rsp\n    jmp hbc_seq_unwind\n.Lsf_end{k}:\n"));
}
