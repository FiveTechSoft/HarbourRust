// lit_origin, extracted from hbc.rs in round 202
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-201: the code moved verbatim. This is the whole top-level
// function (3 lines): the predicate that decides whether a
// variable is a "literal-origin" name -- declared as
// `LOCAL name := <digits>` and used only as a by-value operand
// (see the BI1b comment in lit_origin_names.rs for the
// analysis that fills the set). When it holds, Str()/CStr()
// skip the +-999999999 range check (the BI1 comment above str_origin_asm in str_origin_asm.rs
// describes that asm);
// otherwise the check is emitted.
// FREE NAMES: LIT_ORIGIN (the thread_local set in hbc.rs) and
// Expr resolve via `super::`. The one closure `|s|` captures
// only `n`, a binding of the match arm (a body local), so it
// moves verbatim (round-120 lesson).
// NAME SHARING: the module is named the same as the fn, so the
// three call sites qualify to the module path (round-160
// lesson (2)): lit_origin::lit_origin(...). The sites are
// str_origin_asm in str_origin_asm.rs and the Dyn helpers cg_cstr_dyn and
// cg_str_dyn_helper, which already import the name -- after
// the move it denotes the module. The thread_local!
// LIT_ORIGIN stays in hbc.rs; the BI1 comment moved with
// str_origin_asm in round 204.
// No `.L` labels in the span.

use super::{Expr, LIT_ORIGIN};

pub(crate) fn lit_origin(e: &Expr) -> bool {
    match e { Expr::Var(n) => LIT_ORIGIN.with(|s| s.borrow().contains(&n.to_lowercase())), _ => false }
}
