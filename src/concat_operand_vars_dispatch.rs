// concat_operand_vars_dispatch, extracted
// from hbc.rs in round 387 (2026-12-20).
// Split of src/hbc.rs, same method as
// rounds 14-386: the code moved verbatim,
// modulo a uniform four-space dedent (the
// span was the whole body of
// concat_operand_vars, one level
// shallower here). The inverse check in
// move387.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank lines, no comment lines and no
// string-content lines are exempt from
// the dedent: the body has no literals
// at all, so no literal spans lines
// (the round-379 lesson checked before
// moving). The three names the body needs
// from hbc.rs arrive by use super::
// (concat_operand_vars, free_vars, Expr),
// in the same order and number of uses;
// the recursive calls keep the wrapper
// name concat_operand_vars via super::,
// so the recursion goes through the
// wrapper exactly as before, and the one
// production caller
// (collect_concat_operands, itself a
// dispatch module since round 386, which
// imports this name from super::) keeps
// the wrapper with name and signature
// exact, so no caller changes.
//
// FIRST round of batch 387-396,
// accumulated uncommitted on ff8a6203
// (batch 377-386; push confirmed in
// remote main as dc08a72 over 6a4e48f,
// by ls-remote at the start of this
// round). The batch accumulates locally
// until round 396; push preparation
// (transplant onto the then-current
// remote HEAD plus full re-verification,
// then push in chunks) comes at batch
// close. Nothing is rebased, merged or
// reverted here.
//
// Re-measured on that tree (hbc.rs 9,299
// lines; census387.log in
// ~/workspace/hr-gate387/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands alone at 27,
// cg_dyn_string_unary alone at 14, above
// six bodies at 13.
// concat_operand_vars goes next as the
// smallest blast radius of the 13 tie:
// a pure expression traversal with no
// thread-local, no labels minted, no asm
// emitted and no mutation except pushes
// into the caller's Vec; its one
// production caller
// (collect_concat_operands, on the
// Bin('+') arm only) keeps the wrapper.
// compute_int_only writes four
// thread-locals the checker reads
// program-wide (FD1_OPEN, FD1_PENDING,
// FD2_DEPS, INT_ONLY_DATA) and
// dereferences raw store pointers under
// unsafe; cg_dyn_string_unary emits asm
// with fresh labels. Of the other 13s:
// trace_location and cg_dyn_substr emit
// asm (trace_location also writes
// TRACE_LINE and reads three more
// thread-locals, with seven production
// callers); fd1_final_check writes
// FD1_OPEN and reads
// FD2_DEPS/FD1_PENDING; fd1_data_read
// calls type_expr, which mutates
// env/sigs; first_nested_counter is
// indented one space, not four, so the
// uniform dedent does not apply verbatim.
//
// What it does: gathers the variables of
// one '+' operand subtree for the
// arena-eligibility guard scan
// (hbc_strcat frees its owned operands,
// so a routed slot may never be a direct
// concat operand). A Var pushes its
// name; a Call, Str, Int or Log
// contributes nothing (a call result is
// a fresh temporary); Bin/Cmp,
// LNot/Index, IdxCompound, LAnd/LOr and
// Seq recurse into their subtrees; every
// other shape falls back to free_vars.
// Measured bounds, kept as they are: a
// concat inside a Call argument of a
// '+' operand (Upper(s + "c") + "d", or
// a[Len(s + "c")] as a numeric operand)
// does not gather s, so s stays
// arena-eligible, while the same s as a
// direct Var operand, nested under Bin,
// or mentioned under Cmp/LNot/LAnd/LOr
// inside a Seq operand is gathered and
// the arena moves to the result slot or
// stays off; an inline string assignment
// operand ((t := s) + "c"), string array
// literals and string arguments to user
// functions or methods are rejected by
// the checker before this scan matters;
// macho emits no arena markers at all.
//
// AUDIT: no closures, no return, break,
// continue or unsafe in the body (the
// Seq arm's for loop has no break or
// continue); recursion is the eight
// concat_operand_vars calls, kept
// through the super:: wrapper; free_vars
// is called once, on the fallback arm
// only; nothing is read from or written
// to any thread-local or static.
//
// DESIGN (whole body as one helper): the
// gathering arms and the free_vars
// fallback are one verdict over one
// operand subtree; splitting them would
// publish a partial gather whose caller
// could no longer tell a gathered
// operand from an unscanned shape. The
// whole-body input is already exactly
// the caller's: operand expression in,
// gathered names out through the Vec.
//
// EQUIVALENCE: the same operand subtree
// is walked by the same arms in the same
// order, gathering the same names, so
// the same arena eligibility and the
// same codegen are taken, exactly as
// before.

use super::{concat_operand_vars, free_vars, Expr};

pub(crate) fn concat_operand_vars_dispatch(e: &Expr, out: &mut Vec<String>) {
match e {
    Expr::Var(v) => out.push(v.clone()),
    Expr::Call(_, _) => {}
    Expr::Str(_) | Expr::Int(_) | Expr::Log(_) => {}
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) => { concat_operand_vars(a, out); concat_operand_vars(b, out); }
    Expr::LNot(a) | Expr::Index(_, a) => concat_operand_vars(a, out),
    Expr::IdxCompound(_, a, _, b) => { concat_operand_vars(a, out); concat_operand_vars(b, out); }
    Expr::LAnd(a, b) | Expr::LOr(a, b) => { concat_operand_vars(a, out); concat_operand_vars(b, out); }
    Expr::Seq(es) => for x in es { concat_operand_vars(x, out); }
    _ => { let mut fv = Vec::new(); free_vars(e, &mut fv); out.extend(fv); }
}
}
