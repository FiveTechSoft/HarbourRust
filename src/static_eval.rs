// MIT: Closed lowering of parameterless module blocks used only by direct Eval.
use super::{Expr, Func, Stmt, INTERNAL_MEMVAR_READ, VARIADIC_HEADERS};
use std::collections::{HashMap, HashSet};

pub(crate) fn diagnostic(line: usize) -> String {
    format!("line {}: module STATIC block requires closed direct Eval of a literal-output function or an initialized PUBLIC string", line)
}

fn text(e: &Expr) -> bool {
    matches!(e, Expr::Str(s) if !s.contains('&') && !s.contains('\0'))
}

fn eval_arg(e: &Expr) -> Option<&str> {
    match e {
        Expr::Call(id, args) if id == "eval" => match args.as_slice() {
            [Expr::Var(name)] => Some(name),
            _ => None,
        },
        _ => None,
    }
}

// These public names can be entered by the pinned Harbour VM even if
// the source has no call. Leave such units to the normal STATIC guard.
const VM_HOOKS: &[&str] = &["_appmain", "__dbgentry", "__hbvminit", "__sethelpk", "errorsys"];

pub(crate) fn lower(funcs: &mut [Func], slots: &mut Vec<(usize, String, Expr, usize)>, memvars: &[String], llvm: bool) -> bool {
    // The whole unit is closed: no other consumer can see block identity,
    // install an error callback, or inspect a frame while a block executes.
    let mut names = HashSet::new();
    if !funcs.iter().all(|f| !f.init && !f.name.ends_with("$exit") && f.name != "eval" && !VM_HOOKS.contains(&f.name.as_str())
        && f.params.is_empty() && names.insert(f.name.clone()))
        || VARIADIC_HEADERS.with(|v| !v.borrow().is_empty())
        || slots.iter().any(|(_, _, e, _)| !matches!(e, Expr::BlockLit(..)))
        || memvars.len() > 1 || memvars.iter().any(|n| slots.iter().any(|(_, k, _, _)| n == k))
    {
        return false;
    }
    let Some(index) = funcs.iter().position(|f| f.name == "main") else { return false };
    let (before, main_and_after) = funcs.split_at_mut(index);
    let Some((entry, after)) = main_and_after.split_first_mut() else { return false };
    let leaves = before.iter().chain(after.iter());
    if !leaves.clone().all(|f| f.stmts.iter().all(|s| match s {
        Stmt::Print(_, es, _) => es.iter().all(text),
        Stmt::Ret(_, None | Some(Expr::Nil)) => true,
        _ => false,
    })) { return false; }
    let blocks: HashMap<_, _> = slots.iter().map(|(_, n, e, _)| (n.as_str(), e)).collect();
    let leaf_names: HashSet<_> = leaves.map(|f| f.name.as_str()).collect();
    // The earlier whole-unit checks rule out observers other than the
    // matched Eval sites. For LLVM, carry the last literal binding to
    // those sites; the closed program does not need a runtime memvar.
    let mut public_value = None;
    let mut public_ready = false;
    let mut used = HashSet::new();
    for st in &mut entry.stmts {
        match st {
            Stmt::MemvarSet(_, false, n, e) if text(e) && memvars == [n.as_str()] => {
                public_ready = true;
                if llvm { public_value = Some(e.clone()); }
            }
            Stmt::CallStmt(_, e) => {
                let Some(key) = eval_arg(e) else { return false };
                let Some(Expr::BlockLit(_, _, body)) = blocks.get(key) else { return false };
                if !matches!(body.as_slice(), [Expr::Call(id, args)] if args.is_empty() && leaf_names.contains(id.as_str())) { return false; }
                used.insert(key.to_string());
                *e = body[0].clone();
            }
            Stmt::Print(_, es, _) => for e in es {
                if text(e) { continue; }
                let Some(key) = eval_arg(e) else { return false };
                let Some(Expr::BlockLit(_, _, body)) = blocks.get(key) else { return false };
                let [Expr::Var(n)] = body.as_slice() else { return false };
                // Keep lookup at the original Eval site, not at static initialization.
                if !public_ready || memvars != [n.as_str()] { return false; }
                used.insert(key.to_string());
                *e = if llvm {
                    let Some(value) = &public_value else { return false };
                    value.clone()
                } else {
                    Expr::Call(INTERNAL_MEMVAR_READ.into(), vec![Expr::Str(n.clone())])
                };
            },
            Stmt::Ret(_, None | Some(Expr::Nil)) => {},
            _ => return false,
        }
    }
    if used.len() != slots.len() { return false; }
    if llvm { entry.stmts.retain(|st| !matches!(st, Stmt::MemvarSet(..))); }
    slots.clear();
    true
}
