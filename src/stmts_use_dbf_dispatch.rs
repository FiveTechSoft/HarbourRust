// stmts_use_dbf_dispatch, extracted
// from hbc.rs in round 337
// (2026-12-16). Split of src/hbc.rs,
// same method as rounds 14-336: the
// code moved verbatim, modulo a
// uniform four-space dedent (the
// span was the whole body of
// stmts_use_dbf, one level shallower
// here). The inverse check in
// move337.py re-indents and compares
// 0 lines different, before writing
// hbc.rs. No blank or exempt lines
// in the body.
// FIRST round of batch 337-346,
// accumulated uncommitted on
// e2cfbbc9 (push-prep11; rounds
// 327-336 confirmed pushed as remote
// main cb68eac, tree identical to
// e2cfbbc9). Push preparation comes
// at batch close, after round 346.
// Re-measured on that tree (hbc.rs
// 10,052 lines; census337.log in
// ~/workspace/hr-gate337/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 628, compute_int_only
// stands alone at 27, expr_mentions
// at 26, data_store_check and
// alias_prepare tie at 25, and five
// whole bodies tie at 24:
// stmts_use_dbf, finalize_threads,
// finalize_threads_windows,
// cg_strformat and alias_hazard.
// stmts_use_dbf goes first as the
// smaller blast radius:
// compute_int_only writes four
// thread-locals the checker reads
// program-wide and dereferences raw
// pointers under unsafe;
// expr_mentions is called from all
// over the checker and codegen;
// data_store_check writes the
// DATA_OBJ thread-local and
// alias_prepare writes ALIAS_INFO;
// the finalize_threads pair rewrites
// the whole emitted assembly for
// threaded programs; cg_strformat
// emits assembly; alias_hazard
// reads ALIAS_INFO and has two call
// sites in check_stmts. This scan is
// pure, with exactly one caller
// (the DBF field-rewrite decision in
// real_main_prepare), and reads and
// writes no shared state.
// What it does: decide whether a
// statement list uses DBF, by
// running expr_uses_dbf (which stays
// in hbc.rs) over the expression
// each statement form carries --
// local/static initializers,
// assignments, memvar sets, call and
// send statements, break, the hash
// and array mutation statements,
// self sets, return and print
// expressions, and the paired and
// indexed set forms -- and by
// recursing into the nested lists
// of If, While, For, ForEach,
// ForEachMulti, Switch and Try
// (conditions, bounds, collections
// and selectors included).
// HMerge, HClear, MemvarDecl,
// MemvarUse, Exit, Loop and
// CatchBind carry no scanned
// expression and answer false. The
// caller rewrites bare undeclared
// identifiers to DBF field
// references in every function when
// field declarations exist or any
// function answers true here, so a
// bare field read compiles exactly
// when a DBF call sits in a scanned
// position somewhere in the
// program. Measured quirks, kept as
// they are: a STATIC initializer
// cannot hold a DBF call (constant
// initializers only), so that arm's
// DBF shape is unreachable from
// source today; the scan is purely
// syntactic, so a DBF call in a
// never-called helper or a dead
// branch still turns the field
// rewrite on program-wide.
// AUDIT: the return type is bool;
// the single tail expression (an
// any() over the statements with a
// match per statement) moves whole
// with the body, so the wrapper
// tail call returns exactly what
// the original returned on every
// path. No return, break, continue
// or loop statement anywhere (the
// Stmt::Break and Stmt::Loop arms
// are patterns, not control flow);
// the recursive calls keep the name
// stmts_use_dbf and resolve via
// super:: to the hbc.rs wrapper, in
// the same order and number of
// calls as before, short-circuiting
// identically. The closures capture
// nothing beyond their parameters.
// No thread-local or static is read
// or written and no declaration
// moves. Free names via super:::
// the stmts_use_dbf wrapper, the
// expr_uses_dbf helper and the Stmt
// type. The one call site keeps
// calling the hbc.rs wrapper with
// name and signature exact, so the
// caller is unchanged.
// DESIGN (whole body as one
// helper): the statement arms are
// one decision over one statement
// list; splitting arms would
// publish partial scans for no
// gain. The whole-body input is
// already exactly the caller's:
// the statements in, the DBF-use
// verdict out.
// EQUIVALENCE: the same statement
// shapes are examined in the same
// order, the same expressions are
// handed to expr_uses_dbf, the same
// nested lists are recursed into,
// and the same bool is returned for
// the caller's field-rewrite
// decision, exactly as before.

use super::{expr_uses_dbf, stmts_use_dbf, Stmt};

pub(crate) fn stmts_use_dbf_dispatch(stmts: &[Stmt]) -> bool {
stmts.iter().any(|s| match s {
    Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::MemvarSet(_, _, _, e)
    | Stmt::CallStmt(_, e) | Stmt::SendStmt(_, e) | Stmt::Break(_, e) | Stmt::HDel(_, _, e) | Stmt::HDelAt(_, _, e)
    | Stmt::HFill(_, _, e) | Stmt::HSetCaseMatch(_, _, e) | Stmt::SelfSet(_, _, e) | Stmt::AIns(_, _, e)
    | Stmt::ADel(_, _, e) | Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) => expr_uses_dbf(e),
    Stmt::Ret(_, e) => e.as_ref().is_some_and(expr_uses_dbf),
    Stmt::Print(_, es, _) => es.iter().any(expr_uses_dbf),
    Stmt::HCopy(_, _, _, a, b) | Stmt::AFill(_, _, _, a, b) => [a, b].into_iter().flatten().any(expr_uses_dbf),
    Stmt::HSet(_, _, a, b) | Stmt::ArrSet(_, _, a, b) | Stmt::AAddSub(_, _, a, b) | Stmt::ASizeSub(_, _, a, b)
    | Stmt::SendSet(_, a, _, b) => expr_uses_dbf(a) || expr_uses_dbf(b),
    Stmt::ArrSet2(_, _, a, b, e) | Stmt::AAddSub2(_, _, a, b, e) | Stmt::ASizeSub2(_, _, a, b, e) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(e),
    Stmt::ArrSet3(_, _, a, b, c, e) | Stmt::AAddSub3(_, _, a, b, c, e) | Stmt::ASizeSub3(_, _, a, b, c, e) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c) || expr_uses_dbf(e),
    Stmt::ArrSet4(_, _, a, b, c, d, e) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c) || expr_uses_dbf(d) || expr_uses_dbf(e),
    Stmt::If(_, c, t, el) => expr_uses_dbf(c) || stmts_use_dbf(t) || stmts_use_dbf(el),
    Stmt::While(_, c, b) => expr_uses_dbf(c) || stmts_use_dbf(b),
    Stmt::For(_, _, a, b, c, body) => expr_uses_dbf(a) || expr_uses_dbf(b) || expr_uses_dbf(c) || stmts_use_dbf(body),
    Stmt::ForEach(_, _, c, body, _) => expr_uses_dbf(c) || stmts_use_dbf(body),
    Stmt::ForEachMulti(_, _, cs, body, _) => cs.iter().any(|c| expr_uses_dbf(c)) || stmts_use_dbf(body),
    Stmt::Switch(_, sel, arms, otherwise) => expr_uses_dbf(sel) || arms.iter().any(|(_, _, b)| stmts_use_dbf(b)) || otherwise.as_ref().is_some_and(|(_, b)| stmts_use_dbf(b)),
    Stmt::Try(_, body, catch, finally) => stmts_use_dbf(body) || catch.as_ref().is_some_and(|(_, b)| stmts_use_dbf(b)) || finally.as_ref().is_some_and(|b| stmts_use_dbf(b)),
    Stmt::HMerge(..) | Stmt::HClear(..) | Stmt::MemvarDecl(..) | Stmt::MemvarUse(..) | Stmt::Exit(_) | Stmt::Loop(_) | Stmt::CatchBind(..) => false,
})
}
