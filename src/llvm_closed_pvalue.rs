// SPDX-License-Identifier: MIT
//! Specialize formatted output from a closed, read-only literal call frame.
use super::{tokenizer, Expr, Prog, Stmt, Tok};
use std::collections::BTreeSet;
const LIMIT: &str = "LLVM closed PValue requires direct literal calls to one read-only print helper";

pub(super) fn check_source(src: &str) -> Result<(), String> {
    use Tok::*;
    for (i, raw) in src.lines().enumerate() {
        let line = i + 1;
        let ts = tokenizer::tokenize(raw, line)?;
        if !ts.iter().all(|t| match t {
            Int(s) => s.parse::<i64>().is_ok_and(|n| (0..=999_999_999).contains(&n)),
            Float(s, d) => *d > 0 && *d <= 6 && s.parse::<f64>().is_ok_and(|v| (0.0..100_000.0).contains(&v)),
            Str(s) => s.len() <= 79 && s.bytes().all(|b| (b' '..=b'~').contains(&b) && b != b'&'),
            Ident(_) | KwFunction | KwReturn | KwNil | Question | QuestionQ | LParen | RParen | Comma | LogT | LogF => true,
            _ => false,
        }) { return Err(format!("line {line}: {LIMIT}")); }
    }
    Ok(())
}
fn literal(e: &Expr) -> bool {
    matches!(e, Expr::Int(_) | Expr::Float(..) | Expr::Str(_) | Expr::Log(_) | Expr::Nil)
}

pub(super) fn lower(prog: &mut Prog) -> Result<(), &'static str> {
    let [main, helper] = prog.funcs.as_mut_slice() else { return Err(LIMIT) };
    if main.name != "main" || !main.params.is_empty() || main.init || helper.init
        || matches!(helper.name.as_str(), "main" | "hb_pvalue" | "_appmain" | "__dbgentry" | "__hbvminit" | "__sethelpk" | "errorsys")
        || helper.params.is_empty() || !prog.classes.is_empty() || !prog.methods.is_empty() || !prog.externs.is_empty()
        || super::SYNTH_MAIN.with(|v|v.get()) || !super::VARIADIC_HEADERS.with(|v|v.borrow().is_empty()) {
        return Err(LIMIT);
    }
    let Some((Stmt::Ret(_, None), main_body)) = main.stmts.split_last() else { return Err(LIMIT) };
    let Some((Stmt::Ret(_, None), helper_body)) = helper.stmts.split_last() else { return Err(LIMIT) };
    if main_body.is_empty() || !helper_body.iter().any(|s| matches!(s, Stmt::Print(..))) { return Err(LIMIT); }
    // Non-print uses of incoming parameters must be discarded bare reads.
    // No mutations, calls, escapes or inspection of the skipped call frame.
    let params: BTreeSet<&str> = helper.params.iter().map(String::as_str).collect();
    let mut result = Vec::new();
    let mut used_pvalue = false;
    for call in main_body {
        let Stmt::CallStmt(_, Expr::Call(name, args)) = call else { return Err(LIMIT) };
        if *name != helper.name || args.len() > helper.params.len() || !args.iter().all(literal) { return Err(LIMIT); }
        let value = |i: usize| args.get(i).cloned().unwrap_or(Expr::Nil);
        for st in helper_body {
            match st {
                Stmt::CallStmt(_, Expr::Var(n)) if params.contains(n.as_str()) => {},
                Stmt::Print(source_line, items, inline) => {
                    let mut lowered = Vec::with_capacity(items.len());
                    for item in items {
                        lowered.push(match item {
                            e if literal(e) => e.clone(),
                            Expr::Var(n) => value(helper.params.iter().position(|p| p == n).ok_or(LIMIT)?),
                            Expr::Call(n, args) if n == "hb_pvalue" => {
                                let [Expr::Var(n)] = args.as_slice() else { return Err(LIMIT) };
                                let Expr::Int(i) = value(helper.params.iter().position(|p| p == n).ok_or(LIMIT)?) else { return Err(LIMIT) };
                                used_pvalue = true;
                                let i = i.parse::<usize>().map_err(|_| LIMIT)?;
                                i.checked_sub(1).map_or(Expr::Nil, value)
                            }
                            _ => return Err(LIMIT),
                        });
                    }
                    // Print still uses the helper's source origin.
                    result.push(Stmt::Print(*source_line, lowered, *inline));
                }
                _ => return Err(LIMIT),
            }
        }
        if result.len() > 1024 { return Err("LLVM closed PValue exceeds the output statement budget"); }
    }
    if !used_pvalue { return Err(LIMIT); }
    result.push(Stmt::Ret(super::stmt_line(main.stmts.last().unwrap()), None));
    main.stmts = result;
    prog.funcs.truncate(1);
    Ok(())
}
