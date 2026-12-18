// cg_dyn_string_slice_dispatch,
// extracted from hbc.rs in round 360
// (2026-12-18). Split of src/hbc.rs,
// same method as rounds 14-359: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// cg_dyn_string_slice, one level
// shallower here). The inverse check
// in move360.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body; the one comment
// line inside it moves with it.
//
// FOURTH round of batch 357-366,
// accumulated uncommitted on 5b6e6748
// plus the round-357/358/359 patch
// (batch 347-356; push confirmed in
// remote main as 09467ea over
// ed1a43c). Push preparation comes at
// batch close, after round 366.
//
// Re-measured on that tree (hbc.rs
// 9,679 lines; census360.log in
// ~/workspace/hr-gate360/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// data_store_check and alias_prepare
// tie at 25, finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, cg_num and
// cg_f64_operand tie at 21, unify_ret
// and cg_dyn_minmax tie at 20,
// main_params_as_nil_locals and
// cg_val_discard_arg tie at 19,
// aview_candidates stands alone at 18,
// check_iif_out_rawdyn stands alone
// at 17, and cg_dyn_string_slice
// stands alone at 16.
//
// cg_dyn_string_slice goes next as
// the smallest remaining span and the
// smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe;
// data_store_check writes the DATA_OBJ
// thread-local and alias_prepare
// writes ALIAS_INFO; the
// finalize_threads pair rewrites the
// whole emitted assembly for threaded
// programs, and its Windows leg is
// only reached on the Windows target;
// receiver_pin_class and method_lookup
// read the CLASSES table (the former
// also builds the ambiguity error);
// main is the process entry point with
// the borrow-retry child-process
// dance; cg_num and cg_f64_operand
// emit assembly from codegen call
// sites and dispatch on more operand
// shapes; unify_ret reads three
// thread-locals and the method-results
// state; cg_dyn_minmax emits assembly
// with sequence catch frames;
// cg_val_discard_arg recurses over
// literal arguments from codegen
// modules; main_params_as_nil_locals
// rewrites the main AST and writes
// two thread-locals; aview_candidates
// runs the greatest-fixed-point
// iteration over every signature,
// mutating its table; and
// check_iif_out_rawdyn calls type_expr
// three times over mutable checker
// state (env and sigs) and builds its
// own rejection. This slice lowering
// is bounded: one Dyn source, one
// typed-integer count, one fresh
// label, no shared state read or
// written directly. Its one call site
// (the Left/Right Dyn arm in
// cg_str_transform_builtins) keeps
// calling the hbc.rs wrapper with
// name and signature exact, so no
// caller changes.
//
// What it does: lower Left/Right with
// a Dyn source. One fresh label is
// allocated first, the source is
// snapshotted with cg_data_value and
// retained on the stack, a sequence
// catch frame is pushed when inside a
// sequence, the count is evaluated
// with cg_expr, the frame is popped,
// and the retained kind is checked: a
// string source goes to hbc_left or
// hbc_right, any other kind takes the
// limit path. The owned source is
// released on every path, including
// the catch pad when count evaluation
// throws. The left/right asymmetry is
// kept as measured: Left of a
// non-string Dyn source pushes the
// limit message into strs at compile
// time and throws or panics at run
// time, while Right of a non-string
// Dyn source returns an empty string
// (oracle parity). Measured bounds,
// kept as they are: the checker only
// admits this lowering on ordinary
// Linux without threads or macros
// (Windows rejects it in both modes),
// the count must be a typed integer
// (a Dyn count is rejected), and a
// helper-return or memvar source does
// not reach it, nor do array-element
// or helper-parameter sources (no
// .Ldsl site), while a hash element
// does.
//
// AUDIT: the return type is (); no
// return, break or continue; the
// if/else shape moves whole. No
// closure, no recursion. No
// thread-local or static is read or
// written directly and no declaration
// moves; the one fresh_lbl call, at
// the top before cg_data_value, keeps
// its order and number, and the strs
// push in the Left limit branch keeps
// its compile-time position. Free
// names via super:: cg_data_value,
// cg_dyn_stack_release, cg_expr,
// fresh_lbl, is_builtin and the
// CgLocal, Expr, Sig and Target types
// only.
//
// DESIGN (whole body as one helper):
// the snapshot, the catch frame, the
// kind check and the asymmetric limit
// paths are one judgement over one
// slice; splitting them would publish
// a partial lowering for no gain. The
// whole-body input is already exactly
// the caller's: the builtin name, the
// source and count expressions and
// codegen state in, the emitted
// assembly appended to out.
//
// EQUIVALENCE: the same assembly is
// appended in the same order under
// the same conditions, the same label
// is allocated at the same point, the
// same message is pushed into strs
// for Left, and the same owned source
// is released on the same paths,
// exactly as before.

use super::{cg_data_value, cg_dyn_stack_release, cg_expr, fresh_lbl, is_builtin, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_dyn_string_slice_dispatch(id:&str,a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
let k=fresh_lbl();cg_data_value(a,env,sigs,strs,out,target);
out.push_str(&format!("    sub $64, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldsl_eval{k}\n    lea .Ldsl_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Ldsl_eval{k}:\n"));
cg_expr(b,env,sigs,strs,out,target);
out.push_str(&format!("    mov %rax, 32(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Ldsl_check{k}\n    call hbc_seq_pop\n.Ldsl_check{k}:\n    cmpb $4, (%rsp)\n    jne .Ldsl_limit{k}\n    mov 8(%rsp), %rdi\n    mov -8(%rdi), %rsi\n    mov 32(%rsp), %rdx\n"));
out.push_str(if is_builtin(id,"left") {"    call hbc_left\n"}else{"    call hbc_right\n"});
out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n");cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
out.push_str(&format!("    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    add $64, %rsp\n    jmp .Ldsl_end{k}\n.Ldsl_catch{k}:\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);out.push_str(&format!("    add $64, %rsp\n    jmp hbc_seq_unwind\n.Ldsl_limit{k}:\n"));
cg_dyn_stack_release::cg_dyn_stack_release(out,0,false);
if is_builtin(id,"left") {let msg="Limit: Dyn string slice requires a string source in this increment\n";let si=strs.len();strs.push(msg.to_string());
out.push_str(&format!("    add $64, %rsp\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Ldsl_pr{k}\n    lea .LseqD_roundarg(%rip), %rsi\n    jmp hbc_seq_throw_error\n.Ldsl_pr{k}:\n    lea .Lstr{si}(%rip), %rax\n    mov ${}, %edx\n    call hbc_write_bytes\n    jmp hbc_panic_exit\n.Ldsl_end{k}:\n",msg.len()));}
else {
// Oracle parity: Right of a non-string Dyn source is an empty string.
out.push_str(&format!("    add $64, %rsp\n    xor %esi, %esi\n    call hbc_stralloc\n    xor %edx, %edx\n.Ldsl_end{k}:\n"));}
}
