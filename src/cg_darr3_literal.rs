// cg_darr3_literal, extracted from hbc.rs in round 156
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-155: the code moved verbatim. This is the whole top-level
// function L15445-L15467 (23 lines) pre-move, WITH its header
// comment L15439-L15444 (the comment describes the 3-level
// literal, so it moves with the function -- unlike darr2 in
// round 155, which had no header of its own), confirmed by
// ~/workspace/hr-gate156/audit156.py (AUDIT156 OK).
// Separability audit (before touching anything): the function
// returns () and contains no return / break / continue on code
// lines (word-boundary regex, comments stripped first,
// round-119/149 lesson); no closures (no vertical bar in the
// body); parameter use es 3 / env 2 / sigs 2 / strs 2 / out 9
// / target 2; locals k 4 / j 5 / child 2 / inner 2 move with
// the body. Free names beyond parameters and locals: types
// CgLocal, Expr, Sig, Target and the sibling module
// cg_darr2_literal, all imported by name via use super (the
// use super::pp precedent imports a module the same way).
// One call site, qualified with the module path: the cg_value
// site keeps its `return helper(...)` shape (round-152/153
// form, guard stays at the call site -- the 3-level nesting
// predicate over es).
// Study points the round-155 note demanded, all settled
// inside the body: (1) env/sigs/strs/target are pass-through
// ONLY -- darr3 itself never calls cg_expr or expr_ty; all
// four are forwarded (1x each) to cg_darr2_literal, which
// resolves the inner-inner elements (the darr3_param probe
// proves it: a function parameter is read from its env slot
// two levels down). (2) the stack frame is one slot only:
// `sub $16, %rsp` on entry, (%rsp) = outer ptr; every child
// install reloads with `mov (%rsp), %r11` (one per arm);
// tail restores with `mov (%rsp), %rax` / `mov $k, %edx` /
// `add $16, %rsp`. No second slot: the child ptr never needs
// to survive a call -- darr2 leaves (ptr, len) in (rax, rdx)
// and the install follows immediately; the DArrNew arm builds
// inline with no call at all. (3) the allocs are raw format
// strings, NOT via vas, so they stay `call hbc_alloc` in both
// modes (no valloc rewrite -- round-154 lesson (1), same as
// darr2/darrdyn): two allocs here (outer 8 + k*16, DArrNew
// child 8); ArrLit children alloc inside darr2 (3 each).
// (4) the `_ => unreachable!` arm is pre-checked twice: by
// the checker (type_expr deep3 branch, hbc.rs L9480: children
// must be ArrLit whose elements are ArrLit/DArrNew, or
// DArrNew, else "array elements cannot mix integers and
// arrays") and by the cg_value guard; the innermost elements
// must type I64 | Dyn (same "tagged scalars" rule as darr2),
// so no admissible input reaches it.
// Coverage note: probes in ~/workspace/hr-gate156/probes/,
// verified mode-stable on the before binary (probe156.py, 0
// failures): darr3_int (8 ints), darr3_nil (NIL
// grandchildren take neither tagging branch), darr3_dnew
// (DArrNew child {} built inline, no darr2 call),
// darr3_param (I64 param via env, fires in hbc_fn_show),
// darr3_ret (fires in hbc_fn_getarr). The sub16/add16,
// outerptr and stackbase markers are contaminated by the
// 3-level index reads (round-123 lesson); their composition
// is documented in probe156.py, not asserted as darr3-only.
// Build a nested literal {{1,2},{3,4}} on the heap: outer block of child
// slots, one inner block per child. Children are built left to right and
// every element expression is evaluated exactly once, in order. Capacity
// equals the length (later AAdd growth doubles). On OOM the process aborts
// via hbc_oom; partially built children die with the process (no unwinding
// in this PoC - documented).

use super::{cg_darr2_literal, CgLocal, Expr, Sig, Target};

pub(crate) fn cg_darr3_literal(es: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Parent block of (ptr, len) pairs; each child is emitted by the
    // two-level literal emitter, which leaves the child in rax/rdx and
    // keeps rsp balanced, so the parent pointer survives in scratch.
    let k = es.len();
    out.push_str("    sub $16, %rsp\n"); // (%rsp)=outer ptr
    out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + k * 16));
    out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n    mov %rax, (%rsp)\n", k));
    for (j, child) in es.iter().enumerate() {
        match child {
            Expr::DArrNew => {
                out.push_str("    mov $8, %rdi\n    call hbc_alloc\n    movq $0, (%rax)\n    add $8, %rax\n");
                out.push_str(&format!("    mov (%rsp), %r11\n    mov %rax, {}(%r11)\n    movq $0, {}(%r11)\n", j * 16, j * 16 + 8));
            }
            Expr::ArrLit(inner) => {
                cg_darr2_literal::cg_darr2_literal(inner, env, sigs, strs, out, target);
                out.push_str(&format!("    mov (%rsp), %r11\n    mov %rax, {}(%r11)\n    mov %rdx, {}(%r11)\n", j * 16, j * 16 + 8));
            }
            _ => unreachable!("checked"),
        }
    }
    out.push_str(&format!("    mov (%rsp), %rax\n    mov ${}, %edx\n    add $16, %rsp\n", k));
}
