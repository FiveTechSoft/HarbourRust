// ovf_jump, extracted from hbc.rs in round 206
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-205: the code moved verbatim. This is the whole top-level
// function (12 lines). It returns the `jo` for a checked-I64
// imul/add: with an OVF site (an UNTRACED statement -- the
// site stack pushes Some) it lazily creates the per-statement
// label ".Lovs{n}" (OVF_SEQ counter) and returns `jo .Lovs{n}`;
// without a site (a traced statement pushes None) it returns
// `jo hbc_static_overflow`. The label is the bigmul guard's
// trap: the guard emits `jae {trap}` / `ja {trap}` in its
// double path, ovf_jump emits `jo {label}` for the imul, and
// ovf_stmt_end emits the stub `.Lovs{n}:` + location + `jmp
// hbc_static_overflow` after the function. The ".Lovs{}" format
// string is the label-creating site, not a collision template.
// FREE NAMES: OVF_SITES and OVF_SEQ (thread-locals, still in
// hbc.rs, resolve via `super::`). Three closures (|v|, || {,
// |c| {) capture only body locals and the thread-locals; they
// move verbatim inside the fn. No return/break/continue.
// NAME SHARING: the module is named the same as the fn, so
// the six call sites qualify to the module path (round-200
// precedent): ovf_jump::ovf_jump() in cg_bin_expr.rs (3
// sites), cg_cell_inc_builtins.rs (1 site),
// cg_index_builtins.rs (1 site) and ovf_label.rs (1 site),
// which already import the name -- after the move it denotes
// the module.

use super::{OVF_SEQ, OVF_SITES};

pub(crate) fn ovf_jump() -> String {
    OVF_SITES.with(|v| match v.borrow_mut().last_mut() {
        Some(Some((_, _, lbl))) => {
            let l = lbl.get_or_insert_with(|| {
                let n = OVF_SEQ.with(|c| { let n = c.get(); c.set(n + 1); n });
                format!(".Lovs{}", n)
            });
            format!("    jo {}\n", l)
        }
        _ => "    jo hbc_static_overflow\n".to_string(),
    })
}
