// dyn_expr_owned, extracted from hbc.rs in round 178
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-177: the code moved verbatim. This is the whole top-level
// function L15728-L15747 (20 lines by brace count) pre-move,
// confirmed by ~/workspace/hr-gate178/audit178.py (AUDIT178 OK,
// 97 checks). The fn has NO comment of its own: the 4-line
// "Layout pass" comment L15723-L15726 stays in hbc.rs (it
// documents the layout pass above -- object_dyn_slots closes
// L15721 -- not this fn, round-175/176/177 precedent). The
// __enumvalue / __enumbase / S13 / Bin comments INSIDE the fn
// move with it (they are part of the 20-line span). The splice
// removes exactly the fn L15728-L15747 (20 lines; there is NO
// trailing blank -- the cg_dyn_stack_release comment starts
// directly at L15748) and KEEPS the blank L15727, so exactly
// one blank remains between the Layout comment and the
// cg_dyn_stack_release comment. One `mod` line is added after
// `mod cg_iif_tagged;` (hbc.rs L158): `mod dyn_expr_owned;`.
// NAME SHARING: none. No module named dyn_expr_owned exists;
// the fn keeps its name inside src/dyn_expr_owned.rs (no
// `_helper` suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): ZERO `return`
// / ZERO `break` / ZERO `continue`, so the return-from-
// dispatcher warning does not apply at all. FIVE closures
// moving verbatim (round-120 lesson): `|c|` (Var arm),
// `|v|` + `|(n, _, _, _)|` (the __enumvalue guard), `|v|` +
// `|(n, _, _, _)|` (the __enumbase guard); each captures ONLY
// `id`, bound by the match-arm pattern on the SAME line. The
// tuple-pattern closures are NOT caught by the simple
// `|ident|` regex (round-176 lesson (2)) -- checked by exact
// line text in the audit. Free names exactly {Expr,
// CG_MEMVAR_NAMES, ENUM_VALUE_EMIT, dynplus_marked}, so the
// module needs exactly one `use super` statement (see below).
// CG_MEMVAR_NAMES is the thread_local at hbc.rs:271;
// ENUM_VALUE_EMIT the thread_local at hbc.rs:10696
// (importing a thread-local via `use super` is precedented:
// ENUM_VALUE_EMIT itself is imported exactly so by
// cg_len_builtins.rs:46 and cg_send.rs:69 -- round-171
// lesson: an incomplete `use super` gives E0433);
// dynplus_marked is the top-level fn at hbc.rs:401; Expr is
// the enum at hbc.rs:791. Labels: ZERO label occurrences
// in the raw span -- no label question at all. The fn gains
// pub(crate): it is called from 67 sites (41 in hbc.rs over
// 38 lines -- L9073, L9258, L9265 carry two calls each --
// plus 26 in 17 modules).
// Call sites, qualified with the module path (round-160
// lesson (2)): every calling module already imports
// `dyn_expr_owned` in its `use super` line, which stays
// textually identical -- the imported name now denotes the
// MODULE -- and only the call sites qualify to the module
// path. The two `use super::*;` callers (method_arrays.rs:2,
// timestamp.rs:2) need no import change at all (round-166
// lesson (3)). The Seq arm's `map_or(false, dyn_expr_owned)`
// is a fn-value self-reference INSIDE the moved fn, not a
// call site -- it stays bare inside the new module.
// LIVE POINTERS (round-165 lesson (2)): src/cg_iif_tagged.rs
// :46-47 and src/cg_ext_call.rs:36 pointed at the fn with
// stale line numbers (15753 / 15860 vs the true L15728);
// both are rewritten here to name src/dyn_expr_owned.rs
// with no line number. The historical splice prose in
// src/cg_iif_tagged.rs:17 stays untouched.
// `mod dyn_expr_owned;` sits at hbc.rs L158, right after
// `mod cg_iif_tagged;`.
// Coverage note: probes in ~/workspace/hr-gate178/probes/,
// verified on the before binary (probe178.py, PROBE178 OK,
// 95 probes x 2 modes): p178-memvar-owned -- Var arm TRUE
// (PRIVATE memvar Dyn, print load pushes the cell directly,
// float_clone 0; cvtsi2sd 36 is memvar-machinery background,
// stable in both modes); p178-local-borrowed -- Var arm FALSE
// control (LOCAL Dyn, print load clones, float_clone 2);
// p178-seq-borrowed -- Seq arm FALSE (Seq ends in the borrowed
// local, float_clone 2); p178-bin-owned / p178-bin-local --
// Dyn+Dyn `+` dispatch (`call hbc_dyn_addf`), memvar operands
// 0 clones vs local operands 4 (operand loads; NO clone
// follows the dispatch in either fixture, so the Bin arm
// itself is covered by gate + manifest);
// p178-enumvalue -- __enumvalue arm FALSE (FOR EACH over an
// array, loop var declared first, print load clones,
// float_clone 2); p178-send-owned -- Send arm TRUE (`?
// o:Get()`, no float_clone in main; the 1 whole-file clone
// lives inside hbc_fn_uno__get); p178-data-borrowed --
// data-read control (`? o:text`, float_clone 2);
// p178-index-borrowed -- default arm FALSE (Dyn Index read,
// float_clone 2); p178-seq-owned -- REJECT (a Seq ending in
// an owned Dyn Call result is a named limit: "parenthesized
// comma expressions support numeric/logical/borrowed-string
// results only ... owned Dyn, array and block results remain
// a named limit"). No admissible run probe for the Call arm
// (tried: `? getdyn()` is marker-identical to
// p178-local-borrowed; `x := getdyn()` vs `x := d` are
// identical too) nor for __enumbase / SelfGet / Set -- all
// covered by gate + manifest. Plus the round-177/176/175/
// 174/173/172/171/170/169 probes as controls.
use super::{dynplus_marked, CG_MEMVAR_NAMES, ENUM_VALUE_EMIT, Expr};

pub(crate) fn dyn_expr_owned(e: &Expr) -> bool {
    match e {
        Expr::Var(id)=>CG_MEMVAR_NAMES.with(|c|c.borrow().contains(id)),
        // A `__enumvalue()` read yields the container's OWN cell
        // (borrowed, like the loop variable itself): consumers clone
        // strings on store and the SendStmt discard must not release it.
        Expr::Send(recv, name, args) if name.eq_ignore_ascii_case("__enumvalue") && args.is_empty()
            && matches!(recv.as_ref(), Expr::Var(id) if ENUM_VALUE_EMIT.with(|v| v.borrow().iter().any(|(n, _, _, _)| n == id))) => false,
        // S13: `__enumbase()` yields a borrowed reference to the
        // collection (the container owns the cells): consumers must not
        // release it; the boundary clone passes tags 18/19 through.
        Expr::Send(recv, name, args) if name.eq_ignore_ascii_case("__enumbase") && args.is_empty()
            && matches!(recv.as_ref(), Expr::Var(id) if ENUM_VALUE_EMIT.with(|v| v.borrow().iter().any(|(n, _, _, _)| n == id))) => false,
        Expr::Call(..) | Expr::Send(..) | Expr::SelfGet(..) | Expr::Set(..) => true,
        Expr::Seq(es) => es.last().map_or(false, dyn_expr_owned),
        // Dyn+Dyn runtime '+' yields a fresh cell (owned string or integer).
        Expr::Bin('+' | '-' | '*',..) => dynplus_marked(e),
        _ => false,
    }
}
