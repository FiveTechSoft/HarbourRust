// Statement/expression visitors, extracted from hbc.rs in round 18 (2026-12-08).
// Fifth split of src/hbc.rs, same method as rounds 14-17 (float_lit,
// num_fold, block_ret): stmt_line plus the generic post-order / pre-order
// visitors over statement lists. Free variables are only Expr, Stmt and
// PLAIN_SEQ (all defined in hbc.rs); no Ty, no compiler-global state.
// Callers keep their existing paths: hbc.rs re-exports them
// (pub(crate) use visit::{...}), so the `use super::*` glob imports and
// the `crate::` / `super::` paths in the sibling modules are unchanged.
// foreach_assign_to_writeback travels with the visitors: it is the
// FOR EACH write-back lowering and only walks Stmt/Expr like they do.
use super::{Expr, PLAIN_SEQ, Stmt};

pub(crate) fn stmt_line(s: &Stmt) -> usize {
    match s {
        Stmt::Local(n,..) | Stmt::Static(n,..) | Stmt::Print(n,..) | Stmt::Ret(n,..) | Stmt::If(n,..) |
        Stmt::While(n,..) | Stmt::Assign(n,..) | Stmt::MemvarSet(n,..) | Stmt::MemvarDecl(n,..) | Stmt::MemvarUse(n,..) | Stmt::HDel(n,..) | Stmt::HDelAt(n,..) |
        Stmt::HClear(n,..) | Stmt::HFill(n,..) | Stmt::HMerge(n,..) | Stmt::HCopy(n,..) |
        Stmt::HSet(n,..) | Stmt::HSetCaseMatch(n,..) | Stmt::ArrSet(n,..) |
        Stmt::ArrSet2(n,..) | Stmt::ArrSet3(n,..) | Stmt::ArrSet4(n,..) |
        Stmt::SelfSet(n,..) | Stmt::SendSet(n,..) | Stmt::SendStmt(n,..) |
        Stmt::CallStmt(n,..) | Stmt::AAdd(n,..) | Stmt::AAddSub(n,..) |
        Stmt::ASizeSub(n,..) | Stmt::AAddSub2(n,..) | Stmt::ASizeSub2(n,..) |
        Stmt::AAddSub3(n,..) | Stmt::ASizeSub3(n,..) | Stmt::ASize(n,..) |
        Stmt::AIns(n,..) | Stmt::ADel(n,..) | Stmt::AFill(n,..) |
        Stmt::Exit(n) | Stmt::Loop(n) | Stmt::For(n,..) | Stmt::ForEach(n,..) | Stmt::ForEachMulti(n,..) | Stmt::Switch(n,..) => *n,
        Stmt::Try(n,..) => *n & !PLAIN_SEQ,
        Stmt::CatchBind(n,..) | Stmt::Break(n,..) => *n,
    }
}

// Generic post-order visitor over every expression of a statement list
// (children first, then the node itself).
pub(crate) fn visit_expr_mut(e: &mut Expr, ln: usize, f: &mut dyn FnMut(&mut Expr, usize)) {
    match e {
        Expr::Seq(v) | Expr::ArrLit(v) | Expr::Call(_, v) => for x in v.iter_mut() { visit_expr_mut(x, ln, f); },
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => { visit_expr_mut(a, ln, f); visit_expr_mut(b, ln, f); }
        Expr::Index(_, a) | Expr::Set(_, a) | Expr::LNot(a) => visit_expr_mut(a, ln, f),
        Expr::Index2(_, a, b) | Expr::IdxCompound(_, a, _, b) => { visit_expr_mut(a, ln, f); visit_expr_mut(b, ln, f); }
        Expr::Index3(_, a, b, c) => { visit_expr_mut(a, ln, f); visit_expr_mut(b, ln, f); visit_expr_mut(c, ln, f); }
        Expr::Index4(_, a, b, c, d) => { visit_expr_mut(a, ln, f); visit_expr_mut(b, ln, f); visit_expr_mut(c, ln, f); visit_expr_mut(d, ln, f); }
        Expr::Send(r, _, args) => { visit_expr_mut(r, ln, f); for x in args.iter_mut() { visit_expr_mut(x, ln, f); } }
        Expr::HashLit(kv) => for (k, v) in kv.iter_mut() { visit_expr_mut(k, ln, f); visit_expr_mut(v, ln, f); },
        Expr::BlockLit(_, _, body) => for x in body.iter_mut() { visit_expr_mut(x, ln, f); },
        Expr::FloatV(..) | Expr::Float(..) | Expr::Int(_) | Expr::Str(_) | Expr::Var(_)
        | Expr::Inc(..) | Expr::ByRef(_) | Expr::RefEval(_) | Expr::FuncRef(_)
        | Expr::DArrNew | Expr::SelfObj | Expr::SelfGet(_) | Expr::Nil | Expr::Log(_) => {}
    }
    f(e, ln);
}
// Harbour: assigning a `for each` variable writes through to the enumerated
// element (own oracle probes a_assign/a_assign_str). Lowered to the
// `:__enumvalue(v)` write-back, which keeps the checker's container rules.
pub(crate) fn foreach_assign_to_writeback(body: &mut Vec<Stmt>, vars: &[String]) {
    for st in body.iter_mut() {
        match st {
            Stmt::Assign(n, id, e) if vars.iter().any(|v| v == id) => {
                let n = *n;
                let recv = Expr::Var(id.clone());
                let val = std::mem::replace(e, Expr::Nil);
                *st = Stmt::SendStmt(n, Expr::Send(Box::new(recv), "@fe_assign".to_string(), vec![val]));
            }
            Stmt::If(_, _, a, b) => { foreach_assign_to_writeback(a, vars); foreach_assign_to_writeback(b, vars); }
            Stmt::While(_, _, b) => foreach_assign_to_writeback(b, vars),
            _ => {}
        }
    }
}

pub(crate) fn visit_stmts_mut(ss: &mut [Stmt], f: &mut dyn FnMut(&mut Expr, usize)) {
    for s in ss.iter_mut() {
        let ln = stmt_line(s);
        match s {
            Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::MemvarSet(_, _, _, e)
            | Stmt::HDel(_, _, e) | Stmt::HDelAt(_, _, e) | Stmt::HFill(_, _, e) | Stmt::HSetCaseMatch(_, _, e)
            | Stmt::SelfSet(_, _, e) | Stmt::SendStmt(_, e) | Stmt::CallStmt(_, e) | Stmt::AIns(_, _, e) | Stmt::ADel(_, _, e)
            | Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) | Stmt::Break(_, e) => visit_expr_mut(e, ln, f),
            Stmt::Print(_, v, _) => for e in v.iter_mut() { visit_expr_mut(e, ln, f); },
            Stmt::Ret(_, Some(e)) => visit_expr_mut(e, ln, f),
            Stmt::If(_, c, a, b) => { visit_expr_mut(c, ln, f); visit_stmts_mut(a, f); visit_stmts_mut(b, f); }
            Stmt::While(_, c, b) => { visit_expr_mut(c, ln, f); visit_stmts_mut(b, f); }
            Stmt::HCopy(_, _, _, a, b) => { if let Some(a) = a { visit_expr_mut(a, ln, f); } if let Some(b) = b { visit_expr_mut(b, ln, f); } }
            Stmt::HSet(_, _, a, b) | Stmt::ArrSet(_, _, a, b) | Stmt::AAddSub(_, _, a, b) | Stmt::ASizeSub(_, _, a, b) => { visit_expr_mut(a, ln, f); visit_expr_mut(b, ln, f); }
            Stmt::SendSet(_, r, _, v) => { visit_expr_mut(r, ln, f); visit_expr_mut(v, ln, f); }
            Stmt::ArrSet2(_, _, a, b, c) | Stmt::AAddSub2(_, _, a, b, c) | Stmt::ASizeSub2(_, _, a, b, c) => { visit_expr_mut(a, ln, f); visit_expr_mut(b, ln, f); visit_expr_mut(c, ln, f); }
            Stmt::ArrSet3(_, _, a, b, c, d) | Stmt::AAddSub3(_, _, a, b, c, d) | Stmt::ASizeSub3(_, _, a, b, c, d) => { visit_expr_mut(a, ln, f); visit_expr_mut(b, ln, f); visit_expr_mut(c, ln, f); visit_expr_mut(d, ln, f); }
            Stmt::ArrSet4(_, _, a, b, c, d, g) => { visit_expr_mut(a, ln, f); visit_expr_mut(b, ln, f); visit_expr_mut(c, ln, f); visit_expr_mut(d, ln, f); visit_expr_mut(g, ln, f); }
            Stmt::AFill(_, _, v, a, b) => { visit_expr_mut(v, ln, f); if let Some(a) = a { visit_expr_mut(a, ln, f); } if let Some(b) = b { visit_expr_mut(b, ln, f); } }
            Stmt::For(_, _, a, b, step, body) => { visit_expr_mut(a, ln, f); visit_expr_mut(b, ln, f); visit_expr_mut(step, ln, f); visit_stmts_mut(body, f); }
            Stmt::ForEach(_, _, c, body, _) => { visit_expr_mut(c, ln, f); visit_stmts_mut(body, f); }
            Stmt::ForEachMulti(_, _, cs, body, _) => { for c in cs { visit_expr_mut(c, ln, f); } visit_stmts_mut(body, f); }
            Stmt::Switch(_, sel, arms, other) => { visit_expr_mut(sel, ln, f); for (_, _, b) in arms.iter_mut() { visit_stmts_mut(b, f); } if let Some((_, b)) = other { visit_stmts_mut(b, f); } }
            Stmt::Try(_, b, c, fin) => { visit_stmts_mut(b, f); if let Some((_, cb)) = c { visit_stmts_mut(cb, f); } if let Some(fb) = fin { visit_stmts_mut(fb, f); } }
            Stmt::Ret(_, None) | Stmt::MemvarDecl(..) | Stmt::MemvarUse(..)
            | Stmt::HClear(..) | Stmt::HMerge(..) | Stmt::Exit(_) | Stmt::Loop(_)
            | Stmt::CatchBind(..) => {}
        }
    }
}
// Read-only twins of the visitors above: every statement (pre-order, fs)
// and every expression (post-order, f) of a statement list.
pub(crate) fn visit_expr_ref(e: &Expr, f: &mut dyn FnMut(&Expr)) {
    match e {
        Expr::Seq(v) | Expr::ArrLit(v) | Expr::Call(_, v) => for x in v.iter() { visit_expr_ref(x, f); },
        Expr::Bin(_, a, b) | Expr::Cmp(_, a, b) | Expr::LAnd(a, b) | Expr::LOr(a, b) => { visit_expr_ref(a, f); visit_expr_ref(b, f); }
        Expr::Index(_, a) | Expr::Set(_, a) | Expr::LNot(a) => visit_expr_ref(a, f),
        Expr::Index2(_, a, b) | Expr::IdxCompound(_, a, _, b) => { visit_expr_ref(a, f); visit_expr_ref(b, f); }
        Expr::Index3(_, a, b, c) => { visit_expr_ref(a, f); visit_expr_ref(b, f); visit_expr_ref(c, f); }
        Expr::Index4(_, a, b, c, d) => { visit_expr_ref(a, f); visit_expr_ref(b, f); visit_expr_ref(c, f); visit_expr_ref(d, f); }
        Expr::Send(r, _, args) => { visit_expr_ref(r, f); for x in args.iter() { visit_expr_ref(x, f); } }
        Expr::HashLit(kv) => for (k, v) in kv.iter() { visit_expr_ref(k, f); visit_expr_ref(v, f); },
        Expr::BlockLit(_, _, body) => for x in body.iter() { visit_expr_ref(x, f); },
        _ => {}
    }
    f(e);
}
pub(crate) fn visit_stmts_ref(ss: &[Stmt], fs: &mut dyn FnMut(&Stmt), f: &mut dyn FnMut(&Expr)) {
    for s in ss.iter() {
        fs(s);
        match s {
            Stmt::Local(_, _, e) | Stmt::Static(_, _, e) | Stmt::Assign(_, _, e) | Stmt::MemvarSet(_, _, _, e)
            | Stmt::HDel(_, _, e) | Stmt::HDelAt(_, _, e) | Stmt::HFill(_, _, e) | Stmt::HSetCaseMatch(_, _, e)
            | Stmt::SelfSet(_, _, e) | Stmt::SendStmt(_, e) | Stmt::CallStmt(_, e) | Stmt::AIns(_, _, e) | Stmt::ADel(_, _, e)
            | Stmt::AAdd(_, _, e) | Stmt::ASize(_, _, e) | Stmt::Break(_, e) => visit_expr_ref(e, f),
            Stmt::Print(_, v, _) => for e in v.iter() { visit_expr_ref(e, f); },
            Stmt::Ret(_, Some(e)) => visit_expr_ref(e, f),
            Stmt::If(_, c, a, b) => { visit_expr_ref(c, f); visit_stmts_ref(a, fs, f); visit_stmts_ref(b, fs, f); }
            Stmt::While(_, c, b) => { visit_expr_ref(c, f); visit_stmts_ref(b, fs, f); }
            Stmt::HCopy(_, _, _, a, b) => { if let Some(a) = a { visit_expr_ref(a, f); } if let Some(b) = b { visit_expr_ref(b, f); } }
            Stmt::HSet(_, _, a, b) | Stmt::ArrSet(_, _, a, b) | Stmt::AAddSub(_, _, a, b) | Stmt::ASizeSub(_, _, a, b) => { visit_expr_ref(a, f); visit_expr_ref(b, f); }
            Stmt::SendSet(_, r, _, v) => { visit_expr_ref(r, f); visit_expr_ref(v, f); }
            Stmt::ArrSet2(_, _, a, b, c) | Stmt::AAddSub2(_, _, a, b, c) | Stmt::ASizeSub2(_, _, a, b, c) => { visit_expr_ref(a, f); visit_expr_ref(b, f); visit_expr_ref(c, f); }
            Stmt::ArrSet3(_, _, a, b, c, d) | Stmt::AAddSub3(_, _, a, b, c, d) | Stmt::ASizeSub3(_, _, a, b, c, d) => { visit_expr_ref(a, f); visit_expr_ref(b, f); visit_expr_ref(c, f); visit_expr_ref(d, f); }
            Stmt::ArrSet4(_, _, a, b, c, d, g) => { visit_expr_ref(a, f); visit_expr_ref(b, f); visit_expr_ref(c, f); visit_expr_ref(d, f); visit_expr_ref(g, f); }
            Stmt::AFill(_, _, v, a, b) => { visit_expr_ref(v, f); if let Some(a) = a { visit_expr_ref(a, f); } if let Some(b) = b { visit_expr_ref(b, f); } }
            Stmt::For(_, _, a, b, step, body) => { visit_expr_ref(a, f); visit_expr_ref(b, f); visit_expr_ref(step, f); visit_stmts_ref(body, fs, f); }
            Stmt::ForEach(_, _, c, body, _) => { visit_expr_ref(c, f); visit_stmts_ref(body, fs, f); }
            Stmt::ForEachMulti(_, _, cs, body, _) => { for c in cs { visit_expr_ref(c, f); } visit_stmts_ref(body, fs, f); }
            Stmt::Switch(_, sel, arms, other) => { visit_expr_ref(sel, f); for (_, _, b) in arms.iter() { visit_stmts_ref(b, fs, f); } if let Some((_, b)) = other { visit_stmts_ref(b, fs, f); } }
            Stmt::Try(_, b, c, fin) => { visit_stmts_ref(b, fs, f); if let Some((_, cb)) = c { visit_stmts_ref(cb, fs, f); } if let Some(fb) = fin { visit_stmts_ref(fb, fs, f); } }
            _ => {}
        }
    }
}
