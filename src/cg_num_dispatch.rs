// cg_num_dispatch, extracted from
// hbc.rs in round 369 (2026-12-18).
// Split of src/hbc.rs, same method as
// rounds 14-368: the code moved
// verbatim, modulo a uniform four-
// space dedent (the span was the
// whole body of cg_num, one level
// shallower here). The inverse check
// in move369.py re-indents and
// compares 0 lines different, before
// writing hbc.rs. No blank or exempt
// lines in the body; it carries no
// comment lines.
//
// THIRD round of batch 367-376,
// accumulated uncommitted on ac29ab17
// plus the round-367/368 patch (batch
// 357-366; push confirmed in remote
// main as e825730 over 09467ea).
// Rounds accumulate locally in this
// batch; push preparation comes at
// batch close: transplant onto the
// then-current remote HEAD plus full
// re-verification, then push in
// chunks.
//
// Re-measured on that tree (hbc.rs
// 9,544 lines; census369.log in
// ~/workspace/hr-gate369/): below the
// pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27,
// data_store_check and alias_prepare
// tie at 25, finalize_threads and
// finalize_threads_windows tie at 24,
// receiver_pin_class stands alone at
// 23, and main and cg_num tie at 21,
// the smallest remaining span in this
// sweep.
//
// cg_num goes next of the 21 tie as
// the smaller radius: it is one four-
// way dispatch on the operand type
// emitting assembly, while main is
// the process entry point with its
// borrow-retry child process,
// environment reads and process exit.
// The larger spans above write
// program-wide thread-locals
// (compute_int_only with four of them
// plus unsafe raw pointers,
// data_store_check, alias_prepare),
// rewrite the whole emitted assembly
// (finalize_threads pair, whose
// Windows leg is only reached on the
// Windows target), or read CLASSES
// with a wider judgement
// (receiver_pin_class). Every call
// site (7: one in cg_print_items, two
// in cg_stmt_assign, one in
// cg_stmt_send_local, one in
// cg_f64_operand_dispatch and the two
// recursive ones in num_temps in
// hbc.rs itself) keeps calling the
// hbc.rs wrapper with name and
// signature exact, so no caller
// changes.
//
// What it does: return the payload in
// %rax and the kind/format word in
// %rdx for one numeric operand,
// dispatching once on expr_ty. An F64
// goes through cg_f64_load and moves
// the bits and the packed dec word
// across. A NumLocal variable loads
// its two frame slots. A NumLocal
// binary expression (only +, - and *
// reach here) first lowers both
// operands through num_temps, which
// recurses into cg_num, then ORs the
// two kind words: if either kind is
// float, or the integer operation
// overflows, control goes to .Lnfloat
// and the operation is redone as
// float through cg_f64_load of a
// synthetic Bin(Var, Var) over the
// temp slots; otherwise the integer
// result stands with kind word zero
// under .Lndone. An I64 goes through
// cg_expr. Any other type, and any
// other NumLocal shape, is
// unreachable by checker
// construction. Measured bounds, kept
// as they are: a Bin whose operands
// are both known-int is I64 and emits
// no .Lnfloat at all; division of
// NumLocals does not reach this
// lowering; abs, ^, a string operand,
// a NumLocal return and assignment of
// a string, logical, date or sqrt
// result into a NumLocal are checker
// rejections; and an overflowing
// integer-kind Bin takes the .Lnfloat
// leg in the emitted code yet still
// ends in the runtime Limit error,
// not a promoted float.
//
// AUDIT: the return type is (); there
// is no early return, no break or
// continue; the one closure (the env
// lookup in the Var arm) moves whole
// with its arm. Recursion is mutual
// with num_temps, which stays in
// hbc.rs and keeps calling the
// wrapper, while the moved body keeps
// calling num_temps, so the cycle is
// unchanged. No thread-local or
// static is read or written directly
// and no declaration moves (num_temps
// keeps its AVIEW_FRAME_END access);
// the two fresh_lbl calls in the Bin
// arm (none in the other arms) keep
// their order and number relative to
// num_temps, and expr_ty is consulted
// exactly once. Free names via
// super:: cg_expr, cg_f64_load,
// expr_ty, fresh_lbl, num_temps and
// the types CgLocal, Expr, Sig,
// Target, Ty.
//
// DESIGN (whole body as one helper):
// the four operand kinds are one
// judgement over one expression type
// producing one payload/kind pair;
// splitting them would publish
// partial lowerings for no gain. The
// whole-body input is already exactly
// the callers': the expression, env,
// sigs, strs, out and target in, the
// emitted assembly appended to out.
//
// EQUIVALENCE: the same type dispatch
// chooses the same arm, the same
// helper lowers the same operand, the
// same labels are minted in the same
// order, and the same payload and
// kind word land in %rax and %rdx,
// exactly as before.

use super::{cg_expr, cg_f64_load, expr_ty, fresh_lbl, num_temps, CgLocal, Expr, Sig, Target, Ty};

pub(crate) fn cg_num_dispatch(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
match expr_ty::expr_ty(e,env,sigs) {
    Ty::F64 => {cg_f64_load(e,env,sigs,strs,out,target);out.push_str("    movq %xmm0, %rax\n    mov %rdi, %rdx\n");},
    Ty::NumLocal => match e {
        Expr::Var(id) => {let v=env.iter().rev().find(|v|v.name==*id).unwrap();out.push_str(&format!("    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rdx\n",v.off,v.off-8));},
        Expr::Bin(op,a,b) => {
            let (aa,bb,ee)=num_temps(a,b,env,sigs,strs,out,target);
            let l=fresh_lbl();let d=fresh_lbl();
            out.push_str(&format!("    mov -{}(%rbp), %rdx\n    or -{}(%rbp), %rdx\n    cmp $1, %rdx\n    ja .Lnfloat{}\n    mov -{}(%rbp), %rax\n    mov -{}(%rbp), %rcx\n",aa.off-8,bb.off-8,l,aa.off,bb.off));
            let ins=match op {'+'=>"add",'-'=>"sub",'*'=>"imul",_=>unreachable!("checked numeric-local op")};
            out.push_str(&format!("    {} %rcx, %rax\n    jo .Lnfloat{}\n    xor %edx, %edx\n    jmp .Lndone{}\n.Lnfloat{}:\n",ins,l,d,l));
            let ex=Expr::Bin(*op,Box::new(Expr::Var(aa.name.clone())),Box::new(Expr::Var(bb.name.clone())));
            cg_f64_load(&ex,&ee,sigs,strs,out,target);
            out.push_str(&format!("    movq %xmm0, %rax\n    mov %rdi, %rdx\n.Lndone{}:\n",d));
        },
        _=>unreachable!("numeric-local expression rejected before lowering"),
    },
    Ty::I64 => {cg_expr(e,env,sigs,strs,out,target);},
    _=>unreachable!("checked numeric local input"),
}
}
