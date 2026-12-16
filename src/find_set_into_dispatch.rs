// find_set_into_dispatch, extracted
// from hbc.rs in round 336
// (2026-12-15). Split of src/hbc.rs,
// same method as rounds 14-335: the
// code moved verbatim, modulo a
// uniform four-space dedent (the
// span was the whole body of
// find_set_into, one level shallower
// here). The inverse check in
// move336.py re-indents and compares
// 0 lines different, before writing
// hbc.rs. No blank or exempt lines
// in the body.
// TENTH and LAST round of batch
// 327-336, accumulated uncommitted
// on b6d86578 plus rounds 327-335
// (push-prep10; rounds 317-326 plus
// the Blood roadmap section
// confirmed pushed as remote main
// 07d8b75, tree identical to
// b6d86578). Push preparation comes
// at batch close.
// Re-measured on that tree plus
// rounds 327-335 (hbc.rs 9,871
// lines; census336.log in
// ~/workspace/hr-gate336/): below
// the pending giants emit_asm_inner
// 3,379, check_stmts 970 and
// real_main 447, compute_int_only
// stands alone at 27, expr_mentions
// at 26, data_store_check and
// alias_prepare tie at 25, and six
// whole bodies tie at 24:
// stmts_use_dbf, find_set_into,
// finalize_threads,
// finalize_threads_windows,
// cg_strformat and alias_hazard.
// find_set_into goes first as the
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
// stmts_use_dbf feeds the DBF field
// rewrite decision for the whole
// program; the finalize_threads
// pair rewrites the whole emitted
// assembly for threaded programs;
// cg_strformat emits assembly;
// alias_hazard reads ALIAS_INFO.
// This scan is pure, with exactly
// one caller (the Print arm of
// check_stmts), and reads and
// writes no shared state.
// What it does: scan one output
// item for an assignment or ++/--
// to a Dyn root borrowed by a cell
// read in the same output statement
// (the roots are collected by
// collect_dyn_index_roots, which
// stays in hbc.rs). Expr::Set to a
// root and Expr::Inc on a root
// return the root name; a Set to
// any other name recurses into its
// right-hand side. Seq and ArrLit
// elements, Bin/Cmp/LAnd/LOr
// operands, LNot, Call arguments,
// Index/Index2/Index3/Index4 index
// expressions and the IdxCompound
// index and right-hand side are
// traversed in written order, so
// the first root found is the one
// the caller names in its
// "borrowed by a cell read"
// rejection. Everything else --
// HashLit, BlockLit, Send, ByRef
// and the leaf forms -- returns
// None. Measured quirks, kept as
// they are: a cell compound assign
// (x[2] += e) is not a Set to the
// root and is not caught here (it
// is rejected later for Dyn roots
// on other grounds); computed
// array-literal items, a hash
// literal indexed in place, a
// codeblock capturing the root and
// an assignment inside message-send
// arguments do not parse or check
// in this increment, so those
// non-traversed shapes are
// unreachable from source today.
// AUDIT: the return type is
// Option<String>; the two early
// returns (Set to a root, Inc on a
// root) and every arm value move
// whole with the body, so the
// wrapper tail call returns exactly
// what the original returned on
// every path. No break, continue or
// loop anywhere; the recursive
// calls keep the name find_set_into
// and resolve via super:: to the
// hbc.rs wrapper, in the same
// order and number of calls as
// before. No thread-local or
// static is read or written and no
// declaration moves. Free names
// via super::: the find_set_into
// wrapper and the Expr type. The one call site keeps
// calling the hbc.rs wrapper with
// name and signature exact, so the
// caller is unchanged.
// DESIGN (whole body as one
// helper): the traversal arms are
// one decision over one expression
// and one root set; splitting arms
// would publish partial scans for
// no gain. The whole-body input is
// already exactly the caller's:
// the item and the roots in, the
// first assigned root out.
// EQUIVALENCE: the same expression
// shapes are examined in the same
// order, the same root test
// decides, and the same optional
// name is returned for the
// caller's rejection, exactly as
// before.

use super::{find_set_into, Expr};

pub(crate) fn find_set_into_dispatch(e: &Expr, roots: &[String]) -> Option<String> {
match e {
    Expr::Set(v, r) => {
        if roots.iter().any(|x| x == v) { return Some(v.clone()); }
        find_set_into(r, roots)
    }
    Expr::Inc(v, ..) => {
        if roots.iter().any(|x| x == v) { return Some(v.clone()); }
        None
    }
    Expr::Seq(es) | Expr::ArrLit(es) => es.iter().find_map(|x| find_set_into(x, roots)),
    Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => {
        find_set_into(a, roots).or_else(|| find_set_into(b, roots))
    }
    Expr::LNot(a) => find_set_into(a, roots),
    Expr::Call(_, args) => args.iter().find_map(|a| find_set_into(a, roots)),
    Expr::Index(_, i) => find_set_into(i, roots),
    Expr::IdxCompound(_, i, _, r) => find_set_into(i, roots).or_else(|| find_set_into(r, roots)),
    Expr::Index2(_, a, b) => find_set_into(a, roots).or_else(|| find_set_into(b, roots)),
    Expr::Index3(_, a, b, c) => find_set_into(a, roots).or_else(|| find_set_into(b, roots)).or_else(|| find_set_into(c, roots)),
    Expr::Index4(_, a, b, c, d) => find_set_into(a, roots).or_else(|| find_set_into(b, roots)).or_else(|| find_set_into(c, roots)).or_else(|| find_set_into(d, roots)),
    _ => None,
}
}
