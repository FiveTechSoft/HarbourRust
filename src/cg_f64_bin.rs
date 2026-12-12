// The `Bin` arm of `cg_f64_load_inner`, extracted from hbc.rs in
// round 150 (2026-12-10). Split of src/hbc.rs, same method as
// rounds 14-149: the code moved verbatim. This is the arm
// L580-L724 (145 lines) pre-move, confirmed by
// ~/workspace/hr-gate150/audit150.py. It is the ONLY inline
// codegen arm that was left in `cg_f64_load_inner` after round
// 149 moved Seq + Call|Send; after this round the function holds
// only the Set one-liner, the scalar dispatchers, this dispatch
// arm, the Call|Send dispatch and the catch-all.
// Separability audit (before touching anything; audit150.py):
// the arm is a single contiguous run among the arms of
// `cg_f64_load_inner`, found by exact pattern text restricted
// to the cg_f64_load_inner span -- the pattern hits ONCE. The
// Var dispatch arm stands above it, the Call|Send dispatch arm
// right below it, and the catch-all `_ => unreachable!` arm
// follows that. Braces 83/83, raw counts INCLUDING format
// pairs (round-139 lesson); the format strings hold balanced
// pairs only, and the pow `core` string holds no braces at all.
// `return` / `break` / `continue` by word-boundary regex on
// CODE lines (round-119 lesson, extended: the pow-block comment
// says "return-address stack layout", so a raw count gives 1 --
// the check strips comments first): 0/0/0; the match closes as
// the last statement of cg_f64_load_inner (re-verified from the
// function tail). Closures (round-120 lesson): exactly TWO
// closure heads, both with the same one-letter parameter, on one
// line (filter + map over a parsed integer literal) -- each
// parameter is the closure's own, they capture nothing from the
// enclosing scope, so they move verbatim. Every other vertical
// bar in the arm is a logical OR or match alternation between
// char literals / Ty variants. Parameter use (script counts,
// comments stripped): op 12, a 3, b 11, env 8, sigs 8, strs 5,
// out 29, target 5, e 0. The b count includes the SHADOWED
// pow-block local (a fresh label) plus its 3 uses in the pow
// format string -- same shadowing verbatim in the dispatcher,
// whose `b` parameter is the Bin rhs. The two-letter pattern
// variable of the inner integer-literal check is a BODY local,
// as is the closure parameter. Free names beyond the
// parameters, all imported by name via `use super::{...}`:
// cg_div_operand, cg_f64_operand, expr_ty, f64_const,
// f64_intmul_guard, fresh_lbl, Ty, Expr. Precedent:
// cg_f64_scalars.rs:94 already imports f64_const and Ty by
// name. The dispatcher takes the exact binding types the match
// on a reference gives the arm (a reference to the operator, and
// references to the boxed operands); the operand helpers take a
// plain expression reference and a boxed reference coerces by
// deref, exactly as in the original arm.
// Forced deviations from the usual dispatcher shape:
// (a) exhaustivity (E0004, round-137 lesson): the pattern is
// unguarded in the original, so a plain dispatch arm keeps
// exhaustivity -- but the dispatcher shape used in rounds
// 137-149 carries an always-true `handles_*` guard on the
// dispatch arm, and guards do not count. NO explicit catch-all
// is added here, because the match already ends in an unguarded
// catch-all arm that covers Bin (round-140 precedent).
// (b) CONDITIONAL DEDENT (round-148 lesson): every body line is
// blank or 12-space indented (0 odd lines) -- no multi-line
// format-string continuation lines at 4-space indent or column
// 0, despite the long single-line format strings. The move
// script strips 8 spaces ONLY from lines starting with >= 8
// spaces and compares the inverse check in the DEDENTED domain.
// (c) this header mentions NO assembly-label literal and NO
// float-constant rodata marker literally: header comments count
// toward the marker totals (round-120 lesson), and the label
// audit counts label templates anywhere in src (round-148
// lesson), so naming one here would move a count without
// moving any code.
// Coverage note: probes in ~/workspace/hr-gate150/probes/, all
// verified mode-stable on the before binary (probe150.py, 0
// failures): bin_add, bin_add_lit, bin_sub, bin_mul, bin_div,
// bin_div_lit, bin_pow, bin_mod, bin_dyn_div, bin_dyn_mod,
// bin_big. Every sub-branch of the arm is covered: dynamic
// division true/false, immediate-rhs Some/None, scalar-slot
// rhs true/false, shuffle add/sub vs multiply, pow vs fmod vs
// the else chain, result-decimal match arms, and the width
// tail (bin_big pins the 20-wide branch: 23 bytes after the
// newline vs 12-13 for small values, +10 exactly).
use super::{cg_expr, cg_div_operand, cg_f64_operand, expr_ty, f64_const, f64_intmul_guard, fresh_lbl, CgLocal, Expr, Sig, Target, Ty};

/// True always -- the original Bin pattern is unguarded.
/// Positional: this dispatcher must stay exactly where the Bin
/// arm stood (after the Var dispatch, before the Call|Send dispatch).
pub(crate) fn handles_f64_bin() -> bool {
    true
}

/// Codegen for a float-typed binary operation: Harbour numeric
/// arithmetic on doubles, with the dynamic-division path, the
/// immediate-rhs fold, the scalar-slot rhs shuffle, the pow and
/// fmod sequences, the result-decimal rules and the asymmetric
/// width rule. The moved arm, verbatim.
pub(crate) fn cg_f64_bin_builtin(op: &char, a: &Box<Expr>, b: &Box<Expr>, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
    // Harbour numeric arithmetic on values (oracles hk279/hk292/hk296/hk297): both operands are
    // doubles, integer operands convert with cvtsi2sd like the
    // VM's (double)n reads (hk300). dec = max(+,-), sum(*), SET
    // DECIMALS = 2 (/). Division by a real zero (0.0 or -0.0)
    // raises EG_ZERODIV (hk296 line 33); a NaN divisor is NOT
    // zero (ucomisd sets PF on unordered) and divides through to
    // NaN. The packed metadata carries the asymmetric
    // width rule of the RESULT (oracle 63zb).
    let narrow_integer_rem = *op == '%' && expr_ty::expr_ty(a, env, sigs) == Ty::I64
        && expr_ty::expr_ty(b, env, sigs) == Ty::I64;
    let narrow_done = if narrow_integer_rem {
        // Preserve the evaluated inputs for the existing floating fallback.
        cg_expr(a, env, sigs, strs, out, target);
        out.push_str("    sub $32, %rsp\n    mov %rax, 16(%rsp)\n");
        cg_expr(b, env, sigs, strs, out, target);
        let fallback = fresh_lbl();
        let end = fresh_lbl();
        // Use only the shared narrow display band, where the signed
        // remainder is exact and stays within either width threshold.
        // Keep zero and -1 on the previous safe path, including MIN/-1.
        out.push_str(&format!("    mov %rax, %r10\n    test %r10, %r10\n    je .Li64rem_fallback{fallback}\n    cmp $-1, %r10\n    je .Li64rem_fallback{fallback}\n    mov 16(%rsp), %rax\n    cqo\n    idiv %r10\n    cmp $-999999999, %rdx\n    jl .Li64rem_fallback{fallback}\n    cmp $999999999, %rdx\n    jg .Li64rem_fallback{fallback}\n    cvtsi2sd %rdx, %xmm1\n    test %rdx, %rdx\n    jne .Li64rem_nonzero{end}\n    cmpq $0, 16(%rsp)\n    jge .Li64rem_nonzero{end}\n    movabs $-9223372036854775808, %rax\n    movq %rax, %xmm1\n.Li64rem_nonzero{end}:\n    mov $2, %edi\n    jmp .Li64rem_end{end}\n.Li64rem_fallback{fallback}:\n    cvtsi2sdq 16(%rsp), %xmm1\n    movsd %xmm1, (%rsp)\n    cvtsi2sd %r10, %xmm0\n"));
        Some(end)
    } else {
        None
    };
    let dyn_div = (*op=='/'||*op=='%') && (expr_ty::expr_ty(a, env, sigs)==Ty::Dyn || expr_ty::expr_ty(b, env, sigs)==Ty::Dyn);
    // Literal-nonzero rhs of `/`: the divisor is a compile-time
    // double constant ((f64)v, round-to-nearest-even like
    // cvtsi2sd), so the materialization, the conversion and the
    // runtime zero-check all fold away; a nonzero integer is
    // never +-0.0 or NaN. The lhs spill and the result metadata
    // contract stay exactly as the generic path. Zero literals
    // keep the generic path (hbc_div0_error).
    let imm_rhs_f64 = if *op == '/' && !dyn_div {
        if let Expr::Int(v) = &**b {
            v.parse::<i64>().ok().filter(|x| *x != 0).map(|x| x as f64)
        } else {
            None
        }
    } else {
        None
    };
    if !narrow_integer_rem {
        if dyn_div { cg_div_operand(a, env, sigs, strs, out, target); } else { cg_f64_operand(a, env, sigs, strs, out, target); }
    }
    // Scalar-slot rhs register shuffle (+,-,*): an F64, I64 or
    // NumLocal local rhs loads with slot moves and cvtsi2sd only - no
    // call, no %xmm1/%r8 clobber - so the lhs value stays in
    // %xmm1 and its dec metadata in %r8 instead of the 32-byte
    // spill slot. The metadata contract is the one the generic
    // path applies after its reload (max for +,-, guarded sum
    // for *), and both paths join at .Lf64nt after the shared
    // stack adjustment.
    let float_var_rhs = matches!(*op, '+' | '-' | '*') && !dyn_div
        && matches!(&**b, Expr::Var(_))
        && matches!(expr_ty::expr_ty(b, env, sigs), Ty::F64 | Ty::I64 | Ty::NumLocal);
    let nt = fresh_lbl();
    if float_var_rhs {
        out.push_str("    movsd %xmm0, %xmm1\n    mov %rcx, %r8\n");
        cg_f64_operand(b, env, sigs, strs, out, target);
        let inst = match op { '+' => "addsd", '-' => "subsd", '*' => "mulsd", _ => unreachable!("checked") };
        out.push_str(&format!("    {} %xmm0, %xmm1\n", inst));
        match op {
            '+' | '-' => { out.push_str("    mov %r8, %rdi\n    cmp %rcx, %rdi\n    cmovb %rcx, %rdi\n"); out.push_str(&f64_intmul_guard::f64_intmul_guard("hbc_static_overflow", 0)); }
            '*' => {
                let lok = fresh_lbl();
                out.push_str(&format!("    mov %r8, %rdi\n    add %rcx, %rdi\n    cmp $435, %rdi\n    jbe .Lf64m{lok}\n    call hbc_f64range_error\n.Lf64m{lok}:\n"));
                out.push_str(&f64_intmul_guard::f64_intmul_guard("hbc_static_overflow", 0));
            }
            _ => unreachable!("checked"),
        }
        out.push_str(&format!("    jmp .Lf64nt{}\n", nt));
    }
    if !narrow_integer_rem {
        out.push_str("    sub $32, %rsp\n    movsd %xmm0, (%rsp)\n    mov %rcx, 8(%rsp)\n");
        if dyn_div { out.push_str("    mov %rax, 16(%rsp)\n"); }
        if let Some(dv) = imm_rhs_f64 {
            let k = f64_const(dv.to_bits());
            out.push_str(&format!("    movsd .Lf64c{}(%rip), %xmm0\n    xor %ecx, %ecx\n", k));
        } else if dyn_div { cg_div_operand(b, env, sigs, strs, out, target); } else { cg_f64_operand(b, env, sigs, strs, out, target); }
    }
    if dyn_div {
        let argok = fresh_lbl();
        let argerr = if *op=='/' { "    call hbc_divarg_error\n" } else { "    jmp hbc_type_error\n" };
        out.push_str(&format!("    or 16(%rsp), %rax\n    je .Ldivargok{argok}\n{argerr}.Ldivargok{argok}:\n"));
    }
    if *op == '/' && imm_rhs_f64.is_none() {
        let l = fresh_lbl();
        out.push_str(&format!("    xorpd %xmm2, %xmm2\n    ucomisd %xmm2, %xmm0\n    jp .Ldivok{}\n    jne .Ldivok{}\n    call hbc_div0_error\n.Ldivok{}:\n", l, l, l));
    }
    if *op == '^' {
        // pow(base, exp) via x87 fyl2x/f2xm1/fscale - the result is
        // ALWAYS a double with dec = SET(2) (observed in probes
        // hk350-hk354; the rule for every operand mix is not covered
        // by a capture). The compile-time fold folds
        // literal^literal to a DOUBLE too (no integer-preserving
        // case, unlike %). Domain rules measured (hk353/hk355):
        // exp == 0 -> 1 (0^0 = 1); base 0 with exp > 0 -> 0, with
        // exp < 0 -> +Inf; base < 0 with a non-integer exp ->
        // NaN, with an integer exp -> the sign comes from its
        // oddness; NaN operands propagate. Non-finite results
        // print stars via the shared rule (NaN at length 10 = 13
        // wide, +Inf at 20 = 23 wide, hk355). pow(-0.0, negative)
        // yields +Inf here where C gives -Inf for odd integer
        // exponents - unmeasured frontier, registered.
        let b = fresh_lbl();
        let gen = fresh_lbl();
        let neg = fresh_lbl();
        let nan = fresh_lbl();
        let zero = fresh_lbl();
        let done = fresh_lbl();
        let cone = f64_const(0x3FF0000000000000u64); // 1.0
        let cinf = f64_const(0x7FF0000000000000u64); // +Inf
        let cnan = f64_const(0x7FF8000000000000u64); // quiet NaN
        let core = "    sub $16, %rsp\n    movsd %xmm0, 8(%rsp)\n    movsd %xmm1, (%rsp)\n    fldl 8(%rsp)\n    fldl (%rsp)\n    fyl2x\n    fld %st(0)\n    frndint\n    fxch %st(1)\n    fsub %st(1), %st(0)\n    f2xm1\n    fld1\n    faddp %st(0), %st(1)\n    fscale\n    fstp %st(1)\n    fstpl (%rsp)\n    movsd (%rsp), %xmm1\n    add $16, %rsp\n";
        out.push_str(&format!("    movsd (%rsp), %xmm1\n    xorpd %xmm2, %xmm2\n    ucomisd %xmm2, %xmm0\n    jp .LpB{b}\n    jne .LpB{b}\n    movsd .Lf64c{cone}(%rip), %xmm1\n    jmp .LpD{done}\n.LpB{b}:\n    ucomisd %xmm2, %xmm1\n    jp .LpG{gen}\n    ja .LpG{gen}\n    jne .LpN{neg}\n    ucomisd %xmm2, %xmm0\n    jp .LpNaN{nan}\n    ja .LpZ{zero}\n    movsd .Lf64c{cinf}(%rip), %xmm1\n    jmp .LpD{done}\n.LpZ{zero}:\n    xorpd %xmm1, %xmm1\n    jmp .LpD{done}\n.LpNaN{nan}:\n    movsd .Lf64c{cnan}(%rip), %xmm1\n    jmp .LpD{done}\n.LpN{neg}:\n    cvttsd2si %xmm0, %rax\n    cvtsi2sd %rax, %xmm3\n    ucomisd %xmm3, %xmm0\n    jp .LpNaN{nan}\n    jne .LpNaN{nan}\n    and $1, %eax\n    mov %eax, %r10d\n    xorpd %xmm3, %xmm3\n    subsd %xmm1, %xmm3\n    movsd %xmm3, %xmm1\n{core}    test %r10d, %r10d\n    jz .LpD{done}\n    xorpd %xmm4, %xmm4\n    subsd %xmm1, %xmm4\n    movsd %xmm4, %xmm1\n    jmp .LpD{done}\n.LpG{gen}:\n{core}.LpD{done}:\n    mov $2, %edi\n"));
    } else if *op == '%' {
        // fmod via x87 fprem (hk345: float % result has dec =
        // SET(2) like /). Zero divisor: integer-image 0.0 with
        // dec 0 (hk344); a NaN divisor is NOT zero and fmods
        // through to NaN (same rule as /, hk296).
        let mz = fresh_lbl();
        let mr = fresh_lbl();
        let md = fresh_lbl();
        out.push_str(&format!("    xorpd %xmm2, %xmm2\n    ucomisd %xmm2, %xmm0\n    jp .Lpmod{mz}\n    jne .Lpmod{mz}\n    xorpd %xmm1, %xmm1\n    xor %edi, %edi\n    jmp .Lpmodd{md}\n.Lpmod{mz}:\n    movsd (%rsp), %xmm1\n    sub $16, %rsp\n    movsd %xmm1, 8(%rsp)\n    movsd %xmm0, (%rsp)\n    fldl (%rsp)\n    fldl 8(%rsp)\n.Lpmr{mr}:\n    fprem\n    fnstsw %ax\n    test $4, %ah\n    jnz .Lpmr{mr}\n    fstpl 8(%rsp)\n    fstp %st(0)\n    movsd 8(%rsp), %xmm1\n    add $16, %rsp\n    mov $2, %edi\n.Lpmodd{md}:\n"));
    } else {
        out.push_str("    movsd (%rsp), %xmm1\n");
        let inst = match op { '+' => "addsd", '-' => "subsd", '*' => "mulsd", '/' => "divsd", _ => unreachable!("checked") };
        out.push_str(&format!("    {} %xmm0, %xmm1\n", inst));
    }
    // Result dec in %rdi: max for +,-, sum for *, SET(2) for /.
    match op {
        '+' | '-' => { out.push_str("    mov 8(%rsp), %rdi\n    cmp %rcx, %rdi\n    cmovb %rcx, %rdi\n"); out.push_str(&f64_intmul_guard::f64_intmul_guard("hbc_static_overflow", 32)); }
        // dec = sum. Guard the sum against the u16 metadata and
        // the bounded 456-byte print scratch TOGETHER: dec <= 435
        // keeps length(<=20)+1+dec <= 456 for every length, so a
        // compute-produced value can never reach the printer's
        // range check, and no silent u16 wrap can launder an
        // overflowing dec into the length field (63zd; the fold
        // defers sums it cannot represent, so this runtime path
        // is the only dec producer that can reach the bound).
        '*' => {
            // call, not ja: the helper's prologue expects a
            // return-address stack layout (Wine ExitProcess faults
            // on the jump form - battery t757/t769 on Wine).
            let lok = fresh_lbl();
            out.push_str(&format!("    mov 8(%rsp), %rdi\n    add %rcx, %rdi\n    cmp $435, %rdi\n    jbe .Lf64m{lok}\n    call hbc_f64range_error\n.Lf64m{lok}:\n"));
            out.push_str(&f64_intmul_guard::f64_intmul_guard("hbc_static_overflow", 32));
        }
        '/' => out.push_str("    mov .Lset_decimals(%rip), %edi\n"),
        '%' => {} // dec emitted with the fprem sequence above
        '^' => {} // dec emitted with the pow sequence above
        _ => unreachable!("checked"),
    }
    if let Some(end) = narrow_done { out.push_str(&format!(".Li64rem_end{end}:\n")); }
    out.push_str("    add $32, %rsp\n");
    out.push_str(&format!(".Lf64nt{}:\n", nt));
    // Length: asymmetric width rule - 20 when x > 9999999999.0
    // or x < -999999999.0, else 10 (oracle hk297). NaN
    // fails both tests (unordered) and keeps 10.
    let kc = f64_const(9999999999.0f64.to_bits());
    let kn = f64_const(999999999.0f64.to_bits());
    let la = fresh_lbl();
    let lb = fresh_lbl();
    out.push_str(&format!("    mov $10, %eax\n    movsd .Lf64c{}(%rip), %xmm2\n    ucomisd %xmm2, %xmm1\n    ja .Lf64la{}\n    xorpd %xmm2, %xmm2\n    subsd %xmm1, %xmm2\n    movsd .Lf64c{}(%rip), %xmm3\n    ucomisd %xmm3, %xmm2\n    jbe .Lf64lb{}\n.Lf64la{}:\n    mov $20, %eax\n.Lf64lb{}:\n    shl $16, %rax\n    or %rax, %rdi\n    movsd %xmm1, %xmm0\n", kc, la, kn, lb, la, lb));
}
