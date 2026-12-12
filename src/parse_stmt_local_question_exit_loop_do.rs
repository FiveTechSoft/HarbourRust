// parse_stmt_local_question_exit_loop_do, extracted
// from hbc.rs in round 240 (2026-12-11). Split of
// src/hbc.rs, same method as rounds 14-239: the code
// moved verbatim, modulo a uniform four-space dedent
// of all 217 lines (the match sits inside the
// parse_stmts while loop, so it is one level shallower
// here); the span has no blank lines. It carries no
// multiline-string continuations (every line indents
// at least twelve spaces and a string scan finds no
// odd-quote line), so the dedent cannot touch string
// content. The inverse check in move240.py re-indents
// and compares 0 lines different, before writing
// hbc.rs. Second arm extraction from parse_stmts, the
// statement parser: the KwLocal, Question, QuestionQ,
// KwExit, KwLoop and guarded Ident "do" arms (six
// match arms, one guard), the cluster right after the
// round-239 control-flow cluster. Two replacement arms
// preserve match order and the guard exactly: a single
// or-pattern arm where KwLocal stood dispatches the
// five unguarded tokens (they were consecutive arms
// with no intervening guard, so consolidating them
// changes no match), and a second arm in the do arm's
// own position reproduces its Ident(id) guard
// verbatim before dispatching to the same fn -- an
// or-pattern mixing the guarded Ident binding with the
// unguarded tokens would apply the guard to the whole
// arm, so it is not used. The span carries 17 return
// statements, all of them return Err, no break and one
// continue: that continue targets the parse_stmts
// while loop (DO CASE finishing, after extending out
// with the folded arms) and becomes return Ok(()) here,
// which is equivalent because nothing follows the match
// inside that loop, so falling out of the replacement
// arm reaches the next iteration exactly as continue
// did. That token is the only rewritten token in the
// span; the inverse check un-rewrites it. The Err
// returns are equivalent because both replacement arms
// propagate this fn's Result with the question
// operator, so the same Err leaves parse_stmts either
// way. Free locals crossing the splice are the
// parse_stmts parameters lines/i/out/depth plus the
// per-line n (Copy) and toks (the current line's
// &Vec<Tok>, borrowed from lines, kept as &Vec to match
// the round-239 dispatcher signature; lines and toks
// are shared borrows, i and out mutable). KwLocal
// parses the comma-separated declaration list (NIL
// slots, bracket-group array declarations via
// INTERNAL_DECL_ARRAY, initializers; it shadows depth
// with its own nesting counter, verbatim, and records
// each name in SCAN_ST). Question and QuestionQ parse
// the ? / ?? print item lists (bare ? is a blank line,
// bare ?? prints nothing). KwExit and KwLoop reject an
// expression and push their statements. The do arm
// parses DO WHILE (recursing to ENDDO), DO CASE /
// CASE / OTHERWISE / ENDCASE-or-END folded into nested
// IFs, and DO name [WITH args] as a bare call.
// FREE NAMES: types Expr, Stmt, Tok; fns check_ident,
// check_global_ident, parse_expr_tokens, parse_stmts;
// module tok_shape; constant INTERNAL_DECL_ARRAY;
// thread-local SCAN_ST. All resolve via super::.
// Closures capture only arm parameters and locals (the
// SCAN_ST closure captures the declared id by
// reference). All six dispatcher parameters are used,
// so no underscore prefixes.
// The extracted match closes with a wildcard
// unreachable arm (round-226 precedent): the six arms
// were exhaustive only together with the rest of the
// parse_stmts match, and the two replacement arms
// dispatch exactly those tokens (the do guard checked
// in both places, so no other Ident reaches here).
// NAME SHARING: module and fn share the name, so the
// replacement arms qualify to the module path
// (round-200 precedent).

use super::{
    check_global_ident, check_ident, parse_expr_tokens,
    parse_stmts, tok_shape, Expr, Stmt, Tok,
    INTERNAL_DECL_ARRAY, SCAN_ST,
};

pub(crate) fn parse_stmt_local_question_exit_loop_do(lines: &[(usize, Vec<Tok>)], i: &mut usize, out: &mut Vec<Stmt>, depth: usize, n: usize, toks: &Vec<Tok>) -> Result<(), String> {
    match toks[0].clone() {
        Tok::KwLocal => {
            // Harbour: `local name [:= expr] [, name [:= expr] ...]`.
            // Without an initializer the variable starts NIL (hk239:
            // prints NIL, ValType "U"); a NIL slot is Dyn, so the
            // usual Dyn rules apply to what it can later receive.
            if toks.len() < 2 {
                return Err(format!("line {}: expected `local name [:= expr] [, ...]`", n));
            }
            let rest = &toks[1..];
            let mut depth = 0i32;
            let mut start = 0usize;
            let mut spans: Vec<&[Tok]> = Vec::new();
            for (k, t) in rest.iter().enumerate() {
                match t {
                    Tok::LParen | Tok::LBracket | Tok::LBrace => depth += 1,
                    Tok::RParen | Tok::RBracket | Tok::RBrace => depth -= 1,
                    Tok::Comma if depth == 0 => { spans.push(&rest[start..k]); start = k + 1; }
                    _ => {}
                }
            }
            spans.push(&rest[start..]);
            for it in spans {
                let id = match it.first() {
                    Some(Tok::Ident(id)) => { check_ident(id, n)?; id.clone() }
                    t => return Err(format!("line {}: expected identifier, got {:?}", n, t)),
                };
                SCAN_ST.with(|c| c.borrow_mut().3.push(id.clone()));
                if it.len() == 1 {
                    out.push(Stmt::Local(n, id, Expr::Nil));
                } else if it.get(1)==Some(&Tok::LBracket) {
                    let mut dims = Vec::new();
                    let mut group = 1;
                    // Keep the existing dimension-expression grammar. A
                    // closing bracket may now start another dimension group.
                    while group < it.len() {
                        if it[group] != Tok::LBracket {
                            return Err(format!("line {}: LOCAL array dimensions must use bracket groups without an initializer", n));
                        }
                        let mut start = group + 1;
                        let mut k = start;
                        let mut depth = 0i32;
                        loop {
                            match it.get(k) {
                                Some(Tok::RBracket) if depth == 0 => {
                                    dims.push(parse_expr_tokens(it[start..k].to_vec(), n)?);
                                    group = k + 1;
                                    break;
                                }
                                Some(Tok::LBracket | Tok::RBracket | Tok::Assign) | None => {
                                    return Err(format!("line {}: invalid LOCAL array dimension group or initializer", n));
                                }
                                Some(Tok::LParen | Tok::LBrace) => depth += 1,
                                Some(Tok::RParen | Tok::RBrace) => depth -= 1,
                                Some(Tok::Comma) if depth == 0 => {
                                    dims.push(parse_expr_tokens(it[start..k].to_vec(), n)?);
                                    start = k + 1;
                                }
                                _ => {}
                            }
                            k += 1;
                        }
                    }
                    out.push(Stmt::Local(n,id,Expr::Call(INTERNAL_DECL_ARRAY.into(),dims)));
                } else if it.len() >= 3 && it[1] == Tok::Assign {
                    let e = parse_expr_tokens(it[2..].to_vec(), n)?;
                    out.push(Stmt::Local(n, id, e));
                } else {
                    return Err(format!("line {}: expected `local name [:= expr]`", n));
                }
            }
            *i += 1;
        }
        Tok::Question => {
            // Harbour `?`: bare prints a blank line; otherwise a
            // comma-separated expression list (probes b51/b57).
            let rest = &toks[1..];
            let mut exprs = Vec::new();
            if !rest.is_empty() {
                let mut depth = 0i32;
                let mut start = 0usize;
                for (k, t) in rest.iter().enumerate() {
                    match t {
                        Tok::LParen | Tok::LBracket => depth += 1,
                        Tok::RParen | Tok::RBracket => depth -= 1,
                        Tok::Comma if depth == 0 => {
                            exprs.push(parse_expr_tokens(rest[start..k].to_vec(), n)?);
                            start = k + 1;
                        }
                        _ => {}
                    }
                }
                exprs.push(parse_expr_tokens(rest[start..].to_vec(), n)?);
            }
            out.push(Stmt::Print(n, exprs, false));
            *i += 1;
        }
        Tok::QuestionQ => {
            // Harbour `??`: same QOut item list as `?` but WITHOUT
            // the leading newline (hk274-hk276); bare `??` prints
            // nothing at all.
            let rest = &toks[1..];
            let mut exprs = Vec::new();
            if !rest.is_empty() {
                let mut depth = 0i32;
                let mut start = 0usize;
                for (k, t) in rest.iter().enumerate() {
                    match t {
                        Tok::LParen | Tok::LBracket => depth += 1,
                        Tok::RParen | Tok::RBracket => depth -= 1,
                        Tok::Comma if depth == 0 => {
                            exprs.push(parse_expr_tokens(rest[start..k].to_vec(), n)?);
                            start = k + 1;
                        }
                        _ => {}
                    }
                }
                exprs.push(parse_expr_tokens(rest[start..].to_vec(), n)?);
            }
            out.push(Stmt::Print(n, exprs, true));
            *i += 1;
        }
        Tok::KwExit => {
            if toks.len() != 1 {
                return Err(format!("line {}: `exit` takes no expression", n));
            }
            out.push(Stmt::Exit(n));
            *i += 1;
        }
        Tok::KwLoop => {
            if toks.len() != 1 {
                return Err(format!("line {}: `loop` takes no expression", n));
            }
            out.push(Stmt::Loop(n));
            *i += 1;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("do") => {
            // Harbour command forms (oracle hk244): `DO WHILE <cond>`
            // is the plain `while` loop (same ENDDO); `DO name` and
            // `DO name WITH arg, ...` run the call for its effect
            // (the bare-call statement of hk216 with command sugar).
            if toks.len() >= 2 && toks[1] == Tok::KwWhile {
                if toks.len() < 3 {
                    return Err(format!("line {}: expected `do while <expr>`", n));
                }
                let cond = parse_expr_tokens(toks[2..].to_vec(), n)?;
                *i += 1;
                let mut body = Vec::new();
                parse_stmts(lines, i, &mut body, depth + 1)?;
                if *i >= lines.len() || !tok_shape::closes_block(&lines[*i].1[0], &Tok::KwEnddo) {
                    return Err(format!("line {}: `do while` without `enddo`", n));
                }
                if lines[*i].1.len() != 1 {
                    return Err(format!("line {}: `enddo` takes no expression", lines[*i].0));
                }
                *i += 1;
                out.push(Stmt::While(n, cond, body));
            } else if toks.len() >= 2 {
                let fname = match &toks[1] {
                    Tok::Ident(f) => f.clone(),
                    t => return Err(format!("line {}: expected `do while` or `do name [WITH args]`, got {:?}", n, t)),
                };
                if fname.eq_ignore_ascii_case("case") {
                    // DO CASE (oracles hk374-hk376): the FIRST matching
                    // CASE runs, then control continues past ENDCASE -
                    // no fall-through; OTHERWISE runs when nothing
                    // matched (hk374/hk375); a bare `end` also closes
                    // (hk375); nothing runs when no CASE matches and
                    // there is no OTHERWISE (hk375); nesting works
                    // (hk376). Desugars to the nested-IF shape ELSEIF
                    // already uses (63zg) - no checker/codegen change.
                    if toks.len() != 2 {
                        return Err(format!("line {}: `do case` takes no expression", n));
                    }
                    *i += 1;
                    let mut arms: Vec<(usize, Expr, Vec<Stmt>)> = Vec::new();
                    while *i < lines.len() && matches!(&lines[*i].1[0], Tok::Ident(id) if id.eq_ignore_ascii_case("case")) {
                        let cn = lines[*i].0;
                        if lines[*i].1.len() < 2 {
                            return Err(format!("line {}: `case` takes a condition", cn));
                        }
                        let cc = parse_expr_tokens(lines[*i].1[1..].to_vec(), cn)?;
                        *i += 1;
                        let mut cbody = Vec::new();
                        parse_stmts(lines, i, &mut cbody, depth + 1)?;
                        arms.push((cn, cc, cbody));
                    }
                    let mut else_stmts: Vec<Stmt> = Vec::new();
                    if *i < lines.len() && matches!(&lines[*i].1[0], Tok::Ident(id) if id.eq_ignore_ascii_case("otherwise")) {
                        if lines[*i].1.len() != 1 {
                            return Err(format!("line {}: `otherwise` takes no expression", lines[*i].0));
                        }
                        *i += 1;
                        parse_stmts(lines, i, &mut else_stmts, depth + 1)?;
                    }
                    if *i >= lines.len() || !matches!(&lines[*i].1[0], Tok::Ident(id) if id.eq_ignore_ascii_case("endcase") || id.eq_ignore_ascii_case("end")) {
                        return Err(format!("line {}: `do case` without `endcase`", n));
                    }
                    if lines[*i].1.len() != 1 {
                        return Err(format!("line {}: `endcase` takes no expression", lines[*i].0));
                    }
                    *i += 1;
                    for (cn, cc, cbody) in arms.into_iter().rev() {
                        else_stmts = vec![Stmt::If(cn, cc, cbody, else_stmts)];
                    }
                    out.extend(else_stmts);
                    return Ok(());
                }
                check_global_ident(&fname, n)?;
                let args: Vec<Expr> = if toks.len() == 2 {
                    Vec::new()
                } else if toks.len() >= 4 && matches!(&toks[2], Tok::Ident(w) if w.eq_ignore_ascii_case("with")) {
                    let rest = &toks[3..];
                    let mut d = 0i32;
                    let mut start = 0usize;
                    let mut spans: Vec<&[Tok]> = Vec::new();
                    for (k, t) in rest.iter().enumerate() {
                        match t {
                            Tok::LParen | Tok::LBracket | Tok::LBrace => d += 1,
                            Tok::RParen | Tok::RBracket | Tok::RBrace => d -= 1,
                            Tok::Comma if d == 0 => { spans.push(&rest[start..k]); start = k + 1; }
                            _ => {}
                        }
                    }
                    spans.push(&rest[start..]);
                    let mut v = Vec::new();
                    for sp in spans {
                        v.push(parse_expr_tokens(sp.to_vec(), n)?);
                    }
                    v
                } else {
                    return Err(format!("line {}: expected `do {} [WITH arg, ...]`", n, fname));
                };
                out.push(Stmt::CallStmt(n, Expr::Call(fname, args)));
                *i += 1;
            } else {
                return Err(format!("line {}: expected `do while` or `do name [WITH args]`", n));
            }
        }
        _ => unreachable!("parse_stmt_local_question_exit_loop_do: only KwLocal/Question/QuestionQ/KwExit/KwLoop/do reach here"),
    }
    Ok(())
}
