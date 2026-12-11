// The `Expr::Bin` arm of `cg_expr_inner`, extracted from hbc.rs in
// round 77 (2026-12-08). Split of src/hbc.rs, same method as rounds
// 14-76: the code moved verbatim, comments included. This is the single
// 256-line arm, old hbc.rs lines 17636-17891, the last arm of the
// `cg_expr_inner` match (122 top-level arms) and the last giant of
// `cg_expr_inner` named in the round-76 handoff: date arithmetic,
// Dyn `+`/`*`/`-` (cg_dyn_dyn_plus / cg_dyn_dyn_mul), string-Dyn
// concat, string `-` (hbc_strminus), string `+` (hbc_strcat, with the
// bin_concat fast path and the CG_ARENA_ROOT root flag), D3 DBF decimal
// arithmetic, the immediate-rhs fast path, the scalar-slot-rhs shuffle,
// and the generic spill path with the overflow / bigmul guards.
//
// Separability audit (before touching anything;
// ~/workspace/hr-gate77/audit77.py): the arm appears exactly once as a
// top-level arm of the `cg_expr_inner` match, so one dispatch arm
// placed exactly where it stood preserves match order exactly; it is
// the LAST arm of the match. No `break`/`continue` in the span; brace
// balance 51/51. The 12 `return`s are equivalent in the dispatcher:
// the match IS the last statement of `cg_expr_inner` (closes at old
// line 17892, function at 17893, nothing after), so returning from the
// dispatcher ends the arm and returns from `cg_expr_inner` at the same
// point (round-74 lesson). Free identifiers all resolve via `super::`:
// fns `bigmul_guard`, `bigmul_guard_f`, `cg_dyn_dyn_mul`,
// `cg_dyn_dyn_plus`, `cg_expr`, `cg_f64_load`, `cg_string_dyn_concat`,
// `cg_value`, `dynplus_marked`, `expr_ty`, `mul_mixed_tys`,
// `ovf_jump`, `ovf_label`; module `bin_concat` (`selected`/`emit`);
// thread-locals `CG_ARENA_ROOT`, `CHECKED_I64`, `DBF_USED`; types
// `CgLocal`, `Expr`, `Sig`, `Target`, `Ty`. `scalar_slot_rhs` and
// `arena_root` are locals defined inside the span. Three forced
// deviations from the usual dispatcher shape:
// (a) the moved arm was its variant's ONLY guardless arm, so guarding
// it made the match non-exhaustive (E0004: guards do not count
// towards exhaustivity, round-75 lesson). A trailing guardless arm
// `Expr::Bin(_, _, _) => unreachable!(...)` right after the
// dispatcher restores exhaustivity; it can only fire if `handles`
// ever returned false, which it cannot (literal `true`).
// (b) the dispatcher takes the bindings with EXACTLY the types the
// match binds (`op: &char`, `a`/`b`: `&Box<Expr>`), not the unboxed
// `&Expr`/`&str`: the body uses `&**b` and `a.as_ref()`, which only
// typecheck through `&Box<Expr>` (round-76 lesson). With the exact
// bound types the body stays 100% verbatim (inverse check: 0 lines
// different).
// (c) the body uses bare `e` twice (`dynplus_marked(e)`, old lines
// 17666 and 17670), so the dispatcher takes an extra `e: &Expr`
// parameter passed through from the arm; the body itself is untouched.
// Every line keeps its own trailing newline (round-60 lesson); brace
// balance of this module is verified ignoring braces inside comments
// and string literals (round-68 lesson, stateful scanner).
//
use super::{bigmul_guard, bigmul_guard_f, bin_concat, cg_dyn_dyn_mul, cg_dyn_dyn_plus, cg_expr, cg_f64_load, cg_string_dyn_concat, cg_value, dynplus_marked, expr_ty, mul_mixed_tys, ovf_jump, ovf_label, CG_ARENA_ROOT, CHECKED_I64, DBF_USED, CgLocal, Expr, Sig, Target, Ty};

/// True for every call: the `Bin` arm is guardless and its variant's
/// only arm, so this predicate is unconditionally true *in this
/// position*. Positional: the dispatcher must stay exactly where the
/// arm stood (it was the last arm of the match).
pub(crate) fn handles() -> bool {
    true
}

/// Codegen for `a <op> b`: the moved `Expr::Bin` arm, verbatim.
pub(crate) fn cg_bin_expr_builtin(op: &char, a: &Box<Expr>, b: &Box<Expr>, e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
            // Date arithmetic (issue #1 "sumar fechas"): the packed date
            // scalar rides rax; the helpers convert through the civil day
            // number. date - date answers the integer day distance.
            if matches!(expr_ty::expr_ty(a, env, sigs), Ty::Date) || matches!(expr_ty::expr_ty(b, env, sigs), Ty::Date) {
                if expr_ty::expr_ty(b, env, sigs) == Ty::Date {
                    // date - date: evaluate a, save, evaluate b, diff.
                    cg_expr(a, env, sigs, strs, out, target);
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                    cg_expr(b, env, sigs, strs, out, target);
                    out.push_str("    mov (%rsp), %rdi\n    mov %rax, %rsi\n    call hbc_date_diff\n    add $16, %rsp\n");
                    return;
                }
                if expr_ty::expr_ty(a, env, sigs) == Ty::Date {
                    cg_expr(a, env, sigs, strs, out, target);
                    out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                    cg_expr(b, env, sigs, strs, out, target);
                    out.push_str("    mov (%rsp), %rdi\n    mov %rax, %rsi\n");
                    if *op == '-' { out.push_str("    neg %rsi\n"); }
                    out.push_str("    call hbc_date_add\n    add $16, %rsp\n");
                    return;
                }
                // days + date (the '+' only): evaluate the days, save,
                // evaluate the date, add.
                cg_expr(a, env, sigs, strs, out, target);
                out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n");
                cg_expr(b, env, sigs, strs, out, target);
                out.push_str("    mov %rax, %rdi\n    mov (%rsp), %rsi\n    call hbc_date_add\n    add $16, %rsp\n");
                return;
            }
            if *op == '+' && expr_ty::expr_ty(a,env,sigs)==Ty::Dyn && expr_ty::expr_ty(b,env,sigs)==Ty::Dyn && !DBF_USED.with(|v| v.get()) && dynplus_marked(e) {
                cg_dyn_dyn_plus::cg_dyn_dyn_plus(a,b,env,sigs,strs,out,target);
                return;
            }
            if matches!(*op, '*' | '-' | '+') && { let (xa,xb)=(expr_ty::expr_ty(a,env,sigs),expr_ty::expr_ty(b,env,sigs)); (*op != '+' && xa==Ty::Dyn && xb==Ty::Dyn) || mul_mixed_tys(*op,xa,xb) } && !DBF_USED.with(|v| v.get()) && dynplus_marked(e) {
                cg_dyn_dyn_mul::cg_dyn_dyn_mul(*op,a,b,env,sigs,strs,out,target);
                return;
            }
            if *op == '+' && ((expr_ty::expr_ty(a,env,sigs)==Ty::Dyn && matches!(expr_ty::expr_ty(b,env,sigs),Ty::Str|Ty::StrOwn)) || (expr_ty::expr_ty(b,env,sigs)==Ty::Dyn && matches!(expr_ty::expr_ty(a,env,sigs),Ty::Str|Ty::StrOwn))) {
                cg_string_dyn_concat::cg_string_dyn_concat(a,b,env,sigs,strs,out,target);
                return;
            }
            // String `-`: rtrim(a) + b + the trailing spaces of a, copied
            // into a fresh owned buffer (hbc_strminus); owned temporaries
            // are freed right after the copy, exactly like the `+` arm.
            if *op == '-' && matches!(expr_ty::expr_ty(a, env, sigs), Ty::Str | Ty::StrOwn) && matches!(expr_ty::expr_ty(b, env, sigs), Ty::Str | Ty::StrOwn) {
                let a_tmp = expr_ty::expr_ty(a, env, sigs) == Ty::StrOwn && !matches!(a.as_ref(), Expr::Var(_));
                let b_tmp = expr_ty::expr_ty(b, env, sigs) == Ty::StrOwn && !matches!(b.as_ref(), Expr::Var(_));
                cg_value::cg_value(a, env, sigs, strs, out, target);
                out.push_str("    sub $48, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                cg_value::cg_value(b, env, sigs, strs, out, target);
                out.push_str("    mov %rax, 16(%rsp)\n    mov %rdx, %rcx\n    mov %rax, %rdx\n    mov (%rsp), %rdi\n    mov 8(%rsp), %rsi\n    call hbc_strminus\n");
                out.push_str("    mov %rax, 24(%rsp)\n    mov %rdx, 32(%rsp)\n");
                if b_tmp {
                    out.push_str("    mov 16(%rsp), %rdi\n    call hbc_freestr\n");
                }
                if a_tmp {
                    out.push_str("    mov (%rsp), %rdi\n    call hbc_freestr\n");
                }
                out.push_str("    mov 24(%rsp), %rax\n    mov 32(%rsp), %rdx\n    add $48, %rsp\n");
                return;
            }
            // String `+` (oracle hk215): hbc_strcat copies BOTH operands
            // into a fresh owned buffer; owned temporaries (a nested
            // concat) are freed right after the copy, variables keep
            // theirs. Result: rax=ptr, rdx=len, owned by the consumer
            // (StrOwn slot, print item, comparison, hash key - the
            // established consumers free non-Var StrOwn).
            if *op == '+' && matches!(expr_ty::expr_ty(a, env, sigs), Ty::Str | Ty::StrOwn) {
                if bin_concat::selected(a,b,env,sigs) {bin_concat::emit(a,b,env,sigs,strs,out,target);return;}
                // I2: the outermost concat of an eligible assignment is the
                // root. The flag is taken HERE, at arm entry, before the
                // operands evaluate: nested concats (temps) see it cleared
                // and keep the general allocator with their inline frees.
                let arena_root = CG_ARENA_ROOT.with(|c| c.replace(false));
                let a_tmp = expr_ty::expr_ty(a, env, sigs) == Ty::StrOwn && !matches!(a.as_ref(), Expr::Var(_));
                let b_tmp = expr_ty::expr_ty(b, env, sigs) == Ty::StrOwn && !matches!(b.as_ref(), Expr::Var(_));
                cg_value::cg_value(a, env, sigs, strs, out, target);
                out.push_str("    sub $48, %rsp
    mov %rax, (%rsp)
    mov %rdx, 8(%rsp)
");
                cg_value::cg_value(b, env, sigs, strs, out, target);
                out.push_str("    mov %rax, 16(%rsp)
    mov %rdx, %rcx
    mov %rax, %rdx
    mov (%rsp), %rdi
    mov 8(%rsp), %rsi
");
                if arena_root { out.push_str("    movb $1, hbc_arena_ok(%rip)
"); }
                out.push_str("    call hbc_strcat
");
                if arena_root { out.push_str("    movb $0, hbc_arena_ok(%rip)
"); }
                out.push_str("");
                out.push_str("    mov %rax, 24(%rsp)
    mov %rdx, 32(%rsp)
");
                if b_tmp {
                    out.push_str("    mov 16(%rsp), %rdi
    call hbc_freestr
");
                }
                if a_tmp {
                    out.push_str("    mov (%rsp), %rdi
    call hbc_freestr
");
                }
                out.push_str("    mov 24(%rsp), %rax
    mov 32(%rsp), %rdx
    add $48, %rsp
");
                return;
            }
            // D3 DBF decimal arithmetic: with DBF active and a Dyn operand
            // in +,-,*,/ over numeric mixes (checked in analysis), both
            // operands box as Dyn cells and the runtime helper computes the
            // result cell (hrdbf_app_arith): integer fast path preserved,
            // decimal/double widening with Harbour dec rules. Boxing: a
            // Dyn operand rides as-is; I64 -> tag 0; F64 -> legacy inline
            // float cell (tag 5|(dec<<8) from its static metadata, payload
            // the IEEE-754 bits). Result: rax=tag, rdx=pay (Dyn cell).
            {
                let da = expr_ty::expr_ty(a, env, sigs);
                let db = expr_ty::expr_ty(b, env, sigs);
                if matches!(*op, '+' | '-' | '*' | '/' | '%' | '^')
                    && DBF_USED.with(|v| v.get())
                    && (da == Ty::Dyn || db == Ty::Dyn)
                    && matches!(da, Ty::I64 | Ty::F64 | Ty::Dyn)
                    && matches!(db, Ty::I64 | Ty::F64 | Ty::Dyn)
                {
                    if da == Ty::F64 {
                        cg_f64_load(a, env, sigs, strs, out, target);
                        out.push_str("    movq %xmm0, %rdx\n    mov %rdi, %rax\n    and $65535, %eax\n    shl $8, %rax\n    or $5, %al\n");
                    } else {
                        cg_expr(a, env, sigs, strs, out, target);
                        if da != Ty::Dyn { out.push_str("    mov %rax, %rdx\n    xor %eax, %eax\n"); }
                    }
                    out.push_str("    sub $32, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
                    if db == Ty::F64 {
                        cg_f64_load(b, env, sigs, strs, out, target);
                        out.push_str("    movq %xmm0, %r8\n    mov %rdi, %rcx\n    and $65535, %ecx\n    shl $8, %rcx\n    or $5, %cl\n");
                    } else {
                        cg_expr(b, env, sigs, strs, out, target);
                        if db == Ty::Dyn { out.push_str("    mov %rax, %rcx\n    mov %rdx, %r8\n"); }
                        else { out.push_str("    mov %rax, %r8\n    xor %ecx, %ecx\n"); }
                    }
                    out.push_str(&format!("    mov (%rsp), %rsi\n    mov 8(%rsp), %rdx\n    mov ${}, %edi\n    call hrdbf_app_arith\n    add $32, %rsp\n", *op as u32));
                    return;
                }
            }
            // Operands are i64 or Dyn (checked in analysis): a Dyn operand
            // is extracted with the runtime tag check (NIL payload -> clean
            // type error, Harbour's dialog is the registered difference).
            // Immediate-rhs fast path: a literal right operand fits the
            // imm32 form of add/sub/imul, so the lhs never leaves %rax and
            // no spill/reload shuffle or dead rhs tag load is emitted. The
            // flags contract is identical (same jo overflow check below),
            // the result tag slot keeps the same unspecified-int-tag
            // contract the spill path has (rdx after the op), and there is
            // no call within a literal rhs, so the alignment slot the
            // comment below keeps for is not needed.
            let imm_rhs = if matches!(op, '+' | '-' | '*') {
                if let Expr::Int(v) = &**b {
                    v.parse::<i64>().ok().filter(|x| *x >= i32::MIN as i64 && *x <= i32::MAX as i64)
                } else {
                    None
                }
            } else {
                None
            };
            if let Some(imm) = imm_rhs {
                cg_expr(a, env, sigs, strs, out, target);
                if expr_ty::expr_ty(a, env, sigs) == Ty::Dyn {
                    out.push_str("    call hbc_dyn_to_i64\n");
                }
                if *op == '*' { out.push_str("    mov %rax, %r8\n"); }
                match op {
                    '+' => out.push_str(&format!("    add ${}, %rax\n", imm)),
                    '-' => out.push_str(&format!("    sub ${}, %rax\n", imm)),
                    '*' => out.push_str(&format!("    imul ${}, %rax, %rax\n", imm)),
                    _ => unreachable!("checked"),
                }
                if CHECKED_I64.with(|c| c.get()) {
                    out.push_str(&ovf_jump::ovf_jump());
                }
                if *op == '*' { let t = ovf_label::ovf_label(); let immf = format!("${}", imm); out.push_str(&bigmul_guard_f::bigmul_guard_f("%rax", &["%r8"], &["%r8", &immf], &t)); }
                return;
            }
            cg_expr(a, env, sigs, strs, out, target);
            if expr_ty::expr_ty(a, env, sigs) == Ty::Dyn {
                out.push_str("    call hbc_dyn_to_i64\n");
            }
            // Scalar-slot rhs register shuffle: a statically-typed local
            // rhs (I64/Bool/Date) compiles to one bare `mov -off(%rbp),
            // %rax` - no call and no %rcx clobber - so the lhs goes to
            // %rcx directly instead of through the 16-byte spill slot.
            // The post-op sequence already expects rcx=lhs / rax=rhs, so
            // flags and the jo overflow contract are identical.
            let scalar_slot_rhs = matches!(&**b, Expr::Var(_))
                && matches!(expr_ty::expr_ty(b, env, sigs), Ty::I64 | Ty::Bool | Ty::Date);
            if scalar_slot_rhs && matches!(op, '+' | '-' | '*') {
                // The shared cg_expr(a) above already evaluated the lhs
                // exactly once (side effects included): reuse it.
                out.push_str("    mov %rax, %rcx\n");
                cg_expr(b, env, sigs, strs, out, target);
                match op {
                    '+' => out.push_str("    add %rcx, %rax\n"),
                    '-' => {
                        out.push_str("    sub %rax, %rcx\n");
                        out.push_str("    mov %rcx, %rax\n");
                    }
                    '*' => out.push_str("    mov %rax, %r8\n    imul %rcx, %rax\n"),
                    _ => unreachable!("checked"),
                }
                if CHECKED_I64.with(|c| c.get()) {
                    out.push_str(&ovf_jump::ovf_jump());
                }
                if *op == '*' { let t = ovf_label::ovf_label(); out.push_str(&bigmul_guard("%rax", &["%rcx", "%r8"], &t)); }
                return;
            }
            // Keep the lhs in a full 16-byte slot on both targets so any
            // C/SysV call within the rhs retains call-site alignment.
            match target {
                Target::Linux => out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"),
                Target::Windows => out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n"),
            }
            cg_expr(b, env, sigs, strs, out, target);
            if expr_ty::expr_ty(b, env, sigs) == Ty::Dyn {
                out.push_str("    call hbc_dyn_to_i64\n");
            }
            match target {
                Target::Linux => out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n"), // lhs / rhs
                Target::Windows => out.push_str("    mov (%rsp), %rcx\n    add $16, %rsp\n"),
            }
            match op {
                '+' => out.push_str("    add %rcx, %rax\n"),
                '-' => {
                    out.push_str("    sub %rax, %rcx\n");
                    out.push_str("    mov %rcx, %rax\n");
                }
                '*' => out.push_str("    mov %rax, %r8\n    imul %rcx, %rax\n"),
                '/' => {
                    out.push_str("    mov %rax, %r10\n");
                    out.push_str("    mov %rcx, %rax\n");
                    out.push_str("    cqo\n");
                    out.push_str("    idiv %r10\n");
                }
                _ => unreachable!(),
            }
            if matches!(op, '+' | '-' | '*') && CHECKED_I64.with(|c|c.get()) {
                out.push_str(&ovf_jump::ovf_jump());
            }
            if *op == '*' { let t = ovf_label::ovf_label(); out.push_str(&bigmul_guard("%rax", &["%rcx", "%r8"], &t)); }
}
