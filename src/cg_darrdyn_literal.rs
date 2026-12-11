// cg_darrdyn_literal, extracted from hbc.rs in round 154
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-153: the code moved verbatim. This is the whole top-level
// function L15936-L15958 (23 lines) pre-move, with its 7-line
// header comment L15929-L15935, confirmed by
// ~/workspace/hr-gate154/audit154.py (AUDIT154 OK).
// Separability audit (before touching anything): the function
// returns () and contains no return / break / continue on code
// lines (word-boundary regex, comments stripped first,
// round-119/149 lesson); no closures (no vertical bar in the
// body); parameter use es 3 / strs 3 / out 10; locals m 4 /
// i 9 / e 2 / v 2 / b 2 / s 3 / idx 2 move with the body. Free
// names beyond parameters and locals: only the expression enum,
// imported by name via use super. Four call sites, all
// qualified with the module path: the cg_value site keeps its
// `return helper(...)` shape (round-152/153 form, guard stays
// at the call site -- all Int|Str|Nil|Log with any Str|Nil);
// the other three (hbc.rs x2, cg_send.rs x1) are plain
// statements. The cg_send.rs import line is untouched: it now
// imports the module, the method_results::send idiom.
// Study points the round-153 note demanded, both settled
// inside the body: (1) the base pointer rides the stack
// because hbc_strcpy may clobber caller-saved registers --
// `sub $16, %rsp` / `mov %rax, (%rsp)` on entry, every arm
// reloads with `mov (%rsp), %r11` (4x), tail restores with
// `mov (%rsp), %rax` / `add $16, %rsp`; no caller state, no
// register-carried base (`mov %rax, %r11` absent). (2) the
// strs table is mutated only through the `&mut Vec<String>`
// parameter (`strs.len()` / `strs.push(s.clone())`); the one
// emitted string-table reference indexes that same shared
// table. The alloc is emitted as a raw format string, NOT
// through vas, so it stays `call hbc_alloc` in both modes
// (no valloc rewrite -- the round-153 valloc marker belongs
// to the vas-emitting darr1 arm only).
// Pre-existing mismatch, recorded not fixed: the moved header
// comment says "tag 0 = integer" but the code emits tag 9 for
// Int (Dyn integer literal provenance, asm_helpers.rs:8103);
// the same mismatch round 153 recorded for darr1. Verbatim
// move; the comment is not touched.
// Coverage note: probes in ~/workspace/hr-gate154/probes/,
// verified mode-stable on the before binary (probe154.py, 0
// failures): darrdyn_mix ({ 1, "x", .T., NIL }, tag-9 x1 +
// tag-3 x1 + tag-4 x1), darrdyn_str ({ 1, "ab" }),
// darrdyn_ret (RETURN { 7, "s", NIL } from getarr(), the arm
// fires in hbc_fn_getarr).
use super::{Expr};

// The materialization of a mixed scalar literal (ains piece 1a): a
// Dyn-cell dynamic array - {tag, payload} cells, tag 0 = integer,
// 1 = NIL, 3 = logical, 4 = OWNED string copy (rodata strings are
// copied on store; borrowed tag-2 strings never live in a cell). The
// base pointer rides the stack because hbc_strcpy may clobber
// caller-saved registers (DArrS precedent). Tag 5 stays reserved for
// the pending float decision; tag 6 (owned subarray) lands in 1b.
pub(crate) fn cg_darrdyn_literal(es: &[Expr], strs: &mut Vec<String>, out: &mut String) {
    let m = es.len();
    out.push_str(&format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
    out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n", m));
    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
    for (i, e) in es.iter().enumerate() {
        match e {
            // imm64 payloads go through a register: a 64-bit immediate
            // cannot be encoded as a store operand (verifier 5085ee9).
            Expr::Int(v) => out.push_str(&format!("    mov ${}, %r10\n    mov (%rsp), %r11\n    movq $9, {}(%r11)\n    mov %r10, {}(%r11)\n", v, i * 16, i * 16 + 8)),
            Expr::Log(b) => out.push_str(&format!("    mov (%rsp), %r11\n    movq $3, {}(%r11)\n    movq ${}, {}(%r11)\n", i * 16, if *b { 1 } else { 0 }, i * 16 + 8)),
            Expr::Nil => out.push_str(&format!("    mov (%rsp), %r11\n    movq $1, {}(%r11)\n    movq $0, {}(%r11)\n", i * 16, i * 16 + 8)),
            Expr::Str(s) => {
                let idx = strs.len();
                strs.push(s.clone());
                out.push_str(&format!("    lea .Lstr{}(%rip), %rdi\n    mov ${}, %esi\n    call hbc_strcpy\n", idx, s.as_bytes().len()));
                out.push_str(&format!("    mov (%rsp), %r11\n    movq $4, {}(%r11)\n    mov %rax, {}(%r11)\n", i * 16, i * 16 + 8));
            }
            _ => unreachable!("checker"),
        }
    }
    out.push_str(&format!("    mov (%rsp), %rax\n    add $16, %rsp\n    mov ${}, %edx\n", m));
}
