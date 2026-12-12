// parse_stmt_builtin_mutate, extracted from hbc.rs
// in round 245 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-244: the code moved verbatim,
// modulo a uniform sixteen-space dedent of all 313
// lines (the block sat inside the generic Ident arm of
// the parse_stmts match inside its while loop, so it is
// four levels shallower here); the span has no blank
// lines. It carries no multiline-string continuations
// (every line indents at least twenty spaces and a
// string scan finds no odd-quote line), so the dedent
// cannot touch string content. The inverse check in
// move245.py re-indents, un-rewrites the six rewritten
// tokens and compares 0 lines different, before writing
// hbc.rs. First intra-arm extraction from parse_stmts:
// re-measured after round 244, the generic Ident arm
// (1,058 lines) is a flat sequence of if-blocks by
// statement form, each ending in continue or return
// Err, falling through to the next when its condition
// fails -- terminators, altd/ctinit/ctexit, quit, cls,
// SET (169), bracket assignment (192), this mutating-
// builtin block (315 with its condition and closing
// brace), colon send (46), QOut (30), AEval (118), bare
// call (52) and the inc/dec/op=/assign tail (95). This
// block was chosen as the clean 200-450 tramo: its
// condition (thirteen is_builtin names -- aadd, asize,
// ains, adel, afill, hb_hdel, hb_hdelat, hb_hclear,
// hb_hfill, hb_hset, hb_hmerge, hb_hcopy,
// hb_hsetcasematch -- with toks.len() >= 4, LParen
// second, RParen last) and its closing brace stay
// verbatim in the caller, in the same position between
// the bracket-assignment block and the colon-send
// block, so statement-form order and fall-through when
// the condition fails are unchanged; the caller gains
// only the dispatch and its own continue. The block
// desugars the statement forms of the mutating array
// and hash builtins: hb_HClear, hb_HCopy (with start/
// count), AIns/ADel/AFill, hb_HSet, and the shared
// head/value split for AAdd/ASize (plain, a[i],
// a[i][j], a[i][j][k] onto AAddSub/ASizeSub families)
// and hb_HDel/hb_HDelAt/hb_HFill/hb_HMerge/
// hb_HSetCaseMatch (hash variable only, subscript
// rejected).
// Audit: 22 return statements, all return Err
// (propagated by ? at the single dispatch site, so the
// same Err leaves parse_stmts); 3 break, each inside
// the block's own comma/bracket scans, moved verbatim;
// 6 continues, every one standalone, each immediately
// after *i += 1 and targeting the parse_stmts while
// loop, becoming return Ok(()); here -- equivalent
// because the caller continues the loop right after the
// dispatch returns Ok, and nothing else follows inside
// the if-block. Those 6 tokens are the only rewritten
// tokens in the span; braces 142/142. Every path
// through the block ends in one of those returns or an
// Err, so the fn needs no trailing Ok(()) (the final
// rewritten continue is its last statement). Free
// locals crossing the splice are id (the Ident arm's
// owned String, passed as &str; the span only borrows
// and displays it, so &id inside is &&str and coerces
// at the is_builtin/check_ident calls, tokens
// unchanged), toks (the current line's &Vec<Tok>),
// n (Copy), and the parse_stmts parameters i/out
// (mutable). lines and the outer depth are not used
// (the span shadows depth with its own bracket counter
// in the subscript scan), so neither is passed. No
// thread-locals are touched. The one closure captures
// nothing beyond its parameter (the bracket scan's
// any). FREE NAMES: types Expr, Stmt, Tok; fns
// is_builtin, check_ident, parse_expr_tokens. All
// resolve via super::. NAME SHARING: module and fn
// share the name, so the dispatch qualifies to the
// module path (round-200 precedent).

use super::{check_ident, is_builtin, parse_expr_tokens, Expr, Stmt, Tok};

pub(crate) fn parse_stmt_builtin_mutate(id: &str, toks: &Vec<Tok>, n: usize, i: &mut usize, out: &mut Vec<Stmt>) -> Result<(), String> {
    // AAdd(a, x) / ASize(a, n) as a STATEMENT: in-place
    // mutation of the named local (Harbour writes these as
    // calls; the statement form is the PoC surface - probe
    // e5's return value is out of scope, registered).
    let inner = &toks[2..toks.len() - 1];
    if is_builtin(&id, "hb_hclear") {
        // hb_HClear(h) as a STATEMENT (hk191/hk193;
        // the hash it returns is out of the statement
        // surface, like hb_HDel's).
        match inner {
            [Tok::Ident(v)] => {
                check_ident(v, n)?;
                out.push(Stmt::HClear(n, v.clone()));
            }
            _ => return Err(format!("line {}: `hb_HClear` takes a single hash variable", n)),
        }
        *i += 1;
        return Ok(());
    }
    if is_builtin(&id, "hb_hcopy") {
        // hb_HCopy(src, dst [, start [, count]]) as a
        // STATEMENT (hk195/hk195b/hk195c; the hash it
        // returns is out of the statement surface, like
        // hb_HMerge's). Both must be hash variables and
        // NOT the same one: Harbour raises a self-copy
        // runtime error there (hk195b); with no aliases
        // in this dialect that is a named compile-time
        // rejection.
        let mut parts: Vec<&[Tok]> = Vec::new();
        let mut d0c = 0i32;
        let mut last = 0usize;
        for (p, tk) in inner.iter().enumerate() {
            match tk {
                Tok::LBracket | Tok::LParen => d0c += 1,
                Tok::RBracket | Tok::RParen => d0c -= 1,
                Tok::Comma if d0c == 0 => { parts.push(&inner[last..p]); last = p + 1; }
                _ => {}
            }
        }
        parts.push(&inner[last..]);
        if parts.len() < 2 || parts.len() > 4 {
            return Err(format!("line {}: `hb_HCopy` takes two to four arguments", n));
        }
        let (src, dst) = match (parts[0], parts[1]) {
            ([Tok::Ident(a)], [Tok::Ident(b)]) => { check_ident(a, n)?; check_ident(b, n)?; (a.clone(), b.clone()) }
            _ => return Err(format!("line {}: the first two arguments of `hb_HCopy` must be hash variables", n)),
        };
        if src == dst {
            return Err(format!("line {}: `hb_HCopy` cannot copy a hash onto itself (Harbour's self-copy error family, hk195b)", n));
        }
        let start = if parts.len() >= 3 { Some(parse_expr_tokens(parts[2].to_vec(), n)?) } else { None };
        let count = if parts.len() == 4 { Some(parse_expr_tokens(parts[3].to_vec(), n)?) } else { None };
        out.push(Stmt::HCopy(n, src, dst, start, count));
        *i += 1;
        return Ok(());
    }
    if is_builtin(&id, "ains") || is_builtin(&id, "adel") || is_builtin(&id, "afill") {
        // ains P2 stage 2: AIns/ADel/AFill as STATEMENTS
        // over a Dyn-held scalar array (statement-only
        // contract). The head must be a bare variable;
        // subscript heads are a named rejection.
        let mut parts: Vec<&[Tok]> = Vec::new();
        let mut d0a = 0i32;
        let mut last = 0usize;
        for (p, tk) in inner.iter().enumerate() {
            match tk {
                Tok::LBracket | Tok::LParen | Tok::LBrace => d0a += 1,
                Tok::RBracket | Tok::RParen | Tok::RBrace => d0a -= 1,
                Tok::Comma if d0a == 0 => { parts.push(&inner[last..p]); last = p + 1; }
                _ => {}
            }
        }
        parts.push(&inner[last..]);
        let v = match parts[0] {
            [Tok::Ident(v)] => { check_ident(v, n)?; v.clone() }
            _ => return Err(format!("line {}: the first argument of `{}` must be an array variable (subscript forms are not in this increment)", n, id)),
        };
        if is_builtin(&id, "afill") {
            if parts.len() < 2 || parts.len() > 4 {
                return Err(format!("line {}: `AFill` takes two to four arguments", n));
            }
            let val = parse_expr_tokens(parts[1].to_vec(), n)?;
            let start = if parts.len() >= 3 { Some(parse_expr_tokens(parts[2].to_vec(), n)?) } else { None };
            let count = if parts.len() == 4 { Some(parse_expr_tokens(parts[3].to_vec(), n)?) } else { None };
            out.push(Stmt::AFill(n, v, val, start, count));
        } else {
            if parts.len() != 2 {
                return Err(format!("line {}: `{}` takes two arguments", n, id));
            }
            let ie = parse_expr_tokens(parts[1].to_vec(), n)?;
            if is_builtin(&id, "ains") {
                out.push(Stmt::AIns(n, v, ie));
            } else {
                out.push(Stmt::ADel(n, v, ie));
            }
        }
        *i += 1;
        return Ok(());
    }
    // First comma at depth 0: commas inside the bracket
    // index group (a[i, j, k] comma form, hk105/hk108)
    // belong to the head, not to the head/value split.
    let mut d0 = 0i32;
    let mut comma: Option<usize> = None;
    for (p, t) in inner.iter().enumerate() {
        match t {
            Tok::LBracket | Tok::LParen => d0 += 1,
            Tok::RBracket | Tok::RParen => d0 -= 1,
            Tok::Comma if d0 == 0 => { comma = Some(p); break; }
            _ => {}
        }
    }
    let comma = match comma {
        Some(p) => p,
        None => return Err(format!("line {}: `{}` takes two arguments", n, id)),
    };
    let head = &inner[..comma];
    if is_builtin(&id, "hb_hset") {
        // hb_HSet(h, key, value) as a STATEMENT (the
        // functional hash write, hk159/hk161; the hash it
        // returns is out of the statement surface, like
        // AAdd's return). The value side is re-split at
        // its own first depth-0 comma.
        let rest = &inner[comma + 1..];
        let mut d0b = 0i32;
        let mut comma2: Option<usize> = None;
        for (p, tk) in rest.iter().enumerate() {
            match tk {
                Tok::LBracket | Tok::LParen => d0b += 1,
                Tok::RBracket | Tok::RParen => d0b -= 1,
                Tok::Comma if d0b == 0 => { comma2 = Some(p); break; }
                _ => {}
            }
        }
        let comma2 = match comma2 {
            Some(p) => p,
            None => return Err(format!("line {}: `hb_HSet` takes three arguments", n)),
        };
        let ke = parse_expr_tokens(rest[..comma2].to_vec(), n)?;
        let ve = parse_expr_tokens(rest[comma2 + 1..].to_vec(), n)?;
        match head {
            [Tok::Ident(v)] => {
                check_ident(v, n)?;
                out.push(Stmt::HSet(n, v.clone(), ke, ve));
            }
            _ => return Err(format!("line {}: the first argument of `hb_HSet` must be a hash variable", n)),
        }
        *i += 1;
        return Ok(());
    }
    let e = parse_expr_tokens(inner[comma + 1..].to_vec(), n)?;
    match head {
        // `AAdd(::slot, x)` / `ASize(::slot, n)` as a statement: shared arrays
        // keep identity across aliases, so growing a local alias of the DATA
        // read grows the member's array (B2: arrays in DATA).
        [Tok::ColonColon, Tok::Ident(m)] if is_builtin(&id, "aadd") || is_builtin(&id, "asize") => {
            check_ident(m, n)?;
            let tmp = format!("hbc_slotalias_{}_{}", n, out.len());
            out.push(Stmt::Local(n, tmp.clone(), Expr::SelfGet(m.clone())));
            if is_builtin(&id, "aadd") { out.push(Stmt::AAdd(n, tmp, e)); } else { out.push(Stmt::ASize(n, tmp, e)); }
        }
        [Tok::Ident(v)] => {
            check_ident(v, n)?;
            if is_builtin(&id, "hb_hdel") {
                out.push(Stmt::HDel(n, v.clone(), e));
            } else if is_builtin(&id, "hb_hdelat") {
                // hb_HDelAt(h, n) as a STATEMENT
                // (hk187; the hash it returns is out
                // of the statement surface, like
                // hb_HDel's).
                out.push(Stmt::HDelAt(n, v.clone(), e));
            } else if is_builtin(&id, "hb_hfill") {
                // hb_HFill(h, value) as a STATEMENT
                // (hk192; the hash it returns is out
                // of the statement surface).
                out.push(Stmt::HFill(n, v.clone(), e));
            } else if is_builtin(&id, "hb_hsetcasematch") {
                out.push(Stmt::HSetCaseMatch(n, v.clone(), e));
            } else if is_builtin(&id, "hb_hmerge") {
                // hb_HMerge(dst, src) as a STATEMENT
                // (hk164/hk165; the hash it returns is
                // out of the statement surface, like
                // hb_HSet's). The source must be a hash
                // variable too.
                match e {
                    Expr::Var(s) => out.push(Stmt::HMerge(n, v.clone(), s)),
                    _ => return Err(format!("line {}: the second argument of `hb_HMerge` must be a hash variable", n)),
                }
            } else if is_builtin(&id, "aadd") {
                out.push(Stmt::AAdd(n, v.clone(), e));
            } else {
                out.push(Stmt::ASize(n, v.clone(), e));
            }
        }
        _ if matches!(head.first(), Some(Tok::Ident(_)))
            && head.len() >= 6
            && matches!(head[1], Tok::LBracket)
            && matches!(head[head.len() - 1], Tok::RBracket) => {
            // AAdd/ASize on a[i][j]: split the two bracket
            // groups by their own depth so index expressions
            // keep full token freedom.
            let v = match &head[0] { Tok::Ident(v) => v.clone(), _ => unreachable!() };
            check_ident(&v, n)?;
            let mut depth = 0i32;
            let mut rb = 0usize;
            for (p, tk) in head.iter().enumerate().skip(1) {
                match tk {
                    Tok::LBracket | Tok::LParen => depth += 1,
                    Tok::RBracket | Tok::RParen => {
                        depth -= 1;
                        if depth == 0 { rb = p; break; }
                    }
                    _ => {}
                }
            }
            if rb == head.len() - 1 {
                // One bracket group: a[i], a[i, j] or
                // a[i, j, k] in comma form (probe m2
                // extended; hk105/hk108 measured comma).
                let inner = &head[2..rb];
                let mut d2 = 0i32;
                let mut cs: Vec<usize> = Vec::new();
                for (p, tk) in inner.iter().enumerate() {
                    match tk {
                        Tok::LBracket | Tok::LParen => d2 += 1,
                        Tok::RBracket | Tok::RParen => d2 -= 1,
                        Tok::Comma if d2 == 0 => cs.push(p),
                        _ => {}
                    }
                }
                if cs.len() > 2 {
                    return Err(format!("line {}: `{}` on more than three index levels is not in this increment", n, id));
                }
                let mut idxs: Vec<Expr> = Vec::new();
                let mut start = 0usize;
                for &c in &cs {
                    idxs.push(parse_expr_tokens(inner[start..c].to_vec(), n)?);
                    start = c + 1;
                }
                idxs.push(parse_expr_tokens(inner[start..].to_vec(), n)?);
                let mut it = idxs.into_iter();
                let i1 = it.next().unwrap();
                match (it.next(), it.next()) {
                    (None, None) => {
                        if is_builtin(&id, "hb_hdel") || is_builtin(&id, "hb_hdelat") || is_builtin(&id, "hb_hfill") || is_builtin(&id, "hb_hsetcasematch") { return Err(format!("line {}: `{}` takes a hash variable, not a subscript", n, id)); } else if is_builtin(&id, "aadd") { out.push(Stmt::AAddSub(n, v, i1, e)); } else { out.push(Stmt::ASizeSub(n, v, i1, e)); }
                    }
                    (Some(i2), None) => {
                        if is_builtin(&id, "hb_hdel") || is_builtin(&id, "hb_hdelat") || is_builtin(&id, "hb_hfill") || is_builtin(&id, "hb_hsetcasematch") { return Err(format!("line {}: `{}` takes a hash variable, not a subscript", n, id)); } else if is_builtin(&id, "aadd") { out.push(Stmt::AAddSub2(n, v, i1, i2, e)); } else { out.push(Stmt::ASizeSub2(n, v, i1, i2, e)); }
                    }
                    (Some(i2), Some(i3)) => {
                        if is_builtin(&id, "hb_hdel") || is_builtin(&id, "hb_hdelat") || is_builtin(&id, "hb_hfill") || is_builtin(&id, "hb_hsetcasematch") { return Err(format!("line {}: `{}` takes a hash variable, not a subscript", n, id)); } else if is_builtin(&id, "aadd") { out.push(Stmt::AAddSub3(n, v, i1, i2, i3, e)); } else { out.push(Stmt::ASizeSub3(n, v, i1, i2, i3, e)); }
                    }
                    _ => unreachable!(),
                }
                *i += 1;
                return Ok(());
            }
            if rb <= 2 || rb + 1 >= head.len() - 1 || !matches!(head[rb + 1], Tok::LBracket) {
                return Err(format!("line {}: the first argument of `{}` must be a variable, a[i], a[i][j] or a[i][j][k]", n, id));
            }
            // Second group; a third may follow (hk105).
            let mut depth3 = 0i32;
            let mut rb2 = 0usize;
            for (p, tk) in head.iter().enumerate().skip(rb + 1) {
                match tk {
                    Tok::LBracket | Tok::LParen => depth3 += 1,
                    Tok::RBracket | Tok::RParen => {
                        depth3 -= 1;
                        if depth3 == 0 { rb2 = p; break; }
                    }
                    _ => {}
                }
            }
            if rb2 == 0 {
                return Err(format!("line {}: the first argument of `{}` must be a variable, a[i], a[i][j] or a[i][j][k]", n, id));
            }
            let i1 = parse_expr_tokens(head[2..rb].to_vec(), n)?;
            let i2 = parse_expr_tokens(head[rb + 2..rb2].to_vec(), n)?;
            if rb2 + 1 < head.len() - 1 {
                if !matches!(head[rb2 + 1], Tok::LBracket) {
                    return Err(format!("line {}: the first argument of `{}` must be a variable, a[i], a[i][j] or a[i][j][k]", n, id));
                }
                let i3 = parse_expr_tokens(head[rb2 + 2..head.len() - 1].to_vec(), n)?;
                if is_builtin(&id, "hb_hdel") || is_builtin(&id, "hb_hdelat") || is_builtin(&id, "hb_hfill") || is_builtin(&id, "hb_hsetcasematch") {
                    return Err(format!("line {}: `{}` takes a hash variable, not a subscript", n, id));
                } else if is_builtin(&id, "aadd") {
                    out.push(Stmt::AAddSub3(n, v, i1, i2, i3, e));
                } else {
                    out.push(Stmt::ASizeSub3(n, v, i1, i2, i3, e));
                }
            } else if is_builtin(&id, "hb_hdel") || is_builtin(&id, "hb_hdelat") || is_builtin(&id, "hb_hfill") || is_builtin(&id, "hb_hsetcasematch") {
                return Err(format!("line {}: `{}` takes a hash variable, not a subscript", n, id));
            } else if is_builtin(&id, "aadd") {
                out.push(Stmt::AAddSub2(n, v, i1, i2, e));
            } else {
                out.push(Stmt::ASizeSub2(n, v, i1, i2, e));
            }
        }
        [Tok::Ident(v), Tok::LBracket, rest @ .., Tok::RBracket] if !rest.is_empty() && !rest.iter().any(|t| matches!(t, Tok::LBracket | Tok::RBracket)) => {
            check_ident(v, n)?;
            let idx = parse_expr_tokens(rest.to_vec(), n)?;
            if is_builtin(&id, "hb_hdel") || is_builtin(&id, "hb_hdelat") || is_builtin(&id, "hb_hfill") || is_builtin(&id, "hb_hsetcasematch") {
                return Err(format!("line {}: `{}` takes a hash variable, not a subscript", n, id));
            } else if is_builtin(&id, "aadd") {
                out.push(Stmt::AAddSub(n, v.clone(), idx, e));
            } else {
                out.push(Stmt::ASizeSub(n, v.clone(), idx, e));
            }
        }
        _ => return Err(format!("line {}: the first argument of `{}` must be a variable, a[i] or a[i][j]", n, id)),
    }
    *i += 1;
    return Ok(());
}
