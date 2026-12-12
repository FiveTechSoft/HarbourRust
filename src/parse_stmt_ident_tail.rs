// parse_stmt_ident_tail, extracted from hbc.rs
// in round 247 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-246: the code moved verbatim,
// modulo a uniform twelve-space dedent (the span sat
// inside the generic Ident arm of the parse_stmts match
// inside its while loop, three levels shallower here);
// the span has no blank lines and no multiline-string
// continuations (every line indents at least sixteen
// spaces and a string scan finds only two odd-quote
// lines, both comment lines of the AEval codeblock-
// limit note), so the dedent cannot touch string
// content. The inverse check in move247.py re-indents,
// un-rewrites the rewritten continue tokens and
// compares 0 lines different, before writing hbc.rs.
// Re-measured after round 246: parse_stmts 609 lines,
// generic Ident arm 395 by the round-246 count (394
// lines from its pattern line through its closing
// brace) -- terminators/altd/quit/cls (about 39), the
// SET, bracket-assignment and mutating-builtin
// dispatches (rounds 245-246), then colon send (46),
// QOut (30), AEval (118), bare call (52) and the
// inc/dec/op=/assign tail (95), contiguous. That
// contiguous colon-send..tail span (341 lines) is the
// clean tramo, taken whole rather than AEval+bare+tail
// alone. DESIGN: one fn, not five dispatches -- the
// blocks fall through into each other (a short colon
// line falls to the tail's final assignment error, a
// bare-call shape that does not parse as a call falls
// to the inc/dec/op=/assign forms, the tail's final
// assignment is unconditional), so splitting them
// would need a handled/not-handled signal per block;
// one fn holding the whole span preserves every
// internal fall-through by construction. The caller
// keeps a single unconditional dispatch at the span's
// old position, right after the mutating-builtin
// dispatch, and the Ident arm ends immediately after
// it, so no caller continue is needed: a rewritten
// return Ok(()) and the final assignment's fall-through
// both reach the arm end and the while loop iterates,
// exactly as the original continues and fall-through
// did. parse_stmt_ident_tail desugars o:name := e,
// o:name op= e, chained-receiver sends and o:M(...)
// statements, QOut(...) as Print, AEval(...) statement
// loops (bounds, literal-array hoist, inline block),
// bare f(args) calls with @byref element/member
// write-back, x++/x--, x op= e, the %=/ /= named
// limits, alias->(expr), THREAD STATIC, the
// call-result assignment limits and the final
// x := e / x = e assignment.
// Audit: 9 return statements, all return Err
// (propagated by ? at the dispatch site, same Err
// leaves parse_stmts); 4 break, each inside its own
// scan/for/match in the span, moved verbatim; 12
// continues (10 standalone after *i += 1;, 2 inline
// after *i += 1; on the same line), every one after
// the *i advance and targeting the parse_stmts while
// loop, becoming return Ok(()); -- equivalent because
// the dispatch is the last thing in the Ident arm and
// nothing follows it before the loop iterates. Those
// 12 tokens are the only rewritten tokens; braces
// 108/108. A trailing Ok(()) is needed: the final
// assignment falls through. Free locals: id by value
// (the final assignment moves it; earlier uses clone
// or borrow, and the caller uses nothing after the
// dispatch), toks, n, i, out, and depth by value
// (the THREAD STATIC check and its recursive
// parse_stmts call; the depth counters inside the
// colon/QOut/AEval/call-result scans are their own
// shadowing locals). Thread-locals touched:
// INCDEC_LINES, THREADSTATIC_LINES, LAST_LOCATE and
// SCAN_ST, via super:: (same statics, no state
// change). Closures capture only their parameters /
// bindings inside the span (the colon operator scan,
// the AEval block-parameter substitution, the
// thread-local accesses). FREE NAMES: types CmpOp,
// Expr, Stmt, Tok; fns check_ident, expr_mentions,
// is_builtin, parse_expr_tokens, parse_stmts,
// visit_expr_mut; modules const_array_init,
// parse_send; thread-locals INCDEC_LINES,
// LAST_LOCATE, SCAN_ST, THREADSTATIC_LINES. All via
// super::.

use super::{
    check_ident, const_array_init, expr_mentions, is_builtin, parse_expr_tokens, parse_send,
    parse_stmts, visit_expr_mut, CmpOp, Expr, Stmt, Tok, INCDEC_LINES, LAST_LOCATE, SCAN_ST,
    THREADSTATIC_LINES,
};

pub(crate) fn parse_stmt_ident_tail(
    id: String,
    toks: &Vec<Tok>,
    n: usize,
    i: &mut usize,
    out: &mut Vec<Stmt>,
    depth: usize,
) -> Result<(), String> {
    if toks.len() >= 3 && toks[1] == Tok::Colon {
        // o:name := e (simple receiver) or o:M(...) / o:name as
        // a statement whose value is discarded (oracle cl2).
        if toks.len() >= 4 && toks.iter().any(|t| matches!(t, Tok::Plus | Tok::Minus | Tok::Star | Tok::Slash)) && parse_send::parse_send_assign_stmt(toks, n, out)? { *i += 1; return Ok(()); }
        if toks.len() >= 4 {
            if let [_, Tok::Colon, Tok::Ident(mname), Tok::Assign, rest @ ..] = toks.as_slice() {
                check_ident(mname, n)?;
                let e = parse_expr_tokens(rest.to_vec(), n)?;
                out.push(Stmt::SendSet(n, Expr::Var(id.clone()), mname.clone(), e));
                *i += 1;
                return Ok(());
            }
            // Chained receiver `a:b:c := e` / `a:m(1):c := e`: the
            // first top-level `:=` must follow `: Ident`; everything
            // before the colon is parsed as the receiver expression.
            {
                let mut depth = 0i32;
                let mut k = None;
                for (j, t) in toks.iter().enumerate() {
                    match t {
                        Tok::LParen | Tok::LBracket | Tok::LBrace => depth += 1,
                        Tok::RParen | Tok::RBracket | Tok::RBrace => depth -= 1,
                        Tok::Assign if depth == 0 => { k = Some(j); break; }
                        _ => {}
                    }
                }
                if let Some(k) = k {
                    if k >= 4 {
                        if let (Tok::Ident(mname), Tok::Colon) = (&toks[k - 1], &toks[k - 2]) {
                            check_ident(mname, n)?;
                            let recv = parse_expr_tokens(toks[..k - 2].to_vec(), n)?;
                            let e = parse_expr_tokens(toks[k + 1..].to_vec(), n)?;
                            out.push(Stmt::SendSet(n, recv, mname.clone(), e));
                            *i += 1;
                            return Ok(());
                        }
                    }
                }
            }
            let e = parse_expr_tokens(toks.to_vec(), n)?;
            match e {
                Expr::Send(..) => { out.push(Stmt::SendStmt(n, e)); *i += 1; return Ok(()); }
                _ => return Err(format!("line {}: message-send statement not in the subset", n)),
            }
        }
    }
    if id.eq_ignore_ascii_case("qout") && toks.len() >= 3 && toks[1] == Tok::LParen && toks[toks.len() - 1] == Tok::RParen {
        // QOut (oracle hk383): on the pinned gtstd build QOut
        // is BYTE-IDENTICAL to `?` - leading newline, space-
        // separated items, numbers width-padded, QOut() a
        // blank line - so it desugars to the same
        // Stmt::Print(..., false). Expression-position QOut
        // (it returns NIL in Harbour) stays on the unknown-
        // function path as a named limit of this increment.
        let inner = &toks[2..toks.len() - 1];
        let mut exprs = Vec::new();
        if !inner.is_empty() {
            let mut depth = 0i32;
            let mut start = 0usize;
            for (k, t) in inner.iter().enumerate() {
                match t {
                    Tok::LParen | Tok::LBracket => depth += 1,
                    Tok::RParen | Tok::RBracket => depth -= 1,
                    Tok::Comma if depth == 0 => {
                        exprs.push(parse_expr_tokens(inner[start..k].to_vec(), n)?);
                        start = k + 1;
                    }
                    _ => {}
                }
            }
            exprs.push(parse_expr_tokens(inner[start..].to_vec(), n)?);
        }
        out.push(Stmt::Print(n, exprs, false));
        *i += 1;
        return Ok(());
    }
    if toks.len() >= 3 && toks[1] == Tok::LParen && toks[toks.len() - 1] == Tok::RParen && is_builtin(&id, "aeval") {
        // AEval(a, b [, nStart [, nCount]]) as a STATEMENT
        // (original arreval; oracle ae1-ae4): ascending loop
        // over the array, block evaluated with (element,
        // index); the array it returns is discarded at
        // statement level. Bounds pinned by oracle runs:
        // nStart absent or 0 -> 1; nStart < 0 -> no
        // iterations; nCount absent or negative -> to the
        // end; nCount 0 -> none. Element-typed block args
        // keep the existing increment limit ("codeblock
        // arguments must be integers").
        let inner = &toks[2..toks.len() - 1];
        let mut args: Vec<Expr> = Vec::new();
        if !inner.is_empty() {
            let mut depth = 0i32;
            let mut start = 0usize;
            for (k, t) in inner.iter().enumerate() {
                match t {
                    Tok::LParen | Tok::LBracket | Tok::LBrace => depth += 1,
                    Tok::RParen | Tok::RBracket | Tok::RBrace => depth -= 1,
                    Tok::Comma if depth == 0 => {
                        args.push(parse_expr_tokens(inner[start..k].to_vec(), n)?);
                        start = k + 1;
                    }
                    _ => {}
                }
            }
            args.push(parse_expr_tokens(inner[start..].to_vec(), n)?);
        }
        if args.len() < 2 || args.len() > 4 {
            return Err(format!("line {}: `aeval` takes 2 to 4 arguments (array, block [, start [, count]])", n));
        }
        // AEVAL2: a non-variable first argument (array
        // literal, call result) is evaluated ONCE, first (argument
        // order), into a hidden local; a plain variable keeps the
        // original lowering unchanged.
        let (aname, hoist) = if let Expr::Var(v) = &args[0] { (v.clone(), false) } else { (format!("__aeval#a#{}", n), true) };
        let sname = format!("__aeval#s#{}", n);
        let srname = format!("__aeval#sr#{}", n);
        let crname = format!("__aeval#cr#{}", n);
        let iname = format!("__aeval#i#{}", n);
        let bname = format!("__aeval#b#{}", n);
        let len_e = Expr::Call("len".to_string(), vec![Expr::Var(aname.clone())]);
        // Verifier blocker on 573d572: start/count with side
        // effects must evaluate EXACTLY ONCE and in argument
        // order (Harbour: mark(1), mark(2), then elements) -
        // raw args go into temporaries first; the iif
        // condition/branch and the end expression only read
        // the temporaries (guardrail t1417).
        let start_e = if args.len() >= 3 {
            Expr::Call("iif".to_string(), vec![Expr::Cmp(CmpOp::EqEq, Box::new(Expr::Var(srname.clone())), Box::new(Expr::Int("0".to_string()))), Expr::Int("1".to_string()), Expr::Var(srname.clone())])
        } else { Expr::Int("1".to_string()) };
        let end_e = if args.len() >= 4 {
            let cnt = Expr::Var(crname.clone());
            let s_v = Expr::Var(sname.clone());
            // Overflow-safe end (verifier: start 2 + count
            // i64::MAX must visit to the end, not wrap):
            // never compute s+count-1 unclamped; clamp the
            // count against len-s+1 FIRST, then add.
            let remaining = Expr::Bin('+', Box::new(Expr::Bin('-', Box::new(len_e.clone()), Box::new(s_v.clone()))), Box::new(Expr::Int("1".to_string())));
            let clamped = Expr::Call("min".to_string(), vec![cnt.clone(), remaining]);
            let summed = Expr::Bin('-', Box::new(Expr::Bin('+', Box::new(s_v.clone()), Box::new(clamped))), Box::new(Expr::Int("1".to_string())));
            Expr::Call("iif".to_string(), vec![
                Expr::Cmp(CmpOp::Lt, Box::new(cnt.clone()), Box::new(Expr::Int("0".to_string()))),
                len_e.clone(),
                Expr::Call("min".to_string(), vec![len_e.clone(), summed]),
            ])
        } else { len_e };
        // STRARR-4: a block LITERAL with at most two parameters
        // whose body is only calls and assignments is inlined
        // into the loop (parameters become hidden locals), so
        // it may read and assign the function's locals and take
        // string elements. Anything else keeps the Eval path.
        let mut inl: Option<Vec<Stmt>> = None;
        if let Expr::BlockLit(_, params, body) = &args[1] {
            let hn = format!("__aeval#e#{}", n);
            let mut ok = params.len() <= 2 && !body.is_empty();
            let mut stmts: Vec<Stmt> = Vec::new();
            if ok && !params.is_empty() {
                stmts.push(Stmt::Local(n, hn.clone(), Expr::Index(aname.clone(), Box::new(Expr::Var(iname.clone())))));
            }
            for be in body.iter() {
                let mut be = be.clone();
                for (pi, pn) in params.iter().enumerate() {
                    let rep = if pi == 0 { Expr::Var(hn.clone()) } else { Expr::Var(iname.clone()) };
                    visit_expr_mut(&mut be, n, &mut |x: &mut Expr, _| { if matches!(x, Expr::Var(v) if v == pn) { *x = rep.clone(); } });
                }
                if params.iter().any(|q| expr_mentions(&be, q)) { ok = false; }
                if !ok { break; }
                match be {
                    Expr::Call(..) => stmts.push(Stmt::CallStmt(n, be)),
                    Expr::Set(v, r) => stmts.push(Stmt::Assign(n, v, *r)),
                    Expr::Inc(v, d, _) => stmts.push(Stmt::Assign(n, v.clone(), Expr::Bin(if d > 0 { '+' } else { '-' }, Box::new(Expr::Var(v)), Box::new(Expr::Int("1".to_string()))))),
                    _ => { ok = false; break; }
                }
            }
            if ok { inl = Some(stmts); }
        }
        let has_inl = inl.is_some();
        let loop_body = match inl { Some(st) => st, None => vec![Stmt::CallStmt(n, Expr::Call("eval".to_string(), vec![
            Expr::Var(bname.clone()),
            Expr::Index(aname.clone(), Box::new(Expr::Var(iname.clone()))),
            Expr::Var(iname.clone()),
        ]))] };
        if hoist { out.push(Stmt::Local(n, aname.clone(), args[0].clone())); }
        if !has_inl { out.push(Stmt::Local(n, bname.clone(), args[1].clone())); }
        if args.len() >= 3 {
            out.push(Stmt::Local(n, srname.clone(), args[2].clone()));
        }
        out.push(Stmt::Local(n, sname.clone(), start_e));
        if args.len() >= 4 {
            out.push(Stmt::Local(n, crname.clone(), args[3].clone()));
        }
        out.push(Stmt::If(n, Expr::Cmp(CmpOp::Ge, Box::new(Expr::Var(sname.clone())), Box::new(Expr::Int("1".to_string()))),
            vec![Stmt::For(n, iname.clone(), Expr::Var(sname.clone()), end_e, Expr::Int("1".into()), loop_body)], vec![]));
        *i += 1;
        return Ok(());
    }
    if toks.len() >= 3 && toks[1] == Tok::LParen {
        // Bare call statement (oracle hk216): `f(args)` as a
        // whole line runs the call for its effect and
        // discards the return. Anything else identifier-led
        // with a call shape stays on the old error path.
        if let Ok(Expr::Call(cname, cargs)) = parse_expr_tokens(toks.clone(), n) {
            // STMT1: `@a[i]`, `@a[i,j]`, `@o:m`, `@::m` arguments of a
            // statement call: copy the lvalue into a hidden local, pass
            // the local by reference, write it back after the call.
            let mut pre: Vec<Stmt> = Vec::new();
            let mut post: Vec<Stmt> = Vec::new();
            let mut nargs: Vec<Expr> = Vec::new();
            for (k, a) in cargs.into_iter().enumerate() {
                match a {
                    Expr::Call(m, parts) if m == "@byrefelem" => {
                        let tmp = format!("__byref#{}#{}", n, k);
                        let root = match &parts[0] { Expr::Var(v) => v.clone(), _ => unreachable!("shape checked") };
                        let idx: Vec<Expr> = parts[1..].to_vec();
                        let (rd, wr) = if idx.len() == 1 {
                            (Expr::Index(root.clone(), Box::new(idx[0].clone())), Stmt::ArrSet(n, root.clone(), idx[0].clone(), Expr::Var(tmp.clone())))
                        } else {
                            (Expr::Index2(root.clone(), Box::new(idx[0].clone()), Box::new(idx[1].clone())), Stmt::ArrSet2(n, root.clone(), idx[0].clone(), idx[1].clone(), Expr::Var(tmp.clone())))
                        };
                        pre.push(Stmt::Local(n, tmp.clone(), rd));
                        post.push(wr);
                        nargs.push(Expr::ByRef(tmp));
                    }
                    Expr::Call(m, parts) if m == "@byrefmem" => {
                        let tmp = format!("__byref#{}#{}", n, k);
                        let mname = match &parts[1] { Expr::Str(s) => s.clone(), _ => unreachable!("shape checked") };
                        match &parts[0] {
                            Expr::SelfObj => {
                                pre.push(Stmt::Local(n, tmp.clone(), Expr::SelfGet(mname.clone())));
                                post.push(Stmt::SelfSet(n, mname, Expr::Var(tmp.clone())));
                            }
                            recv => {
                                pre.push(Stmt::Local(n, tmp.clone(), Expr::Send(Box::new(recv.clone()), mname.clone(), vec![])));
                                post.push(Stmt::SendSet(n, recv.clone(), mname, Expr::Var(tmp.clone())));
                            }
                        }
                        nargs.push(Expr::ByRef(tmp));
                    }
                    other => nargs.push(other),
                }
            }
            out.extend(pre);
            out.push(Stmt::CallStmt(n, Expr::Call(cname, nargs)));
            out.extend(post);
            *i += 1;
            return Ok(());
        }
    }
    // Standalone ++/-- retain their existing desugaring
    // (oracle hk246): `x++`/`x--` desugar to `x := x +/- 1`
    // and `x op= e` desugars to `x := x op e` for +, -, *.
    if toks.len() == 2 && toks[1] == Tok::IncTok {
        check_ident(&id, n)?;
        INCDEC_LINES.with(|m| m.borrow_mut().insert(n, '+'));
        out.push(Stmt::Assign(n, id.clone(), Expr::Bin('+', Box::new(Expr::Var(id.clone())), Box::new(Expr::Int("1".to_string())))));
        *i += 1;
        return Ok(());
    }
    if toks.len() == 2 && toks[1] == Tok::DecTok {
        check_ident(&id, n)?;
        INCDEC_LINES.with(|m| m.borrow_mut().insert(n, '-'));
        out.push(Stmt::Assign(n, id.clone(), Expr::Bin('-', Box::new(Expr::Var(id.clone())), Box::new(Expr::Int("1".to_string())))));
        *i += 1;
        return Ok(());
    }
    if toks.len() >= 4 && toks[2] == Tok::Eq && matches!(toks[1], Tok::Plus | Tok::Minus | Tok::Star) {
        let op = match toks[1] { Tok::Plus => '+', Tok::Minus => '-', _ => '*' };
        check_ident(&id, n)?;
        let e = parse_expr_tokens(toks[3..].to_vec(), n)?;
        out.push(Stmt::Assign(n, id.clone(), Expr::Bin(op, Box::new(Expr::Var(id.clone())), Box::new(e))));
        *i += 1;
        return Ok(());
    }
    if toks.len() >= 3 && toks[1] == Tok::Pct && toks[2] == Tok::Eq {
        return Err(format!("line {}: `%=` is not in this increment: Harbour modulo here yields decimals (oracle b_modassign2: 47 %= 5 prints 2.00) and the float/decimal design is parked (same family as `/=`, hk226-hk233)", n));
    }
    if toks.len() >= 3 && toks[1] == Tok::Slash && toks[2] == Tok::Eq {
        return Err(format!("line {}: `/=` is not in this increment: Harbour division yields decimals (oracle hk246: n /= 2 prints 24.00) and the float/decimal design is parked (hk226-hk233)", n));
    }
    // Harbour also assigns with a single `=` in statement
    // position (oracle hk214: `x = 41 + 1`, `c = 'eq'`); `=`
    // stays a comparison inside expressions.
    if toks.len() >= 4 && toks[1] == Tok::Minus && toks[2] == Tok::Gt && toks[3] == Tok::LParen {
        // alias->(expr) as a statement (D6b): the value is dropped.
        let e = parse_expr_tokens(toks.clone(), n)?;
        out.push(Stmt::CallStmt(n, e));
        *i += 1;
        return Ok(());
    }
    if matches!(&toks[0], Tok::Ident(k) if k.eq_ignore_ascii_case("thread")) && matches!(toks.get(1), Some(Tok::Ident(k2)) if k2.eq_ignore_ascii_case("static")) {
        if depth != 0 { return Err(format!("line {}: STATIC declarations inside a control-flow block are not in this increment", n)); }
        // TSTATIC-1: a program that never starts a thread has exactly
        // one thread at run time, so Harbour's per-thread copy IS the
        // single static slot (oracle probe t1: a THREAD STATIC
        // counter prints 1 2 3, the plain-STATIC behavior). Accepted
        // here as a plain STATIC through the same constant-init route
        // as `static`; the post-parse guard rejects the program when
        // it also starts a thread (hb_threadStart), where one shared
        // slot would diverge from Harbour's per-thread copies.
        THREADSTATIC_LINES.with(|l| l.borrow_mut().push(n));
        let mut declaration = toks.clone();
        declaration.remove(0);
        declaration[0] = Tok::KwLocal;
        let mut local = Vec::new();
        let saved_scan = (LAST_LOCATE.with(|l| l.borrow().clone()), SCAN_ST.with(|c| c.borrow().clone()));
        parse_stmts(&[(n, declaration)], &mut 0, &mut local, depth)?;
        LAST_LOCATE.with(|l| *l.borrow_mut() = saved_scan.0); SCAN_ST.with(|c| *c.borrow_mut() = saved_scan.1);
        for st in local {
            if let Stmt::Local(ln, name, value) = st {
                if !matches!(&value, Expr::Nil | Expr::Str(_) | Expr::DArrNew | Expr::Float(..) | Expr::FloatV(..) | Expr::Log(_)) && !matches!(&value, Expr::Int(v) if v.parse::<i64>().is_ok()) && !matches!(&value,Expr::ArrLit(es)if es.iter().all(const_array_init::const_array_init)) {
                    return Err(format!("line {}: local STATIC requires NIL, folded i64, literal float/logical/string or constant shared array; hash initializers remain outside this increment", n));
                }
                out.push(Stmt::Static(ln, name, value));
            }
        }
        *i += 1;
        return Ok(());
    }
    if toks.len() >= 5 && toks[1] == Tok::LParen {
        // STMT1: assignment into the result of a call. Harbour keeps the
        // mutation (the call returns a shared reference); this compiler's
        // single-owner model has no such alias.
        let mut depth = 0i32; let mut close = None;
        for (k, t) in toks.iter().enumerate().skip(1) {
            match t { Tok::LParen => depth += 1, Tok::RParen => { depth -= 1; if depth == 0 { close = Some(k); break; } } _ => {} }
        }
        if let Some(c) = close {
            let rest = &toks[c + 1..];
            if matches!(rest.first(), Some(Tok::LBracket)) && rest.iter().any(|t| *t == Tok::Assign) {
                return Err(format!("line {}: assigning into an element of a call result (`f()[i] := v`) is not in this increment: Harbour keeps the change through the shared array reference (oracle b_idx_callret prints z), this compiler has no shared aliases", n));
            }
            if matches!(rest.first(), Some(Tok::Colon)) && rest.iter().any(|t| *t == Tok::Assign) {
                return Err(format!("line {}: assigning to a member of a call result (`f():m := v`) is not in this increment: Harbour keeps the change through the shared object reference (oracle c_set_callret prints 42), this compiler has no shared aliases", n));
            }
        }
    }
    if toks.len() < 3 || (toks[1] != Tok::Assign && toks[1] != Tok::Eq) {
        return Err(format!("line {}: statement not in the subset (identifier-led line is not an assignment; expected `name := expr`)", n));
    }
    check_ident(&id, n)?;
    let e = parse_expr_tokens(toks[2..].to_vec(), n)?;
    out.push(Stmt::Assign(n, id, e));
    *i += 1;
    Ok(())
}
