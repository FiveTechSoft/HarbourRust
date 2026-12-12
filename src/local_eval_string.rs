// MIT. A local block whose only use is Eval may transfer a fresh string
// through the ordinary native two-register return. No callback or escaped
// block gets a new representation.
use super::{expr_mentions, is_builtin, is_output_call, stmt_mentions, visit_stmts_ref,
    Expr, Func, Stmt, DECIMAL_LOCAL_PROFILE, EXTERNS, MACRO_CONTEXT};
use std::{cell::RefCell, collections::HashSet};

thread_local! {
    static OWNED_RESULTS: RefCell<HashSet<usize>> = RefCell::new(HashSet::new());
}

pub(crate) fn returns_owned_string(id: usize) -> bool {
    OWNED_RESULTS.with(|ids| ids.borrow().contains(&id))
}

fn string_part(e: &Expr, params: &[String]) -> bool {
    match e {
        Expr::Str(_) => true,
        Expr::Var(name) => params.contains(name),
        Expr::Bin('+', a, b) => string_part(a, params) && string_part(b, params),
        _ => false,
    }
}

fn only_eval_uses(owner: &Func, local: &str, block: usize, arity: usize) -> bool {
    if owner.params.iter().any(|name| name == local) { return false; }
    let mut bad_binding = false;
    let mut uses = 0;
    let mut direct_evals = 0;
    let mut other_mention = false;
    visit_stmts_ref(&owner.stmts, &mut |st| {
        match st {
            Stmt::Local(_, name, Expr::BlockLit(id, ..)) if name == local && *id == block => {}
            Stmt::Local(_, name, _) | Stmt::Static(_, name, _) | Stmt::Assign(_, name, _) => {
                bad_binding |= name == local;
            }
            Stmt::For(_, counter, ..) => bad_binding |= counter == local,
            Stmt::Print(..) | Stmt::CallStmt(..) | Stmt::Ret(..) | Stmt::If(..)
            | Stmt::While(..) | Stmt::Exit(..) | Stmt::Loop(..) => {}
            _ => bad_binding |= stmt_mentions(st, local),
        }
    }, &mut |expr| {
        match expr {
            Expr::Var(name) if name == local => uses += 1,
            Expr::Call(name, args) if is_builtin(name, "eval") => {
                if args.len() == arity + 1
                    && matches!(&args[0], Expr::Var(name) if name == local)
                    && args[1..].iter().all(|arg| matches!(arg, Expr::Str(_))) {
                    direct_evals += 1;
                }
            }
            Expr::BlockLit(..) | Expr::Set(..) | Expr::Inc(..) | Expr::ByRef(_)
            | Expr::RefEval(_) | Expr::Index(..) | Expr::Index2(..) | Expr::Index3(..)
            | Expr::Index4(..) | Expr::IdxCompound(..) => other_mention |= expr_mentions(expr, local),
            _ => {}
        }
    });
    !bad_binding && !other_mention && uses > 0 && uses == direct_evals
}

pub(crate) fn analyze(funcs: &[Func]) {
    OWNED_RESULTS.with(|slot| {
        let mut ids = slot.borrow_mut();
        ids.clear();
        if !DECIMAL_LOCAL_PROFILE.with(|v| v.get()) || MACRO_CONTEXT.with(|v| v.get())
            || EXTERNS.with(|names| !names.borrow().is_empty()) { return; }
        for owner in funcs {
            for st in &owner.stmts {
                if let Stmt::Local(_, name, Expr::BlockLit(id, params, body)) = st {
                    let Some((tail, effects)) = body.split_last() else { continue; };
                    // A concatenation always makes a fresh owner. Literal or parameter
                    // leaves cannot capture a frame. Prior output calls are resolved
                    // builtins and their arguments follow the same no-capture grammar.
                    if !params.is_empty() && matches!(tail, Expr::Bin('+', ..))
                        && string_part(tail, params)
                        && effects.iter().all(|e| matches!(e, Expr::Call(name, args)
                            if is_output_call(name) && args.iter().all(|arg| string_part(arg, params))))
                        && only_eval_uses(owner, name, *id, params.len()) {
                        ids.insert(*id);
                    }
                }
            }
        }
    });
}
