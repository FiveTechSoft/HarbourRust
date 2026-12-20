// operr_code_for_expr_dispatch,
// extracted from hbc.rs in round 381
// (2026-12-20). Split of src/hbc.rs, same
// method as rounds 14-380: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// operr_code_for_expr, one level
// shallower here). The inverse check in
// move381.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank lines in the body, one comment
// line moves with it, and no multi-line
// string literals (only "1" and "0"), so
// no line is exempt from the dedent.
//
// FIFTH round of batch 377-386,
// accumulated uncommitted on c3b9df8e
// (batch 367-376; push confirmed in
// remote main as 6a4e48f over f5b9cdf,
// by ls-remote at the start of this
// round). Rounds accumulate locally in
// this batch; push preparation comes at
// batch close, after round 386:
// transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks. Nothing is
// rebased, merged or reverted here.
//
// Re-measured on that tree (hbc.rs
// 9,355 lines; census381.log in
// ~/workspace/hr-gate381/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// above three bodies at 14
// (operr_code_for_expr, dbf_result,
// cg_dyn_string_unary).
// operr_code_for_expr goes next as the
// smallest blast radius of the 14 tie:
// it only reads, emits no asm, mints no
// labels and mutates nothing; two call
// sites (cg_expr_dispatch and cg_f64_load
// in hbc.rs), both keeping the wrapper
// with name and signature exact, so no
// caller changes. compute_int_only
// writes four thread-locals the checker
// reads program-wide (FD1_OPEN,
// FD1_PENDING, FD2_DEPS, INT_ONLY_DATA)
// and dereferences raw store pointers
// under unsafe; dbf_result reads EXTERNS,
// calls is_builtin and hb_rdd and is
// called from many modules;
// cg_dyn_string_unary emits asm with
// fresh labels and calls cg_data_value,
// is_builtin and operr_enabled.
//
// What it does: the operator-error code
// for a Bin expression, asked after
// codegen when both operands are
// operr_simple; the code feeds
// operr_rewrite, which stamps it into
// hbc_err_op before the type-error jumps
// (Linux only). Var +/- Int "1" on a line
// the parser recorded in INCDEC_LINES
// (the standalone ++/-- desugaring) is
// 1086/1087; Bin('-', Int "0", _), the
// parser's unary minus, is 1080; any
// other Bin defers to operr_code_for_bin
// (+1081 -1082 *1083 /1084 %1085 ^1088);
// a non-Bin is None, unreachable from
// the two callers, which both guard on
// Bin. Measured bounds, kept as they
// are: plain n + 1, n - 1 and n += 1
// are 1081/1082, not 1086/1087 (their
// line has no INCDEC_LINES entry), even
// on the line after an m++; 0 - n is
// 1080 like -n; n - 0 is 1082; nested
// (n * 2) + 1 stamps both codes and the
// outer + is the one reported; the f64
// path ((n + 1) * 1.5, (-n) * 1.5)
// stamps the same codes; windows and
// macho stamp none.
//
// AUDIT: one early `return Some(..)`
// moves whole with the body (same
// function); no break, continue,
// recursion, closure or unsafe. The
// thread-locals CUR_STMT_LINE and
// INCDEC_LINES stay declared in hbc.rs
// and are read here via super::, once
// each, in the same order; Expr and
// operr_code_for_bin likewise. Nothing
// is written anywhere.
//
// DESIGN (whole body as one helper):
// the inc/dec line test, the unary-
// minus arm and the deferral to the
// per-operator table are one verdict
// over one expression; splitting any
// arm out would publish a partial code
// choice whose callers could no longer
// tell an increment from a plain add.
// The whole-body input is already
// exactly the callers': the expression
// in, the Option code out.
//
// EQUIVALENCE: the same expression
// yields the same code by the same
// tests in the same order, so the same
// movq stamp is written before the same
// error jumps and the same BASE error
// is reported, exactly as before.

use super::{operr_code_for_bin, Expr, CUR_STMT_LINE, INCDEC_LINES};

pub(crate) fn operr_code_for_expr_dispatch(e: &Expr) -> Option<u32> {
if let Expr::Bin(op, a, b) = e {
    if matches!(&**a, Expr::Var(_)) && matches!(&**b, Expr::Int(t) if t == "1") {
        let l = CUR_STMT_LINE.with(|c| c.get());
        if INCDEC_LINES.with(|m| m.borrow().get(&l) == Some(op)) { return Some(if *op == '+' { 1086 } else { 1087 }); }
    }
}
match e {
    // The parser lowers unary minus to 0 - x.
    Expr::Bin('-', a, _) if matches!(&**a, Expr::Int(t) if t == "0") => Some(1080),
    Expr::Bin(op, _, _) => operr_code_for_bin(*op),
    _ => None,
}
}
