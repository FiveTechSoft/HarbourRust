// MIT. Reaching-literal evidence for successive output blocks in one local.
// In this profile the only observations of the slot are direct Eval calls.
use super::{expr_mentions, is_builtin, is_output_call, stmt_line, stmt_mentions, Expr, Func,
    Stmt, Ty, CUR_FN, DECIMAL_LOCAL_PROFILE, EXTERNS, MACRO_CONTEXT};
use std::{cell::RefCell, collections::HashMap};

type Calls = HashMap<(usize, String), usize>;
thread_local! {
    static CALLS: RefCell<HashMap<String, Calls>> = RefCell::new(HashMap::new());
    static PARAMETERS: RefCell<HashMap<usize, Vec<Ty>>> = RefCell::new(HashMap::new());
}

pub(crate) fn at_call(line: usize, local: &str) -> Option<usize> {
    CUR_FN.with(|owner| CALLS.with(|calls| {
        calls.borrow().get(owner.borrow().as_str())?.get(&(line, local.to_owned())).copied()
    }))
}

pub(crate) fn param(id: usize, index: usize) -> Option<Ty> {
    PARAMETERS.with(|params| params.borrow().get(&id)?.get(index).copied())
}

fn borrowed_text(e: &Expr, params: &[String]) -> bool {
    match e {
        Expr::Var(n) => params.contains(n),
        Expr::Str(_) => true,
        Expr::Bin('+', lhs, rhs) => borrowed_text(lhs, params) && borrowed_text(rhs, params),
        _ => false,
    }
}

#[derive(Clone, Copy, PartialEq)]
enum ArgFamily { Text, Integer }

fn integer_operand(e: &Expr, params: &[String]) -> bool {
    match e {
        Expr::Var(name) => params.contains(name),
        Expr::Int(_) => true,
        Expr::Bin('+' | '-' | '*', lhs, rhs) => integer_operand(lhs, params) && integer_operand(rhs, params),
        _ => false,
    }
}

#[derive(Clone, Copy)]
struct Binding { id: usize, width: usize, statement: usize }
type Uses = Vec<(usize, Binding)>;

fn output_block(e: &Expr, statement: usize, family: ArgFamily) -> Option<Binding> {
    let Expr::BlockLit(id, params, body) = e else { return None; };
    if params.is_empty() { return None; }
    // One output effect and the existing NIL return kind. Both grammars
    // are capture-free and rely on the usual parameter checking.
    let operand = match family { ArgFamily::Text => borrowed_text, ArgFamily::Integer => integer_operand };
    match body.as_slice() {
        [Expr::Call(name, args)] if is_output_call(name) && !args.is_empty()
            && args.iter().all(|arg| operand(arg, params)) => {
            Some(Binding { id: *id, width: params.len(), statement })
        }
        _ => None,
    }
}

fn straight_lifetimes(owner: &Func, decl: usize, local: &str, family: ArgFamily) -> Option<(Vec<Binding>, Uses)> {
    if owner.params.iter().any(|p| p == local)
        || owner.stmts[..decl].iter().any(|st| stmt_mentions(st, local)) { return None; }
    let Stmt::Local(_, _, block) = &owner.stmts[decl] else { return None; };
    let mut reaching = output_block(block, decl, family)?;
    let mut blocks = vec![reaching];
    let mut calls = Vec::new();
    let literal = |arg: &Expr| match family { ArgFamily::Text => matches!(arg, Expr::Str(_)), ArgFamily::Integer => matches!(arg, Expr::Int(_)) };
    for (index, st) in owner.stmts.iter().enumerate().skip(decl + 1) {
        if !stmt_mentions(st, local) { continue; }
        match st {
            Stmt::Assign(_, name, block) if name == local && !expr_mentions(block, local) => {
                reaching = output_block(block, index, family)?;
                blocks.push(reaching);
            }
            Stmt::CallStmt(_, Expr::Call(name, args)) if is_builtin(name, "eval")
                && args.len() == reaching.width + 1 && matches!(&args[0], Expr::Var(name) if name == local)
                && args[1..].iter().all(literal) => calls.push((index, reaching)),
            _ => return None,
        }
    }
    (blocks.len() > 1 && !calls.is_empty()).then_some((blocks, calls))
}

fn enabled() -> bool {
    DECIMAL_LOCAL_PROFILE.with(|v| v.get()) && !MACRO_CONTEXT.with(|v| v.get())
        && EXTERNS.with(|names| names.borrow().is_empty())
}

// A late source LOCAL is outside both forms of the proof. This restriction
// does not affect declaration checking for any preexisting route.
fn declaration_prefix(owner: &Func) -> impl Iterator<Item = (usize, &Stmt)> {
    owner.stmts.iter().take_while(|st| matches!(st,
        Stmt::Local(..) | Stmt::Static(..) | Stmt::MemvarDecl(..) | Stmt::MemvarUse(..))).enumerate()
}

pub(crate) fn split_two_widths(funcs: &mut [Func]) {
    if !enabled() { return; }
    for owner in funcs {
        let plans: Vec<_> = declaration_prefix(owner).filter_map(|(decl, st)| {
            let Stmt::Local(_, local, _) = st else { return None; };
            let (blocks, calls) = straight_lifetimes(owner, decl, local, ArgFamily::Text)
                .or_else(|| straight_lifetimes(owner, decl, local, ArgFamily::Integer))?;
            let [first, second] = blocks.as_slice() else { return None; };
            if first.width == second.width || !calls.iter().any(|(_, b)| b.id == first.id)
                || !calls.iter().any(|(_, b)| b.id == second.id) { return None; }
            Some((*second, calls))
        }).collect();
        for (second, calls) in plans {
            // Block ids are unique; '$' cannot start a source identifier.
            // The existing typed local and Eval paths see just one width each.
            let split = format!("$evalwidth{}", second.id);
            let Stmt::Assign(line, _, literal) = &mut owner.stmts[second.statement] else { unreachable!("proved reassignment"); };
            let block = std::mem::replace(literal, Expr::Nil);
            owner.stmts[second.statement] = Stmt::Local(*line, split.clone(), block);
            for (index, at) in calls {
                if at.id != second.id { continue; }
                let Stmt::CallStmt(_, Expr::Call(_, args)) = &mut owner.stmts[index] else { unreachable!("proved evaluation"); };
                args[0] = Expr::Var(split.clone());
            }
        }
    }
}

pub(crate) fn analyze(funcs: &[Func]) {
    let param_types = CALLS.with(|slot| {
        let mut slot = slot.borrow_mut();
        slot.clear();
        let mut param_types = HashMap::new();
        if !enabled() { return param_types; }
        for owner in funcs {
            for (decl, st) in declaration_prefix(owner) {
                let Stmt::Local(_, local, _) = st else { continue; };
                let Some((blocks, uses)) = straight_lifetimes(owner, decl, local, ArgFamily::Text) else { continue; };
                if blocks.iter().any(|b| b.width != blocks[0].width) { continue; }
                let mut calls = Calls::new();
                if uses.into_iter().any(|(index, binding)| {
                    let key = (stmt_line(&owner.stmts[index]), local.clone());
                    calls.insert(key, binding.id).is_some_and(|previous| previous != binding.id)
                }) { continue; }
                for block in blocks { param_types.insert(block.id, vec![Ty::Str; block.width]); }
                slot.entry(owner.name.clone()).or_default().extend(calls);
            }
        }
        param_types
    });
    PARAMETERS.with(|slot| *slot.borrow_mut() = param_types);
}
