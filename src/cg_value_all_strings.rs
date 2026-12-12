// The all-strings ArrLit block of cg_value, extracted from hbc.rs in
// round 152 (2026-12-10). Split of src/hbc.rs, same method as
// rounds 14-151: the code moved verbatim. This is the block
// L15907-L15926 (20 lines) pre-move, confirmed by
// ~/workspace/hr-gate152/audit152.py: the guard stays at the call
// site and the moved body is L15908-L15925 (18 lines), minus the
// trailing return, which the call site now carries as the return
// of the helper call -- the exact shape of the four sibling arms
// in the same if-let chain (darr3, darr2, darr1, darrdyn).
// Separability audit (before touching anything; audit152.py):
// the guard pattern hits ONCE in the cg_value span. Braces 10/10
// raw, including format pairs and the comment pair in the first
// body line; 2/2 on code lines with strings and comments
// stripped. Return / break / continue by word-boundary regex on
// code lines (round-119 lesson, comments stripped first): 1/0/0
// -- the single return is the trailing one, and it moves to the
// call site, so return-equivalence is by construction, not by
// the match-is-last-statement argument (this is an if block, not
// a match arm; the function tail after the block -- the darr1
// and darrdyn arms, then the Str / cg_expr fall-through -- was
// re-read and is untouched). Closures (round-120 lesson): the
// moved body holds NO vertical bar at all; the guard's one-letter
// closure stays at the call site and does not move. Parameter
// use (script counts, comments stripped): es 2, strs 2, out 6;
// env / sigs / target 0. The loop locals move with the body:
// the index, the element binding, the length, the string
// binding and the string-table index. Free names beyond the
// parameters: only the expression enum, imported by name via
// use super. The helper takes the element slice, the string
// table and the output buffer -- the same parameter shape as the
// sibling darrdyn helper. Markers: the block emits no fresh
// labels and no label definitions (one string-table reference,
// defined elsewhere), so the label-collision audit totals cannot
// move; this header mentions no label literal literally
// (round-120 lesson; the move script asserts it).
// Coverage note: probes in ~/workspace/hr-gate152/probes/, all
// verified mode-stable on the before binary (probe152.py, 0
// failures): allstr_two (two elements, tag-2 cells x2), allstr_one
// (one element), allstr_ret (the arm firing in a called function
// through a returned literal). Indexing a literal directly is
// rejected by the parser, so it has no probe.
use super::{Expr};

/// Codegen for an all-strings array literal: a dynamic array of
/// tag-2 cells holding owned string copies, the same layout the
/// AAdd string arm appends. The base pointer rides the stack
/// because the string copy may clobber caller-saved registers.
/// The moved block, verbatim except for its trailing return,
/// which the call site carries.
pub(crate) fn cg_value_all_strings_literal(es: &[Expr], strs: &mut Vec<String>, out: &mut String) {
    // All-strings literal: dynamic array with {tag 2, owned copy}
    // cells - the same layout the AAdd string arm appends (hk254).
    // The base pointer rides the stack because hbc_strcpy may
    // clobber caller-saved registers.
    let m = es.len();
    out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
    out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n", m));
    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
    for (i, e) in es.iter().enumerate() {
        if let Expr::Str(s) = e {
            let idx = strs.len();
            strs.push(s.clone());
            out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hbc_strcpy\n", idx, s.as_bytes().len()));
            out.push_str(&format!("    mov (%rsp), %r11\n    movq $2, {}(%r11)\n    mov %rax, {}(%r11)\n", i * 16, i * 16 + 8));
        }
    }
    out.push_str(&format!("    mov (%rsp), %rax\n    add $16, %rsp\n    mov ${}, %edx\n", m));
}

use super::{cg_value, expr_ty, is_builtin, CgLocal, Sig, Target, Ty, CG_ARENA_ROOT};

// An owned argument survives Replicate's count evaluation in its emitter.
// Allow only fixed, non-throwing inputs, so no user recovery can strand it.
// This includes the actual computed cells in the SHA-2 test vectors.
pub(crate) fn measured_repetitions(items: &[Expr]) -> bool {
    if !super::DECIMAL_LOCAL_PROFILE.with(|v| v.get()) || super::MACRO_CONTEXT.with(|v| v.get())
        || !super::EXTERNS.with(|v| v.borrow().is_empty()) || super::shared_local::active() {
        return false;
    }
    let natural = |e: &Expr| match e { Expr::Int(n) => n.parse::<u64>().ok(), _ => None };
    let mut repeated = false;
    let valid = items.iter().all(|item| match item {
        Expr::Str(_) => true,
        Expr::Call(name, args) if is_builtin(name, "replicate") => {
            repeated = true;
            match args.as_slice() {
                [source, count] if natural(count).is_some_and(|count| count <= 1_000_000) => match source {
                    Expr::Str(text) => text.len().checked_mul(natural(count).unwrap() as usize)
                        .is_some_and(|size| size <= 1_000_000),
                    Expr::Call(byte, arg) if is_builtin(byte, "chr") =>
                        matches!(arg.as_slice(), [n] if natural(n).is_some_and(|n| n <= 255)),
                    _ => false,
                },
                _ => false,
            }
        }
        _ => false,
    });
    valid && repeated
}

pub(crate) fn emit_computed(items: &[Expr], env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    let count = items.len();
    // Use the same allocation and cell representation as the literal
    // constructor. Repetition outputs transfer; literal bytes are copied.
    out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n    movq ${count}, (%rax)\n    add $8, %rax\n    sub $16, %rsp\n    mov %rax, (%rsp)\n", 8 + 16 * count));
    let previous = CG_ARENA_ROOT.with(|v| v.replace(false));
    for (i, item) in items.iter().enumerate() {
        cg_value::cg_value(item, env, sigs, strs, out, target);
        if expr_ty::expr_ty(item, env, sigs) == Ty::Str {
            out.push_str("    mov %rax, %rdi\n    mov %rdx, %rsi\n    call hbc_strcpy\n");
        }
        out.push_str(&format!("    mov (%rsp), %r11\n    movq $2, {}(%r11)\n    mov %rax, {}(%r11)\n", i * 16, i * 16 + 8));
    }
    CG_ARENA_ROOT.with(|v| v.set(previous));
    out.push_str(&format!("    mov (%rsp), %rax\n    mov ${count}, %edx\n    add $16, %rsp\n"));
}
