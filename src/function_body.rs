// FUNCTION-implementation body, extracted from hbc.rs in round 47
// (2026-12-08). Twenty-third split of src/hbc.rs, same method as rounds
// 14-46: the code moved verbatim, comments included, as a pub(crate) free
// function. This closes the last big cluster of parse(): header parsing
// (variadic `...`, INIT/EXIT hooks, STATIC FUNCTION visibility is handled
// by the caller), the statement body via parse_stmts, the boundary /
// BREAK-tail closing rules and the INIT/EXIT post-checks (check_init,
// platform guards, STATIC NIL rules).
//
// Separability audit (before touching anything): the FUNCTION body branch's
// only shared state with the rest of parse() is `lines` (read-only), `i`
// (cursor, advanced past the closing return line), `funcs` (the finished
// Func is pushed) and the values `toks`/`n`/`init`/`exit_hook` — all passed
// as parameters, so no struct or signature change was needed. The
// thread-locals VARIADIC_HEADERS, PARSE_MEMVARS, EXIT_LLVM_MODE,
// CURDIR_LINUX_NATIVE and MACRO_CONTEXT stay in hbc.rs and are accessed via
// super::, same pattern as SCOPES in class_body.rs (round 44) and the
// thread-locals in dbf_scan.rs (round 45). parse_stmts, stmt_line,
// check_ident and check_global_ident resolve via super::; the closing
// return reuses method_body::closing_ret (round 46). The branch is entered
// only when toks[0] == Tok::KwFunction: the preceding `if toks[0] !=
// Tok::KwFunction` block in parse() either continues (implicit main) or
// returns Err, so the call site needs no guard.
//
// Mechanical changes, all forced by the move: 8-space dedent; `i` arrives
// as `&mut usize`, so `i += 1` -> `*i += 1` (2 sites), `i < lines.len()` ->
// `*i < lines.len()` (2 sites), `lines[i]` -> `lines[*i]` (2 sites), and
// `parse_stmts(&lines, &mut i, ...)` -> `parse_stmts(lines, i, ...)`.
// Deliberately NOT moved with it: the implicit-main body (only its
// closing-return match is shared via closing_ret) and the file-scope
// declaration branches above it (MEMVAR/REQUEST/EXTERNAL/STATIC/CLASS/
// METHOD), which stay in parse().
use super::{check_global_ident, check_ident, parse_stmts, stmt_line, Expr, Func, Stmt, Tok};

/// Body of a `FUNCTION name(params)` / `PROCEDURE` / `INIT FUNCTION` /
/// `EXIT FUNCTION` definition: parses the header (including the variadic
/// `...` form), the statements up to the closing `return`, applies the
/// boundary / BREAK-tail closing rules and the INIT/EXIT post-checks, and
/// pushes the finished Func. Called from parse() when the current line
/// starts with `Tok::KwFunction`. `i` is advanced past the closing return
/// line when one was consumed.
pub(crate) fn parse_function_body(lines: &[(usize, Vec<Tok>)], i: &mut usize, toks: &[Tok], n: usize, init: bool, exit_hook: bool, funcs: &mut Vec<Func>) -> Result<(), String> {
    let mut header=toks.to_vec();
    let variadic=header.contains(&Tok::Ellipsis);
    if variadic {
        if init || exit_hook {return Err(format!("line {}: variadic INIT/EXIT headers are outside this increment",n));}
        let pos=header.iter().position(|t|*t==Tok::Ellipsis).unwrap();
        if pos+2!=header.len() || header.last()!=Some(&Tok::RParen) || pos<3 || (pos>3 && (pos%2==0 || header[pos-1]!=Tok::Comma)) {
            return Err(format!("line {}: ellipsis must be the final function parameter",n));
        }
        header.remove(pos);
        if pos>3 {header.remove(pos-1);}
    }
    let toks=header.as_slice();
    let (name, params) = match toks {
        [Tok::KwFunction, Tok::Ident(id), Tok::LParen, Tok::RParen] => {
            check_global_ident(id, n)?;
            (id.clone(), Vec::new())
        }
        [Tok::KwFunction, Tok::Ident(id), Tok::LParen, rest @ .., Tok::RParen] if !rest.is_empty() => {
            check_global_ident(id, n)?;
            let mut ps: Vec<String> = Vec::new();
            for (k, t) in rest.iter().enumerate() {
                let want_ident = k % 2 == 0;
                match (want_ident, t) {
                    (true, Tok::Ident(p)) => {
                        check_ident(p, n)?;
                        if ps.iter().any(|q| q == p) {
                            return Err(format!("line {}: duplicate parameter `{}`", n, p));
                        }
                        ps.push(p.clone());
                    }
                    (false, Tok::Comma) => {}
                    _ => return Err(format!("line {}: expected `function name(a, b)` with comma-separated parameters", n)),
                }
            }
            (id.clone(), ps)
        }
        _ => return Err(format!("line {}: expected `function name(...)`", n)),
    };
    if variadic {
        if name=="main" {return Err(format!("line {}: variadic Main is outside this increment",n));}
        super::VARIADIC_HEADERS.with(|v|v.borrow_mut().insert(name.clone(),params.len()));
    }
    if exit_hook && !params.is_empty() {return Err(format!("line {}: EXIT hook parameters are outside this increment",n));}
    if init && !params.is_empty() {
        return Err(format!("line {}: INIT procedures with parameters are not in this increment", n));
    }
    *i += 1;
    super::PARSE_MEMVARS.with(|c| c.borrow_mut().clear()); let mut f = Func { init, name: if init { format!("{}$", name) } else if exit_hook {format!("{}$exit",name)} else { name }, params, ret: None, stmts: Vec::new(), dyn_names: std::collections::HashSet::new() };
    parse_stmts(lines, i, &mut f.stmts, 0)?;
    let explicit_return = *i < lines.len() && lines[*i].1[0] == Tok::KwReturn;
    let boundary = *i >= lines.len()
        || matches!(lines[*i].1.as_slice(), [Tok::KwFunction, ..]
            | [Tok::KwInit, Tok::KwFunction, ..] | [Tok::KwExit, Tok::KwFunction, ..])
        || matches!(lines[*i].1.as_slice(), [Tok::Ident(k), Tok::KwFunction, ..]
            if k.eq_ignore_ascii_case("static"));
    let stmt = if explicit_return {
        let (rn, rt) = &lines[*i];
        super::method_body::closing_ret(rt, *rn)?
    } else if boundary && matches!(f.stmts.last(), Some(Stmt::Break(..))) {
        // The closing NIL return is unreachable after unconditional
        // BREAK. Keep the old closure requirement for fallthrough.
        Stmt::Ret(f.stmts.last().map(stmt_line).unwrap_or(n), None)
    } else {
        return Err(format!("function `{}` without closing return", f.name));
    };
    f.stmts.push(stmt);
    if init || exit_hook {
        // A startup/teardown call has no user argument frame or result consumer.
        // Keep retained values/global storage outside this first route.
        fn check_init(ss: &[Stmt]) -> bool {
            ss.iter().all(|st| match st {
                Stmt::Static(..) => true,
                Stmt::Ret(_, None | Some(Expr::Nil)) => true,
                Stmt::Ret(..) => false,
                Stmt::If(_, _, a, b) => check_init(a) && check_init(b),
                Stmt::While(_, _, b) | Stmt::For(_, _, _, _, _, b) | Stmt::ForEach(_, _, _, b, _) | Stmt::ForEachMulti(_, _, _, b, _) => check_init(b),
                Stmt::Switch(_, _, arms, other) => arms.iter().all(|(_,_,b)| check_init(b)) && other.as_ref().map_or(true, |(_,b)| check_init(b)),
                _ => true,
            })
        }
        if !check_init(&f.stmts) {
            return Err(format!("line {}: {} procedures require bare/NIL returns in this increment", n,if exit_hook {"EXIT"}else{"INIT"}));
        }
    }
    if exit_hook && super::EXIT_LLVM_MODE.with(|v|v.get()) {return Err(format!("line {}: EXIT hook LLVM guard: --experimental-llvm does not implement teardown callbacks",n));}
    if exit_hook && (!super::CURDIR_LINUX_NATIVE.with(|v|v.get()) || super::MACRO_CONTEXT.with(|v|v.get())) {
        return Err(format!("line {}: EXIT hook platform guard requires ordinary Linux without macros",n));
    }
    if exit_hook && f.stmts.iter().any(|st|matches!(st,Stmt::Static(_,_,Expr::Nil))) {return Err(format!("line {}: EXIT STATIC NIL or missing initializer is outside this increment",n));}
    if init && f.stmts.iter().any(|st|matches!(st,Stmt::Static(_,_,Expr::Nil))) {
        return Err(format!("line {}: INIT STATIC NIL or missing initializer is outside this increment",n));
    }
    if init && f.stmts.iter().any(|st|matches!(st,Stmt::Static(..)))
        && (!super::CURDIR_LINUX_NATIVE.with(|v|v.get()) || super::MACRO_CONTEXT.with(|v|v.get())) {
        return Err(format!("line {}: INIT STATIC platform guard requires ordinary Linux without macros",n));
    }
    funcs.push(f);
    if explicit_return { *i += 1; }
    Ok(())
}
