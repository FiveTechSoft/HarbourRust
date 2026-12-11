// Self-slot store shape check, extracted from hbc.rs in round 24 (2026-12-08).
// Eleventh split of src/hbc.rs, same method as rounds 14-23 (float_lit,
// num_fold, block_ret, visit, tok_shape, tokenizer, Tok, scan_line,
// parse_send): self_slot_store moved verbatim, comments included, as
// pub(crate). Free variables are only Tok (re-exported at the crate root);
// no Ty, no Expr, no compiler-global state. Callers use the qualified path
// self_slot::... (repo convention). Both call sites are the `::slot[i] := e`
// arm of parse_stmts; the store itself (alias temp + ArrSet/ArrSet2) stays
// there, only the shape check moves.
// Reachability note, verified this round: the success path is only
// exercised by the tok2 fixtures (o6 `::a[2] := 99`, g1 `::a[2][1] := 30`
// and `::a[1,2] := 20`) — the activation idiom is `::a := {}` (empty
// literal) plus AAdd, per the CHANGELOG B2 array-DATA profile. A
// non-empty literal INIT or assignment (`::n := { 1, 2 }`, a local array,
// a function returning an array) is a named rejection in this increment
// (DATA holding an array / scalar-only INIT), so no manifest program
// reaches the store; fd1 d11/d12/e01 fail earlier at the INIT check.
// Deliberately NOT moved with it: nothing — the function is self-contained.
use super::Tok;

// `rest` starts after `::m[`. Returns the index token groups (1 or 2) and where the
// right-hand side starts, for `i] := e`, `i][j] := e` and `i,j] := e`.
pub(crate) fn self_slot_store(rest: &[Tok]) -> Option<(Vec<Vec<Tok>>, usize)> {
    let mut groups: Vec<Vec<Tok>> = Vec::new();
    let mut cur: Vec<Tok> = Vec::new();
    let mut depth = 0usize;
    let mut p = 0usize;
    loop {
        let t = rest.get(p)?;
        match t {
            Tok::LParen | Tok::LBrace => { depth += 1; cur.push(t.clone()); }
            Tok::RParen | Tok::RBrace => { depth = depth.checked_sub(1)?; cur.push(t.clone()); }
            Tok::LBracket if depth == 0 => return None,
            Tok::Comma if depth == 0 => { if cur.is_empty() { return None; } groups.push(std::mem::take(&mut cur)); }
            Tok::RBracket if depth == 0 => {
                if cur.is_empty() { return None; }
                groups.push(std::mem::take(&mut cur));
                if matches!(rest.get(p + 1), Some(Tok::LBracket)) { p += 2; continue; }
                if matches!(rest.get(p + 1), Some(Tok::Assign)) && rest.len() > p + 2 && groups.len() <= 2 { return Some((groups, p + 2)); }
                return None;
            }
            _ => cur.push(t.clone()),
        }
        p += 1;
    }
}
