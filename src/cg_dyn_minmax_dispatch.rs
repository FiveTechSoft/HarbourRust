// cg_dyn_minmax_dispatch, extracted
// from hbc.rs in round 366
// (2026-12-18). Split of src/hbc.rs,
// same method as rounds 14-365: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// cg_dyn_minmax, one level shallower
// here). The inverse check in
// move366.py re-indents and compares
// 0 lines different, before writing
// hbc.rs. No blank, comment or exempt
// lines in the body.
//
// TENTH and LAST round of batch
// 357-366, accumulated uncommitted
// on 5b6e6748 plus the round-357/
// 358/359/360/361/362/363/364/365
// patch (batch 347-356; push
// confirmed in remote main as
// 09467ea over ed1a43c). Push
// preparation comes now, at batch
// close: transplant onto the
// then-current remote HEAD plus full
// re-verification, then push in
// chunks. No round 367 starts here.
//
// Re-measured on that tree (hbc.rs
// 9,594 lines; census366.log in
// ~/workspace/hr-gate366/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, data_store_
// check and alias_prepare tie at 25,
// finalize_threads and finalize_
// threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, cg_num
// and cg_f64_operand tie at 21, and
// cg_dyn_minmax stands alone at 20,
// the smallest remaining span in
// this sweep.
//
// cg_dyn_minmax goes next as that
// smallest span, deferred in earlier
// rounds only while a smaller span
// existed: the larger spans above it
// write program-wide thread-locals
// (compute_int_only with four of
// them plus unsafe raw pointers,
// data_store_check, alias_prepare),
// rewrite the whole emitted assembly
// (finalize_threads pair, whose
// Windows leg is only reached on the
// Windows target), read the CLASSES
// table (receiver_pin_class,
// method_lookup), are the process
// entry point (main), or emit
// assembly over more operand shapes
// (cg_num, cg_f64_operand). This
// lowering is bounded: two operands,
// one fresh label, one snapshot call
// per operand, no shared state read
// or written directly. Its one call
// site (cg_minmax_dyn_builtin in
// cg_minmax_dyn) keeps calling the
// hbc.rs wrapper with name and
// signature exact, so no caller
// changes.
//
// What it does: lower Min/Max when
// the call types Dyn (a Dyn operand,
// or mixed numeric types). The fresh
// label is allocated first and the
// jump pair chosen by is_max; both
// operands become owned snapshots
// left to right via cg_minmax_
// snapshot (a static I64 keeps its
// display provenance, anything else
// goes through cg_mul_snapshot), a
// sequence catch frame is pushed
// while the second operand evaluates
// inside a TRY so the landing pad
// releases both snapshots, integer
// tags compare as integers and float
// tags as doubles (the first item
// wins a tie, so Min(2, 2.0) displays
// 2 and Min(2.0, 2) displays 2.0;
// the jp arm sends a NaN comparison
// to the second operand), the chosen
// snapshot is the result and the
// other is released with cg_concat_
// drop, and any other tag takes
// .Lmm_err, releasing both, to
// hbc_type_error. Measured bounds,
// kept as they are: mixed typed
// literals reach this lowering only
// on ordinary Linux (Windows and
// macho reject them in both modes,
// while a Dyn-operand Min/Max
// compiles there), ValType over the
// result is rejected by the checker,
// date and array PRIVATE operands
// are rejected before codegen, a
// string second operand fails in its
// snapshot with BASE/1093 on stderr
// while a string first operand
// reaches the tag check and its
// NIL-number type error on stdout,
// and parameter inference can still
// route Min(p, q) to the typed
// sibling while Max(p, q) in the
// same program takes this Dyn site.
//
// AUDIT: the return type is (); no
// return, break or continue; the
// for loop over the two operand
// slots moves whole. No closure, no
// recursion. No thread-local or
// static is read or written directly
// (hbc_seq_edepth is an assembly
// symbol inside the emitted text)
// and no declaration moves; the one
// fresh_lbl call, first, the two
// cg_minmax_snapshot calls in
// operand order and the six
// cg_concat_drop calls (second,
// first, error pair, catch pair)
// keep their order and number. Free
// names via super:: cg_concat_drop,
// cg_minmax_snapshot, fresh_lbl and
// the CgLocal, Expr, Sig and Target
// types only; the cg_concat_drop::
// path in the body stays verbatim.
//
// DESIGN (whole body as one helper):
// the snapshots, the catch frame,
// the tag dispatch, the comparison
// and the release paths are one
// judgement over one Min/Max;
// splitting them would publish a
// partial lowering for no gain. The
// whole-body input is already
// exactly the caller's: the
// direction, the two operand
// expressions and codegen state in,
// the emitted assembly appended to
// out.
//
// EQUIVALENCE: the same assembly is
// appended in the same order under
// the same conditions, the same
// label is allocated at the same
// point, the same snapshots are
// taken and released on the same
// paths, exactly as before.

use super::{cg_concat_drop, cg_minmax_snapshot, fresh_lbl, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_dyn_minmax_dispatch(is_max:bool,a:&Expr,b:&Expr,env:&[CgLocal],sigs:&[Sig],strs:&mut Vec<String>,out:&mut String,target:Target) {
let k=fresh_lbl();
let (ji,jf)=if is_max {("jge","jae")} else {("jle","jbe")};
cg_minmax_snapshot(a,env,sigs,strs,out,target);
out.push_str(&format!("    sub $80, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n    movq $1, 16(%rsp)\n    movq $0, 24(%rsp)\n    movq $0, 48(%rsp)\n    cmpq $0, hbc_seq_edepth(%rip)\n    je .Lmm_eval{k}\n    lea .Lmm_catch{k}(%rip), %rdi\n    call hbc_seq_push\n    movq $1, 48(%rsp)\n.Lmm_eval{k}:\n"));
cg_minmax_snapshot(b,env,sigs,strs,out,target);
out.push_str(&format!("    mov %rax, 16(%rsp)\n    mov %rdx, 24(%rsp)\n    cmpq $0, 48(%rsp)\n    je .Lmm_chk{k}\n    call hbc_seq_pop\n.Lmm_chk{k}:\n    movq $0, 72(%rsp)\n"));
for (tag,pay,dbl,bit,l) in [(0,8,56,1,"a"),(16,24,64,2,"b")] {
    out.push_str(&format!("    mov {tag}(%rsp), %rax\n    mov {pay}(%rsp), %rdx\n    cmp $5, %al\n    je .Lmm_{l}f{k}\n    @HBC_TAG_KIND@cmpq $0, {tag}(%rsp)@HBC_TAG_END@\n    je .Lmm_{l}i{k}\n    @HBC_TAG_KIND@cmpq $9, {tag}(%rsp)@HBC_TAG_END@\n    jne .Lmm_err{k}\n.Lmm_{l}i{k}:\n    cvtsi2sd %rdx, %xmm0\n    movsd %xmm0, {dbl}(%rsp)\n    orq ${bit}, 72(%rsp)\n    jmp .Lmm_{l}d{k}\n.Lmm_{l}f{k}:\n    call hbc_float_unpack\n    movsd %xmm0, {dbl}(%rsp)\n.Lmm_{l}d{k}:\n"));
}
out.push_str(&format!("    cmpq $3, 72(%rsp)\n    jne .Lmm_dbl{k}\n    mov 8(%rsp), %r10\n    cmp 24(%rsp), %r10\n    {ji} .Lmm_first{k}\n    jmp .Lmm_second{k}\n.Lmm_dbl{k}:\n    movsd 56(%rsp), %xmm1\n    movsd 64(%rsp), %xmm0\n    ucomisd %xmm0, %xmm1\n    jp .Lmm_second{k}\n    {jf} .Lmm_first{k}\n.Lmm_second{k}:\n    mov 16(%rsp), %rax\n    mov 24(%rsp), %rdx\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
cg_concat_drop::cg_concat_drop(out,0);
out.push_str(&format!("    jmp .Lmm_done{k}\n.Lmm_first{k}:\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n    mov %rax, 32(%rsp)\n    mov %rdx, 40(%rsp)\n"));
cg_concat_drop::cg_concat_drop(out,16);
out.push_str(&format!(".Lmm_done{k}:\n    mov 32(%rsp), %rax\n    mov 40(%rsp), %rdx\n    add $80, %rsp\n    jmp .Lmm_end{k}\n.Lmm_err{k}:\n"));
cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
out.push_str(&format!("    add $80, %rsp\n    jmp hbc_type_error\n.Lmm_catch{k}:\n"));
cg_concat_drop::cg_concat_drop(out,0);cg_concat_drop::cg_concat_drop(out,16);
out.push_str(&format!("    add $80, %rsp\n    jmp hbc_seq_unwind\n.Lmm_end{k}:\n"));
}
