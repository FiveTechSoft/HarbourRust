// parse_stmts_dispatch, extracted from hbc.rs
// in round 265 (2026-12-12). Split of src/hbc.rs,
// same method as rounds 14-264: the code moved
// verbatim, modulo a uniform four-space dedent
// (the span was the whole body of parse_stmts,
// one level shallower here). No line is exempt
// from the dedent: the span has no blank lines,
// no column-0 lines, no line ending with a
// backslash (so no backslash continuation can be
// touched), no odd-quote lines and no raw or
// multiline string literals; the multiline match
// guards are plain code lines whose relative
// indentation the uniform dedent preserves. The
// inverse check in move265.py re-indents and
// compares 0 lines different, before writing
// hbc.rs.
// Re-measured after round 264: parse_stmts is
// 269 lines (body 267) with twenty-one call lines
// in extracted modules (function_body,
// implicit_main, method_body, static_decl and the
// parse_stmt_* arm modules) plus one recursive
// call inside the span itself (the STATIC
// declaration rewrite): the depth-0 LAST_LOCATE /
// SCAN_ST reset, the nesting-depth guard, the
// STATIC and WAIT statement forms, the block
// terminator returns/rejects, and the ordered
// dispatch match over statement heads to the
// already-extracted parse_stmt_* arm helpers.
// Alternatives studied and left: parse_units
// (245) and layout_locals (240, recursing) are
// whole-body candidates of the same kind but
// smaller; real_main (393) still needs a
// non-self-referential span (pos borrows args /
// default_output), and check_stmts (935) still
// needs the enum-observe design for its
// post-match observe. parse_stmts goes now
// because its whole body is one self-contained
// statement-dispatch unit, like type_expr
// (round 261), apply_moves (round 262), cg_func
// (round 263) and finalize_trace (round 264),
// and it is the largest of the clean whole-body
// candidates.
// DESIGN (whole body as one helper): the arm
// helpers were extracted in earlier rounds; what
// remains is the ordered guard chain itself,
// whose arm order is the disambiguation contract
// (specific DBF/ident heads before the generic
// Ident arm, terminators before dispatch), so
// splitting it would scatter that ordering
// across files. The whole body is 267 lines and
// its inputs and output are already exactly the
// caller's: lines, i, out and depth in,
// Result<(), String> out. The caller keeps the
// fn name and type all twenty-one external call
// lines use and one line:
//   parse_stmts_dispatch::parse_stmts_dispatch(
//       lines, i, out, depth)
// The one recursive call inside the span names
// parse_stmts, imported from super::, so it
// resolves to the wrapper exactly as the
// extracted arm modules' recursive calls do.
// EQUIVALENCE: every statement runs in the
// original order exactly once; nothing is
// evaluated in the caller beyond passing the
// same references and the Copy depth. The 25
// returns and 11 continues in the span keep
// their targets (the helper's own return and
// its while loop, the same shapes as the
// original fn); the two break words are string
// literals naming the BREAK statement head.
// Side effects are the same thread-local writes
// and reads (LAST_LOCATE, SCAN_ST, QUIT_USED),
// each exactly as before inside the helper.
// Closures in the span capture only locals of
// the span itself, as before.
// FREE NAMES: types Expr, Stmt, Tok; fns
// is_builtin, parse_expr_tokens, parse_ret_expr,
// parse_stmts (the wrapper, for the recursion);
// modules const_array_init,
// parse_stmt_break_begin_try_field_use,
// parse_stmt_builtin_mutate,
// parse_stmt_for_while_switch_if,
// parse_stmt_go_to_delete, parse_stmt_ident_tail,
// parse_stmt_local_question_exit_loop_do,
// parse_stmt_private_to_self,
// parse_stmt_replace_dbcreate,
// parse_stmt_set_bracket, tok_shape; const
// MAX_DEPTH; thread-locals LAST_LOCATE, QUIT_USED,
// SCAN_ST. All resolve via super::. NAME
// SHARING: module and fn share the name, so the
// caller qualifies to the module path
// (round-200 precedent).

use super::{
    check_ident, const_array_init, is_builtin, parse_expr_tokens,
    parse_ret_expr, parse_stmt_break_begin_try_field_use,
    parse_stmt_builtin_mutate, parse_stmt_for_while_switch_if,
    parse_stmt_go_to_delete, parse_stmt_ident_tail,
    parse_stmt_local_question_exit_loop_do,
    parse_stmt_private_to_self, parse_stmt_replace_dbcreate,
    parse_stmt_set_bracket, parse_stmts, tok_shape, Expr,
    Stmt, Tok, LAST_LOCATE, MAX_DEPTH, QUIT_USED, SCAN_ST,
};

pub(crate) fn parse_stmts_dispatch(lines: &[(usize, Vec<Tok>)], i: &mut usize, out: &mut Vec<Stmt>, depth: usize) -> Result<(), String> {
if depth == 0 { LAST_LOCATE.with(|l| *l.borrow_mut() = None); SCAN_ST.with(|c| *c.borrow_mut() = (0, false, false, Vec::new())); }
if depth > MAX_DEPTH {
    return Err("nesting too deep (64 levels max)".to_string());
}
while *i < lines.len() {
    let (n, toks) = &lines[*i];
    let n = *n;
    if matches!(&toks[0], Tok::Ident(k) if k.eq_ignore_ascii_case("static")) {
        if toks.get(1) == Some(&Tok::KwFunction) { return Ok(()); }
        if depth != 0 { return Err(format!("line {}: STATIC declarations inside a control-flow block are not in this increment", n)); }
        let mut declaration = toks.clone();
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
        continue;
    }
    if matches!(&toks[0],Tok::Ident(k) if k.eq_ignore_ascii_case("wait")) && toks.get(1)!=Some(&Tok::LParen) {
        if toks.len()==1 {out.push(Stmt::CallStmt(n,Expr::Call("hrbase_wait".to_string(),vec![])));*i+=1;continue;}
        if let [_,Tok::Str(prompt)]=toks.as_slice() {out.push(Stmt::CallStmt(n,Expr::Call("hrbase_wait".to_string(),vec![Expr::Str(prompt.clone())])));*i+=1;continue;}
        return Err(format!("line {}: WAIT supports no argument or one literal string prompt in this increment",n));
    }
    match toks[0].clone() {
        Tok::KwInit | Tok::KwExit if toks.get(1) == Some(&Tok::KwFunction) => return Ok(()),
        Tok::KwFunction => return Ok(()),
        Tok::KwMethod | Tok::KwCreate => return Ok(()),
        Tok::KwReturn if depth == 0 => return Ok(()),
        Tok::KwReturn => {
            // Early return inside a block (oracles hk378-hk381): a
            // BARE `return` is Harbour-valid anywhere and returns NIL
            // (hk378: inside an `if`, hk380: inside `do while`, hk381:
            // inside a `do case` arm); it maps to the same Ret(None)
            // the closing top-level bare return already uses, so the
            // existing single-epilogue cleanup is preserved untouched.
            let stmt = match toks.len() {
                1 => Stmt::Ret(n, None),
                // `return nil` IS a value since v2c: NIL is a real
                // tagged value, so an early nil return unifies with the
                // other returns like any expression (probe n2 order-
                // independence).
                2 if toks[1] == Tok::KwNil => Stmt::Ret(n, None),
                _ => parse_ret_expr(toks[1..].to_vec(), n)?,
            };
            out.push(stmt);
            *i += 1;
        }
        Tok::KwElseif | Tok::KwElse | Tok::KwEndif => {
            if depth == 0 {
                return Err(format!("line {}: `elseif`/`else`/`endif` without `if`", n));
            }
            return Ok(());
        }
        Tok::KwEnddo => {
            if depth == 0 {
                return Err(format!("line {}: `enddo` without `while`", n));
            }
            return Ok(());
        }
        Tok::KwNext => {
            if depth == 0 {
                return Err(format!("line {}: `next` without `for`", n));
            }
            return Ok(());
        }
        Tok::KwEndswitch => {
            if depth == 0 {
                return Err(format!("line {}: `endswitch` without `switch`", n));
            }
            return Ok(());
        }
        Tok::KwFor | Tok::KwWhile | Tok::KwSwitch | Tok::KwIf => {
            parse_stmt_for_while_switch_if::parse_stmt_for_while_switch_if(lines, i, out, depth, n, toks)?;
        }
        Tok::KwLocal | Tok::Question | Tok::QuestionQ | Tok::KwExit | Tok::KwLoop => {
            parse_stmt_local_question_exit_loop_do::parse_stmt_local_question_exit_loop_do(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("activate")
            && matches!(toks.get(1), Some(Tok::Ident(kind)) if ["window", "dialog", "form"].contains(&kind.as_str())) => {
            out.extend(parse_activate_gui(toks, n)?);
            *i += 1;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("do") => {
            parse_stmt_local_question_exit_loop_do::parse_stmt_local_question_exit_loop_do(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("break") && toks.len() >= 4 && toks[1] == Tok::LParen && toks[toks.len() - 1] == Tok::RParen => {
            parse_stmt_break_begin_try_field_use::parse_stmt_break_begin_try_field_use(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("break") &&
            (toks.len()==1 || !matches!(toks[1],Tok::LParen|Tok::Assign|Tok::Eq)) => {
            parse_stmt_break_begin_try_field_use::parse_stmt_break_begin_try_field_use(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("begin") && toks.len() >= 2 && matches!(&toks[1], Tok::Ident(s) if s.eq_ignore_ascii_case("sequence")) => {
            parse_stmt_break_begin_try_field_use::parse_stmt_break_begin_try_field_use(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("try") && toks.len() == 1 => {
            parse_stmt_break_begin_try_field_use::parse_stmt_break_begin_try_field_use(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("field") && matches!(toks.get(1), Some(Tok::Ident(_))) => {
            parse_stmt_break_begin_try_field_use::parse_stmt_break_begin_try_field_use(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("use")
            && (toks.len() == 1 || matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Str(_)))) => {
            parse_stmt_break_begin_try_field_use::parse_stmt_break_begin_try_field_use(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("go") || id.eq_ignore_ascii_case("goto"))
            && matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Int(_)) | Some(Tok::Minus) | Some(Tok::KwTo)) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("skip")
            && (toks.len() == 1 || matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Int(_)) | Some(Tok::Minus))) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("request") && toks.len() >= 2
            && toks[1..].iter().enumerate().all(|(k, t)| if k % 2 == 0 { matches!(t, Tok::Ident(w) if ["dbf","dbfntx","dbfcdx","dbffpt","hb_gt_std","hb_gt_std_default"].iter().any(|a| w.eq_ignore_ascii_case(a))) } else { *t == Tok::Comma })
            && toks.len() % 2 == 0 => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("set") && toks.len() >= 3 && toks[2] == Tok::KwTo
            && matches!(toks.get(1), Some(Tok::Ident(w)) if ["index","filter","relation","scope","scopetop","scopebottom"].iter().any(|v|w.eq_ignore_ascii_case(v))) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("set") && toks.len() >= 3 && toks[2] == Tok::KwTo
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("order")) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("index")
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("on")) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("seek") && toks.len() >= 2
            && !matches!(toks.get(1), Some(Tok::Assign) | Some(Tok::LParen) | Some(Tok::Colon) | Some(Tok::Eq)) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("close") && toks.len() == 1 => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("close") && toks.len() == 2
            && matches!(toks.get(1), Some(Tok::Ident(w)) if !["databases","all","index","alternate","format","procedure","indexes","sdf","delimited"].iter().any(|k| w.eq_ignore_ascii_case(k))) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("close") && toks.len() == 2
            && matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("databases") || w.eq_ignore_ascii_case("all")) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("count") || id.eq_ignore_ascii_case("sum") || id.eq_ignore_ascii_case("locate") || id.eq_ignore_ascii_case("continue"))
            && (if id.eq_ignore_ascii_case("continue") { toks.len() == 1 } else { matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::KwTo) | Some(Tok::KwFor) | Some(Tok::KwWhile) | Some(Tok::KwNext)) }) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("select") && toks.len() >= 2
            && matches!(toks.get(1), Some(Tok::Ident(_)) | Some(Tok::Int(_)) | Some(Tok::LParen))
            && (!matches!(toks.get(1), Some(Tok::LParen)) || parse_expr_tokens(toks[1..].to_vec(), n).is_ok()) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if ["pack","zap","reindex","commit"].iter().any(|w| id.eq_ignore_ascii_case(w)) && toks.len() == 1 => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("sort") || id.eq_ignore_ascii_case("total")) && matches!(toks.get(1),Some(Tok::KwTo)) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("copy") && matches!(toks.get(1),Some(Tok::KwTo)) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("append")
            && (matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("blank")) && toks.len() == 2
                || matches!(toks.get(1), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("from"))) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("delete")
            && matches!(toks.get(1),Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("tag")) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("delete") || id.eq_ignore_ascii_case("recall"))
            && (toks.len() == 1 || matches!(toks.get(1), Some(Tok::Ident(w)) if ["record","next","all","rest"].iter().any(|k| w.eq_ignore_ascii_case(k))) || matches!(toks.get(1), Some(Tok::KwFor) | Some(Tok::KwWhile) | Some(Tok::KwNext))) => {
            parse_stmt_go_to_delete::parse_stmt_go_to_delete(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("replace") => {
            parse_stmt_replace_dbcreate::parse_stmt_replace_dbcreate(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if (id.eq_ignore_ascii_case("m") || id.eq_ignore_ascii_case("memvar"))
            && toks.get(1) == Some(&Tok::Minus) && toks.get(2) == Some(&Tok::Gt)
            && toks.iter().skip(3).any(|t| matches!(t, Tok::Assign | Tok::Eq)) => {
            let [_, _, _, Tok::Ident(name), Tok::Assign | Tok::Eq, rhs @ ..] = toks.as_slice() else {
                return Err(format!("line {}: explicit MEMVAR write needs a literal scalar destination", n));
            };
            super::check_global_ident(name, n)?;
            if !super::CURDIR_LINUX_NATIVE.with(|v| v.get()) {
                return Err(format!("line {}: explicit MEMVAR writes require ordinary Linux native", n));
            }
            let rhs = parse_expr_tokens(rhs.to_vec(), n)?;
            super::MACRO_CONTEXT.with(|v| v.set(true));
            out.push(Stmt::CallStmt(n, Expr::Call(super::builtin_names::INTERNAL_MEMVAR_WRITE.into(), vec![Expr::Str(name.clone()), rhs])));
            *i += 1;
        }
        Tok::Ident(id) if toks.len() >= 6 && toks[1] == Tok::Minus && toks[2] == Tok::Gt
            && matches!(&toks[3], Tok::Ident(_)) && matches!(toks[4], Tok::Assign | Tok::Eq)
            && !id.eq_ignore_ascii_case("m") && !id.eq_ignore_ascii_case("memvar") => {
            parse_stmt_replace_dbcreate::parse_stmt_replace_dbcreate(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("memvar")
            && (tok_shape::bare_memvar_decl_shape(&toks) || matches!(toks.get(1), Some(Tok::Ident(_)))) => {
            parse_stmt_replace_dbcreate::parse_stmt_replace_dbcreate(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if id.eq_ignore_ascii_case("dbcreate") && toks.get(1) == Some(&Tok::LParen) && toks.last() == Some(&Tok::RParen) => {
            parse_stmt_replace_dbcreate::parse_stmt_replace_dbcreate(lines, i, out, depth, n, toks)?;
        }
        Tok::Ident(id) if matches!(id.as_str(), "publ" | "publi" | "priv" | "priva" | "privat")
            && matches!(toks.get(1), Some(Tok::Ident(_))) => {
            parse_stmt_private_to_self::parse_memvar_declaration(&toks[1..], n, out, id.starts_with("priv"), true)?;
            *i += 1;
        }
        Tok::Ident(id) => {
            // DO CASE body terminators (oracles hk374-hk376): inside a
            // nested body these hand control back to the enclosing
            // `do case` loop. A same-named variable being ASSIGNED
            // stays a statement (the NOTE precedent, oracle hk249).
            if depth > 0
                && (id.eq_ignore_ascii_case("case") || id.eq_ignore_ascii_case("otherwise") || id.eq_ignore_ascii_case("endcase") || id.eq_ignore_ascii_case("end")
                    || ((id.eq_ignore_ascii_case("catch") || id.eq_ignore_ascii_case("finally")) && (toks.len() == 1 || (toks.len() == 2 && matches!(&toks[1], Tok::Ident(_)))))
                || (id.eq_ignore_ascii_case("recover") && (toks.len() == 1 || (toks.len() == 3 && matches!(&toks[1], Tok::Ident(u) if u.eq_ignore_ascii_case("using")) && matches!(&toks[2], Tok::Ident(_))))))
                && !matches!(toks.get(1), Some(Tok::Assign) | Some(Tok::Eq))
            {
                return Ok(());
            }
            if (id.eq_ignore_ascii_case("altd")||id.eq_ignore_ascii_case("ctinit")||id.eq_ignore_ascii_case("ctexit")) && toks.len()==3 && toks[1]==Tok::LParen && toks[2]==Tok::RParen {
                // Keep the call in the AST: whether it is the (no-op)
                // builtin or a user function ALTD is decided after the
                // user function names are registered.
                out.push(Stmt::CallStmt(n, Expr::Call(id.clone(), Vec::new())));
                *i += 1;
                continue;
            }
            if toks.len() == 1 && id.eq_ignore_ascii_case("quit") {
                // QUIT (Harbour 3.2, measured): ends the program from any
                // depth with exit code 0; output already written stays.
                // Lowered to a return into _start right after the call
                // to Main, so the normal exit path (output flush, DBF
                // close, cleanup) runs.
                QUIT_USED.with(|v|v.set(true));
                out.push(Stmt::CallStmt(n, Expr::Call("hbc_quit".to_string(), vec![])));
                *i += 1;
                continue;
            }
            if toks.len() == 1 && id.eq_ignore_ascii_case("cls") {
                // CLS (Harbour 3.2, measured under GTCGI and GTSTD with
                // redirected output): no bytes. hbc's console is a
                // stream, so CLS writes nothing; an interactive Harbour
                // console would clear the screen (registered difference).
                *i += 1;
                continue;
            }
            if id.eq_ignore_ascii_case("set") && !(toks.len() >= 2 && toks[1] == Tok::LParen) {
                parse_stmt_set_bracket::parse_stmt_set(toks, n, i, out)?;
                continue;
            }
            if toks.len() >= 2 && toks[1] == Tok::LBracket {
                parse_stmt_set_bracket::parse_stmt_bracket_assign(id, toks, n, i, out)?;
                continue;
            }
            if (is_builtin(&id, "aadd") || is_builtin(&id, "asize") || is_builtin(&id, "ains") || is_builtin(&id, "adel") || is_builtin(&id, "afill") || is_builtin(&id, "hb_hdel") || is_builtin(&id, "hb_hdelat") || is_builtin(&id, "hb_hclear") || is_builtin(&id, "hb_hfill") || is_builtin(&id, "hb_hset") || is_builtin(&id, "hb_hmerge") || is_builtin(&id, "hb_hcopy") || is_builtin(&id, "hb_hsetcasematch")) && toks.len() >= 4 && toks[1] == Tok::LParen && toks[toks.len() - 1] == Tok::RParen {
                parse_stmt_builtin_mutate::parse_stmt_builtin_mutate(&id, toks, n, i, out)?;
                continue;
            }
            parse_stmt_ident_tail::parse_stmt_ident_tail(id, toks, n, i, out, depth)?;
        }
        Tok::KwPrivate | Tok::KwPublic => {
            parse_stmt_private_to_self::parse_stmt_private_to_self(lines, i, out, depth, n, toks)?;
        }
        Tok::LParen
            if matches!(toks.as_slice(), [Tok::LParen, Tok::At, Tok::Ident(_), Tok::RParen, Tok::Colon, Tok::Ident(_), Tok::Assign, ..]) =>
        {
            parse_stmt_private_to_self::parse_stmt_private_to_self(lines, i, out, depth, n, toks)?;
        }
        Tok::ColonColon => {
            parse_stmt_private_to_self::parse_stmt_private_to_self(lines, i, out, depth, n, toks)?;
        }
        Tok::IncTok => {
            parse_stmt_private_to_self::parse_stmt_private_to_self(lines, i, out, depth, n, toks)?;
        }
        Tok::DecTok => {
            parse_stmt_private_to_self::parse_stmt_private_to_self(lines, i, out, depth, n, toks)?;
        }
        Tok::Macro => {
            parse_stmt_private_to_self::parse_stmt_private_to_self(lines, i, out, depth, n, toks)?;
        }
        Tok::LParen => {
            parse_stmt_private_to_self::parse_stmt_private_to_self(lines, i, out, depth, n, toks)?;
        }
        // `Self:name := e`, `Self:name op= e`, `Self:M(...)`, `Self:peer:n := e` as statements
        // (Self is the method receiver, the same object as `::`).
        Tok::KwSelfTok if toks.len() >= 3 && toks[1] == Tok::Colon => {
            parse_stmt_private_to_self::parse_stmt_private_to_self(lines, i, out, depth, n, toks)?;
        }
        t => return Err(format!("line {}: statement not in the subset ({:?})", n, t)),
    }
}
Ok(())
}


// Native GUI command sugar. Form handles are scalar variables, so reading
// one in each generated call has no side effects. No new runtime entrypoints.
fn parse_activate_gui(toks: &[Tok], n: usize) -> Result<Vec<Stmt>, String> {
    let err = |msg: &str| format!("line {}: ACTIVATE: {}", n, msg);
    let mut modal = matches!(toks.get(1), Some(Tok::Ident(k)) if k == "dialog");
    let form = match toks.get(2) {
        Some(Tok::Ident(name)) => { check_ident(name, n)?; name.clone() }
        _ => return Err(err("expected a form handle variable after WINDOW, DIALOG or FORM")),
    };
    let (mut centered, mut maximized, mut autolayout, mut explicit_modal) = (false, false, false, false);
    let mut result = None;
    let mut i = 3;
    while i < toks.len() {
        let option = match &toks[i] {
            Tok::Ident(name) => name.as_str(),
            _ => return Err(err("expected CENTERED, MAXIMIZED, AUTOLAYOUT, MODAL or RESULT")),
        };
        if option == "result" {
            if result.is_some() { return Err(err("duplicate RESULT")); }
            i += 1;
            match toks.get(i) {
                Some(Tok::Ident(name)) => { check_ident(name, n)?; result = Some(name.clone()); }
                _ => return Err(err("RESULT needs a destination variable")),
            }
        } else {
            let flag = match option {
                "centered" => &mut centered,
                "maximized" => &mut maximized,
                "autolayout" => &mut autolayout,
                "modal" => &mut explicit_modal,
                _ => return Err(err(&format!("unsupported option {}", option))),
            };
            if *flag { return Err(err(&format!("duplicate option {}", option))); }
            *flag = true;
        }
        i += 1;
    }
    modal |= explicit_modal;
    if result.is_some() && !modal { return Err(err("RESULT requires DIALOG or MODAL")); }

    let call = |name: &str| Expr::Call(name.to_owned(), vec![Expr::Var(form.clone())]);
    let mut stmts = Vec::new();
    for (enabled, name) in [
        (centered, "ui_formcenter"),
        (autolayout, "ui_formautolayout"),
        (maximized, "ui_formmaximize"),
    ] {
        if enabled { stmts.push(Stmt::CallStmt(n, call(name))); }
    }
    if let Some(dest) = result {
        stmts.push(Stmt::Assign(n, dest, Expr::Call("int".into(), vec![call("ui_formshowmodal")])));
    } else {
        stmts.push(Stmt::CallStmt(n, call(if modal { "ui_formshowmodal" } else { "ui_formrun" })));
    }
    Ok(stmts)
}

#[cfg(test)]
mod gui_native_activate_tests {
    use super::*;
    fn parse_command(src: &str) -> Result<Vec<Stmt>, String> {
        let lines = vec![(1, crate::tokenizer::tokenize(src, 1)?)];
        let mut stmts = Vec::new();
        let mut i = 0;
        parse_stmts_dispatch(&lines, &mut i, &mut stmts, 0)?;
        assert_eq!(i, lines.len());
        Ok(stmts)
    }
    fn call_names(stmts: &[Stmt]) -> Vec<&str> {
        stmts.iter().map(|s| match s {
            Stmt::CallStmt(1, Expr::Call(name, args)) => {
                assert!(matches!(&args[..], [Expr::Var(v)] if v == "f"));
                name.as_str()
            }
            _ => panic!("unexpected statement: {:?}", s),
        }).collect()
    }
    #[test]
    fn gui_native_activate_modes_and_order() {
        assert_eq!(call_names(&parse_command("ACTIVATE WINDOW f MAXIMIZED CENTERED AUTOLAYOUT").unwrap()),
            ["ui_formcenter", "ui_formautolayout", "ui_formmaximize", "ui_formrun"]);
        assert_eq!(call_names(&parse_command("activate dialog f centered").unwrap()),
            ["ui_formcenter", "ui_formshowmodal"]);
        assert_eq!(call_names(&parse_command("ACTIVATE FORM f MODAL MAXIMIZED").unwrap()),
            ["ui_formmaximize", "ui_formshowmodal"]);
        assert_eq!(call_names(&parse_command("ACTIVATE FORM f").unwrap()), ["ui_formrun"]);
        assert_eq!(call_names(&parse_command("Activate(f)").unwrap()), ["activate"]);
    }
    #[test]
    fn gui_native_activate_modal_result() {
        let stmts = parse_command("ACTIVATE DIALOG f RESULT nResult CENTERED").unwrap();
        assert_eq!(call_names(&stmts[..1]), ["ui_formcenter"]);
        assert!(matches!(&stmts[1], Stmt::Assign(1, dest, Expr::Call(int, args))
            if dest == "nresult" && int == "int" &&
                matches!(&args[..], [Expr::Call(name, fs)] if name == "ui_formshowmodal" &&
                    matches!(&fs[..], [Expr::Var(v)] if v == "f"))));
        assert!(parse_command("ACTIVATE WINDOW f MODAL RESULT n").is_ok());
    }
    #[test]
    fn gui_native_activate_invalid_clauses() {
        for src in ["ACTIVATE WINDOW", "ACTIVATE WINDOW 1", "ACTIVATE FORM f CENTERED CENTERED",
                    "ACTIVATE DIALOG f MAXIMIZED MAXIMIZED", "ACTIVATE DIALOG f MODAL MODAL",
                    "ACTIVATE FORM f RESULT n", "ACTIVATE DIALOG f RESULT",
                    "ACTIVATE DIALOG f RESULT n RESULT m", "ACTIVATE FORM f NOWAIT"] {
            assert!(parse_command(src).unwrap_err().contains("ACTIVATE"), "{}", src);
        }
    }
}
