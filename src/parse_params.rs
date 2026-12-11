// Parameter-name list parser, extracted from hbc.rs in round 25 (2026-12-08).
// Twelfth split of src/hbc.rs, same method as rounds 14-24 (float_lit,
// num_fold, block_ret, visit, tok_shape, tokenizer, Tok, scan_line,
// parse_send, self_slot): parse_param_names moved verbatim, comments
// included, as pub(crate). Free variables are only Tok and check_ident
// (defined in hbc.rs, called via super:: — same pattern as parse_send.rs,
// which also calls check_ident via super::); no Ty, no Expr, no
// compiler-global state, no thread-locals. Callers use the qualified path
// parse_params::... (repo convention). All 9 call sites are class
// parsing in hbc.rs: METHOD/DATA/INLINE declarations inside CREATE CLASS,
// and METHOD Name(params) CLASS ClassName implementation headers (incl.
// the METHOD FUNCTION and Class:Name spellings).
// Deliberately NOT moved with it: check_ident itself (called from ~30
// places in hbc.rs, so it stays at the crate root) and the class-decl
// parser that calls this (it builds ClassDecl/MethodDef and spans
// parse_stmts; a bigger step for a later round).
use super::{check_ident, Tok};

// Comma-separated parameter names out of a method declaration's token
// slice (same rules as `function name(a, b)`).
pub(crate) fn parse_param_names(rest: &[Tok], n: usize) -> Result<Vec<String>, String> {
    let mut ps: Vec<String> = Vec::new();
    for (k, tk) in rest.iter().enumerate() {
        match (k % 2 == 0, tk) {
            (true, Tok::Ident(p)) => {
                check_ident(p, n)?;
                if ps.iter().any(|q| q == p) { return Err(format!("line {}: duplicate parameter `{}`", n, p)); }
                ps.push(p.clone());
            }
            (false, Tok::Comma) => {}
            _ => return Err(format!("line {}: expected comma-separated parameters", n)),
        }
    }
    Ok(ps)
}
