// parse_stmt_break_begin_try_field_use, extracted
// from hbc.rs in round 241 (2026-12-11). Split of
// src/hbc.rs, same method as rounds 14-240: the code
// moved verbatim, modulo a uniform four-space dedent
// of all 227 lines (the match sits inside the
// parse_stmts while loop, so it is one level shallower
// here); the span has no blank lines. It carries no
// multiline-string continuations (every line indents
// at least twelve spaces and a string scan finds no
// odd-quote line), so the dedent cannot touch string
// content. The inverse check in move241.py re-indents
// and compares 0 lines different, before writing
// hbc.rs. Third arm extraction from parse_stmts, the
// statement parser: the two break arms, begin, try,
// field and use arms (six match arms, every one a
// guarded Ident arm), the cluster right after the
// round-240 local/question/exit/loop/do cluster. Six
// replacement arms preserve match order and every
// guard exactly: each arm reproduces its own
// Ident(id) guard verbatim in its own position (the
// second break guard and the use guard span two
// lines, reproduced as two lines) before dispatching
// to this fn -- an or-pattern would apply one guard
// to the whole arm, so it is not used, and the two
// break arms keep their relative order (parenthesized
// Break(value) first, bare/command BREAK second). The
// span carries 17 return statements, all of them
// return Err, no break and four continues: one inline
// continue inside the FIELD name-list loop stays
// verbatim, and the three standalone continues target
// the parse_stmts while loop (FIELD finishing, bare
// USE closing the area, USE finishing) and become
// return Ok(()) here, which is equivalent because
// nothing follows the match inside that loop, so
// falling out of the replacement arm reaches the next
// iteration exactly as continue did. Those three
// tokens are the only rewritten tokens in the span;
// the inverse check un-rewrites them. The Err returns
// are equivalent because every replacement arm
// propagates this fn's Result with the question
// operator, so the same Err leaves parse_stmts either
// way. Free locals crossing the splice are the
// parse_stmts parameters lines/i/out/depth plus the
// per-line n (Copy) and toks (the current line's
// &Vec<Tok>, borrowed from lines, kept as &Vec to
// match the round-239/240 dispatcher signature; lines
// and toks are shared borrows, i and out mutable).
// The break arms parse Break(value) and bare/command
// BREAK (NIL or expression). The begin arm parses
// BEGIN SEQUENCE [WITH {|x| Break(x)}] / RECOVER
// [USING var] / END, recursing into parse_stmts for
// body and recover body and marking a plain sequence
// with PLAIN_SEQ. The try arm parses TRY / CATCH
// [var] / FINALLY / END, recursing likewise. The
// field arm parses FIELD name list [IN alias] into
// internal FIELD marker statements. The use arm parses
// bare USE (dbclosearea) and USE file [ALIAS/NEW/
// SHARED/EXCLUSIVE/READONLY/INDEX clauses] into the
// dbusearea/ordlistadd desugaring.
// FREE NAMES: types Expr, Stmt, Tok; fns check_ident,
// parse_expr_tokens, parse_stmts; constant PLAIN_SEQ;
// thread-locals AMP_MEMVARS, PARSE_MEMVARS. All
// resolve via super::. Closures capture only arm
// parameters and locals (the thread-local closures
// capture the recover/catch/field name by reference;
// the USE alias-derivation closures capture nothing
// beyond their parameters). All six dispatcher
// parameters are used, so no underscore prefixes.
// The extracted match closes with a wildcard
// unreachable arm (round-226 precedent): the six arms
// were exhaustive only together with the rest of the
// parse_stmts match, and the six replacement arms
// dispatch exactly those guarded Idents (every guard
// checked in both places, so no other Ident reaches
// here).
// NAME SHARING: module and fn share the name, so the
// replacement arms qualify to the module path
// (round-200 precedent).

use super::{
    check_ident, parse_expr_tokens, parse_stmts, Expr,
    Stmt, Tok, AMP_MEMVARS, PARSE_MEMVARS, PLAIN_SEQ,
};

pub(crate) fn parse_stmt_break_begin_try_field_use(lines: &[(usize, Vec<Tok>)], i: &mut usize, out: &mut Vec<Stmt>, depth: usize, n: usize, toks: &Vec<Tok>) -> Result<(), String> {
    match toks[0].clone() {
        Tok::Ident(id) if id.eq_ignore_ascii_case("break") && toks.len() >= 4 && toks[1] == Tok::LParen && toks[toks.len() - 1] == Tok::RParen => {
            // Break( value ): unwind to the nearest active TRY (Harbour
            // Break(); statement form only in this increment).
            let e = parse_expr_tokens(toks[2..toks.len() - 1].to_vec(), n)?;
            out.push(Stmt::Break(n, e));
            *i += 1;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("break") &&
            (toks.len()==1 || !matches!(toks[1],Tok::LParen|Tok::Assign|Tok::Eq)) => {
            // Harbour command spelling: a bare BREAK carries NIL.
            // Parenthesized Break(value) retains its existing parser;
            // empty Break() is a Harbour syntax error, not bare BREAK.
            let e=if toks.len()==1 {Expr::Nil}else{parse_expr_tokens(toks[1..].to_vec(),n)?};
            out.push(Stmt::Break(n,e));
            *i+=1;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("begin") && toks.len() >= 2 && matches!(&toks[1], Tok::Ident(s) if s.eq_ignore_ascii_case("sequence")) => {
            // BEGIN SEQUENCE [WITH <block>] ... RECOVER [USING <var>] ... END [SEQUENCE]
            // Harbour-native spelling of the TRY/CATCH machinery (same hbc_seq_*
            // semantics): mapped onto Stmt::Try. The WITH block is accepted and
            // discarded - with RECOVER present it is inert (oracle spec usage);
            // A bare no-RECOVER sequence consumes BREAK like an empty catch.
            // WITH without RECOVER stays closed: its error-block semantics differ.
            // SEQWITH1: the WITH block IS the error handler (oracle probes sw_a1/a2/a5: it runs with the error
            // object; its return value is the substitute result when it does not Break). Only the handler
            // `{|x| Break(x)}` is the TRY/CATCH machinery this arm lowers to (Harbour compiles TRY as
            // BEGIN SEQUENCE WITH such a block); any other WITH block was silently dropped before this package
            // (false accept), now a named rejection.
            if toks.len() > 2 {
                let ok = toks.len() == 12 && toks[11] == Tok::RBrace
                    && matches!(&toks[2], Tok::Ident(w) if w.eq_ignore_ascii_case("with"))
                    && toks[3] == Tok::LBrace && toks[4] == Tok::Pipe
                    && toks[6] == Tok::Pipe && matches!(&toks[7], Tok::Ident(b) if b.eq_ignore_ascii_case("break"))
                    && toks[8] == Tok::LParen && toks[10] == Tok::RParen
                    && matches!((&toks[5], &toks[9]), (Tok::Ident(a), Tok::Ident(b)) if a.eq_ignore_ascii_case(b));
                if !ok {
                    return Err(format!("line {}: `begin sequence` WITH <block> other than {{|x| Break(x)}} is outside this increment (the block is the error handler: ErrorBlock semantics are a named limit)", n));
                }
            }
            *i += 1;
            let mut body = Vec::new();
            parse_stmts(lines, i, &mut body, depth + 1)?;
            let mut catch: Option<(Option<String>, Vec<Stmt>)> = None;
            if *i < lines.len() {
                if let Tok::Ident(cid) = &lines[*i].1[0] {
                    if cid.eq_ignore_ascii_case("recover") {
                        let cn = lines[*i].0;
                        let var = match (lines[*i].1.get(1), lines[*i].1.get(2)) {
                            (Some(Tok::Ident(u)), Some(Tok::Ident(v))) if u.eq_ignore_ascii_case("using") => { check_ident(v, cn)?; Some(v.clone()) }
                            _ => None,
                        };
                        if let Some(v) = &var {
                            AMP_MEMVARS.with(|c| c.borrow_mut().insert(v.to_ascii_uppercase()));
                            if PARSE_MEMVARS.with(|c| c.borrow().contains(&v.to_ascii_uppercase())) {
                                return Err(format!("line {}: RECOVER variable `{}` is a PRIVATE/PUBLIC (MEMVAR) binding; the recover variable must be a LOCAL in this increment", cn, v));
                            }
                        }
                        *i += 1;
                        let mut cbody = Vec::new();
                        parse_stmts(lines, i, &mut cbody, depth + 1)?;
                        if let Some(v) = &var {
                            cbody.insert(0, Stmt::CatchBind(cn, v.clone()));
                        }
                        catch = Some((var, cbody));
                    }
                }
            }
            if catch.is_none() {
                if toks.len()!=2 {
                    return Err(format!("line {}: `begin sequence` WITH without `recover` is outside this increment", n));
                }
                catch=Some((None,Vec::new()));
            }
            if *i >= lines.len() || !matches!(&lines[*i].1[0], Tok::Ident(eid) if eid.eq_ignore_ascii_case("end")) {
                return Err(format!("line {}: `begin sequence` without `end`", n));
            }
            *i += 1;
            out.push(Stmt::Try(if toks.len()==2 { n | PLAIN_SEQ } else { n }, body, catch, None));
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("try") && toks.len() == 1 => {
            // TRY ... [CATCH [var]] ... [FINALLY] ... END - the
            // compatibility-header shape (TRY/CATCH/FINALLY over BEGIN SEQUENCE /
            // RECOVER / ALWAYS), measured against the oracle pin:
            // CATCH receives the error value, FINALLY always runs, an
            // uncaught error keeps unwinding after FINALLY, nesting and
            // cross-function unwinding work, RETURN/EXIT from within the
            // TRY body are Harbour compile errors (E0025 parity, checked
            // in check_stmts). At least one of CATCH/FINALLY is required.
            *i += 1;
            let mut body = Vec::new();
            parse_stmts(lines, i, &mut body, depth + 1)?;
            let mut catch: Option<(Option<String>, Vec<Stmt>)> = None;
            let mut finally: Option<Vec<Stmt>> = None;
            if *i < lines.len() {
                if let Tok::Ident(cid) = &lines[*i].1[0] {
                    if cid.eq_ignore_ascii_case("catch") && (lines[*i].1.len() == 1 || (lines[*i].1.len() == 2 && matches!(&lines[*i].1[1], Tok::Ident(_)))) {
                        let cn = lines[*i].0;
                        let var = match lines[*i].1.get(1) {
                            Some(Tok::Ident(v)) => { check_ident(v, cn)?; Some(v.clone()) }
                            _ => None,
                        };
                        if let Some(v) = &var {
                            AMP_MEMVARS.with(|c| c.borrow_mut().insert(v.to_ascii_uppercase()));
                            if PARSE_MEMVARS.with(|c| c.borrow().contains(&v.to_ascii_uppercase())) {
                                return Err(format!("line {}: CATCH variable `{}` is a PRIVATE/PUBLIC (MEMVAR) binding; the catch variable must be a LOCAL in this increment", cn, v));
                            }
                        }
                        *i += 1;
                        let mut cbody = Vec::new();
                        parse_stmts(lines, i, &mut cbody, depth + 1)?;
                        if let Some(v) = &var {
                            cbody.insert(0, Stmt::CatchBind(cn, v.clone()));
                        }
                        catch = Some((var, cbody));
                    }
                }
            }
            if *i < lines.len() {
                if let Tok::Ident(fid) = &lines[*i].1[0] {
                    if fid.eq_ignore_ascii_case("finally") && lines[*i].1.len() == 1 {
                        *i += 1;
                        let mut fbody = Vec::new();
                        parse_stmts(lines, i, &mut fbody, depth + 1)?;
                        finally = Some(fbody);
                    }
                }
            }
            if catch.is_none() && finally.is_none() {
                return Err(format!("line {}: `try` needs a `catch` or a `finally` block (xHarbour rule)", n));
            }
            if *i >= lines.len() || !matches!(&lines[*i].1[0], Tok::Ident(eid) if eid.eq_ignore_ascii_case("end")) || lines[*i].1.len() != 1 {
                return Err(format!("line {}: `try` without `end`", n));
            }
            *i += 1;
            out.push(Stmt::Try(n, body, catch, finally));
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("field") && matches!(toks.get(1), Some(Tok::Ident(_))) => {
            // FIELD a, b [IN alias] (D2): declaration only. Lowered to marker
            // statements that main() strips into a per-function table before any
            // analysis; the marker never reaches the checker or codegen.
            let mut names: Vec<String> = Vec::new();
            let mut k = 1usize;
            loop {
                match toks.get(k) {
                    Some(Tok::Ident(f)) => { names.push(f.clone()); AMP_MEMVARS.with(|c| c.borrow_mut().insert(f.to_ascii_uppercase())); k += 1; }
                    _ => return Err(format!("line {}: FIELD expects a field name list", n)),
                }
                match toks.get(k) {
                    Some(Tok::Comma) => { k += 1; continue; }
                    _ => break,
                }
            }
            let mut alias = String::new();
            if matches!(toks.get(k), Some(Tok::KwIn)) {
                match toks.get(k + 1) {
                    Some(Tok::Ident(a)) if k + 2 == toks.len() => alias = a.to_ascii_uppercase(),
                    _ => return Err(format!("line {}: FIELD ... IN expects one alias name", n)),
                }
            } else if k != toks.len() {
                return Err(format!("line {}: FIELD: unexpected token after the name list", n));
            }
            for f in names {
                out.push(Stmt::CallStmt(n, Expr::Call(super::builtin_names::INTERNAL_FIELD_DECL.into(), vec![Expr::Str(f), Expr::Str(alias.clone())])));
            }
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("use")
            && (toks.len() == 1 || matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Str(_)))) => {
            // `use(` stays an ordinary call (tests t695/t887 define a function named use); USE (expr) is not a command here.
            // USE command (D1): desugared onto dbUseArea/dbCloseArea with the
            // literal six-argument form. Measured on the pinned oracle
            // (probes use_forms, use_readonly_write, use_dup_alias): default
            // driver from RddSetDefault (initially DBFNTX natively), default extension .dbf, alias = upper-cased file
            // stem unless ALIAS is given, clauses accepted in any order,
            // default open is exclusive read-write, bare USE closes the area.
            if toks.len() == 1 {
                out.push(Stmt::CallStmt(n, Expr::Call("dbclosearea".to_string(), vec![])));
                *i += 1;
                return Ok(());
            }
            let file = match &toks[1] { Tok::Ident(f) | Tok::Str(f) => f.clone(), _ => unreachable!() };
            let (mut alias, mut new, mut shared, mut excl, mut ro) = (None::<String>, false, false, false, false);
            let mut idx: Option<String> = None;
            let mut driver: Option<String> = None;
            let mut k = 2usize;
            while k < toks.len() {
                let w = match &toks[k] { Tok::Ident(w) => w.to_ascii_lowercase(), _ => return Err(format!("line {}: USE: unexpected token after the file name", n)) };
                match w.as_str() {
                    "alias" => {
                        match toks.get(k + 1) {
                            Some(Tok::Ident(a)) | Some(Tok::Str(a)) if alias.is_none() => { alias = Some(a.to_ascii_uppercase()); k += 2; }
                            _ => return Err(format!("line {}: USE ALIAS expects one alias name (identifier or string), once", n)),
                        }
                    }
                    "new" => { new = true; k += 1; }
                    "exclusive" => { excl = true; k += 1; }
                    "shared" => { shared = true; k += 1; }
                    "readonly" => { ro = true; k += 1; }
                    "index" => {
                        match (toks.get(k + 1), toks.get(k + 2)) {
                            (Some(Tok::Ident(f)) | Some(Tok::Str(f)), after) if idx.is_none() && !matches!(after, Some(Tok::Comma)) => { idx = Some(f.clone()); k += 2; }
                            _ => return Err(format!("line {}: USE INDEX takes one index file name (identifier or string), once; an index list is outside this increment", n)),
                        }
                    }
                    "via" => {
                        match toks.get(k + 1) {
                            Some(Tok::Ident(v)) | Some(Tok::Str(v)) if driver.is_none() && (v.eq_ignore_ascii_case("DBFNTX") || v.eq_ignore_ascii_case("DBFCDX")) => {
                                driver=Some(v.to_ascii_uppercase()); k+=2;
                            }
                            _ => return Err(format!("line {}: USE VIA expects literal DBFNTX or DBFCDX once", n)),
                        }
                    }
                    _ => return Err(format!("line {}: USE: unknown clause `{}`", n, w)),
                }
            }
            if shared && excl { return Err(format!("line {}: USE cannot combine SHARED and EXCLUSIVE", n)); }
            let base = file.rsplit(|c| c == '/' || c == '\\').next().unwrap_or("").to_string();
            let path = if base.contains('.') { file.clone() } else { format!("{}.dbf", file) };
            let alias = match alias {
                Some(a) => a,
                None => {
                    let stem = base.split('.').next().unwrap_or("").to_ascii_uppercase();
                    if stem.is_empty() || !stem.chars().all(|c| c.is_ascii_alphanumeric() || c == '_') || stem.chars().next().map_or(true, |c| c.is_ascii_digit()) {
                        return Err(format!("line {}: USE cannot derive an alias from this file name; write ALIAS name", n));
                    }
                    stem
                }
            };
            out.push(Stmt::CallStmt(n, Expr::Call("dbusearea".to_string(), vec![
                Expr::Log(new), driver.map(Expr::Str).unwrap_or(Expr::Nil), Expr::Str(path), Expr::Str(alias), Expr::Log(shared), Expr::Log(ro)])));
            if let Some(f) = idx { out.push(Stmt::CallStmt(n, Expr::Call("ordlistadd".to_string(), vec![Expr::Str(f)]))); }
            *i += 1;
            return Ok(());
        }
        _ => unreachable!("parse_stmt_break_begin_try_field_use: only break/begin/try/field/use reach here"),
    }
    Ok(())
}
