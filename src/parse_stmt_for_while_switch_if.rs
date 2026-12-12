// parse_stmt_for_while_switch_if, extracted from hbc.rs
// in round 239 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-238: the code moved verbatim,
// modulo a uniform four-space dedent of all 334 lines
// (the match sits inside the parse_stmts while loop, so
// it is one level shallower here); the span has no blank
// lines. It carries no multiline-string continuations
// (every line indents at least twelve spaces and a
// string scan finds no odd-quote line), so the dedent
// cannot touch string content. The inverse check in
// move239.py re-indents and compares 0 lines different,
// before writing hbc.rs. First arm extraction from
// parse_stmts, the statement parser: the KwFor, KwWhile,
// KwSwitch and KwIf arms (four match arms, no guards),
// the control-flow cluster at the head of the match. A
// single or-pattern replacement arm where KwFor stood;
// match order and exhaustiveness are preserved exactly
// (the parse_stmts match keeps its wildcard arm, but a
// handles guard would still be wrong here: these four
// tokens are matched unconditionally). The span carries
// 36 return statements, all of them return Err, 3 break
// and 3 continue: the breaks and one continue are
// internal to loops inside the arms (enumerate-variable
// scan, collection split, case-string fold, switch arm
// loop) and move unchanged; the other two continue
// statements target the parse_stmts while loop (the
// for-each path finishing, and the inline-IIF IF
// statement) and become return Ok(()) here, which is
// equivalent because nothing follows the match inside
// that loop, so falling out of the replacement arm
// reaches the next iteration exactly as continue did.
// Those two tokens are the only rewritten tokens in the
// span; the inverse check un-rewrites them. The Err
// returns are equivalent because the replacement arm
// propagates this fn's Result with the question
// operator, so the same Err leaves parse_stmts either
// way. Free locals crossing the splice are the
// parse_stmts parameters lines/i/out/depth plus the
// per-line n (Copy) and toks (the current line's
// &Vec<Tok>, borrowed from lines, kept as &Vec so the
// inline-IIF arm's toks.clone() stays verbatim; lines
// and toks are shared borrows, i and out mutable). KwFor parses
// FOR EACH (lockstep multi-variable, DESCEND, the
// hb_HKeys hidden-local path, writeback rewrite) and
// the counted FOR with literal or dynamic STEP, each
// recursing for the body and demanding NEXT. KwWhile
// recurses to ENDDO. KwSwitch collects CASE arms
// (integer/string literals, folded integer arithmetic,
// string joins and Chr folds, duplicate and
// otherwise-order checks) plus OTHERWISE, recursing per
// arm body. KwIf distinguishes the inline IIF statement
// and comma-sequence conditions from block IF, collects
// ELSEIF arms and folds them behind the ELSE body.
// FREE NAMES: types CaseLit, Expr, Stmt, Tok; fns
// check_ident, fold_case_array, fold_case_chr,
// fold_case_integer, foreach_assign_to_writeback,
// foreach_strarr_has_assign, is_builtin,
// parse_expr_tokens, parse_stmts; module tok_shape;
// thread-locals CASE_CHR_SITE, FOR_INLINE_BLOCKS. All
// resolve via super::. Closures capture only arm
// parameters and locals. All six dispatcher parameters
// are used, so no underscore prefixes.
// The extracted match closes with a wildcard
// unreachable arm (round-226 precedent): the four arms
// were exhaustive only together with the rest of the
// parse_stmts match, and the replacement arm dispatches
// exactly those four tokens.
// NAME SHARING: module and fn share the name, so the
// replacement arm qualifies to the module path
// (round-200 precedent).

use super::{
    check_ident, fold_case_array, fold_case_chr,
    fold_case_integer, foreach_assign_to_writeback,
    foreach_strarr_has_assign, is_builtin,
    parse_expr_tokens, parse_stmts, tok_shape, CaseLit,
    Expr, Stmt, Tok, CASE_CHR_SITE, FOR_INLINE_BLOCKS,
};

fn named_next(close: &[Tok]) -> bool {
    // NEXT's optional name is parsed but never evaluated by Harbour.
    // It need not name a declared local or the FOR that is closing.
    matches!(close, [Tok::KwNext,
        Tok::Ident(_) | Tok::KwFunction | Tok::KwLocal | Tok::KwReturn
        | Tok::KwIf | Tok::KwElseif | Tok::KwElse | Tok::KwEndif
        | Tok::KwWhile | Tok::KwEnddo | Tok::KwExit | Tok::KwLoop
        | Tok::KwPrivate | Tok::KwPublic | Tok::KwFor | Tok::KwTo
        | Tok::KwStep | Tok::KwNext | Tok::KwEach | Tok::KwIn
        | Tok::KwSwitch | Tok::KwEndswitch | Tok::KwCreate | Tok::KwClass
        | Tok::KwEndclass | Tok::KwMethod | Tok::KwData | Tok::KwInherit
        | Tok::KwConstructor | Tok::KwInit | Tok::KwSelfTok])
}

pub(crate) fn parse_stmt_for_while_switch_if(lines: &[(usize, Vec<Tok>)], i: &mut usize, out: &mut Vec<Stmt>, depth: usize, n: usize, toks: &Vec<Tok>) -> Result<(), String> {
    match toks[0].clone() {
        Tok::KwFor => {
            // `for each x in <collection>`: Harbour REQUIRES the EACH
            // keyword - `for x in a` is its E0030 syntax error
            // (oracle hk17). Iterates array elements and hash VALUES
            // (hk17/hk18/hk26).
            if toks.get(1) == Some(&Tok::KwEach) {
                // Harbour admits several enumerate variables over as
                // many collections (own probes m_*): the iteration is
                // lockstep over ONE shared index and stops at the
                // shortest collection; a count mismatch is its E0054.
                let mut vars = Vec::new();
                let mut vi = 2;
                loop {
                    match toks.get(vi) {
                        Some(Tok::Ident(id)) => { check_ident(id, n)?; vars.push(id.clone()); }
                        _ => return Err(format!("line {}: expected `for each <var> in <collection>`", n)),
                    }
                    if toks.get(vi + 1) == Some(&Tok::Comma) { vi += 2; } else { break; }
                }
                if toks.get(vi + 1) != Some(&Tok::KwIn) || toks.len() < vi + 3 {
                    return Err(format!("line {}: expected `for each <var> in <collection>`", n));
                }
                // Trailing DESCEND iterates last-to-first (own probe
                // fe_desc2, oracle-pinned: indices stay real, so
                // __enumisfirst/islast remain index-based).
                let mut ctoks = toks[vi + 2..].to_vec();
                let desc = matches!(ctoks.last(), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("descend"));
                if desc { ctoks.pop(); }
                // Split the collection list on top-level commas.
                let mut parts: Vec<Vec<Tok>> = Vec::new();
                let mut cur: Vec<Tok> = Vec::new();
                let mut cdepth = 0i32;
                for t in ctoks {
                    match t {
                        Tok::LParen | Tok::LBracket | Tok::LBrace => cdepth += 1,
                        Tok::RParen | Tok::RBracket | Tok::RBrace => cdepth -= 1,
                        Tok::Comma if cdepth == 0 => { parts.push(std::mem::take(&mut cur)); continue; }
                        _ => {}
                    }
                    cur.push(t);
                }
                parts.push(cur);
                if parts.iter().any(|p| p.is_empty()) {
                    return Err(format!("line {}: expected `for each <var> in <collection>`", n));
                }
                if vars.len() != parts.len() {
                    return Err(format!("line {}: incorrect number of enumerate variables (Harbour E0054: one variable per collection)", n));
                }
                let id = vars[0].clone();
                *i += 1;
                let mut body = Vec::new();
                parse_stmts(lines, i, &mut body, depth + 1)?;
                if *i >= lines.len() || !tok_shape::closes_block(&lines[*i].1[0], &Tok::KwNext) {
                    return Err(format!("line {}: `for each` without `next`", n));
                }
                let close = &lines[*i].1;
                if close.len() != 1 && !named_next(close) {
                    return Err(format!("line {}: `next` takes no expression (only one optional name)", n));
                }
                *i += 1;
                if vars.len() > 1 {
                    let mut colls = Vec::new();
                    for p in parts { colls.push(parse_expr_tokens(p, n)?); }
                    let mut body = body;
                    if colls.iter().all(|c| matches!(c, Expr::Var(_))) {
                        foreach_assign_to_writeback(&mut body, &vars);
                    }
                    out.push(Stmt::ForEachMulti(n, vars, colls, body, desc));
                } else {
                    let coll = parse_expr_tokens(parts.into_iter().next().unwrap(), n)?;
                    let mut body = body;
                    // HKEYS-3: `FOR EACH k IN hb_HKeys( h )` with a body that
                    // assigns: evaluate the keys once into a hidden local, so
                    // the loop runs as over a string-array variable.
                    let coll = if matches!(&coll, Expr::Call(cn, ca) if is_builtin(cn, "hb_hkeys") && ca.len() == 1) && foreach_strarr_has_assign(&body) {
                        let hn = format!("__fe#keys#{}", n);
                        out.push(Stmt::Local(n, hn.clone(), coll));
                        Expr::Var(hn)
                    } else { coll };
                    if matches!(coll, Expr::Var(_)) {
                        foreach_assign_to_writeback(&mut body, std::slice::from_ref(&id));
                    }
                    out.push(Stmt::ForEach(n, id, coll, body, desc));
                }
                return Ok(());
            }
            if toks.iter().any(|t| *t == Tok::KwIn) {
                return Err(format!("line {}: Harbour requires EACH here: `for each <var> in <collection>` (without EACH it is its E0030 syntax error, oracle hk17)", n));
            }
            // for i := <start> to <end> [step <n>]
            // Constant and measured dynamic i64 STEP paths share the loop AST.
            // Parsing first admits expressions already reduced to Int.
            // Do not use fold_int: its Seq rule ignores prefix effects.
            let id = match toks.get(1) {
                Some(Tok::Ident(id)) => { check_ident(id, n)?; id.clone() }
                _ => return Err(format!("line {}: expected `for i := <start> to <end> [step <n>]`", n)),
            };
            if toks.len() < 6 || toks[2] != Tok::Assign {
                return Err(format!("line {}: expected `for i := <start> to <end> [step <n>]`", n));
            }
            let to_pos = match toks[3..].iter().position(|t| *t == Tok::KwTo) {
                Some(p) => p + 3,
                None => return Err(format!("line {}: expected `for i := <start> to <end> [step <n>]`", n)),
            };
            let step_pos = toks[to_pos + 1..].iter().position(|t| *t == Tok::KwStep).map(|p| p + to_pos + 1);
            let end_slice_end = step_pos.unwrap_or(toks.len());
            if to_pos == 3 || end_slice_end == to_pos + 1 {
                return Err(format!("line {}: expected `for i := <start> to <end> [step <n>]`", n));
            }
            let start = parse_expr_tokens(toks[3..to_pos].to_vec(), n)?;
            let end = parse_expr_tokens(toks[to_pos + 1..end_slice_end].to_vec(), n)?;
            let step = match step_pos {
                None => Expr::Int("1".into()),
                Some(p) => {
                    let e=parse_expr_tokens(toks[p+1..].to_vec(),n)?;
                    match &e {
                        Expr::Int(v) => match v.parse::<i64>() {
                            Ok(s) if s!=0=>{},
                            Ok(_)=>return Err(format!("line {}: the `for` step must be a non-zero integer literal in this PoC",n)),
                            Err(_)=>return Err(format!("line {}: integer literal out of range (i64)",n)),
                        },
                        Expr::Var(_)=>{},
                        Expr::Call(_,aa) if aa.is_empty()=>{},
                        Expr::Call(id,aa) if is_builtin(id,"eval") && matches!(aa.as_slice(),[Expr::BlockLit(_,pp,bb)]if pp.is_empty() && bb.len()==1 && matches!(&bb[0],Expr::Call(_,args)if args.is_empty()))=>{},
                        _=>return Err(format!("line {}: dynamic FOR STEP supports only an integer variable or zero-argument function call",n)),
                    }
                    e
                }
            };
            *i += 1;
            let mut body = Vec::new();
            parse_stmts(lines, i, &mut body, depth + 1)?;
            if *i >= lines.len() || !tok_shape::closes_block(&lines[*i].1[0], &Tok::KwNext) {
                return Err(format!("line {}: `for` without `next`", n));
            }
            let close = &lines[*i].1;
            if close.len() != 1 && !named_next(close) {
                return Err(format!("line {}: `next` takes no expression (only one optional name)", n));
            }
            *i += 1;
            for e in [&start,&end,&step] {
                if let Expr::Call(name,args)=e {if is_builtin(name,"eval") {if let [Expr::BlockLit(bid,pp,bb)]=args.as_slice(){if pp.is_empty()&&matches!(bb.as_slice(),[Expr::Call(_,aa)]if aa.is_empty()){FOR_INLINE_BLOCKS.with(|v|v.borrow_mut().insert(*bid));}}}}
            }
            out.push(Stmt::For(n, id, start, end, step, body));
        }
        Tok::KwWhile => {
            if toks.len() < 2 {
                return Err(format!("line {}: expected `while <expr> <comparison> <expr>`", n));
            }
            let cond = parse_expr_tokens(toks[1..].to_vec(), n)?;
            *i += 1;
            let mut body = Vec::new();
            parse_stmts(lines, i, &mut body, depth + 1)?;
            if *i >= lines.len() || !tok_shape::closes_block(&lines[*i].1[0], &Tok::KwEnddo) {
                return Err(format!("line {}: `while` without `enddo`", n));
            }
            if lines[*i].1.len() != 1 {
                return Err(format!("line {}: `enddo` takes no expression", lines[*i].0));
            }
            *i += 1;
            out.push(Stmt::While(n, cond, body));
        }
        Tok::KwSwitch => {
            // SWITCH (oracle contract W1-W10): exact == comparisons,
            // fall-through between cases AND into OTHERWISE
            // (sw-fall / sw-str-trail-a/b), selector evaluated once.
            // CASE accepts integer/string literals, checked integer
            // arithmetic and pure joins of string literals. Other forms remain out
            // of scope; non-constant labels are E0055. Duplicates are
            // E0070 parity; OTHERWISE is unique. The checker restricts
            // a non-final OTHERWISE to a state-neutral native slice.
            if toks.len() < 2 {
                return Err(format!("line {}: expected `switch <expr>`", n));
            }
            let sel = parse_expr_tokens(toks[1..].to_vec(), n)?;
            *i += 1;
            let mut arms: Vec<(usize, CaseLit, Vec<Stmt>)> = Vec::new();
            let mut otherwise: Option<(usize, Vec<Stmt>)> = None;
            loop {
                if *i >= lines.len() {
                    return Err(format!("line {}: `switch` without `endswitch`", n));
                }
                let (ln, ref ltoks) = lines[*i];
                match &ltoks[0] {
                    Tok::Ident(id) if id.eq_ignore_ascii_case("case")
                        && !matches!(ltoks.get(1), Some(Tok::Assign) | Some(Tok::Eq)) => {
                        let cn = ln;
                        if otherwise.is_some() && !super::CURDIR_LINUX_NATIVE.with(|v| v.get()) {
                            return Err(super::switch_early_default_limit(cn));
                        }
                        let lit = match &ltoks[1..] {
                            [Tok::Int(v)] => CaseLit::Int(v.clone()),
                            [Tok::Str(s)] => CaseLit::Str(s.clone()),
                            extra => {
                                // Recognize this grammar without the runtime
                                // expression parser. Defer all ampersand-bearing
                                // joins: Harbour can treat a join as macro text.
                                let mut parts = extra.iter();
                                let mut text = match parts.next() {
                                    Some(Tok::Str(s)) if !s.contains('&') => Some(s.clone()),
                                    _ => None,
                                };
                                while let Some(plus) = parts.next() {
                                    match (&mut text, plus, parts.next()) {
                                        (Some(s), Tok::Plus, Some(Tok::Str(next))) if !next.contains('&') => s.push_str(next),
                                        _ => { text = None; break; }
                                    }
                                }
                                if let Some(text) = text {
                                    if text.len() > 255 {
                                        return Err(format!("line {}: folded `case` string exceeds 255 bytes (Harbour Error E0056)", cn));
                                    }
                                    CaseLit::Str(text)
                                } else if let Some(text) = fold_case_chr(extra) {
                                    if text.len() > 255 {
                                        return Err(format!("line {}: folded `case` string exceeds 255 bytes (Harbour Error E0056)", cn));
                                    }
                                    CASE_CHR_SITE.with(|site| { if site.get().is_none() { site.set(Some(cn)); } });
                                    CaseLit::Str(text)
                                } else if let [Tok::Ident(name), Tok::LParen, Tok::Str(arg), Tok::RParen] = extra {
                                    if name.eq_ignore_ascii_case("asc") && !arg.contains('&') && arg.is_ascii() {
                                        super::CASE_ASC_SITE.with(|site| { if site.get().is_none() { site.set(Some(cn)); } });
                                        CaseLit::Int(arg.as_bytes().first().copied().unwrap_or(0).to_string())
                                    } else {
                                        return Err(format!("line {}: `case` takes exactly one literal constant (Harbour Error E0055 parity)", cn));
                                    }
                                } else if let Some(value) = fold_case_integer(extra, cn).or(fold_case_array(extra, cn)?) {
                                    CaseLit::Int(value)
                                } else if extra.len() == 1 {
                                    return Err(format!("line {}: `case` takes an integer or string literal only (Harbour Error E0055 parity; NIL, floats, booleans and expressions are out of this increment)", cn));
                                } else {
                                    return Err(format!("line {}: `case` takes exactly one literal constant (Harbour Error E0055 parity)", cn));
                                }
                            }
                        };
                        let dup = arms.iter().any(|(_, l, _)| match (l, &lit) {
                            (CaseLit::Int(a), CaseLit::Int(b)) => a.parse::<i64>().ok() == b.parse::<i64>().ok(),
                            (CaseLit::Str(a), CaseLit::Str(b)) => a == b,
                            _ => false,
                        });
                        if dup {
                            return Err(format!("line {}: duplicate `case` literal (Harbour Error E0070 parity)", cn));
                        }
                        *i += 1;
                        let mut cbody = Vec::new();
                        parse_stmts(lines, i, &mut cbody, depth + 1)?;
                        arms.push((cn, lit, cbody));
                    }
                    Tok::Ident(id) if id.eq_ignore_ascii_case("otherwise") => {
                        let on = ln;
                        if otherwise.is_some() {
                            return Err(format!("line {}: duplicate `otherwise` (Harbour Error E0037 parity)", on));
                        }
                        if ltoks.len() != 1 {
                            return Err(format!("line {}: `otherwise` takes no expression", on));
                        }
                        *i += 1;
                        let mut obody = Vec::new();
                        parse_stmts(lines, i, &mut obody, depth + 1)?;
                        otherwise = Some((on, obody));
                    }
                    Tok::KwEndswitch => {
                        if ltoks.len() != 1 {
                            return Err(format!("line {}: `endswitch` takes no expression", ln));
                        }
                        *i += 1;
                        break;
                    }
                    _ => return Err(format!("line {}: expected `case`, `otherwise` or `endswitch` inside `switch`", ln)),
                }
            }
            out.push(Stmt::Switch(n, sel, arms, otherwise));
        }
        Tok::KwIf => {
            // A comma at the outer call depth distinguishes IF(c,a,b)
            // from block IF (condition), including parenthesized lists.
            // Harbour's rule (parexpr.prg's own comment, verified
            // against the reference): EXACTLY two top-level commas =
            // three expressions = IIF inline; ONE comma is a block IF
            // with a parenthesized comma-sequence condition
            // (`IF ( x := 10, y := ( x == 10 ) )`).
            let mut parens = 0i32;
            let mut commas = 0usize;
            let inline = toks.get(1) == Some(&Tok::LParen) && {
                for t in toks.iter() {
                    match t {
                        Tok::LParen | Tok::LBracket | Tok::LBrace => parens += 1,
                        Tok::RParen | Tok::RBracket | Tok::RBrace => parens -= 1,
                        Tok::Comma if parens == 1 => commas += 1,
                        _ => {}
                    }
                }
                commas == 2
            };
            if inline {
                let e = parse_expr_tokens(toks.clone(), n)?;
                out.push(Stmt::CallStmt(n, e));
                *i += 1;
                return Ok(());
            }
            if toks.len() < 2 {
                return Err(format!("line {}: expected `if <expr> <comparison> <expr>`", n));
            }
            let cond = parse_expr_tokens(toks[1..].to_vec(), n)?;
            *i += 1;
            let mut then_stmts = Vec::new();
            parse_stmts(lines, i, &mut then_stmts, depth + 1)?;
            // ELSEIF arms (stock ifelse.prg): exactly Harbour's nested
            // IF - collect, then fold from the last arm behind the
            // optional ELSE body.
            let mut arms: Vec<(usize, Expr, Vec<Stmt>)> = Vec::new();
            while *i < lines.len() && lines[*i].1[0] == Tok::KwElseif {
                let en = lines[*i].0;
                if lines[*i].1.len() < 2 {
                    return Err(format!("line {}: `elseif` takes a condition", en));
                }
                let ec = parse_expr_tokens(lines[*i].1[1..].to_vec(), en)?;
                *i += 1;
                let mut ebody = Vec::new();
                parse_stmts(lines, i, &mut ebody, depth + 1)?;
                arms.push((en, ec, ebody));
            }
            let mut else_stmts = Vec::new();
            if *i < lines.len() && lines[*i].1[0] == Tok::KwElse {
                if lines[*i].1.len() != 1 {
                    return Err(format!("line {}: `else` takes no expression", lines[*i].0));
                }
                *i += 1;
                parse_stmts(lines, i, &mut else_stmts, depth + 1)?;
            }
            for (en, ec, ebody) in arms.into_iter().rev() {
                else_stmts = vec![Stmt::If(en, ec, ebody, else_stmts)];
            }
            if *i >= lines.len() || !tok_shape::closes_block(&lines[*i].1[0], &Tok::KwEndif) {
                return Err(format!("line {}: `if` without `endif`", n));
            }
            if lines[*i].1.len() != 1 {
                return Err(format!("line {}: `endif` takes no expression", lines[*i].0));
            }
            *i += 1;
            out.push(Stmt::If(n, cond, then_stmts, else_stmts));
        }
        _ => unreachable!("parse_stmt_for_while_switch_if: only KwFor/KwWhile/KwSwitch/KwIf reach here"),
    }
    Ok(())
}
