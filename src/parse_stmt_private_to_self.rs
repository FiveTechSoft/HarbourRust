// parse_stmt_private_to_self, extracted from hbc.rs
// in round 244 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-243: the code moved verbatim,
// modulo a uniform four-space dedent of all 164 lines
// (the match sits inside the parse_stmts while loop,
// so it is one level shallower here); the span has no
// blank lines. It carries no multiline-string
// continuations (every line indents at least twelve
// spaces and a string scan finds no odd-quote line),
// so the dedent cannot touch string content. The
// inverse check in move244.py re-indents and compares
// 0 lines different, before writing hbc.rs. Sixth arm
// extraction from parse_stmts, the statement parser:
// its tail cluster, the eight arms after the generic
// Ident arm and before the t => fallback, whose
// position is unchanged: KwPrivate/KwPublic, the
// guarded LParen (@o):name := e arm, ColonColon,
// IncTok, DecTok, Macro, the unguarded LParen arm and
// the guarded KwSelfTok arm (with its two leading
// comment lines). Eight replacement arms preserve
// match order and every guard exactly: each arm
// reproduces its own pattern and guard verbatim in
// its own position (the guarded LParen spans three
// lines, the KwSelfTok arm keeps its two comment
// lines plus its guard, the other six one line each)
// before dispatching to this fn -- combining the
// unguarded tokens into one or-pattern would move
// the unguarded LParen arm ahead of the guarded one
// and of ColonColon/IncTok/DecTok/Macro in the
// caller, so it is not used; the extracted match
// keeps the original arm order, guarded LParen
// before ColonColon and unguarded LParen after
// Macro, so a parenthesized line reaches the same
// arm as before. The span carries 8 return
// statements, all of them return Err, 1 break (inside
// the Macro arm's own for loop scanning for the
// closing paren, moved verbatim) and 5 continues,
// every one targeting the parse_stmts while loop:
// 3 standalone (IncTok, DecTok, Macro, each finishing
// after advancing i) and 2 inline in the KwSelfTok
// arm (after a successful parse_send_assign_stmt and
// after pushing a SendStmt). Each becomes return
// Ok(()) here, which is equivalent because nothing
// follows the match inside that loop, so falling out
// of the replacement arm reaches the next iteration
// exactly as continue did, and the inline forms
// return from this fn at the same point the continue
// left the arm. Those 5 tokens are the only rewritten
// tokens in the span; the inverse check un-rewrites
// them. The KwPrivate/KwPublic, guarded LParen,
// ColonColon and unguarded LParen arms fall out of
// the match, so the fn ends with a trailing Ok(())
// after the match (reachable, round-243 precedent).
// The Err returns are equivalent because every
// replacement arm propagates this fn's Result with
// the question operator, so the same Err leaves
// parse_stmts either way. Free locals crossing the
// splice are the parse_stmts parameters i/out plus
// the per-line n (Copy) and toks (the current line's
// &Vec<Tok>, borrowed from lines, kept as &Vec to
// match the round-239..243 dispatcher signature; toks
// is a shared borrow, i and out mutable). lines is
// not used and the KwPrivate/KwPublic and Macro arms
// each shadow depth with their own counter, so both
// carry an underscore prefix to keep the dispatcher
// signature. The arms desugar onto declarations and
// stores: PRIVATE/PUBLIC memvar declarations (multi-
// name, optional initializer, registering the memvar
// sets), (@o):name := e onto SendSet over RefEval,
// ::name := / ::name++ / ::slot[i] := / ::name op=
// onto SelfSet/SelfGet (with the ::name /= rejection
// and the parse_send fallback), ++x / --x onto Assign
// of x +/- 1 recording INCDEC_LINES, &name := /
// &(text) op= / &name++ macro stores onto __mvput
// (other macro statements rejected via macro_m1), a
// parenthesized expression onto CallStmt, and
// Self:name := / Self:M(...) onto the parse_send
// assignment form or SendStmt.
// FREE NAMES: types Expr, Stmt, Tok; fns check_ident,
// check_global_ident, parse_expr_tokens; modules
// macro_m1, parse_send, self_slot; thread-locals
// MACRO_CONTEXT (set by the KwPrivate/KwPublic arm),
// PARSE_MEMVARS and AMP_MEMVARS (inserted into by
// that arm), INCDEC_LINES (inserted into by the
// IncTok/DecTok arms). All resolve via super::.
// Closures capture only arm parameters and locals
// (the thread-local closures capture the memvar name
// or the line number by reference; the matches!
// guards capture nothing). The extracted match closes
// with a wildcard unreachable arm (round-226
// precedent): the eight arms were exhaustive only
// together with the rest of the parse_stmts match,
// and the eight replacement arms dispatch exactly
// those patterns and guards (every guard checked in
// both places, so nothing else reaches here).
// NAME SHARING: module and fn share the name, so the
// replacement arms qualify to the module path
// (round-200 precedent).

use super::{
    check_global_ident, check_ident, macro_m1, parse_expr_tokens,
    parse_send, self_slot, Expr, Stmt, Tok, AMP_MEMVARS,
    INCDEC_LINES, MACRO_CONTEXT, PARSE_MEMVARS,
};

pub(crate) fn parse_memvar_declaration(rest: &[Tok], n: usize, out: &mut Vec<Stmt>, private: bool, abbreviated: bool) -> Result<(), String> {
    MACRO_CONTEXT.with(|c|c.set(true));
    let mut depth=0i32;let mut start=0;let mut spans=Vec::new();
    for(k,t)in rest.iter().enumerate(){match t {Tok::LParen|Tok::LBracket|Tok::LBrace=>depth+=1,Tok::RParen|Tok::RBracket|Tok::RBrace=>depth-=1,Tok::Comma if depth==0=>{spans.push(&rest[start..k]);start=k+1;},_=>{}}}spans.push(&rest[start..]);
    for it in spans {
        if abbreviated && it.get(1) == Some(&Tok::Eq) {
            return Err(format!("line {}: abbreviated PUBLIC/PRIVATE requires := for an initializer", n));
        }
        let id=match it.first(){Some(Tok::Ident(id))=>{check_global_ident(id,n)?;id.clone()},_=>return Err(format!("line {}: MEMVAR declaration expects an identifier",n))};
        { PARSE_MEMVARS.with(|c| c.borrow_mut().insert(id.to_ascii_uppercase())); AMP_MEMVARS.with(|c| c.borrow_mut().insert(id.to_ascii_uppercase())); }
        if it.len()==1 {out.push(Stmt::MemvarDecl(n,private,id));}
        else if it.len()>=3&&matches!(it[1],Tok::Assign|Tok::Eq){
            let rhs = parse_expr_tokens(it[2..].to_vec(),n)?;
            // A new spelling must not admit temporaries with no unwind path.
            if abbreviated && !matches!(rhs, Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..)
                | Expr::Log(_) | Expr::Str(_) | Expr::Nil) {
                return Err(format!("line {}: abbreviated PUBLIC/PRIVATE initializers require scalar literals in this increment", n));
            }
            out.push(Stmt::MemvarSet(n,private,id,rhs));
        }
        else{return Err(format!("line {}: MEMVAR declaration expects name [:= expression]",n));}
    }
    Ok(())
}

pub(crate) fn parse_stmt_private_to_self(_lines: &[(usize, Vec<Tok>)], i: &mut usize, out: &mut Vec<Stmt>, _depth: usize, n: usize, toks: &Vec<Tok>) -> Result<(), String> {
    match toks[0].clone() {
        Tok::KwPrivate | Tok::KwPublic => {
            parse_memvar_declaration(&toks[1..], n, out, toks[0] == Tok::KwPrivate, false)?;
            *i+=1;
        }
        Tok::LParen
            if matches!(toks.as_slice(), [Tok::LParen, Tok::At, Tok::Ident(_), Tok::RParen, Tok::Colon, Tok::Ident(_), Tok::Assign, ..]) =>
        {
            // `(@o):name := e` (S8): Harbour compiles it and fails at
            // runtime - BASE/1005 "No exported variable" (oracle f4),
            // like the send form.
            if let [Tok::LParen, Tok::At, Tok::Ident(id), Tok::RParen, Tok::Colon, Tok::Ident(mname), Tok::Assign, rest @ ..] = toks.as_slice() {
                check_ident(id, n)?;
                check_ident(mname, n)?;
                let e = parse_expr_tokens(rest.to_vec(), n)?;
                out.push(Stmt::SendSet(n, Expr::RefEval(id.clone()), mname.clone(), e));
                *i += 1;
            }
        }
        Tok::ColonColon => {
            // ::name := e (statement form inside a method body)
            match toks.as_slice() {
                [Tok::ColonColon, Tok::Ident(mname), Tok::IncTok] => {
                    check_ident(mname,n)?;
                    out.push(Stmt::SelfSet(n,mname.clone(),Expr::Bin('+',Box::new(Expr::SelfGet(mname.clone())),Box::new(Expr::Int("1".into())))));
                    *i+=1;
                }
                [Tok::ColonColon, Tok::Ident(mname), Tok::Assign, rest @ ..] => {
                    check_ident(mname, n)?;
                    let e = parse_expr_tokens(rest.to_vec(), n)?;
                    out.push(Stmt::SelfSet(n, mname.clone(), e));
                    *i += 1;
                }
                [Tok::ColonColon, Tok::Ident(mname), Tok::LBracket, rest @ ..] if self_slot::self_slot_store(rest).is_some() => {
                    // `::slot[i] := e`, `::slot[i][j] := e`, `::slot[i,j] := e`: store
                    // through an alias of the member array (shared arrays keep
                    // identity; B2 arrays in DATA).
                    check_ident(mname, n)?;
                    let (idxs, vstart) = self_slot::self_slot_store(rest).unwrap();
                    let mut ix: Vec<Expr> = Vec::new();
                    for t in idxs { ix.push(parse_expr_tokens(t, n)?); }
                    let e = parse_expr_tokens(rest[vstart..].to_vec(), n)?;
                    let tmp = format!("hbc_slotalias_{}_{}", n, out.len());
                    out.push(Stmt::Local(n, tmp.clone(), Expr::SelfGet(mname.clone())));
                    if ix.len() == 1 { out.push(Stmt::ArrSet(n, tmp, ix.remove(0), e)); }
                    else { let b = ix.pop().unwrap(); let a = ix.pop().unwrap(); out.push(Stmt::ArrSet2(n, tmp, a, b, e)); }
                    *i += 1;
                }
                [Tok::ColonColon, Tok::Ident(mname), op_tok @ (Tok::Plus | Tok::Minus | Tok::Star), Tok::Eq, rest @ ..] => {
                    // ::name op= e (S10, foreach2 line 86): desugars to
                    // `::name := ::name op e`, same as the local form
                    // (oracle hk246). `rest` must be non-empty; an empty
                    // right side falls to parse_expr_tokens' named error.
                    let op = match op_tok { Tok::Plus => '+', Tok::Minus => '-', _ => '*' };
                    check_ident(mname, n)?;
                    let e = parse_expr_tokens(rest.to_vec(), n)?;
                    out.push(Stmt::SelfSet(n, mname.clone(), Expr::Bin(op, Box::new(Expr::SelfGet(mname.clone())), Box::new(e))));
                    *i += 1;
                }
                [Tok::ColonColon, Tok::Ident(_), Tok::Slash, Tok::Eq, ..] => {
                    return Err(format!("line {}: `::name /= e` is not in this increment: Harbour division yields decimals (oracle hk246) and the float/decimal design is parked (hk226-hk233)", n));
                }
                _ if parse_send::parse_send_assign_stmt(toks, n, out)? => { *i += 1; }
                _ => {
                    let e = parse_expr_tokens(toks.to_vec(), n)?;
                    match e {
                        Expr::Send(..) | Expr::SelfGet(_) | Expr::SelfObj => { out.push(Stmt::SendStmt(n, e)); *i += 1; }
                        _ => return Err(format!("line {}: `::` statement not in the subset (expected `::name := expr`)", n)),
                    }
                }
            }
        }
        Tok::IncTok => {
            // Prefix increment statement (oracle hk246): `++x` desugars
            // to `x := x + 1`. Longer shapes keep a named rejection.
            if toks.len() == 2 {
                if let Tok::Ident(pid) = &toks[1] {
                    check_ident(pid, n)?;
                    INCDEC_LINES.with(|m| m.borrow_mut().insert(n, '+'));
                out.push(Stmt::Assign(n, pid.clone(), Expr::Bin('+', Box::new(Expr::Var(pid.clone())), Box::new(Expr::Int("1".to_string())))));
                    *i += 1;
                    return Ok(());
                }
            }
            return Err(format!("line {}: expected the statement form `++x`; expression increments require a variable lvalue and an expression context", n));
        }
        Tok::DecTok => {
            // Prefix decrement statement (oracle hk246): `--x`.
            if toks.len() == 2 {
                if let Tok::Ident(pid) = &toks[1] {
                    check_ident(pid, n)?;
                    INCDEC_LINES.with(|m| m.borrow_mut().insert(n, '-'));
                out.push(Stmt::Assign(n, pid.clone(), Expr::Bin('-', Box::new(Expr::Var(pid.clone())), Box::new(Expr::Int("1".to_string())))));
                    *i += 1;
                    return Ok(());
                }
            }
            return Err(format!("line {}: expected the statement form `--x`; expression increments require a variable lvalue and an expression context", n));
        }
        Tok::Macro => {
            // MACRO-N3L: `&name := expr` and `&(text) := expr` store into the
            // memvar named by the text. Other statement forms stay rejected.
            let split=if matches!(toks.get(1),Some(Tok::Ident(_))) {
                Some((vec![toks[1].clone()],2))
            } else if toks.get(1)==Some(&Tok::LParen) {
                let mut depth=0usize; let mut close=None;
                for (k,t) in toks.iter().enumerate().skip(1) {
                    match t { Tok::LParen=>depth+=1, Tok::RParen=>{depth-=1; if depth==0 {close=Some(k);break;}}, _=>{} }
                }
                match close { Some(k) if k>2 => Some((toks[2..k].to_vec(),k+1)), _=>None }
            } else { None };
            if let Some((name_toks,op))=split {
                // Compound forms re-read the name through the same macro,
                // so the name text must have no calls (evaluated twice).
                let no_calls=!name_toks.iter().any(|t|matches!(t,Tok::LParen));
                let rest=&toks[op.min(toks.len())..];
                let plan=match rest.first() {
                    Some(Tok::Assign) if rest.len()>1 => Some((None,1usize)),
                    Some(Tok::Plus|Tok::Minus|Tok::Star) if no_calls && rest.get(1)==Some(&Tok::Eq) && rest.len()>2 => Some((Some(match rest[0]{Tok::Plus=>'+',Tok::Minus=>'-',_=>'*'}),2usize)),
                    Some(Tok::IncTok|Tok::DecTok) if no_calls && rest.len()==1 => Some((Some(if rest[0]==Tok::IncTok {'+'} else {'-'}),usize::MAX)),
                    _=>None,
                };
                if let Some((cop,skip))=plan {
                    let name=parse_expr_tokens(name_toks,n)?;
                    let val=match cop {
                        None=>parse_expr_tokens(rest[skip..].to_vec(),n)?,
                        Some(c)=>{
                            let rhs=if skip==usize::MAX {Expr::Int("1".to_string())} else {parse_expr_tokens(rest[skip..].to_vec(),n)?};
                            Expr::Bin(c,Box::new(Expr::Call("&".into(),vec![name.clone()])),Box::new(rhs))
                        }
                    };
                    out.push(Stmt::If(n,Expr::Call("__mvput".into(),vec![name,val]),Vec::new(),Vec::new()));
                    *i += 1;
                    return Ok(());
                }
            }
            return Err(macro_m1::limit(n, "statement and lvalue macro contexts require the later evaluator"));
        }
        Tok::LParen => {
            // HB_SYMBOL_UNUSED becomes a parenthesized expression. Evaluate the
            // expression; a bare variable is only read, never moved.
            let e = parse_expr_tokens(toks.clone(), n)?;
            out.push(Stmt::CallStmt(n, e));
            *i += 1;
        }
        // `Self:name := e`, `Self:name op= e`, `Self:M(...)`, `Self:peer:n := e` as statements
        // (Self is the method receiver, the same object as `::`).
        Tok::KwSelfTok if toks.len() >= 3 && toks[1] == Tok::Colon => {
            if parse_send::parse_send_assign_stmt(&toks, n, out)? { *i += 1; return Ok(()); }
            let e = parse_expr_tokens(toks.to_vec(), n)?;
            match e {
                Expr::Send(..) => { out.push(Stmt::SendStmt(n, e)); *i += 1; return Ok(()); }
                _ => return Err(format!("line {}: message-send statement not in the subset", n)),
            }
        }
        _ => unreachable!("parse_stmt_private_to_self: only private/public, (@o):name, ::, ++x, --x, macro, (expr), Self: reach here"),
    }
    Ok(())
}
