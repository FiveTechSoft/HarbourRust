// cg_str_f64_helper, extracted from hbc.rs in round 164
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-163: the code moved verbatim. This is the whole top-level
// function L15456-L15470 (15 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate164/audit164.py (AUDIT164 OK),
// plus its header comment L15454-L15455, which describes only
// this function and moves with it (round-159/160 precedent).
// The batch comment above it (L15448-L15453) STAYS in hbc.rs:
// it describes the whole Str batch (round-158 precedent).
// Separability audit (before touching anything): the function
// renders the `Str()` default image of a numeric first argument
// -- a float is loaded with `cg_f64_load`, any other first
// argument is evaluated and converted with `cvtsi2sd` -- then
// width and dec are evaluated once left to right into stack
// slots and the sizing rules are applied. It contains no return
// / break / continue on code lines (word-boundary regex,
// comments stripped first, round-119/149 lessons), so no
// return-equivalence argument is needed at all; no closures and
// no `|` bars in the span. Parameter use (signature + body):
// args 7 / env 5 / sigs 5 / strs 4 / out 8 / target 4. Free
// names exactly {cg_expr, cg_f64_load, expr_ty, CgLocal, Expr,
// Sig, Target, Ty} (the fn's own name and the Ty::F64 variant
// are not free names, round-159/162 lessons), so the module
// needs exactly one `use super` statement (see below). The fn
// gains pub(crate): it is called from hbc.rs (the crate root)
// and from three dispatcher modules.
// Four call sites, all qualified with the module path: the `str`
// dispatcher (src/cg_str_f64.rs:124), the `hb_cstr` F64 arm
// (src/cg_hb_cstr.rs:95), the `hb_ntos` F64 arm
// (src/cg_hb_ntos_f64.rs:118) and `cg_str_builtin`'s `strzero`
// branch (src/cg_str_builtin_helper.rs). The module is named cg_str_f64_helper
// because a module named cg_str_f64 ALREADY exists (the
// dispatcher itself, mod at hbc.rs L86); each call site's import
// brings in the MODULE (round-160 lesson (2): importing the
// function path would bind the function name and the
// module-qualified call site could not resolve).
// Coverage note: probes in ~/workspace/hr-gate164/probes/,
// verified on the before binary (probe164.py, 0 failures): the
// 3 new probes through the `hb_cstr` / `hb_ntos` call sites
// (F64 positive + int negative control), the 6 round-162 Str /
// StrZero controls through the other two call sites (including
// the 3-arg int path inside the helper), and fixtures
// strfmt.prg (86 f64 calls) and the round-157 kinds_batch probe.
// The helper emits no labels of its own, so coverage is the run
// + the marker counts.
use super::{cg_expr, cg_f64_load, expr_ty, CgLocal, Expr, Sig, Target, Ty};

// Value (xmm0 + packed item metadata), then width and dec, evaluated once
// left to right; hbc_str_f64 applies the Str() sizing rules.
pub(crate) fn cg_str_f64(args: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    if expr_ty::expr_ty(&args[0],env,sigs)==Ty::F64 {
        cg_f64_load(&args[0],env,sigs,strs,out,target);
    } else {
        cg_expr(&args[0],env,sigs,strs,out,target);
        out.push_str("    cvtsi2sd %rax, %xmm0\n    mov $655360, %edi\n");
    }
    out.push_str("    sub $32, %rsp\n    movsd %xmm0, (%rsp)\n    mov %rdi, 8(%rsp)\n    movq $0, 16(%rsp)\n    movq $0, 24(%rsp)\n");
    for i in 1..args.len() {
        cg_expr(&args[i],env,sigs,strs,out,target);
        out.push_str(&format!("    mov %rax, {}(%rsp)\n",8+8*i));
    }
    let flags=match args.len() { 1=>0, 2=>1, _=>3 };
    out.push_str(&format!("    movsd (%rsp), %xmm0\n    mov 8(%rsp), %rdi\n    mov 16(%rsp), %rsi\n    mov 24(%rsp), %rdx\n    mov ${}, %ecx\n    call hbc_str_f64\n    add $32, %rsp\n",flags));
}
