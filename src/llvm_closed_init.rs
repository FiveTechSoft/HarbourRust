// SPDX-License-Identifier: MIT
//! Admit only closed, parameterless startup hooks whose only effect is
//! formatted literal output. No startup ABI is exposed to user code.
use super::{tokenizer, Expr, Prog, Stmt, Tok};
use std::collections::BTreeSet;

const LIMIT: &str = "LLVM closed INIT requires explicit Main and parameterless literal-output INIT hooks";

pub(super) fn check_source(src: &str) -> Result<(), String> {
    use Tok::*;
    let mut in_body = false;
    for (i, raw) in src.lines().enumerate() {
        let line = i + 1;
        let ts = tokenizer::tokenize(raw, line)?;
        if ts.is_empty() { continue; }
        let valid = match (in_body, ts.as_slice()) {
            (false, [KwFunction, Ident(n), LParen, RParen]) if n == "main" => {
                in_body = true;
                true
            }
            (false, [KwInit, KwFunction, Ident(_)|KwInit, LParen, RParen]) => {
                in_body = true;
                true
            }
            (true, [KwReturn] | [KwReturn, KwNil]) => {
                in_body = false;
                true
            }
            (true, [Question | QuestionQ, items @ ..]) => items.iter().enumerate().all(|(j, t)| {
                if j % 2 == 0 {
                    matches!(t, Str(s) if s.bytes().all(|c| (b' '..=b'~').contains(&c) && c != b'&'))
                } else { *t == Comma }
            }) && (items.is_empty() || items.len() % 2 == 1),
            _ => false,
        };
        if !valid { return Err(format!("line {line}: {LIMIT}")); }
    }
    if in_body { return Err(LIMIT.into()); }
    Ok(())
}

pub(super) fn lower(prog: &mut Prog) -> Result<(), String> {
    let mut names = BTreeSet::new();
    if super::SYNTH_MAIN.with(|v| v.get()) || !prog.classes.is_empty() || !prog.methods.is_empty() || !prog.externs.is_empty()
        || !prog.funcs.iter().any(|f| f.init) || prog.funcs.iter().filter(|f| f.name == "main" && !f.init).count() != 1
        || !prog.funcs.iter().all(|f| (f.init || f.name == "main") && names.insert(f.name.clone()) && f.params.is_empty()
            && matches!(f.stmts.split_last(), Some((Stmt::Ret(_, None), body)) if body.iter().all(|s| {
                matches!(s, Stmt::Print(_, items, _) if items.iter().all(|e| matches!(e, Expr::Str(_))))
            })))
    {
        return Err(LIMIT.into());
    }
    let mut calls = Vec::new();
    // The pinned oracle runs hooks in reverse declaration order, including
    // hooks declared after Main. Keep each print statement independent.
    for f in prog.funcs.iter_mut().rev().filter(|f| f.init) {
        let line = f.stmts.first().map(super::stmt_line).unwrap_or(1);
        calls.push(Stmt::CallStmt(line, Expr::Call(f.name.clone(), Vec::new())));
        f.init = false;
    }
    let main = prog.funcs.iter_mut().find(|f| f.name == "main").unwrap();
    calls.append(&mut main.stmts);
    main.stmts = calls;
    Ok(())
}
