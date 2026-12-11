// Scan-line synthesis helpers, extracted from hbc.rs in round 22 (2026-12-08).
// Ninth split of src/hbc.rs, same method as rounds 14-21 (float_lit,
// num_fold, block_ret, visit, tok_shape, tokenizer, Tok): ScanPiece and
// scan_line moved verbatim, comments included. Free variables are only Tok
// (re-exported at the crate root) and tokenizer::tokenize; no Ty, no
// compiler-global state. Callers use the qualified path scan_line::...
// (repo convention). This closes the anchor the scan cluster still had in
// hbc.rs (rounds 19-21 left it there because it calls tokenize; tokenize
// has lived in tokenizer.rs since round 20).
// Deliberately NOT moved with them: dbf_scan_expand itself stays in
// hbc.rs — it uses the SCAN_SEQ / LAST_LOCATE / SCAN_ST thread-locals,
// and the LAST_LOCATE bookkeeping spans parse_stmts, not just the scan
// expansion.
use super::{tokenizer, Tok};

pub(crate) enum ScanPiece<'a> { S(&'a str), X(&'a [Tok]) }

pub(crate) fn scan_line(lines: &mut Vec<(usize, Vec<Tok>)>, n: usize, parts: &[ScanPiece]) -> Result<(), String> {
    let mut t: Vec<Tok> = Vec::new();
    for p in parts { match p { ScanPiece::S(s) => t.extend(tokenizer::tokenize(s, n)?), ScanPiece::X(x) => t.extend(x.iter().cloned()) } }
    lines.push((n, t));
    Ok(())
}
