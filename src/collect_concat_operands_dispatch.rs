// collect_concat_operands_dispatch, extracted
// from hbc.rs in round 386 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-385: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// collect_concat_operands, one level
// shallower here). The inverse check in
// move386.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank lines, no comment lines and no
// string-content lines are exempt from
// the dedent: the only literal is the
// char '+', so no literal spans lines
// (the round-379 lesson checked before
// moving). The two names the body needs
// from hbc.rs arrive by use super::
// (Expr, concat_operand_vars), in the
// same order and number of uses; the
// recursive calls keep the wrapper name
// collect_concat_operands via super::,
// so the recursion goes through the
// wrapper exactly as before.
//
// TENTH and LAST round of batch 377-386,
// accumulated uncommitted on c3b9df8e
// (batch 367-376; push confirmed in
// remote main as 6a4e48f over f5b9cdf,
// by ls-remote at the start of this
// round). The chain stops after this
// round until the batch push is
// confirmed in remote: push preparation
// (transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks) comes next.
// Nothing is rebased, merged or reverted
// here.
//
// Re-measured on that tree (hbc.rs 9,308
// lines; census386.log in
// ~/workspace/hr-gate386/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14, above
// seven bodies at 13.
// collect_concat_operands goes next as
// the smallest blast radius of the 13
// tie: a pure expression traversal with
// no thread-local, no labels minted, no
// asm emitted and no mutation except
// pushes into the caller's Vec through
// concat_operand_vars; its one
// production caller (EligW::note_expr,
// the arena-eligibility walk) keeps the
// wrapper with name and signature exact,
// so no caller changes. compute_int_only
// writes four thread-locals the checker
// reads program-wide (FD1_OPEN,
// FD1_PENDING, FD2_DEPS, INT_ONLY_DATA)
// and dereferences raw store pointers
// under unsafe; cg_dyn_string_unary
// emits asm with fresh labels. Of the
// other 13s: trace_location and
// cg_dyn_substr emit asm (trace_location
// also writes TRACE_LINE and reads three
// more thread-locals); fd1_final_check
// writes FD1_OPEN and reads
// FD2_DEPS/FD1_PENDING; fd1_data_read
// calls type_expr, which mutates
// env/sigs; concat_operand_vars also
// recurses and pushes into the caller's
// Vec but is called from here as well as
// recursing, and falls back to free_vars;
// first_nested_counter is indented one
// space, not four, so the uniform dedent
// does not apply verbatim.
//
// What it does: the arena-eligibility
// guard scan. hbc_strcat frees its owned
// operands, so a routed (arena) slot may
// never be a direct concat operand; this
// walk finds every Bin('+') node
// reachable through Bin/Cmp, LNot/Index,
// IdxCompound, LAnd/LOr, Call arguments
// and Seq, and gathers the variables of
// its two operand subtrees via
// concat_operand_vars (a Call operand
// contributes nothing: its result is a
// fresh temporary, and its arguments are
// scanned on their own '+' nodes).
// Measured bounds, kept as they are: a
// concat inside a Call argument of a
// numeric '+' (Len(s + "c")) does not
// gather s, so s stays arena-eligible,
// while the same concat under Cmp, LAnd,
// LOr or LNot gathers s and the arena
// stays off; string array literals and
// string arguments to user functions or
// methods are rejected by the checker
// before this scan matters; macho emits
// no arena markers at all.
//
// AUDIT: no closures, no return, break,
// continue or unsafe in the body;
// recursion is the nine
// collect_concat_operands calls, kept
// through the super:: wrapper;
// concat_operand_vars is called twice,
// on the '+' arm only; nothing is read
// from or written to any thread-local
// or static.
//
// DESIGN (whole body as one helper): the
// reachability arms and the '+' gathering
// are one verdict over one expression;
// splitting them would publish a partial
// scan whose caller could no longer tell
// a gathered operand from an unscanned
// shape. The whole-body input is already
// exactly the caller's: expression in,
// gathered names out through the Vec.
//
// EQUIVALENCE: the same expression is
// walked by the same arms in the same
// order, gathering the same names, so
// the same arena eligibility and the
// same codegen are taken, exactly as
// before.

use super::{collect_concat_operands, concat_operand_vars, Expr};

pub(crate) fn collect_concat_operands_dispatch(e: &Expr, out: &mut Vec<String>) {
match e {
    Expr::Bin('+', a, b) => { concat_operand_vars(a, out); concat_operand_vars(b, out); }
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => { collect_concat_operands(a, out); collect_concat_operands(b, out); }
    Expr::Var(_) | Expr::Str(_) | Expr::Int(_) | Expr::Log(_) => {}
    Expr::LNot(a) | Expr::Index(_, a) => collect_concat_operands(a, out),
    Expr::IdxCompound(_, a, _, b) => { collect_concat_operands(a, out); collect_concat_operands(b, out); }
    Expr::LAnd(a, b) | Expr::LOr(a, b) => { collect_concat_operands(a, out); collect_concat_operands(b, out); }
    Expr::Call(_, args) => for x in args { collect_concat_operands(x, out); }
    Expr::Seq(es) => for x in es { collect_concat_operands(x, out); }
    _ => {}
}
}
