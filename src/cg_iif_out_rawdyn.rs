// cg_iif_out_rawdyn, extracted from hbc.rs in round 194
// (2026-12-10). Split of src/hbc.rs, same method as rounds
// 14-193: the code moved verbatim. This is the whole top-level
// function L16608-L16621 (14 lines by brace count) pre-move,
// with its 4-line comment L16604-L16607 (it names the iif
// shape and the 4-tuple the fn returns; it documents this
// fn, not cg_print_items -- lesson 190), confirmed by
// ~/workspace/hr-gate194/audit194.py (AUDIT194 OK, 57
// checks). The blank L16603 above the comment stays; the
// trailing blank L16622 is spliced with the fn (round-188
// precedent), so after the splice the layout is `}` / blank
// / fn cg_print_items. The splice removes exactly 19 lines
// (comment 4 + fn 14 + trailing blank 1). One mod line is
// added after mod cg_send_discard (hbc.rs L169):
// mod cg_iif_out_rawdyn. hbc.rs: 27748 -> 27730 lines
// (-18 net).
// NAME SHARING: the module is named the same as the fn, so
// the three hbc.rs call sites qualify to the module path
// (round-160 lesson (2)):
// cg_iif_out_rawdyn::cg_iif_out_rawdyn(...), and the fn
// keeps its name inside src/cg_iif_out_rawdyn.rs (no
// _helper suffix, rounds 159/161/166 precedent).
// Separability audit (before touching anything): TWO
// return in the span (word-boundary regex, lesson 119) --
// `return None` (the else arm of the owned/cell/cell1
// chain) and `return Some(...)` (inside the guarded if).
// Both are returns OF THE FN ITSELF: the span is the whole
// top-level fn moved verbatim, so each return still returns
// from cg_iif_out_rawdyn (round-186 precedent -- NOT a
// match-arm slice, where a return would escape to the
// dispatcher). The tail expression is `None`. No `match`
// keyword in the span (only the `matches!` macro, lesson
// 187), ZERO `=>`, ZERO `break`, ZERO `continue`. TWO
// closures: `|x: &Expr|` (cell_arm) capturing ONLY `env`,
// a fn parameter, and the nested `|l|` inside it capturing
// ONLY `v`, a match-bound identifier of the outer
// closure's own matches! guard (lesson 120) -- both move
// verbatim. Free names: expr_ty (module), is_builtin
// (re-exported from hbc.rs line 203 via pub(crate) use
// builtin_names), Ty, plus the signature types Expr,
// CgLocal, Sig -- so the module needs the one import line
// below (box_gtstd.rs precedent for is_builtin in a brace
// list; cg_send_discard.rs precedent for expr_ty).
// Labels: the fn is a pure predicate -- it EMITS no
// assembly at all, so ZERO dot-labels and ZERO numeric
// labels. The labels it classifies (Lprdraw/Lprdone at
// the eval site, Lprs/Lprf/Lpre at the render site) are
// emitted by cg_print_items, not by this fn.
// Call sites: hbc.rs:16651 (pend_kind closure), 16669
// (eval branch), 16888 (render branch), all inside
// cg_print_items; post-move they land at 16633, 16651
// and 16870 (-18). No other src file uses the fn.
// Coverage note: probes in ~/workspace/hr-gate194/probes/,
// verified on the before binary (probe194.py, PROBE194 OK,
// 224 probes x 2 modes -- 8 new + 216 round-193/192/191/
// 190/189/188/187/186/185/184/183/182/181/180/179/178/
// 177/176/175/174/173/172/171/170/169 controls). The arms
// are pinned by whole-file marker counts on the before
// binary: Some both orientations (p194-cell-true, 4 of
// each Lprdraw/Lprdone/Lprs/Lprf/Lpre + 4 print_dyncell),
// Some in a loop over all 6 cell tags (p194-cell-multi, 1
// each), codegen None path (p194-none-plain, 0 markers),
// pend_kind 0 for an iif first item (p194-pad-iif, Lppev
// 0) vs 1 for a Dyn first item (p194-pad-dyn control,
// Lppev 1). The three reject probes pin the CHECKER mirror
// (check_iif_out_rawdyn): a literal owned arm, a Var owned
// arm and two cell arms are all compile rejections, so
// those codegen None branches are unreachable in a
// compiling program.

use super::{expr_ty, is_builtin, CgLocal, Expr, Sig, Ty};
// ains piece 1b step (c)-next (bounded; see check_iif_out_rawdyn):
// iif(cond, ownedStrTemp, rawDynCell) as an output item. Returns
// (cond, owned arm, cell arm). Mirrors the checker exactly.
// Returns (cond, true-arm, false-arm, true-arm-is-the-cell).
pub(crate) fn cg_iif_out_rawdyn<'a>(e: &'a Expr, env: &[CgLocal], sigs: &[Sig]) -> Option<(&'a Expr, &'a Expr, &'a Expr, bool)> {
    if let Expr::Call(id, args) = e {
        if is_builtin(id, "iif") && args.len() == 3 {
            let cell_arm = |x: &Expr| matches!(x, Expr::Index(v, _) if env.iter().any(|l| l.name == *v && matches!(l.ty, Ty::AView | Ty::DArrDyn)));
            let (owned, cell, cell1) = if cell_arm(&args[2]) && !cell_arm(&args[1]) { (&args[1], &args[2], false) }
                else if cell_arm(&args[1]) && !cell_arm(&args[2]) { (&args[2], &args[1], true) }
                else { return None };
            if !matches!(owned, Expr::Var(_)) && expr_ty::expr_ty(cell, env, sigs) == Ty::Dyn && expr_ty::expr_ty(owned, env, sigs) == Ty::StrOwn {
                return Some((&args[0], &args[1], &args[2], cell1));
            }
        }
    }
    None
}
