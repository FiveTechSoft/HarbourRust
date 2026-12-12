// parse_stmt_go_to_delete, extracted from hbc.rs
// in round 242 (2026-12-11). Split of src/hbc.rs, same
// method as rounds 14-241: the code moved verbatim,
// modulo a uniform four-space dedent of all 203 lines
// (the match sits inside the parse_stmts while loop,
// so it is one level shallower here); the span has no
// blank lines. It carries no multiline-string
// continuations (every line indents at least twelve
// spaces and a string scan finds no odd-quote line),
// so the dedent cannot touch string content. The
// inverse check in move242.py re-indents and compares
// 0 lines different, before writing hbc.rs. Fourth arm
// extraction from parse_stmts, the statement parser:
// the go/goto, skip, request, set index, set order,
// index on, seek, close (bare, alias and databases/
// all), count/sum/locate/continue, select, append
// blank and delete/recall arms (fourteen match arms,
// every one a guarded Ident arm), the first 203 lines
// of the go..memvar cluster right after the round-241
// break/begin/try/field/use cluster; replace, the
// alias->field assignment and memvar stay for later.
// Fourteen replacement arms preserve match order and
// every guard exactly: each arm reproduces its own
// Ident(id) guard verbatim in its own position (the
// request and select guards span three lines, the
// other eleven span two, close-bare spans one) before
// dispatching to this fn -- an or-pattern would apply
// one guard to the whole arm, so it is not used. The
// span carries 13 return statements, all of them
// return Err, no break and 17 standalone continues,
// every one targeting the parse_stmts while loop
// (each arm finishing after advancing i; the index-on
// tag and finishing continues keep their trailing
// comments) and becoming return Ok(()) here, which is
// equivalent because nothing follows the match inside
// that loop, so falling out of the replacement arm
// reaches the next iteration exactly as continue did.
// Those 17 tokens are the only rewritten tokens in
// the span; the inverse check un-rewrites them. The
// Err returns are equivalent because every replacement
// arm propagates this fn's Result with the question
// operator, so the same Err leaves parse_stmts either
// way. Free locals crossing the splice are the
// parse_stmts parameters lines/i/out/depth plus the
// per-line n (Copy) and toks (the current line's
// &Vec<Tok>, borrowed from lines, kept as &Vec to
// match the round-239/240/241 dispatcher signature;
// lines and toks are shared borrows, i and out
// mutable). The arms desugar the DBF command surface
// onto runtime calls: GO/GOTO TOP/BOTTOM/<expr> onto
// dbgotop/dbgobottom/dbgoto, SKIP onto dbskip, inert
// REQUEST of an allowlisted RDD/GT name, SET INDEX TO
// onto ordlistclear/ordlistadd, SET ORDER TO onto
// dbsetorder, INDEX ON <field> TO <file> [DESCENDING]
// and the TAG form onto dbfindexon/dbfindextag, SEEK
// [SOFTSEEK] onto dbseek, CLOSE/CLOSE <alias>/CLOSE
// DATABASES|ALL onto dbclosearea (via a synthesized
// alias send for the alias form) and dbcloseall,
// COUNT/SUM/LOCATE/CONTINUE expanded by dbf_scan_expand
// into synthesized statements reparsed here, SELECT
// <n>/<alias>/(<expr>) onto dbselect/dbselectalias/
// dbselectparen, APPEND BLANK onto dbappend and
// DELETE/RECALL [RECORD <n>] onto dbdelete/dbrecall
// (with a dbgoto first for the RECORD form).
// FREE NAMES: types Expr, Stmt, Tok; fns
// dbf_scan_expand, parse_expr_tokens, parse_stmts;
// thread-local DYN_SEND_LINUX (read once, in the
// index-on arm, to pick the field-name casing). All
// resolve via super::. Closures capture only arm
// parameters and locals (the guard closures capture
// toks/n by reference; the request allowlist and
// close/delete word-list closures capture nothing
// beyond their parameters; the index-on rsplit closure
// captures nothing). Five of the six dispatcher
// parameters are used; lines is not (the close-alias
// and count arms reparse synthesized statements, not
// the input lines), so it carries an underscore prefix
// to keep the round-239/240/241 dispatcher signature.
// Every arm returns (the rewritten continues, or an
// Err), so the match is the fn's tail expression with
// no trailing Ok(()) -- it would be unreachable.
// The extracted match closes with a wildcard
// unreachable arm (round-226 precedent): the fourteen
// arms were exhaustive only together with the rest of
// the parse_stmts match, and the fourteen replacement
// arms dispatch exactly those guarded Idents (every
// guard checked in both places, so no other Ident
// reaches here).
// NAME SHARING: module and fn share the name, so the
// replacement arms qualify to the module path
// (round-200 precedent).

use super::{
    dbf_scan_expand, parse_expr_tokens, parse_stmts, Expr,
    Stmt, Tok, DYN_SEND_LINUX,
};

pub(crate) fn parse_stmt_go_to_delete(_lines: &[(usize, Vec<Tok>)], i: &mut usize, out: &mut Vec<Stmt>, depth: usize, n: usize, toks: &Vec<Tok>) -> Result<(), String> {
    match toks[0].clone() {
        Tok::Ident(id) if (id.eq_ignore_ascii_case("go") || id.eq_ignore_ascii_case("goto"))
            && matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Int(_)) | Some(Tok::Minus) | Some(Tok::KwTo)) => {
            // GO / GOTO command (D4), desugared onto dbGoTop/dbGoBottom/dbGoto.
            // Measured on the pinned oracle (probes d4_go_forms, d4_go_empty,
            // d4_go_var_names, negative/go_to, negative/goto_to_top): the forms
            // are GO|GOTO TOP, GO|GOTO BOTTOM and GO|GOTO <expr>; a TO word is a
            // Harbour syntax error (E0030); TOP/BOTTOM as the only operand
            // wins over a variable of that name only for the keyword spelling.
            if matches!(toks.get(1), Some(Tok::KwTo)) {
                return Err(format!("line {}: GO/GOTO TO is a syntax error in Harbour (E0030; oracle probes go_to, goto_to_top); write GO <n>, GO TOP or GO BOTTOM", n));
            }
            if toks.len() == 2 {
                if let Some(Tok::Ident(w)) = toks.get(1) {
                    if w.eq_ignore_ascii_case("top") || w.eq_ignore_ascii_case("bottom") {
                        let f = if w.eq_ignore_ascii_case("top") { "dbgotop" } else { "dbgobottom" };
                        out.push(Stmt::CallStmt(n, Expr::Call(f.to_string(), vec![])));
                        *i += 1;
                        return Ok(());
                    }
                }
            }
            if matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("record")) {
                return Err(format!("line {}: GO RECORD is outside this increment (use GO <n>)", n));
            }
            let e = parse_expr_tokens(toks[1..].to_vec(), n)?;
            out.push(Stmt::CallStmt(n, Expr::Call("dbgoto".to_string(), vec![e])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("skip")
            && (toks.len() == 1 || matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Int(_)) | Some(Tok::Minus))) => {
            // SKIP command (D4): SKIP [<expr>] over dbSkip. ALIAS/IN forms are not covered.
            if toks.len() == 1 {
                out.push(Stmt::CallStmt(n, Expr::Call("dbskip".to_string(), vec![])));
                *i += 1;
                return Ok(());
            }
            if toks.iter().skip(1).any(|t| matches!(t, Tok::Ident(w) if w.eq_ignore_ascii_case("alias") || w.eq_ignore_ascii_case("in"))) || toks.iter().skip(1).any(|t| matches!(t, Tok::KwIn)) {
                return Err(format!("line {}: SKIP ... ALIAS/IN is outside this increment (single work area)", n));
            }
            let e = parse_expr_tokens(toks[1..].to_vec(), n)?;
            out.push(Stmt::CallStmt(n, Expr::Call("dbskip".to_string(), vec![e])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("request") && toks.len() >= 2
            && toks[1..].iter().enumerate().all(|(k, t)| if k % 2 == 0 { matches!(t, Tok::Ident(w) if ["dbf","dbfntx","dbfcdx","dbffpt","hb_gt_std","hb_gt_std_default"].iter().any(|a| w.eq_ignore_ascii_case(a))) } else { *t == Tok::Comma })
            && toks.len() % 2 == 0 => {
            // REQUEST of an incorporated RDD/GT name inside a body is inert (oracle probe r5), same allowlist as at file level.
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("set") && toks.len() >= 3 && toks[2] == Tok::KwTo
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("index")) => {
            // SET INDEX TO [file]: closes the open indexes, then opens the one file (oracle probes s_setidx2, s_useidx; one file only).
            if toks.len() > 4 || matches!(toks.get(3), Some(Tok::Comma)) { return Err(format!("line {}: SET INDEX TO takes at most one index file name in this increment", n)); }
            out.push(Stmt::CallStmt(n, Expr::Call("ordlistclear".to_string(), vec![])));
            match toks.get(3) {
                None => {}
                Some(Tok::Ident(f)) | Some(Tok::Str(f)) => out.push(Stmt::CallStmt(n, Expr::Call("ordlistadd".to_string(), vec![Expr::Str(f.clone())]))),
                _ => return Err(format!("line {}: SET INDEX TO takes an identifier or a string file name in this increment", n)),
            }
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("set") && toks.len() >= 4 && toks[2] == Tok::KwTo
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("order")) => {
            // SET ORDER TO <expr>: dbSetOrder(<expr>) (oracle probe s_setord).
            if matches!(toks.get(3), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("tag")) { return Err(format!("line {}: SET ORDER TO TAG is outside this increment (numeric order only)", n)); }
            let e = parse_expr_tokens(toks[3..].to_vec(), n)?;
            out.push(Stmt::CallStmt(n, Expr::Call("dbsetorder".to_string(), vec![e])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("index")
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("on")) => {
            // INDEX ON <field> TO <file> [DESCENDING] (TYPES-10), desugared onto dbfindexon.
            // Measured on the pinned oracle (probes t10 c1/c2/e1/o1/o2/st2/k5/mp1): the
            // file is created or silently overwritten (open or not), any open order is
            // closed, the new order becomes the active one and the pointer moves to its
            // top. Subset: the key is one bare field identifier; a computed key
            // expression (UPPER(f), f+f, ...) is a named rejection here. The
            // native Linux keeps the written expression for the NTX header;
            // the unchanged runtime resolves the field case-insensitively.
            if let [_, _, Tok::Ident(field), Tok::Ident(keyword), Tok::Ident(tag)] = toks.as_slice() {
                if keyword.eq_ignore_ascii_case("tag") {
                    out.push(Stmt::CallStmt(n, Expr::Call("dbfindextag".to_string(), vec![Expr::Str(field.to_ascii_uppercase()), Expr::Str(tag.to_ascii_uppercase()), Expr::Log(false)])));
                    *i += 1;
                    return Ok(()); // the selected workarea supplies the driver and file path
                } // one literal structural tag; TO and other clauses stay separate
            } // finished testing the TAG-only shape
            let to = match toks.iter().position(|t| matches!(t, Tok::KwTo)) {
                Some(p) => p,
                None => return Err(format!("line {}: INDEX ON expects TO <file>", n)),
            }; // TO separates the key from the target file
            let field = match &toks[2..to] {
                [Tok::Ident(f)] => f.clone(),
                _ => return Err(format!("line {}: INDEX ON with a computed key expression is outside this increment (single field name)", n)),
            }; // the key of this increment is one bare field name
            let file = match toks.get(to + 1) {
                Some(Tok::Ident(f)) | Some(Tok::Str(f)) => f.clone(),
                _ => return Err(format!("line {}: INDEX ON TO takes one index file name (identifier or string)", n)),
            }; // the target file follows the TO word
            let (mut desc, mut k) = (false, to + 2);
            while k < toks.len() {
                match &toks[k] {
                    Tok::Ident(w) if w.eq_ignore_ascii_case("descending") && !desc => { desc = true; k += 1; }
                    _ => return Err(format!("line {}: INDEX ON clause outside this increment (only DESCENDING)", n)),
                } // one clause at a time
            } // DESCENDING is the only admitted clause
            let base = file.rsplit(|c| c == '/' || c == '\\').next().unwrap_or("");
            let path = if base.contains('.') { file.clone() } else { format!("{}.ntx", file) };
            out.push(Stmt::CallStmt(n, Expr::Call("dbfindexon".to_string(), vec![Expr::Str(if DYN_SEND_LINUX.with(|native| native.get()) { field } else { field.to_ascii_uppercase() }), Expr::Str(path), Expr::Log(desc)])));
            *i += 1;
            return Ok(()); // the desugared call replaces the command line
        } // end of the INDEX ON command arm
        Tok::Ident(id) if id.eq_ignore_ascii_case("seek") && toks.len() >= 2
            && !matches!(toks.get(1), Some(Tok::Assign) | Some(Tok::LParen) | Some(Tok::Colon) | Some(Tok::Eq)) => {
            // SEEK <expr> [SOFTSEEK] -> dbSeek(expr[, .T.]); LAST stays rejected.
            let (body, soft) = match toks.last() { Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("softseek") && toks.len() >= 3 => (&toks[1..toks.len() - 1], true), _ => (&toks[1..], false) };
            if matches!(body.last(), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("last")) { return Err(format!("line {}: SEEK ... LAST is outside this increment", n)); }
            let e = parse_expr_tokens(body.to_vec(), n)?;
            let mut args = vec![e];
            if soft { args.push(Expr::Log(true)); }
            out.push(Stmt::CallStmt(n, Expr::Call("dbseek".to_string(), args)));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("close") && toks.len() == 1 => {
            // CLOSE: close the selected area (oracle probes q_close, w_fn1/w_fn3: same as dbCloseArea()).
            out.push(Stmt::CallStmt(n, Expr::Call("dbclosearea".to_string(), vec![])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("close") && toks.len() == 2
            && matches!(toks.get(1), Some(Tok::Ident(w)) if !["databases","all","index","alternate","format","procedure","indexes","sdf","delimited"].iter().any(|k| w.eq_ignore_ascii_case(k))) => {
            // CLOSE <alias>: alias->(dbCloseArea()); an unknown alias raises BASE/1002 like the oracle (probe closeunused).
            let synth = vec![(n, vec![toks[1].clone(), Tok::Minus, Tok::Gt, Tok::LParen, Tok::Ident("dbclosearea".to_string()), Tok::LParen, Tok::RParen, Tok::RParen])];
            let mut j = 0usize;
            parse_stmts(&synth, &mut j, out, depth.max(1))?;
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("close") && toks.len() == 2
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("databases") || w.eq_ignore_ascii_case("all")) => {
            // CLOSE DATABASES / CLOSE ALL (D6a): close every area, then area 1 is selected (probe d6_select_basic).
            out.push(Stmt::CallStmt(n, Expr::Call("dbcloseall".to_string(), vec![])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("count") || id.eq_ignore_ascii_case("sum") || id.eq_ignore_ascii_case("locate") || id.eq_ignore_ascii_case("continue"))
            && (if id.eq_ignore_ascii_case("continue") { toks.len() == 1 } else { matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::KwTo) | Some(Tok::KwFor) | Some(Tok::KwWhile) | Some(Tok::KwNext)) }) => {
            // COUNT / SUM / LOCATE / CONTINUE (D7): expanded into DO WHILE loops over SKIP (oracle probes d7_count, d7_sum, d7_locate).
            let synth = dbf_scan_expand(&id[..], toks, n, depth)?;
            let mut j = 0usize;
            parse_stmts(&synth, &mut j, out, depth.max(1))?;
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("select") && toks.len() >= 2
            && matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Int(_)) | Some(Tok::LParen))
            && (!matches!(toks.get(1), Some(Tok::LParen)) || parse_expr_tokens(toks[1..].to_vec(), n).is_ok()) => {
            // SELECT command (D6a): SELECT <n>, SELECT <alias> (an identifier is always an alias name), SELECT (<expr>).
            // `select(` stays a call. Measured: probes d6_select_basic, d6_select_reuse.
            if matches!(toks.get(1), Some(Tok::LParen)) {
                let e = parse_expr_tokens(toks[1..].to_vec(), n)?;
                // Marker: the post-parse pass makes it the command, or a plain call when the program defines its own `select`.
                out.push(Stmt::CallStmt(n, Expr::Call("dbselectparen".to_string(), vec![e])));
            } else if toks.len() != 2 {
                return Err(format!("line {}: SELECT expects one area number, alias name or parenthesized expression", n));
            } else if let Some(Tok::Int(v)) = toks.get(1) {
                let e = parse_expr_tokens(vec![Tok::Int(v.clone())], n)?;
                out.push(Stmt::CallStmt(n, Expr::Call("dbselect".to_string(), vec![e])));
            } else if let Some(Tok::Ident(a)) = toks.get(1) {
                out.push(Stmt::CallStmt(n, Expr::Call("dbselectalias".to_string(), vec![Expr::Str(a.to_ascii_uppercase())])));
            }
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("append")
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("blank")) && toks.len() == 2 => {
            // APPEND BLANK (D5) over dbAppend (measured: probes d5_append_blank, d5_append_empty).
            out.push(Stmt::CallStmt(n, Expr::Call("dbappend".to_string(), vec![])));
            *i += 1;
            return Ok(());
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("delete") || id.eq_ignore_ascii_case("recall"))
            && (toks.len() == 1 || matches!(toks.get(1), Some(Tok::Ident(w)) if ["record","next","all","rest"].iter().any(|k| w.eq_ignore_ascii_case(k))) || matches!(toks.get(1), Some(Tok::KwFor) | Some(Tok::KwWhile) | Some(Tok::KwNext))) => {
            // DELETE / RECALL (D5): the current record, or RECORD <n> (the oracle moves to
            // that record first, probe d5_delete_scopes), over dbDelete / dbRecall.
            let f = if id.eq_ignore_ascii_case("delete") { "dbdelete" } else { "dbrecall" };
            if toks.len() == 1 {
                out.push(Stmt::CallStmt(n, Expr::Call(f.to_string(), vec![])));
            } else if matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("record")) && toks.len() > 2 {
                let e = parse_expr_tokens(toks[2..].to_vec(), n)?;
                out.push(Stmt::CallStmt(n, Expr::Call("dbgoto".to_string(), vec![e])));
                out.push(Stmt::CallStmt(n, Expr::Call(f.to_string(), vec![])));
            } else {
                return Err(format!("line {}: {} with a NEXT/ALL/REST/FOR/WHILE scope is outside this increment (current record or RECORD <n> only)", n, id.to_ascii_uppercase()));
            }
            *i += 1;
            return Ok(());
        }
        _ => unreachable!("parse_stmt_go_to_delete: only go/skip/request/set/index/seek/close/count/select/append/delete reach here"),
    }
}
