// bigmul_guard_f, extracted from hbc.rs in round 201
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-200: the code moved verbatim. This is the whole top-level
// function with its own 4-line FD2e-a comment above it (lesson
// 190): the comment documents this guard's semantics (the double
// computation, the cast back below 2^63, the loud stop at or
// above 2^63) and its `fac` parameter -- a parameter of this fn
// only (the one-line wrapper bigmul_guard above it in hbc.rs
// has prod/ops/trap). The splice removes comment + fn (20
// lines), leaving the wrapper directly above the BI1 comment;
// no blank is removed on either side. One mod line is added
// after mod f64_intmul_guard: mod bigmul_guard_f. Net: -20 +
// 1 mod line = -19.
// NAME SHARING: the module is named the same as the fn, so the
// two external call sites qualify to the module path
// (round-160 lesson (2)): bigmul_guard_f::bigmul_guard_f(...),
// and the fn keeps its name inside src/bigmul_guard_f.rs (no
// _helper suffix, rounds 159/161/166 precedent). The two sites
// are the one-line wrapper bigmul_guard in hbc.rs and the
// direct site in src/cg_bin_expr.rs (the immediate-rhs `*` fast
// path), which already imports the name -- after the move it
// denotes the module. The wrapper's other callers
// (cg_bin_expr.rs, cg_dyn_dyn_mul.rs, cg_index_builtins.rs)
// call bigmul_guard and stay untouched.
// FREE NAMES: ORDINARY_NATIVE (plain static Cell in hbc.rs)
// and fresh_lbl (fn in hbc.rs) resolve via `super::`.
// The one internal `return g;` is the last statement of its
// own `if !native` -- a whole-fn verbatim move preserves it
// (precedent rounds 186/194/198).
// Labels: .Lbma/.Lbmok/.Lbmd, one def each per guard call
// under --target=linux native; the non-native path emits only
// the .Lbmok def and returns early.

use super::{fresh_lbl, ORDINARY_NATIVE};

// FD2e-a (oracle /tmp/w3/m.prg, fresh captures): when an operand is outside int32 and |product| > 2^53 Harbour computes the
// product as a DOUBLE and, if it is below 2^63, stores it back as an integer (cast): 3000000001*3000000000 is
// 9000000003000000512 and +1 is exact. At or above 2^63 it becomes a double (len 20, dec 2): that stays the loud stop (`trap`).
// `fac` are the two factors (a register, a memory operand, or `$imm`); the result replaces `prod`. Clobbers %r9, %xmm0, %xmm1.
pub(crate) fn bigmul_guard_f(prod: &str, ops: &[&str], fac: &[&str], trap: &str) -> String {
    let native = ORDINARY_NATIVE.with(|v| v.get()); // FD2e-a: x86-64 Linux/Windows native only; Mach-O and LLVM keep the loud stop
    let k = fresh_lbl();
    let mut g = format!("    mov {p}, %r9\n    test %r9, %r9\n    jns .Lbma{k}\n    neg %r9\n.Lbma{k}:\n    test %r9, %r9\n    jz .Lbmok{k}\n    dec %r9\n    shr $53, %r9\n    jz .Lbmok{k}\n", p = prod, k = k);
    for o in ops { g.push_str(&format!("    mov {o}, %r9\n    sar $31, %r9\n    add $1, %r9\n    cmp $1, %r9\n    ja {d}\n", o = o, d = if native { format!(".Lbmd{}", k) } else { trap.to_string() })); }
    if !native { g.push_str(&format!(".Lbmok{k}:\n", k = k)); return g; }
    g.push_str(&format!("    jmp .Lbmok{k}\n.Lbmd{k}:\n", k = k));
    for (i, f) in fac.iter().enumerate() {
        if f.starts_with('$') { g.push_str(&format!("    mov {f}, %r9\n    cvtsi2sdq %r9, %xmm{i}\n", f = f, i = i)); }
        else { g.push_str(&format!("    cvtsi2sdq {f}, %xmm{i}\n", f = f, i = i)); }
    }
    g.push_str("    mulsd %xmm1, %xmm0\n");
    g.push_str(&format!("    movabs $0x43e0000000000000, %r9\n    movq %r9, %xmm1\n    ucomisd %xmm1, %xmm0\n    jae {t}\n    movabs $0xc3e0000000000000, %r9\n    movq %r9, %xmm1\n    ucomisd %xmm0, %xmm1\n    ja {t}\n    cvttsd2si %xmm0, {p}\n", t = trap, p = prod));
    g.push_str(&format!(".Lbmok{k}:\n", k = k));
    g
}
