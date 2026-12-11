// cg_darr1_literal, extracted from hbc.rs in round 153
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-152: the code moved verbatim. This is the whole top-level
// function L15931-L15947 (17 lines) pre-move, with its 3-line
// header comment L15928-L15930, confirmed by
// ~/workspace/hr-gate153/audit153.py (AUDIT153 OK).
// Separability audit (before touching anything): the function
// returns () and has a single call site in cg_value (the guard
// -- all Int|Log with any Log -- stays at the call site; only
// the call is qualified with the module path, the exact shape
// the all-strings arm took in round 152). No return / break /
// continue on code lines (word-boundary regex, comments
// stripped first, round-119/149 lesson); no closures (no
// vertical bar in the body); parameter use es 3 / out 6;
// locals m 4 / i 3 / e 2 / tag 2 / val 2 / v 2 / b 2 move with
// the body. Free names beyond parameters and locals: only the
// expression enum and the vas module, imported by name via
// use super (vas precedent: cg_darrnew.rs). The body emits no
// fresh labels, no label definitions and no string-table
// references, so the label-collision audit totals cannot move;
// this header mentions no label literal literally
// (round-120 lesson).
// Pre-existing mismatch, recorded not fixed: the moved header
// comment says "tag 0 = integer" but the code emits tag 9 for
// Int (Dyn integer literal provenance, asm_helpers.rs:8103);
// the darrdyn header says tag 0 too while its code also emits
// 9. Verbatim move; the comment is not touched.
// Coverage note: probes in ~/workspace/hr-gate153/probes/,
// verified mode-stable on the before binary (probe153.py, 0
// failures): darr1_mix (three elements, tag-9 x2 + tag-3 x1),
// darr1_one (single logical), darr1_ret (the arm firing in a
// called function through a returned literal).
use super::{Expr, vas};

// The materialization of a flat literal mixing integers and logicals:
// a dynamic tagged array ({tag, payload} cells; tag 0 = integer,
// tag 3 = logical), the same shape as an AAdd-grown array (hk201).
pub(crate) fn cg_darr1_literal(es: &[Expr], out: &mut String) {
    let m = es.len();
    vas::emit_flat(out, &format!("    mov ${}, %rdi\n    call hbc_alloc\n", 8 + m * 16));
    out.push_str(&format!("    movq ${}, (%rax)\n    add $8, %rax\n", m));
    out.push_str("    mov %rax, %r11\n");
    for (i, e) in es.iter().enumerate() {
        let (tag, val) = match e {
            Expr::Int(v) => (9i64, v.clone()),
            Expr::Log(b) => (3i64, if *b { "1".to_string() } else { "0".to_string() }),
            _ => unreachable!("checker"),
        };
        // imm64 payloads go through a register (same encoding limit as
        // the mixed literal; verifier 5085ee9).
        out.push_str(&format!("    movq ${}, {}(%r11)\n    mov ${}, %r10\n    mov %r10, {}(%r11)\n", tag, i * 16, val, i * 16 + 8));
    }
    out.push_str(&format!("    mov %r11, %rax\n    mov ${}, %edx\n", m));
}
