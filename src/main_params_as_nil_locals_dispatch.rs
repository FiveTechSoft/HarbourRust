// main_params_as_nil_locals_dispatch,
// extracted from hbc.rs in round 364
// (2026-12-18). Split of src/hbc.rs,
// same method as rounds 14-363: the
// code moved verbatim, modulo a
// uniform four-space dedent (the span
// was the whole body of
// main_params_as_nil_locals, one
// level shallower here). The inverse
// check in move364.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body; the seven-line
// comment block above the function
// stays in hbc.rs with the wrapper.
//
// EIGHTH round of batch 357-366,
// accumulated uncommitted on 5b6e6748
// plus the round-357/358/359/360/361/
// 362/363 patch (batch 347-356; push
// confirmed in remote main as
// 09467ea over ed1a43c). Push
// preparation comes at batch close,
// after round 366.
//
// Re-measured on that tree (hbc.rs
// 9,625 lines; census364.log in
// ~/workspace/hr-gate364/): below the
// pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, data_store_check
// and alias_prepare tie at 25,
// finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, method_lookup, main, cg_num and
// cg_f64_operand tie at 21, unify_ret
// and cg_dyn_minmax tie at 20, and
// main_params_as_nil_locals stands
// alone at 19, the smallest remaining
// span in this sweep.
//
// main_params_as_nil_locals goes next
// as that smallest span, deferred in
// earlier rounds only while an equal
// span with a smaller blast radius
// existed: the larger spans above it
// write or read program-wide
// thread-locals (compute_int_only
// with four of them plus unsafe raw
// pointers, data_store_check,
// alias_prepare, unify_ret), rewrite
// the whole emitted assembly
// (finalize_threads pair, whose
// Windows leg is only reached on the
// Windows target), read the CLASSES
// table (receiver_pin_class,
// method_lookup), are the process
// entry point (main), or emit
// assembly over more operand shapes
// with their own label frames
// (cg_num, cg_f64_operand,
// cg_dyn_minmax). This body is one
// whole-program entry decision with a
// single call site in
// real_main_prepare, which keeps
// calling the hbc.rs wrapper with
// name and signature exact, so no
// caller changes.
//
// What it does: unless the program
// itself calls main (any case,
// anywhere in any function body), it
// records MAIN_DELIVERS = deliver
// and rewrites main's parameters as
// leading locals, in order, at the
// line of main's first statement (1
// when there is none): initialized by
// hbc_main_arg(i+1), an owned copy of
// command-line argument i+1 or NIL
// past the last one, when deliver
// (also setting MAIN_ARGS_USED), and
// by NIL when not (Mach-O and LLVM
// targets do not deliver arguments
// yet). When the program calls main,
// it returns early: the parameters
// stay real and neither thread-local
// is written by this body. Measured
// bounds, kept as they are: a program
// that calls main at all panics in
// the checker on the before binary
// too (rc 101, expr_ty checked, with
// or without parameters), Date and
// hash stores into a parameter local
// are type mismatches, PCount and
// Empty on a parameter local are
// rejected on Mach-O where the NIL
// initializer carries no argv proof,
// and the LLVM leg rejects the NIL
// initializer as an unsupported Nil
// expression.
//
// AUDIT: the return type is (); one
// early return, when the program
// calls main, before any write; no
// break or continue. Closures: the
// two visit_stmts_ref callbacks (a
// no-op statement walk and the
// expression walk that sets called)
// and the iter_mut filter predicate,
// all moved with the body and
// capturing the same locals. No
// recursion and no self-call. The
// only other calls are
// visit_stmts_ref once per function
// in order and stmt_line once per
// rewritten main, in the same order
// and number as before. Thread-
// locals MAIN_DELIVERS and
// MAIN_ARGS_USED stay declared in
// hbc.rs and are written through
// super:: in the same order and
// number (MAIN_DELIVERS once after
// the early-return check,
// MAIN_ARGS_USED once per parameter
// when deliver); no other static is
// read or written and no declaration
// moves. No fresh_lbl call, so no
// label order or number changes.
// Free names via super::
// visit_stmts_ref, stmt_line,
// MAIN_DELIVERS, MAIN_ARGS_USED and
// the Func, Expr and Stmt types
// only.
//
// DESIGN (whole body as one helper):
// the called-main scan, the
// MAIN_DELIVERS record and the
// parameter rewrite are one entry
// decision; splitting the scan from
// the rewrite would publish a
// half-decided entry state for no
// gain. The whole-body input is
// already exactly the caller's: the
// function list and the deliver flag
// in, the rewritten main and the two
// thread-local records out.
//
// EQUIVALENCE: the same functions are
// scanned in the same order, the same
// early return fires, the same
// thread-locals are written in the
// same order and number, and the
// same leading locals with the same
// initializers are inserted into the
// same main, exactly as before.

use super::{stmt_line, visit_stmts_ref, Expr, Func, Stmt, MAIN_ARGS_USED, MAIN_DELIVERS};

pub(crate) fn main_params_as_nil_locals_dispatch(funcs:&mut [Func], deliver:bool) {
let mut called=false;
for f in funcs.iter() {
    visit_stmts_ref(&f.stmts,&mut |_|{},&mut |e| {if let Expr::Call(id,_)=e {if id.eq_ignore_ascii_case("main") {called=true;}}});
}
if called { return; }
MAIN_DELIVERS.with(|v|v.set(deliver));
for f in funcs.iter_mut().filter(|f|f.name=="main" && !f.params.is_empty()) {
    let n=f.stmts.first().map_or(1,stmt_line);
    let params=std::mem::take(&mut f.params);
    for (i,p) in params.into_iter().enumerate() {
        let init=if deliver {
            MAIN_ARGS_USED.with(|v|v.set(true));
            Expr::Call("hbc_main_arg".to_string(),vec![Expr::Int((i+1).to_string())])
        } else { Expr::Nil };
        f.stmts.insert(i,Stmt::Local(n,p,init));
    }
}
}
