// stmt_write_targets_dispatch, extracted
// from hbc.rs in round 376
// (2026-12-19). Split of src/hbc.rs, same
// method as rounds 14-375: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// stmt_write_targets, one level shallower
// here). The inverse check in
// move376.py re-indents and compares 0
// lines different, before writing hbc.rs.
// No blank or exempt lines in the body;
// no comment line moves with it, and the
// BORROW-1 comment above the signature
// stays in hbc.rs with the wrapper.
//
// TENTH and LAST round of batch
// 367-376, accumulated uncommitted on
// ac29ab17 plus the rounds 367-375
// patch (batch 357-366; push confirmed
// in remote main as e825730 over
// 09467ea; the remote had moved to
// f5b9cdf by ls-remote during round
// 372 and stood there at the start of
// this round). Rounds accumulate
// locally in this batch; push
// preparation comes at batch close,
// after this round: transplant onto
// the then-current remote HEAD plus
// full re-verification, then push in
// chunks. Nothing is rebased, merged
// or reverted here.
//
// Re-measured on that tree (hbc.rs
// 9,409 lines; census376.log in
// ~/workspace/hr-gate376/): below the
// pending giants emit_asm_inner 3,379,
// check_stmts 970 and real_main 628,
// compute_int_only stands at 27 and
// four bodies tie at 15:
// stmt_write_targets, cg_sarr_root,
// cg_aview_whole and aview_stmts_safe.
// stmt_write_targets goes next as the
// smallest blast radius of the tie: a
// pure match over one statement, no
// thread-local or static, no asm
// emission, no recursion and no callee
// beyond vec! and one iterator map,
// where cg_sarr_root emits asm and
// reads CUR_FN through module_static,
// cg_aview_whole emits asm with an
// unreachable! arm, aview_stmts_safe
// recurses and calls aview_expr_safe,
// and compute_int_only writes four
// thread-locals the checker reads
// program-wide (FD1_OPEN, FD1_PENDING,
// FD2_DEPS, INT_ONLY_DATA) and
// dereferences raw store pointers
// under unsafe. Its two call sites,
// borrow_readonly_args_dispatch and
// retain_readonly_argv_dispatch, keep
// importing the hbc.rs wrapper through
// super:: with name and signature
// exact, so no caller changes; hbc.rs
// itself has no direct call site.
//
// What it does: the names one
// statement writes, for the BORROW-1
// read-only parameter test and the
// argv retain proof. Thirty-one
// single-target forms (declaration,
// assignment, memvar declaration/use,
// hash delete/clear/fill/set/case-
// match, array element set at depths
// one to four, AIns/ADel/AFill/AAdd/
// ASize and their subscript forms,
// FOR, FOR EACH and the CATCH/RECOVER
// binding) yield their one name;
// hb_HMerge and hb_HCopy yield both
// hash names, source included, so a
// merge or copy source counts as
// written conservatively; FOR EACH
// over several collections yields
// every enumerate variable; every
// other statement yields no name.
// Measured bounds, kept as they are:
// a callee that writes its parameter
// by assignment (typed, dyn, case-
// variant, dead-branch or nested),
// any hash mutator on either side of
// a merge or copy, a depth-two or
// depth-three element set or
// subscript AAdd/ASize, or a FOR EACH
// / multi-collection FOR EACH over
// the parameter it also reads blocks
// the borrow, and passing a heap
// local twice is the named use-of-
// moved-value rejection; a read-only
// or print-only callee, a write to
// another local, a FOR EACH or
// CATCH binding that shadows an
// unread parameter, a FOR over an
// integer parameter and an hb_SToD
// argv parameter nothing writes all
// compile and run as they are; a
// LOCAL/STATIC redeclaration of the
// parameter, a MEMVAR set/declare/use
// of its name, a typed-array element
// set or AAdd/ASize, AIns/ADel/AFill
// on a parameter, depth-four nesting,
// a typed CATCH variable and a FOR
// over a string parameter are named
// rejections of their own, so those
// arms stay defensive in this dialect.
//
// AUDIT: the return type is
// Vec<&str> borrowed from the
// statement, and the match is the
// whole body: no return, break or
// continue, and no recursion. The one
// closure, the ForEachMulti map from
// enumerate variables to &str, moves
// whole with its capture. No
// thread-local or static is read or
// written and no declaration moves;
// the only free name is the Stmt type
// via super::, variants included.
// Both callers compare the returned
// names exactly as before (case-
// insensitively against parameters in
// borrow_readonly_args, exactly
// against the argv set in
// retain_readonly_argv), so the
// read-only flags and the blocked set
// are unchanged.
//
// DESIGN (whole body as one helper):
// the four arms are one classification
// of one statement; splitting the
// single-target list from the two- and
// multi-target arms would publish a
// partial write set whose callers
// could no longer bound a parameter
// or an argv name. The whole-body
// input is already exactly the
// callers': one statement in, the
// written names out.
//
// EQUIVALENCE: the same statement
// yields the same names in the same
// order, the same borrow is blocked
// or allowed and the same argv name
// is retained or dropped, exactly as
// before.

use super::Stmt;

pub(crate) fn stmt_write_targets_dispatch(s: &Stmt) -> Vec<&str> {
match s {
    Stmt::Local(_, n, _) | Stmt::Static(_, n, _) | Stmt::Assign(_, n, _) | Stmt::MemvarSet(_, _, n, _) | Stmt::MemvarDecl(_, _, n)
    | Stmt::MemvarUse(_, n) | Stmt::HDel(_, n, _) | Stmt::HDelAt(_, n, _) | Stmt::HClear(_, n) | Stmt::HFill(_, n, _)
    | Stmt::HSet(_, n, _, _) | Stmt::HSetCaseMatch(_, n, _) | Stmt::ArrSet(_, n, _, _) | Stmt::ArrSet2(_, n, _, _, _)
    | Stmt::ArrSet3(_, n, _, _, _, _) | Stmt::ArrSet4(_, n, _, _, _, _, _) | Stmt::AIns(_, n, _) | Stmt::ADel(_, n, _)
    | Stmt::AFill(_, n, _, _, _) | Stmt::AAdd(_, n, _) | Stmt::AAddSub(_, n, _, _) | Stmt::ASizeSub(_, n, _, _)
    | Stmt::AAddSub2(_, n, _, _, _) | Stmt::ASizeSub2(_, n, _, _, _) | Stmt::AAddSub3(_, n, _, _, _, _)
    | Stmt::ASizeSub3(_, n, _, _, _, _) | Stmt::ASize(_, n, _) | Stmt::For(_, n, _, _, _, _) | Stmt::ForEach(_, n, _, _, _)
    | Stmt::CatchBind(_, n) => vec![n.as_str()],
    Stmt::HMerge(_, a, b) | Stmt::HCopy(_, a, b, _, _) => vec![a.as_str(), b.as_str()],
    Stmt::ForEachMulti(_, vs, _, _, _) => vs.iter().map(|v| v.as_str()).collect(),
    _ => Vec::new(),
}
}
