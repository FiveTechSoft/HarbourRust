// Send-assignment statement parser, extracted from hbc.rs in round 23 (2026-12-08).
// Tenth split of src/hbc.rs, same method as rounds 14-22: parse_send_assign_stmt
// moved verbatim, comments included. Free variables are only Tok / Expr /
// Stmt (defined in hbc.rs) plus parse_expr_tokens and check_ident, which stay
// in hbc.rs and are called via super:: (same pattern as macro_m1.rs). No Ty,
// no compiler-global state, no thread-locals. Callers use the qualified path
// parse_send::... (repo convention).
// Deliberately NOT moved with it: parse_expr_tokens itself (it builds the
// expression parser P, ~1100 lines of impl P in hbc.rs) and parse_stmts /
// dbf_scan_expand (the scan cluster's LAST_LOCATE bookkeeping spans
// parse_stmts; a bigger step for a later round).
use super::{check_ident, parse_expr_tokens, Expr, Stmt, Tok};

// Member-chain / compound send assignment statements (package 2):
//   `::peer:n := e`, `Self:peer:n := e`, `r:n op= e` with op in + - *.
// Returns Ok(true) when a statement was produced. Compound forms evaluate the
// receiver twice, so the receiver must be a plain local, Self or `::data`
// (anything else is a named limit); `/=` keeps the existing decimal limit.
pub(crate) fn parse_send_assign_stmt(toks: &[Tok], n: usize, out: &mut Vec<Stmt>) -> Result<bool, String> {
    let mut depth = 0i32;
    let mut hit: Option<(usize, Option<char>)> = None;
    for (j, t) in toks.iter().enumerate() {
        match t {
            Tok::LParen | Tok::LBracket | Tok::LBrace => depth += 1,
            Tok::RParen | Tok::RBracket | Tok::RBrace => depth -= 1,
            Tok::Assign if depth == 0 => { hit = Some((j, None)); break; }
            Tok::Plus | Tok::Minus | Tok::Star if depth == 0 && toks.get(j + 1) == Some(&Tok::Eq) => {
                let op = match t { Tok::Plus => '+', Tok::Minus => '-', _ => '*' };
                hit = Some((j, Some(op))); break;
            }
            Tok::Slash if depth == 0 && toks.get(j + 1) == Some(&Tok::Eq) && j >= 2 && toks[j - 2] == Tok::Colon => {
                return Err(format!("line {}: `recv:name /= e` is not in this increment: Harbour division yields decimals (oracle hk246) and the float/decimal design is parked (hk226-hk233)", n));
            }
            _ => {}
        }
    }
    let (k, op) = match hit { Some(h) => h, None => return Ok(false) };
    if k < 3 || toks[k - 2] != Tok::Colon { return Ok(false); }
    let mname = match &toks[k - 1] { Tok::Ident(m) => m.clone(), _ => return Ok(false) };
    check_ident(&mname, n)?;
    let rest_at = if op.is_some() { k + 2 } else { k + 1 };
    let recv = parse_expr_tokens(toks[..k - 2].to_vec(), n)?;
    let e = parse_expr_tokens(toks[rest_at..].to_vec(), n)?;
    match op {
        None => out.push(Stmt::SendSet(n, recv, mname, e)),
        Some(op) => {
            if !matches!(recv, Expr::Var(_) | Expr::SelfObj | Expr::SelfGet(_)) {
                return Err(format!("line {}: `recv:name {}= e` through a chained or call receiver is not in this increment (the receiver would be evaluated twice)", n, op));
            }
            let cur = Expr::Send(Box::new(recv.clone()), mname.clone(), Vec::new());
            out.push(Stmt::SendSet(n, recv, mname, Expr::Bin(op, Box::new(cur), Box::new(e))));
        }
    }
    Ok(true)
}
