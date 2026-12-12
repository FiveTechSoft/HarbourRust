// MIT. Evidence for successive same-signature output blocks in one local.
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

fn output_block(e: &Expr, width: usize) -> Option<usize> {
    let Expr::BlockLit(id, params, body) = e else { return None; };
    if width == 0 || params.len() != width { return None; }
    // One effect, and thus the existing NIL return kind. The restricted
    // string expression grammar gives all parameters the same borrowed ABI.
    match body.as_slice() {
        [Expr::Call(name, args)] if is_output_call(name) && !args.is_empty()
            && args.iter().all(|arg| borrowed_text(arg, params)) => Some(*id),
        _ => None,
    }
}

fn straight_lifetimes(owner: &Func, decl: usize, local: &str, width: usize) -> Option<(Vec<usize>, Calls)> {
    if owner.params.iter().any(|p| p == local)
        || owner.stmts[..decl].iter().any(|st| stmt_mentions(st, local)) { return None; }
    let Stmt::Local(_, _, block) = &owner.stmts[decl] else { return None; };
    let mut reaching = output_block(block, width)?;
    let mut blocks = vec![reaching];
    let mut calls = Calls::new();
    for st in &owner.stmts[decl + 1..] {
        if !stmt_mentions(st, local) { continue; }
        match st {
            Stmt::Assign(_, name, block) if name == local && !expr_mentions(block, local) => {
                reaching = output_block(block, width)?;
                blocks.push(reaching);
            }
            Stmt::CallStmt(_, Expr::Call(name, args)) if is_builtin(name, "eval")
                && args.len() == width + 1 && matches!(&args[0], Expr::Var(name) if name == local)
                && args[1..].iter().all(|arg| matches!(arg, Expr::Str(_))) => {
                // Compare same-line sites if preprocessing keeps their line shared.
                // Only an unambiguous source key overrides the old fallback.
                let key = (stmt_line(st), local.to_owned());
                if let Some(previous) = calls.insert(key, reaching) {
                    if previous != reaching { return None; }
                }
            }
            _ => return None,
        }
    }
    (blocks.len() > 1 && !calls.is_empty()).then_some((blocks, calls))
}

pub(crate) fn analyze(funcs: &[Func]) {
    let param_types = CALLS.with(|slot| {
        let mut slot = slot.borrow_mut();
        slot.clear();
        let mut param_types = HashMap::new();
        if !DECIMAL_LOCAL_PROFILE.with(|v| v.get()) || MACRO_CONTEXT.with(|v| v.get())
            || EXTERNS.with(|names| !names.borrow().is_empty()) { return param_types; }
        for owner in funcs {
            // Do not make a late LOCAL compile through this new evidence.
            // Other checker paths keep their existing declaration rules.
            let declaration_prefix = owner.stmts.iter().take_while(|st| matches!(st,
                Stmt::Local(..) | Stmt::Static(..) | Stmt::MemvarDecl(..) | Stmt::MemvarUse(..)));
            for (decl, st) in declaration_prefix.enumerate() {
                if let Stmt::Local(_, local, Expr::BlockLit(_, params, _)) = st {
                    if let Some((blocks, calls)) = straight_lifetimes(owner, decl, local, params.len()) {
                        for id in blocks { param_types.insert(id, vec![Ty::Str; params.len()]); }
                        slot.entry(owner.name.clone()).or_default().extend(calls);
                    }
                }
            }
        }
        param_types
    });
    PARAMETERS.with(|slot| *slot.borrow_mut() = param_types);
}
