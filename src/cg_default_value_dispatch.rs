// cg_default_value_dispatch,
// extracted from hbc.rs in round
// 333 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-332: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// cg_default_value, one level
// shallower here). The inverse
// check in move333.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// Seventh round of batch
// 327-336, accumulated
// uncommitted on b6d86578 plus
// rounds 327-332 (push-prep10;
// rounds 317-326 plus the Blood
// roadmap section confirmed
// pushed as remote main 07d8b75,
// tree identical to b6d86578).
// Re-measured on that tree plus
// rounds 327-332 (hbc.rs 9,936
// lines; census333.log in
// ~/workspace/hr-gate333/): below
// the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, compute_int_only stands
// alone at 27 and three whole
// bodies tie at 26:
// prescan_numeric, expr_mentions
// and cg_default_value.
// cg_default_value goes first as
// the smaller blast radius:
// compute_int_only writes four
// thread-locals the checker
// reads program-wide and
// dereferences raw pointers
// under unsafe; expr_mentions
// is called from all over the
// checker and codegen;
// prescan_numeric feeds
// NUM_LOCALS for a whole
// function. cg_default_value
// has exactly one caller
// (cg_default_builtins, for
// hb_defaultValue) and touches
// only the output text, the
// string table and the label
// counter it is handed.
// What it does: scalar-only
// hb_defaultValue(a, b) codegen.
// Both arguments become
// independent snapshots, left
// to right, on a 64-byte stack
// frame, with a seq guard
// (.Ldf_catch) around the
// second evaluation when a
// handler is live, before
// Harbour value categories are
// matched. A snapshot whose tag
// is outside the scalar range
// jumps to .Ldf_limit, which
// releases both snapshots and
// reports the fatal scalar-only
// limit. Kinds are normalized
// for comparison: display
// integer tag 9 and float kind
// 5 both count as number,
// borrowed and owned string
// tags 2 and 4 both count as
// character. On a kind match
// the first snapshot is the
// result and the fallback is
// released; otherwise the
// fallback is the result and
// the first is released. The
// catch path releases both
// snapshots and unwinds. Dyn
// inputs are borrowed
// variables or this function's
// own scalar result, never an
// arbitrary owning container
// producer, so only scalar
// payloads enter snapshot
// cleanup. hb_defaultValue is
// ordinary-Linux-only in this
// increment (rejected off
// Linux by the checker), so
// there is no windows sibling
// emission to preserve.
// AUDIT: the return type is
// unit and the body ends with
// the .Ldf_end label push, so
// the wrapper tail call returns
// exactly what the original
// returned on every path. No
// return, break or continue
// anywhere in the body; the
// two for loops over the
// snapshot offsets move whole
// with it. No thread-local or
// static is read or written
// directly and no declaration
// moves: the shared state stays
// behind fresh_lbl (the label
// counter, called once, first),
// cg_data_value (each argument
// snapshot, in order) and
// cg_dyn_stack_release (the
// unselected, catch and limit
// releases), all called in the
// same order and number of
// times as before.
// Free names via super::: the
// types CgLocal, Expr, Sig and
// Target, the fns
// cg_data_value and fresh_lbl,
// and the module
// cg_dyn_stack_release. The one
// call site keeps calling the
// hbc.rs wrapper with name and
// signature exact, so the
// caller is unchanged.
// DESIGN (whole body as one
// helper): the snapshot frame,
// the kind normalization and
// the select/release tails are
// one selection over one stack
// frame; splitting the limit or
// catch tail from the frame
// layout would publish half a
// frame protocol for no gain.
// The whole-body inputs are
// already exactly the caller's:
// both argument expressions,
// env, sigs, string table,
// output and target in, the
// selected snapshot left in
// rax:rdx.
// EQUIVALENCE: the same
// snapshots are taken in the
// same order under the same
// guard, the same kinds are
// compared, the same snapshot
// is selected and the other
// released, and the same
// .Ldf labels are minted in the
// same order, exactly as
// before.

use super::{cg_data_value, cg_dyn_stack_release, fresh_lbl, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_default_value_dispatch(a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
let k=fresh_lbl();
cg_data_value(a,env,sigs,strs,out,target);
out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $1, 16(%rsp)\n    movq $0, 24(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldf_eval{k}\n    lea .Ldf_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Ldf_eval{k}:\n"));
cg_data_value(b,env,sigs,strs,out,target);
out.push_str(&format!("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Ldf_check{k}\n    call hbc_seq_pop\n.Ldf_check{k}:\n"));
for off in [0,16] {
    out.push_str(&format!("    mov {off}(%rsp), %rax\n    and $255, %eax\n    cmp $5, %eax\n    jbe .Ldf_valid{off}_{k}\n    cmp $9, %eax\n    jne .Ldf_limit{k}\n.Ldf_valid{off}_{k}:\n"));
}
// Normalize display-provenance integer tag9 to number, float kind5 to
// number, and borrowed/owned string tags2/4 to character for comparison.
for (off,reg) in [(0,"%ecx"),(16,"%r8d")] {
    out.push_str(&format!("    mov {off}(%rsp), %rax\n    and $255, %eax\n    cmp $9, %eax\n    je .Ldf_num{off}_{k}\n    cmp $5, %eax\n    je .Ldf_num{off}_{k}\n    cmp $4, %eax\n    jne .Ldf_kind{off}_{k}\n    mov $2, %eax\n    jmp .Ldf_kind{off}_{k}\n.Ldf_num{off}_{k}:\n    xor %eax, %eax\n.Ldf_kind{off}_{k}:\n    mov %eax, {reg}\n"));
}
out.push_str(&format!("    cmp %ecx, %r8d\n    je .Ldf_first{k}\n    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
out.push_str(&format!("    jmp .Ldf_done{k}\n.Ldf_first{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
out.push_str(&format!(".Ldf_done{k}:\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $64, %rsp\n    jmp .Ldf_end{k}\n.Ldf_catch{k}:\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Ldf_limit{k}:\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);cg_dyn_stack_release::cg_dyn_stack_release(out,16,false);
let message="Limit: hb_defaultValue supports scalar values only in this increment\n";
let si=strs.len();strs.push(message.to_string());
out.push_str(&format!("    add $64, %rsp\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Ldf_end{k}:\n",message.len()));
}
