// parse_stmt_set_bracket, extracted from hbc.rs
// in round 246 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-245: the code moved verbatim,
// modulo a uniform sixteen-space dedent (both blocks sat
// inside the generic Ident arm of the parse_stmts match
// inside its while loop, four levels shallower here);
// neither span has blank lines or multiline-string
// continuations (every line indents at least twenty
// spaces and a string scan finds no odd-quote line), so
// the dedent cannot touch string content. The inverse
// check in move246.py re-indents, un-rewrites the
// rewritten continue tokens and compares 0 lines
// different in both spans, before writing hbc.rs.
// Re-measured after round 245: parse_stmts 962 lines,
// generic Ident arm 747 -- terminators (12), altd (8),
// quit (11), cls (8), SET (169 with condition and
// closing brace), bracket assignment (192), the
// mutating-builtin dispatch (round 245), colon send
// (46), QOut (30), AEval (118), bare call (52) and the
// inc/dec/op=/assign tail (95). The two contiguous
// SET + bracket-assignment blocks (361 lines together)
// are the clean tramo. DESIGN: two dispatches, not one
// combined fn -- each condition line and closing brace
// stays verbatim in the caller in its original position
// and order (SET first, bracket second, between cls and
// the mutating-builtin dispatch), each caller block
// gains only its dispatch plus its own continue, so
// statement-form order and fall-through when a condition
// fails are unchanged by construction; a single fn
// holding both conditions would have needed a handled/
// not-handled signal to preserve the fall-through to
// the colon-send block. parse_stmt_set desugars the SET
// command forms (DEFAULT/PATH, TALK/ECHO, DECIMALS,
// DELETED, FIXED, DATE [FORMAT], EPOCH, CENTURY and the
// UI switches WRAP/SCOREBOARD/CONFIRM/DELIMITERS/BELL/
// INTENSITY/ESCAPE/CURSOR, everything else rejected);
// parse_stmt_bracket_assign desugars a[i] := v with
// literal inc/dec, op=, comma form a[i,j..] (2-4
// levels), nested a[i][j].. (2-4 levels) and the
// chained ArrSet form.
// Audit: SET 10 return statements, all return Err;
// bracket 9, all return Err (propagated by ? at the
// dispatch sites, same Err leaves parse_stmts). SET 0
// break; bracket 7 break, each inside its own bracket
// scans / chained-target while, moved verbatim. SET 11
// continues (9 standalone after *i += 1;, 2 inline
// *i+=1;continue;) and bracket 8 (7 standalone, 1
// inline), every one after the *i advance and targeting
// the parse_stmts while loop, becoming return Ok(());
// -- equivalent because the caller continues the loop
// right after the dispatch returns Ok and nothing else
// follows inside either if-block. Those 19 tokens are
// the only rewritten tokens; braces 53/53 and 56/56.
// Every SET path ends in a return (final return Err is
// its last statement) and every bracket path in a
// return (final rewritten continue last), so neither
// fn needs a trailing Ok(()). Free locals: SET uses
// neither id nor the outer depth nor lines, so it
// takes only toks, n, i, out; bracket takes id by
// value (the span moves it into ArrSet/ArrSet2/3/4,
// and the caller continues right after the dispatch,
// so the conditional move leaves later arm code
// reachable only unmoved), toks, n, i, out; its depth
// is its own bracket counter shadowing the outer one.
// Thread-locals touched: FILE_PATH_LINE and
// SET_CONSOLE_LINE in the SET span, via super:: (same
// statics, no state change). Closures capture only
// their parameters / borrowed words/name bindings
// inside the spans. FREE NAMES: types Expr, Stmt, Tok;
// fns check_ident, parse_expr_tokens; thread-locals
// FILE_PATH_LINE, SET_CONSOLE_LINE. All via super::.

use super::{check_ident, parse_expr_tokens, Expr, Stmt, Tok, FILE_PATH_LINE, SET_CONSOLE_LINE};

pub(crate) fn parse_stmt_set(toks: &Vec<Tok>, n: usize, i: &mut usize, out: &mut Vec<Stmt>) -> Result<(), String> {
    if matches!(toks.get(1),Some(Tok::Ident(v)) if v.eq_ignore_ascii_case("default") || v.eq_ignore_ascii_case("path")) {
        let name=if matches!(&toks[1],Tok::Ident(v) if v.eq_ignore_ascii_case("default")){"hrfile_setdefault"}else{"hrfile_setpath"};
        let start=if matches!(toks.get(2),Some(Tok::KwTo)) {3}else{2};
        let value=match &toks[start..] {
            []=>Expr::Str(String::new()),
            [Tok::Ident(v)]=>Expr::Str(v.clone()),
            rest=>parse_expr_tokens(rest.to_vec(),n)?,
        };
        FILE_PATH_LINE.with(|v|v.set(Some(n)));
        out.push(Stmt::CallStmt(n,Expr::Call(name.to_string(),vec![value])));
        *i+=1;return Ok(());
    }
    if matches!(toks.get(1),Some(Tok::Ident(name)) if name.eq_ignore_ascii_case("talk") || name.eq_ignore_ascii_case("echo")) {
        if toks.len()!=3 || !matches!(toks.get(2),Some(Tok::Ident(value)) if value.eq_ignore_ascii_case("on") || value.eq_ignore_ascii_case("off")) {
            return Err(format!("line {}: SET TALK/ECHO require exactly ON or OFF in this increment",n));
        }
        // No observable effect in measured console-only programs.
        // Reject mixed DBF programs after all functions are checked:
        // TALK feedback for that subsystem is not implemented here.
        SET_CONSOLE_LINE.with(|v|if v.get().is_none(){v.set(Some(n));});
        *i += 1;
        return Ok(());
    }
    // Clean-room Round increment: the spec's display sections
    // use SET DECIMALS TO <n> and SET FIXED ON/OFF. Measured
    // no-ops for this console output (hk295: `? 10/3` prints
    // 3.3333 even under SET DECIMALS TO 4; the oracle's own
    // expected outputs match the no-op behaviour).
    if matches!(toks.get(1), Some(Tok::Ident(name)) if name.eq_ignore_ascii_case("decimals")) {
        if toks.len() == 4
            && matches!(toks.get(2), Some(Tok::KwTo))
            && matches!(toks.get(3), Some(Tok::Int(_))) {
            // Clean-room Round increment: division result dec
            // IS the runtime SET DECIMALS value (oracle
            // O_2059/O_2107/O_2131: 1/3 prints 0 / 0.33333 /
            // 0.3333333333 under SET DECIMALS TO 0/5/10), so
            // the statement lowers to a runtime store.
            let v = match &toks[3] { Tok::Int(v) => v.clone(), _ => unreachable!() };
            out.push(Stmt::CallStmt(n, Expr::Call("hbc_set_decimals".to_string(), vec![Expr::Int(v)])));
            *i += 1;
            return Ok(());
        }
        return Err(format!("line {}: SET DECIMALS requires TO <integer> in this increment", n));
    }
    if matches!(toks.get(1), Some(Tok::Ident(name)) if name.eq_ignore_ascii_case("deleted")) {
        if toks.len() == 3
            && matches!(toks.get(2), Some(Tok::Ident(v)) if v.eq_ignore_ascii_case("on") || v.eq_ignore_ascii_case("off")) {
            let on=matches!(toks.get(2),Some(Tok::Ident(v))if v.eq_ignore_ascii_case("on"));
            out.push(Stmt::CallStmt(n,Expr::Call("hbc_set_deleted".into(),vec![Expr::Log(on)])));
            *i += 1;
            return Ok(());
        }
        return Err(format!("line {}: SET DELETED requires ON or OFF in this increment", n));
    }
    if matches!(toks.get(1), Some(Tok::Ident(name)) if name.eq_ignore_ascii_case("fixed")) {
        if toks.len() == 3
            && matches!(toks.get(2), Some(Tok::Ident(v)) if v.eq_ignore_ascii_case("on") || v.eq_ignore_ascii_case("off")) {
            let on=matches!(toks.get(2),Some(Tok::Ident(v))if v.eq_ignore_ascii_case("on"));
            out.push(Stmt::CallStmt(n,Expr::Call("hbc_set_fixed".into(),vec![Expr::Log(on)])));
            *i += 1;
            return Ok(());
        }
        return Err(format!("line {}: SET FIXED requires ON or OFF in this increment", n));
    }
    if matches!(toks.get(1), Some(Tok::Ident(name)) if name.eq_ignore_ascii_case("date")) {
        // Command spelling uses the same checked mask path as
        // Set(4, value). Keep expression/type/profile limits there.
        if matches!(toks.get(2), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("format")) {
            let start=if toks.get(3)==Some(&Tok::KwTo){4}else{3};
            let value=parse_expr_tokens(toks[start..].to_vec(),n)?;
            out.push(Stmt::CallStmt(n,Expr::Call("set".to_string(),vec![Expr::Int("4".to_string()),value])));
            *i+=1;return Ok(());
        }
        // SET DATE [TO] <format>: the runtime date render
        // state (runtime/hrdate.c). Oracle-fitted table
        // (Harbour 3.2, native Windows): AMERICAN MM/DD/YY,
        // ANSI YYYY.MM.DD, BRITISH/FRENCH DD/MM/YY, GERMAN
        // DD.MM.YY, ITALIAN DD-MM-YY, USA MM-DD-YY,
        // JAPANESE YYYY/MM/DD.
        let wi = if matches!(toks.get(2), Some(Tok::KwTo)) { 3usize } else { 2usize };
        if toks.len() != wi + 1 {
            return Err(format!("line {}: SET DATE [TO] <format> takes one format word in this increment", n));
        }
        let words = ["american","ansi","british","german","italian","usa","japanese","french"];
        let fmt = match toks.get(wi) {
            Some(Tok::Ident(w)) => words.iter().position(|f| w.eq_ignore_ascii_case(f)),
            _ => None,
        };
        match fmt {
            // FRENCH shares the BRITISH row (DD/MM/YY).
            Some(f) => {
                let f = if f == 7 { 2 } else { f };
                out.push(Stmt::CallStmt(n, Expr::Call("hbc_set_datefmt".to_string(), vec![Expr::Int(f.to_string())])));
                *i += 1;
                return Ok(());
            }
            None => return Err(format!("line {}: SET DATE needs AMERICAN, ANSI, BRITISH, FRENCH, GERMAN, ITALIAN, USA or JAPANESE in this increment", n)),
        }
    }
    if matches!(toks.get(1), Some(Tok::Ident(name)) if name.eq_ignore_ascii_case("epoch")) {
        // SET EPOCH TO <year>: the pivot of the 2-digit year
        // rule in CTOD (see hbc_ctod). Integer literal 0..9999
        // only; the rule is a hypothesis, not oracle measured
        // (tests/setdate-bb/README.md).
        let wi = if matches!(toks.get(2), Some(Tok::KwTo)) { 3usize } else { 2usize };
        if toks.len() == wi + 1 {
            if let Some(Tok::Int(v)) = toks.get(wi) {
                match v.parse::<i64>() {
                    Ok(y) if (0..=9999).contains(&y) => {
                        out.push(Stmt::CallStmt(n, Expr::Call("hbc_set_epoch".to_string(), vec![Expr::Int(y.to_string())])));
                        *i += 1;
                        return Ok(());
                    }
                    _ => return Err(format!("line {}: SET EPOCH TO needs an integer literal between 0 and 9999 in this increment", n)),
                }
            }
        }
        return Err(format!("line {}: SET EPOCH TO needs an integer literal between 0 and 9999 in this increment", n));
    }
    if matches!(toks.get(1), Some(Tok::Ident(name)) if name.eq_ignore_ascii_case("century")) {
        // SET CENTURY ON/OFF: the 4-vs-2-digit year of the
        // date render state (hrdate.c). The TO <year>
        // ROLLOVER form is unmeasured.
        match toks.get(2) {
            Some(Tok::Ident(v)) if v.eq_ignore_ascii_case("on") => {
                out.push(Stmt::CallStmt(n, Expr::Call("hbc_set_century".to_string(), vec![Expr::Int("1".to_string())])));
                *i += 1;
                return Ok(());
            }
            Some(Tok::Ident(v)) if v.eq_ignore_ascii_case("off") => {
                out.push(Stmt::CallStmt(n, Expr::Call("hbc_set_century".to_string(), vec![Expr::Int("0".to_string())])));
                *i += 1;
                return Ok(());
            }
            _ => return Err(format!("line {}: SET CENTURY requires ON or OFF in this increment (the TO <year> ROLLOVER form is unmeasured)", n)),
        }
    }
    if let Some(Tok::Ident(name)) = toks.get(1) {
        // SET WRAP/SCOREBOARD/CONFIRM/DELIMITERS/BELL/INTENSITY/ESCAPE/CURSOR ON|OFF:
        // user-interface switches whose only readers (Set(), the menu, GET and
        // cursor functions) are all rejected by this compiler, and which write
        // nothing to the gtstd stream (oracle probes sv1..sv8, tests/set1). Any
        // other operand shape (a variable, a macro, TO) stays rejected below.
        const UI: [&str; 8] = ["wrap", "scoreboard", "confirm", "delimiters", "bell", "intensity", "escape", "cursor"];
        if toks.len() == 3 && UI.iter().any(|u| name.eq_ignore_ascii_case(u)) {
            if let Some(Tok::Ident(v)) = toks.get(2) {
                if v.eq_ignore_ascii_case("on") || v.eq_ignore_ascii_case("off") {
                    *i += 1;
                    return Ok(());
                }
            }
        }
    }
    // SET commands switch runtime state. Measured sweep
    // forms (63zk): SET PRINTER/DEVICE/ALTERNATE/MARGIN
    // belong to the output-routing subsystem (dev/longdev/
    // output), SET EXCLUSIVE to the RDD layer (rdd), SET
    // CENTURY to the date subsystem (say) - all parked
    // WITH their subsystems; a no-op accept would send
    // output to the wrong place silently. SET DECIMALS
    // stays fixed at the Harbour default 2 (oracle hk295:
    // 10/3 prints 3.3333 under `set decimals to 4`).
    // `Set(` with parens is the Set() FUNCTION call, not
    // a SET command - it falls through to the ordinary
    // call-statement path (dates2/dates3/directry/extend1/
    // say/vmasort were misclassified here before 63zk).
    return Err(format!("line {}: SET commands are not in this increment (measured forms: SET PRINTER/DEVICE/ALTERNATE/MARGIN belong to output routing, SET EXCLUSIVE to the RDD layer, SET CENTURY/DATEFORMAT to the date subsystem - each parked with its subsystem; SET DECIMALS is fixed at the Harbour default 2, oracle hk295)", n));
}

pub(crate) fn parse_stmt_bracket_assign(id: String, toks: &Vec<Tok>, n: usize, i: &mut usize, out: &mut Vec<Stmt>) -> Result<(), String> {
    // a[i] := v, a[i][j] := v or a[i,j] := v (probe m2: the
    // comma form is the same nested access in Harbour)
    check_ident(&id, n)?;
    let mut depth = 0i32;
    let mut rb = 0usize;
    let mut commas: Vec<usize> = Vec::new();
    for (p, t) in toks.iter().enumerate().skip(1) {
        match t {
            Tok::LBracket | Tok::LParen => depth += 1,
            Tok::RBracket | Tok::RParen => {
                depth -= 1;
                if depth == 0 { rb = p; break; }
            }
            Tok::Comma if depth == 1 => commas.push(p),
            _ => {}
        }
    }
    if rb == 0 {
        return Err(format!("line {}: expected `name[idx] := expr`", n));
    }
    // Statement-only literal index update: no duplicated
    // index effects and no expression-result semantics.
    if rb==3 && toks.len()==rb+2 && matches!(toks.get(2),Some(Tok::Int(_))) && matches!(toks.get(rb+1),Some(Tok::IncTok|Tok::DecTok)) {
        let ie=parse_expr_tokens(toks[2..rb].to_vec(),n)?;
        let op=if toks[rb+1]==Tok::IncTok {'+'}else{'-'};
        let rhs=Expr::Bin(op,Box::new(Expr::Index(id.clone(),Box::new(ie.clone()))),Box::new(Expr::Int("1".into())));
        out.push(Stmt::ArrSet(n,id,ie,rhs));*i+=1;return Ok(());
    }
    if commas.is_empty()
        && matches!(toks.get(rb + 1), Some(Tok::Plus | Tok::Minus | Tok::Star | Tok::Slash | Tok::Caret | Tok::Pct))
        && toks.get(rb + 2) == Some(&Tok::Eq)
    {
        // `a[i] op= e` as a statement (arrayidx family):
        // the same indexed compound assignment with its
        // value discarded, like a bare call statement
        // (hk216). `/=`, `^=`, `%=` keep their parked
        // error from the expression parser.
        let e = parse_expr_tokens(toks.clone(), n)?;
        out.push(Stmt::CallStmt(n, e));
        *i += 1;
        return Ok(());
    }
    if !commas.is_empty() {
        // a[i, j] := v, a[i, j, k] := v, a[i, j, k, l] := v
        // (probe m2 extended: the comma form is the same
        // nested access; 4-level write measured in hk104)
        if toks.len() <= rb + 1 || !matches!(toks[rb + 1], Tok::Assign | Tok::Eq) {
            return Err(format!("line {}: expected `name[idx, ...] := expr`", n));
        }
        if commas.len() > 3 {
            return Err(format!("line {}: more than four index levels are not in this increment", n));
        }
        let mut idxs: Vec<Expr> = Vec::new();
        let mut start = 2usize;
        for &c in &commas {
            idxs.push(parse_expr_tokens(toks[start..c].to_vec(), n)?);
            start = c + 1;
        }
        idxs.push(parse_expr_tokens(toks[start..rb].to_vec(), n)?);
        let e = parse_expr_tokens(toks[rb + 2..].to_vec(), n)?;
        let mut it = idxs.into_iter();
        let (i1, i2) = (it.next().unwrap(), it.next().unwrap());
        match (it.next(), it.next()) {
            (None, None) => out.push(Stmt::ArrSet2(n, id, i1, i2, e)),
            (Some(i3), None) => out.push(Stmt::ArrSet3(n, id, i1, i2, i3, e)),
            (Some(i3), Some(i4)) => out.push(Stmt::ArrSet4(n, id, i1, i2, i3, i4, e)),
            _ => unreachable!(),
        }
        *i += 1;
        return Ok(());
    }
    if toks.len() > rb + 1 && toks[rb + 1] == Tok::LBracket {
        // a[i][j] := v
        let mut depth2 = 0i32;
        let mut rb2 = 0usize;
        for (p, t) in toks.iter().enumerate().skip(rb + 1) {
            match t {
                Tok::LBracket | Tok::LParen => depth2 += 1,
                Tok::RBracket | Tok::RParen => {
                    depth2 -= 1;
                    if depth2 == 0 { rb2 = p; break; }
                }
                _ => {}
            }
        }
        if rb2 == 0 || toks.len() <= rb2 + 1 {
            return Err(format!("line {}: expected `name[idx][idx2] := expr`", n));
        }
        if toks[rb2 + 1] == Tok::LBracket {
            // a[i][j][k] := v
            let mut depth3 = 0i32;
            let mut rb3 = 0usize;
            for (p, t) in toks.iter().enumerate().skip(rb2 + 1) {
                match t {
                    Tok::LBracket | Tok::LParen => depth3 += 1,
                    Tok::RBracket | Tok::RParen => {
                        depth3 -= 1;
                        if depth3 == 0 { rb3 = p; break; }
                    }
                    _ => {}
                }
            }
            if rb3 == 0 || toks.len() <= rb3 + 1 {
                return Err(format!("line {}: expected `name[idx][idx2][idx3] := expr`", n));
            }
            if toks[rb3 + 1] == Tok::LBracket {
                // a[i][j][k][l] := v (hk107)
                let mut depth4 = 0i32;
                let mut rb4 = 0usize;
                for (p, t) in toks.iter().enumerate().skip(rb3 + 1) {
                    match t {
                        Tok::LBracket | Tok::LParen => depth4 += 1,
                        Tok::RBracket | Tok::RParen => {
                            depth4 -= 1;
                            if depth4 == 0 { rb4 = p; break; }
                        }
                        _ => {}
                    }
                }
                if rb4 == 0 || toks.len() <= rb4 + 1 || !matches!(toks[rb4 + 1], Tok::Assign | Tok::Eq) {
                    return Err(format!("line {}: expected `name[idx][idx2][idx3][idx4] := expr`", n));
                }
                let i1 = parse_expr_tokens(toks[2..rb].to_vec(), n)?;
                let i2 = parse_expr_tokens(toks[rb + 2..rb2].to_vec(), n)?;
                let i3 = parse_expr_tokens(toks[rb2 + 2..rb3].to_vec(), n)?;
                let i4 = parse_expr_tokens(toks[rb3 + 2..rb4].to_vec(), n)?;
                let e = parse_expr_tokens(toks[rb4 + 2..].to_vec(), n)?;
                out.push(Stmt::ArrSet4(n, id, i1, i2, i3, i4, e));
                *i += 1;
                return Ok(());
            }
            if !matches!(toks[rb3 + 1], Tok::Assign | Tok::Eq) {
                return Err(format!("line {}: expected `name[idx][idx2][idx3] := expr`", n));
            }
            let i1 = parse_expr_tokens(toks[2..rb].to_vec(), n)?;
            let i2 = parse_expr_tokens(toks[rb + 2..rb2].to_vec(), n)?;
            let i3 = parse_expr_tokens(toks[rb2 + 2..rb3].to_vec(), n)?;
            let e = parse_expr_tokens(toks[rb3 + 2..].to_vec(), n)?;
            out.push(Stmt::ArrSet3(n, id, i1, i2, i3, e));
            *i += 1;
            return Ok(());
        }
        if !matches!(toks[rb2 + 1], Tok::Assign | Tok::Eq) {
            return Err(format!("line {}: expected `name[idx][idx2] := expr`", n));
        }
        let i1 = parse_expr_tokens(toks[2..rb].to_vec(), n)?;
        let i2 = parse_expr_tokens(toks[rb + 2..rb2].to_vec(), n)?;
        let e = parse_expr_tokens(toks[rb2 + 2..].to_vec(), n)?;
        out.push(Stmt::ArrSet2(n, id, i1, i2, e));
        *i += 1;
        return Ok(());
    }
    if rb == 2 || toks.len() <= rb + 1 || !matches!(toks[rb + 1], Tok::Assign | Tok::Eq) {
        return Err(format!("line {}: expected `name[idx] := expr`", n));
    }
    let idx = parse_expr_tokens(toks[2..rb].to_vec(), n)?;
    // CHAIN-1: `a[i] := b[j] := ... := literal` (right-associative, one
    // element target per link, a bracket-free index, final value a
    // single literal token) stores the literal in the LAST target and
    // copies it leftwards; with a literal source there is nothing to
    // evaluate twice, so the order of the stores is unobservable.
    {
        let mut targets: Vec<(String, Vec<Tok>)> = vec![(id.clone(), toks[2..rb].to_vec())];
        let mut p = rb + 2;
        let mut chained = false;
        while p + 3 < toks.len() {
            let (Tok::Ident(nm), Tok::LBracket) = (&toks[p], &toks[p + 1]) else { break };
            let Some(off) = toks[p + 2..].iter().position(|t| matches!(t, Tok::RBracket | Tok::LBracket)) else { break };
            if !matches!(toks[p + 2 + off], Tok::RBracket) || !matches!(toks.get(p + 3 + off), Some(Tok::Assign | Tok::Eq)) { break; }
            targets.push((nm.clone(), toks[p + 2..p + 2 + off].to_vec()));
            p = p + 4 + off;
            chained = true;
        }
        if chained && p + 1 == toks.len() && matches!(toks[p], Tok::Int(_) | Tok::Str(_) | Tok::LogT | Tok::LogF) && targets.iter().all(|(_, t)| !t.is_empty()) {
            let lit = parse_expr_tokens(vec![toks[p].clone()], n)?;
            let mut prev: Option<(String, Expr)> = None;
            for (nm, it) in targets.iter().rev() {
                let ix = parse_expr_tokens(it.clone(), n)?;
                let val = match &prev { None => lit.clone(), Some((pn, pi)) => Expr::Index(pn.clone(), Box::new(pi.clone())) };
                out.push(Stmt::ArrSet(n, nm.clone(), ix.clone(), val));
                prev = Some((nm.clone(), ix));
            }
            *i += 1;
            return Ok(());
        }
    }
    let e = parse_expr_tokens(toks[rb + 2..].to_vec(), n)?;
    out.push(Stmt::ArrSet(n, id, idx, e));
    *i += 1;
    return Ok(());
}
