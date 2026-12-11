// ovf_label, extracted from hbc.rs in round 205
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-204: the code moved verbatim. This is the whole top-level
// function (3 lines). It strips the "jo " prefix off
// ovf_jump()'s output: with an OVF site (an UNTRACED
// statement -- the site stack pushes Some) it returns the
// per-statement label ".Lovs{n}" (created lazily by
// ovf_jump); without a site (a traced statement pushes None)
// it returns the literal "hbc_static_overflow". The label is
// the bigmul guard's trap: the guard emits `jae {trap}` / `ja
// {trap}` in its double path, ovf_jump emits `jo {label}`
// for the imul, and ovf_stmt_end emits the stub `.Lovs{n}:` +
// location + `jmp hbc_static_overflow` after the function.
// FREE NAMES: ovf_jump (moved to its own module in round
// 206; the call qualifies to ovf_jump::ovf_jump()).
// NAME SHARING: the module is named the same as the fn, so
// the four call sites qualify to the module path (round-200
// precedent): ovf_label::ovf_label() in cg_bin_expr.rs (3
// sites) and cg_index_builtins.rs (1 site), which already
// import the name -- after the move it denotes the module.
// No `.L` labels, no closures, no return/break/continue in
// the span.

use super::ovf_jump;

pub(crate) fn ovf_label() -> String {
    ovf_jump::ovf_jump().trim().strip_prefix("jo ").unwrap_or("hbc_static_overflow").to_string()
}
