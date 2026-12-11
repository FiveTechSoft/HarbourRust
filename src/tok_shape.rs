// Token-shape helpers, extracted from hbc.rs in round 19 (2026-12-08).
// Sixth split of src/hbc.rs, same method as rounds 14-18 (float_lit,
// num_fold, block_ret, visit): closes_block, bare_memvar_decl_shape and
// scan_split_commas moved verbatim, comments included. Free variables are
// only Tok (defined in hbc.rs); no Ty, no compiler-global state. Callers
// use the qualified path tok_shape::... (repo convention).
// Deliberately NOT moved with them: scan_line calls tokenize, and
// dbf_scan_expand uses the SCAN_SEQ / LAST_LOCATE / SCAN_ST thread-locals.
use super::Tok;

// Bare END closes the innermost supported block; END used as an assigned
// identifier remains a statement in parse_stmts's existing disambiguation.
pub(crate) fn closes_block(t: &Tok, expected: &Tok) -> bool {
    t == expected || matches!(t, Tok::Ident(id) if id.eq_ignore_ascii_case("end"))
}

pub(crate) fn bare_memvar_decl_shape(toks: &[Tok]) -> bool {
    // `MEMVAR a, b, c`: at least one name, comma-separated single
    // identifiers only. Anything else (`memvar := 1`, `memvar[1] := x`,
    // `memvar()`, `memvar++`, trailing comma) is NOT the declaration -
    // `memvar` is an ordinary identifier in Harbour (oracle mm1-mm4).
    if toks.len() < 2 { return false; }
    let mut expect_ident = true;
    for t in &toks[1..] {
        match (expect_ident, t) {
            (true, Tok::Ident(_)) => expect_ident = false,
            (false, Tok::Comma) => expect_ident = true,
            _ => return false,
        }
    }
    !expect_ident
}

pub(crate) fn scan_split_commas(t: &[Tok]) -> Vec<Vec<Tok>> {
    let mut out: Vec<Vec<Tok>> = vec![Vec::new()]; let mut d = 0i32;
    for k in t {
        match k { Tok::LParen | Tok::LBrace | Tok::LBracket => d += 1, Tok::RParen | Tok::RBrace | Tok::RBracket => d -= 1, _ => {} }
        if d == 0 && *k == Tok::Comma { out.push(Vec::new()); } else { out.last_mut().unwrap().push(k.clone()); }
    }
    if out.len() == 1 && out[0].is_empty() { out.clear(); }
    out
}
