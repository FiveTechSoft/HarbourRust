// COUNT / SUM / LOCATE / CONTINUE expansion (D7/D7b), extracted from
// hbc.rs in round 45 (2026-12-08). Twenty-first split of src/hbc.rs,
// same method as rounds 14-44: the cluster moved verbatim, comments
// included. This closes the last big deferred cluster (rounds 22-44 left
// it in hbc.rs because it uses the SCAN_SEQ / LAST_LOCATE / SCAN_ST
// thread-locals and the LAST_LOCATE bookkeeping spans parse_stmts).
//
// What moved (lines 1172-1292 of the old hbc.rs, ~121 lines): the whole
// thread_local! block (SCAN_SEQ, LAST_LOCATE, SCAN_ST) plus the free
// function dbf_scan_expand -- COUNT / SUM / LOCATE / CONTINUE expanded
// into DO WHILE / IF / SKIP / GO TOP lines via scan_line (oracle probes
// d7_* in tests/dbf/oracle-cmd/probes, D7b CONTINUE scope rules).
//
// The thread-locals move WITH the cluster, the round-30/31 way
// (is_builtin / USER_FUNC_NAMES, factor / AIDX_*): they are defined here
// now, as `pub(crate) static` inside `thread_local!`, and hbc.rs
// re-exports dbf_scan_expand, LAST_LOCATE and SCAN_ST so their other
// users resolve unchanged -- the single dbf_scan_expand call site in
// parse_stmts and the four LAST_LOCATE / SCAN_ST bookkeeping sites
// (depth-0 reset, STATIC and THREAD STATIC save/restore, LOCAL shadow
// push). SCAN_SEQ needs no re-export: dbf_scan_expand is its only user.
// The bookkeeping itself stays in parse_stmts in hbc.rs; only the
// definitions moved, so the shared state is still exactly one copy.
//
// Non-verbatim changes, all forced by the module split: `pub(crate)` on
// the three thread-local statics and on dbf_scan_expand; the inner
// `use scan_line::ScanPiece::{self, *};` becomes
// `use super::scan_line::ScanPiece::{self, *};` (a child module cannot
// reach a sibling by its bare name); `use super::{scan_line, tok_shape,
// Tok}` so the `scan_line::scan_line`, `tok_shape::scan_split_commas`
// and `Tok::...` paths in the moved body resolve. Body and comments are
// otherwise verbatim.
use super::{scan_line, tok_shape, Tok};

thread_local! {
    pub(crate) static SCAN_SEQ: std::cell::Cell<usize> = std::cell::Cell::new(0);
    // (FOR tokens, WHILE tokens, whether NEXT was used) of the last LOCATE in the current function (CONTINUE, D7).
    pub(crate) static LAST_LOCATE: std::cell::RefCell<Option<(Vec<Tok>, Vec<Tok>, u8)>> = std::cell::RefCell::new(None);
    // (LOCATEs seen in this function, one of them nested in a block, a CONTINUE nested in a block was seen, names LOCAL-declared after the last LOCATE) (D7b).
    pub(crate) static SCAN_ST: std::cell::RefCell<(usize, bool, bool, Vec<String>)> = std::cell::RefCell::new((0, false, false, Vec::new()));
}

/// COUNT / SUM / LOCATE / CONTINUE (D7), expanded into the existing statements (oracle probes d7_*).
pub(crate) fn dbf_scan_expand(kw: &str, toks: &[Tok], n: usize, depth: usize) -> Result<Vec<(usize, Vec<Tok>)>, String> {
    use super::scan_line::ScanPiece::{self, *};
    let kw = kw.to_ascii_lowercase();
    let k = SCAN_SEQ.with(|c| { let k = c.get(); c.set(k + 1); k });
    let (iv, fv) = (format!("hbdi{}", k), format!("hbdf{}", k));
    let mut lines: Vec<(usize, Vec<Tok>)> = Vec::new();
    let (mut first, mut to, mut cond, mut wh, mut nx, mut rec): (Vec<Tok>, Vec<Tok>, Vec<Tok>, Vec<Tok>, Vec<Tok>, Vec<Tok>) = Default::default();
    let (mut has_for, mut has_while, mut has_next, mut has_rest, mut has_all, mut has_rec, mut has_to) = (false, false, false, false, false, false, false);
    // 0 first, 1 to, 2 for, 3 while, 4 next, 5 record, 6 none (REST / ALL)
    let mut cur = 0usize; let mut d = 0i32;
    for t in &toks[1..] {
        match t { Tok::LParen | Tok::LBrace | Tok::LBracket => d += 1, Tok::RParen | Tok::RBrace | Tok::RBracket => d -= 1, _ => {} }
        if d == 0 {
            match t {
                Tok::KwTo => { cur = 1; has_to = true; continue; }
                Tok::KwFor => { cur = 2; has_for = true; continue; }
                Tok::KwWhile => { cur = 3; has_while = true; continue; }
                Tok::KwNext => { cur = 4; has_next = true; continue; }
                Tok::Ident(w) if w.eq_ignore_ascii_case("record") => { cur = 5; has_rec = true; continue; }
                Tok::Ident(w) if w.eq_ignore_ascii_case("rest") => { cur = 6; has_rest = true; continue; }
                Tok::Ident(w) if w.eq_ignore_ascii_case("all") => { cur = 6; has_all = true; continue; }
                _ => {}
            }
        }
        match cur { 0 => first.push(t.clone()), 1 => to.push(t.clone()), 2 => cond.push(t.clone()), 3 => wh.push(t.clone()), 4 => nx.push(t.clone()), 5 => rec.push(t.clone()), _ => return Err(format!("line {}: unexpected tokens after REST/ALL in {}", n, kw.to_ascii_uppercase())) }
    }
    if (has_for && cond.is_empty()) || (has_while && wh.is_empty()) || (has_next && nx.is_empty()) || (has_rec && rec.is_empty()) { return Err(format!("line {}: {} clause without an expression", n, kw.to_ascii_uppercase())); }
    if (has_rec as u8) + (has_next as u8) + (has_rest as u8) + (has_all as u8) > 1 { return Err(format!("line {}: {}: only one of RECORD, NEXT, REST, ALL is accepted", n, kw.to_ascii_uppercase())); }
    if has_rec && has_while { return Err(format!("line {}: {}: RECORD with WHILE is not in this increment", n, kw.to_ascii_uppercase())); }
    let continue_kw = kw == "continue";
    if kw == "continue" {
        if toks.len() != 1 { return Err(format!("line {}: CONTINUE takes no arguments", n)); }
        let saved = LAST_LOCATE.with(|l| l.borrow().clone());
        match saved {
            None => return Err(format!("line {}: CONTINUE needs a LOCATE earlier in the same function (a locate condition kept across functions is not supported yet)", n)),
            Some((c, w, nxt)) => {
                if nxt == 1 { return Err(format!("line {}: CONTINUE after LOCATE ... NEXT is not in this increment", n)); }
                if nxt == 2 { return Err(format!("line {}: CONTINUE after LOCATE ... RECORD is not in this increment", n)); }
                let (cnt, deep_loc, _, shadow) = SCAN_ST.with(|c| c.borrow().clone());
                if cnt >= 2 && deep_loc { return Err(format!("line {}: CONTINUE with several LOCATE in one function is supported only when no LOCATE is inside an IF/DO WHILE/FOR block (Harbour continues the LOCATE executed last, this compiler the last one written)", n)); }
                if c.iter().chain(w.iter()).any(|t| matches!(t, Tok::Ident(id) if shadow.iter().any(|s| s.eq_ignore_ascii_case(id)))) { return Err(format!("line {}: CONTINUE: a variable of the LOCATE condition is redeclared as LOCAL after the LOCATE; the condition would bind to the new variable", n)); }
                if depth > 0 { SCAN_ST.with(|c| c.borrow_mut().2 = true); }
                cond = c; wh = w; has_for = true; has_while = !wh.is_empty();
            }
        }
    } else if kw == "locate" {
        if !has_for || has_to || !first.is_empty() { return Err(format!("line {}: LOCATE expects FOR <condition> and optional scope", n)); }
        let (cnt, _, cont_deep, _) = SCAN_ST.with(|c| c.borrow().clone());
        if cnt >= 1 && cont_deep && depth > 0 { return Err(format!("line {}: LOCATE inside a block after a CONTINUE inside a block, with an earlier LOCATE in the same function, is not supported (CONTINUE would have to follow the LOCATE executed last)", n)); }
    } else if kw == "count" {
        if !has_to || !first.is_empty() || tok_shape::scan_split_commas(&to).len() != 1 { return Err(format!("line {}: COUNT expects TO <variable>", n)); }
    } else if kw == "sum" {
        if !has_to || first.is_empty() { return Err(format!("line {}: SUM expects <expressions> TO <variables>", n)); }
    }
    let sums = if kw == "sum" { tok_shape::scan_split_commas(&first) } else { Vec::new() };
    let tgts = if kw == "sum" || kw == "count" { tok_shape::scan_split_commas(&to) } else { Vec::new() };
    if kw == "sum" && (sums.len() != tgts.len() || sums.iter().any(|x| x.is_empty()) || tgts.iter().any(|x| x.is_empty())) { return Err(format!("line {}: SUM needs as many variables as expressions", n)); }
    for t in &tgts { scan_line::scan_line(&mut lines, n, &[X(t), S(":= 0")])?; }
    let from_top = !continue_kw && (has_all || !(has_rest || has_next || has_while || has_rec));
    if continue_kw { scan_line::scan_line(&mut lines, n, &[S("SKIP")])?; }
    if from_top { scan_line::scan_line(&mut lines, n, &[S("GO TOP")])?; }
    let body = |lines: &mut Vec<(usize, Vec<Tok>)>| -> Result<(), String> {
        if kw == "count" { scan_line::scan_line(lines, n, &[X(&tgts[0]), S(":="), X(&tgts[0]), S("+ 1")])?; }
        else if kw == "sum" { for (t, e) in tgts.iter().zip(sums.iter()) { scan_line::scan_line(lines, n, &[X(t), S(":="), X(t), S("+ ("), X(e), S(")")])?; } }
        else { scan_line::scan_line(lines, n, &[S(&format!("{} := .T.", fv))])?; scan_line::scan_line(lines, n, &[S("EXIT")])?; }
        Ok(())
    };
    let locating = kw == "locate" || continue_kw;
    if locating { scan_line::scan_line(&mut lines, n, &[S(&format!("LOCAL {} := .F.", fv))])?; }
    if has_rec {
        scan_line::scan_line(&mut lines, n, &[S("GO"), X(&rec)])?;
        if locating {
            // LOCATE ... RECORD n: test record n once; EXIT needs an enclosing loop (D7b).
            scan_line::scan_line(&mut lines, n, &[S("DO WHILE .T.")])?;
            scan_line::scan_line(&mut lines, n, &[S("IF ("), X(&cond), S(")")])?;
            body(&mut lines)?;
            scan_line::scan_line(&mut lines, n, &[S("ENDIF")])?;
            scan_line::scan_line(&mut lines, n, &[S("EXIT")])?;
            scan_line::scan_line(&mut lines, n, &[S("ENDDO")])?;
        } else {
            if has_for { scan_line::scan_line(&mut lines, n, &[S("IF ("), X(&cond), S(")")])?; }
            body(&mut lines)?;
            if has_for { scan_line::scan_line(&mut lines, n, &[S("ENDIF")])?; }
        }
    } else {
        if has_next { scan_line::scan_line(&mut lines, n, &[S(&format!("LOCAL {} := 0", iv))])?; }
        let mut head: Vec<ScanPiece> = Vec::new();
        let nxs = format!("{} < (", iv);
        if has_next { head.push(S(&nxs)); head.push(X(&nx)); head.push(S(") .AND. !Eof()")); } else { head.push(S("!Eof()")); }
        if has_while { head.push(S(" .AND. (")); head.push(X(&wh)); head.push(S(")")); }
        let mut dw: Vec<ScanPiece> = vec![S("DO WHILE")]; dw.extend(head);
        scan_line::scan_line(&mut lines, n, &dw)?;
        if has_for { scan_line::scan_line(&mut lines, n, &[S("IF ("), X(&cond), S(")")])?; }
        body(&mut lines)?;
        if has_for { scan_line::scan_line(&mut lines, n, &[S("ENDIF")])?; }
        if has_next {
            scan_line::scan_line(&mut lines, n, &[S(&format!("{} := {} + 1", iv, iv))])?;
            scan_line::scan_line(&mut lines, n, &[S(&format!("IF {} < (", iv)), X(&nx), S(")")])?;
            scan_line::scan_line(&mut lines, n, &[S("SKIP")])?;
            scan_line::scan_line(&mut lines, n, &[S("ENDIF")])?;
        } else { scan_line::scan_line(&mut lines, n, &[S("SKIP")])?; }
        scan_line::scan_line(&mut lines, n, &[S("ENDDO")])?;
    }
    if locating {
        scan_line::scan_line(&mut lines, n, &[S(&format!("dbsetfound({})", fv))])?;
        if kw == "locate" {
            LAST_LOCATE.with(|l| *l.borrow_mut() = Some((cond.clone(), wh.clone(), if has_next { 1 } else if has_rec { 2 } else { 0 })));
            SCAN_ST.with(|c| { let mut c = c.borrow_mut(); c.0 += 1; if depth > 0 { c.1 = true; } c.3.clear(); });
        }
    }
    Ok(lines)
}
