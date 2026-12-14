// SPDX-License-Identifier: MIT
//! A closed TEXT route on the scalar Linux console. The existing
//! preprocessor supplies the literal lines and keeps their source origins.
use super::{tokenizer, CmpOp, Expr, Prog, Stmt, Tok};
const LIMIT: &str = "LLVM closed TEXT requires bare TEXT and an explicit Main with only literal formatted output";

pub(super) fn check_source(src: &str, bare_text: bool) -> Result<(), String> {
    use Tok::*;
    if !bare_text { return Err(LIMIT.into()); }
    let mut state = 0;
    for (i, line) in src.lines().enumerate() {
        let n = i + 1;
        let tokens = tokenizer::tokenize(line, n)?;
        if tokens.is_empty() { continue; }
        let valid = match (state, tokens.as_slice()) {
            (0, [KwFunction, Ident(name), LParen, RParen]) if name == "main" => { state = 1; true }
            (1, [Question | QuestionQ, items @ ..]) => items.iter().all(|token| match token {
                Str(s) => s.len() <= 79 && s.bytes().all(|b| (b' '..=b'~').contains(&b)),
                Comma | Eq | EqEq => true,
                _ => false,
            }),
            (1, [KwReturn]) => { state = 2; true }
            _ => false,
        };
        if !valid { return Err(format!("line {n}: {LIMIT}")); }
    }
    if state != 2 { return Err(LIMIT.into()); }
    Ok(())
}

pub(super) fn lower(p: &mut Prog) -> Result<(), String> {
    let [main] = p.funcs.as_mut_slice() else { return Err(LIMIT.into()) };
    if main.name != "main" || main.init || !main.params.is_empty()
        || !p.classes.is_empty() || !p.methods.is_empty() || !p.externs.is_empty() {
        return Err(LIMIT.into());
    }
    let Some((Stmt::Ret(_, None), body)) = main.stmts.split_last_mut() else { return Err(LIMIT.into()) };
    for stmt in body {
        let Stmt::Print(_, items, _) = stmt else { return Err(LIMIT.into()) };
        for e in items {
            match e {
                Expr::Str(_) => {},
                Expr::Cmp(op @ (CmpOp::Eq | CmpOp::EqEq), a, b) => {
                    let (Expr::Str(left), Expr::Str(right)) = (&**a, &**b) else { return Err(LIMIT.into()) };
                    // No statement can change the initial SET EXACT OFF.
                    // `==` still compares both lengths; `=` uses the RHS prefix.
                    *e = Expr::Log(if *op == CmpOp::Eq { left.starts_with(right.as_str()) } else { left == right });
                }
                _ => return Err(LIMIT.into()),
            }
        }
    }
    Ok(())
}
