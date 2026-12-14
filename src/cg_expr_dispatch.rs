// cg_expr_dispatch, extracted from
// hbc.rs in round 303 (2026-12-13).
// Split of src/hbc.rs, same method as
// rounds 14-302: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body
// of cg_expr, one level shallower
// here). No blank lines, no column-0
// lines, no line ending with a
// backslash (so no backslash
// continuation can be touched), no
// odd-quote lines and no raw or
// multiline string literals. The
// inverse check in move303.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured on the push-prep6 tree
// (1ae914e plus the uncommitted rounds
// 297-302 patch; rounds 292-296 already
// in remote as 184447a, tree identical
// to 1ae914e): the largest whole body
// below the pending giants real_main
// 407, check_stmts 970 and
// emit_asm_inner 3,379 is cg_expr at
// 41 lines, then emit_sarr_desc 40,
// cg_round_discard_arg / cg_hb_at 39
// and fd1_floaty 38. Deferred in
// rounds 301-302 as the central
// dispatcher, chosen now because the
// whole-body pattern makes it
// mechanical: hbc.rs keeps a 3-line
// wrapper with the signature intact,
// so all 314 external call
// occurrences (316 cg_expr( call
// occurrences in src/*.rs outside
// comments, minus the definition and
// the 2 recursive calls inside this
// body) keep calling the wrapper
// unchanged, and the 2 recursive
// min/max argument calls resolve via
// super::cg_expr to that same
// wrapper (precedent aview_expr_safe /
// foreach_string_body_safe_m). The
// two early returns (after the i64
// min/max metadata snapshot, and the
// non-i64 guard before the metadata
// tail) return from this dispatch fn
// exactly where they returned from
// cg_expr, since the wrapper does
// nothing after the call. No break or
// continue, no nested fn, no
// thread-locals or statics read or
// written directly (fresh_lbl and the
// operr helpers keep their own state
// in hbc.rs, called in the same order
// and number of times). Closures: the
// args.iter().all(operr_simple) fn
// pointer and the sigs.iter().any
// closure capturing id, both
// unchanged. The effect is directly
// probeable: i64 Min/Max emit the
// .Limeta snapshot with jg/jl
// (nested Min recurses twice),
// float Min/Max fall through with no
// .Limeta, dyn bin/cmp/inc/builtin
// forms get their operr codes
// (1081/1084/1080/1086/1087/1089/
// 1111; cmp 1073 arm present but no
// rewrite fires on the probe shape),
// and the metadata tail emits
// mov $1, %edx for folded values,
// xor %edx, %edx otherwise, and
// nothing extra for Var / Inc / Set /
// Seq / Int / Iif / user-fn-i64 arms.
// The span is the cg_expr wrapper
// logic around cg_expr_inner: i64
// min/max metadata snapshot, operr
// rewrite of the emitted tail for
// simple bin/call/inc/cmp forms, and
// the i64 display-metadata tail.
// DESIGN (whole body as one helper):
// the three phases share op_start and
// the expr_ty verdicts in a fixed
// order; splitting by phase would
// scatter the dispatcher contract.
// EQUIVALENCE: every expression is
// evaluated in the original order with
// the same short-circuiting; nothing
// is evaluated in the caller beyond
// passing the same arguments.
// Free names via super::: types Expr,
// Ty, CgLocal, Sig and Target, fns
// cg_expr (recursion), cg_expr_inner,
// is_builtin, fresh_lbl, operr_simple,
// operr_code_for_expr, operr_rewrite,
// operr_builtin_code,
// operr_code_for_cmp and fold_int, and
// modules expr_ty and cg_expr_i64_var.

use super::{cg_expr, cg_expr_i64_var, cg_expr_inner, expr_ty, fold_int, fresh_lbl, is_builtin, operr_builtin_code, operr_code_for_cmp, operr_code_for_expr, operr_rewrite, operr_simple, CgLocal, Expr, Sig, Target, Ty};

pub(crate) fn cg_expr_dispatch(e: &Expr, env: &[CgLocal], sigs: &[Sig], strs: &mut Vec<String>, out: &mut String, target: Target) {
if expr_ty::expr_ty(e, env, sigs) == Ty::I64 {
    if let Expr::Call(id, args) = e {
        if (is_builtin(id, "min") || is_builtin(id, "max")) && args.len() == 2 {
            cg_expr(&args[0], env, sigs, strs, out, target);
            out.push_str("    sub $16, %rsp\n    mov %rax, (%rsp)\n    mov %rdx, 8(%rsp)\n");
            cg_expr(&args[1], env, sigs, strs, out, target);
            let k = fresh_lbl();
            // On equality Harbour returns the first item's metadata.
            out.push_str(&format!("    cmp %rax, (%rsp)\n    {} .Limeta{}\n    mov (%rsp), %rax\n    mov 8(%rsp), %rdx\n.Limeta{}:\n    add $16, %rsp\n", if is_builtin(id, "min") { "jg" } else { "jl" }, k, k));
            return;
        }
    }
}
let op_start = out.len();
cg_expr_inner(e, env, sigs, strs, out, target);
match e {
    Expr::Bin(op, a, b) if operr_simple(a) && operr_simple(b) => { if let Some(c) = operr_code_for_expr(e) { let _ = op; operr_rewrite(target, out, op_start, c); } }
    Expr::Call(id, args) if args.iter().all(operr_simple) && operr_builtin_code(id, args.len()).is_some() => { operr_rewrite(target, out, op_start, operr_builtin_code(id, args.len()).unwrap()); }
    Expr::Inc(_, d, _) => { operr_rewrite(target, out, op_start, if *d > 0 { 1086 } else { 1087 }); }
    Expr::Cmp(op, a, b) if operr_simple(a) && operr_simple(b) => { if let Some(c) = operr_code_for_cmp(op) { operr_rewrite(target, out, op_start, c); } }
    _ => {}
}
if expr_ty::expr_ty(e, env, sigs) != Ty::I64 { return; }
match e {
    Expr::Var(id) if cg_expr_i64_var::handles_i64_var() => { cg_expr_i64_var::cg_expr_i64_var_builtin(id, env, out); }
    // These routes already return the selected/snapshotted metadata.
    Expr::Inc(..) | Expr::Set(..) | Expr::Seq(_) => {}
    // Integer Int inputs keep display provenance, including tag-9 Dyn.
    // The Dyn truncation adapter returns runtime metadata for floats.
    Expr::Call(id, args) if is_builtin(id, "int") && args.len() == 1
        && matches!(expr_ty::expr_ty(&args[0], env, sigs), Ty::I64 | Ty::Dyn) => {}
    Expr::Call(id, _) if is_builtin(id, "iif") || is_builtin(id, "eval")
        || sigs.iter().any(|s| s.name == *id && s.ret == Some(Ty::I64)) => {}
    _ => out.push_str(if fold_int(e).is_some() {
        "    mov $1, %edx\n"
    } else {
        "    xor %edx, %edx\n"
    }),
}
}
