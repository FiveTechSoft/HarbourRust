// SPDX-License-Identifier: MIT
//! Proof for the opt-in scalar sequence profile. A bare local has no
//! readable value until a dominating write. No NIL payload reaches LLVM.
use super::{is_builtin, CmpOp, Expr, Func, Stmt};
use std::collections::BTreeMap;

const LIMIT: &str = "LLVM closed sequences requires assigned small scalar locals and print-only text";
#[derive(Clone, Copy, PartialEq, Eq)]
enum Value { Unset, Int(i64), Logical, Text, Discard }
type Locals = BTreeMap<String, Value>;
fn int(n: i64) -> Result<Value, &'static str> {
    if (-999_999_999..=999_999_999).contains(&n) { Ok(Value::Int(n)) } else { Err(LIMIT) }
}
fn expr(e: &Expr, slots: &mut Locals, leaf: Option<(&str, usize)>, allow_text: bool, discard: bool) -> Result<Value, &'static str> {
    let value = match e {
        Expr::Int(s) => int(s.parse().map_err(|_| LIMIT)?)?,
        Expr::Log(_) => Value::Logical,
        Expr::Str(s) if s.bytes().all(|b| (b' '..=b'~').contains(&b) && b != b'&') => Value::Text,
        Expr::Var(n) => *slots.get(n).ok_or(LIMIT)?,
        Expr::Seq(es) => {
            let (last, prefix) = es.split_last().ok_or(LIMIT)?;
            let before = logical_shape(last, slots);
            for e in prefix { expr(e, slots, leaf, true, true)?; }
            if before != logical_shape(last, slots) { return Err(LIMIT) }
            expr(last, slots, leaf, allow_text, discard)?
        }
        Expr::Set(n, rhs) => {
            let v = expr(rhs, slots, leaf, false, false)?;
            *slots.get_mut(n).ok_or(LIMIT)? = v;
            v
        }
        Expr::Bin(op @ ('+' | '-' | '*'), a, b) => {
            let Value::Int(a) = expr(a, slots, leaf, false, false)? else { return Err(LIMIT) };
            let Value::Int(b) = expr(b, slots, leaf, false, false)? else { return Err(LIMIT) };
            int(match op { '+' => a.checked_add(b), '-' => a.checked_sub(b), _ => a.checked_mul(b) }.ok_or(LIMIT)?)?
        }
        Expr::Cmp(CmpOp::EqEq, a, b) => {
            if !matches!(expr(a, slots, leaf, false, false)?, Value::Int(_)) || !matches!(expr(b, slots, leaf, false, false)?, Value::Int(_)) { return Err(LIMIT) }
            Value::Logical
        }
        Expr::LAnd(a,b) | Expr::LOr(a,b) => {
            if expr(a, slots, leaf, false, false)? != Value::Logical { return Err(LIMIT) }
            let mut rhs = slots.clone();
            if expr(b, &mut rhs, leaf, false, false)? != Value::Logical || rhs != *slots || has_store(b) { return Err(LIMIT) }
            Value::Logical
        }
        Expr::Call(n, a) if is_builtin(n, "iif") && allow_text && a.len() == 3 => {
            if expr(&a[0], slots, leaf, false, false)? != Value::Logical { return Err(LIMIT) }
            if !quiet_text(&a[1]) || !quiet_text(&a[2]) { return Err(LIMIT) }
            let mut other = slots.clone();
            if expr(&a[1], &mut other, leaf, true, false)? != Value::Text || expr(&a[2], &mut other, leaf, true, false)? != Value::Text { return Err(LIMIT) }
            Value::Text
        }
        Expr::Call(n, args) if discard && leaf == Some((n, args.len())) && args.iter().all(|a| matches!(a, Expr::Int(_))) => {
            for a in args { expr(a, slots, leaf, false, false)?; }
            Value::Discard
        }
        _ => return Err(LIMIT),
    };
    if value == Value::Unset || (!allow_text && value == Value::Text) || (!discard && value == Value::Discard) { return Err(LIMIT) }
    Ok(value)
}
// The existing scalar emitter classifies the final expression before
// emitting the sequence. Refuse prefix writes that change that answer.
fn logical_shape(e: &Expr, slots: &Locals) -> bool {
    match e {
        Expr::Var(n) => slots.get(n) == Some(&Value::Logical),
        Expr::Set(_, rhs) => logical_shape(rhs, slots),
        Expr::Seq(items) => items.last().is_some_and(|x| logical_shape(x, slots)),
        Expr::Log(_) | Expr::Cmp(..) | Expr::LAnd(..) | Expr::LOr(..) => true,
        _ => false,
    }
}
fn has_store(e: &Expr) -> bool {
    let mut found = false;
    super::visit_expr_ref(e, &mut |x| found |= matches!(x, Expr::Set(..)));
    found
}
fn quiet_text(e: &Expr) -> bool {
    !has_store(e) && match e {
        Expr::Str(_) => true,
        Expr::Seq(es) => matches!(es.split_last(), Some((last, prefix)) if prefix.iter().all(|e| matches!(e, Expr::Str(_))) && quiet_text(last)),
        Expr::Call(n, args) => is_builtin(n, "iif") && args.len() == 3 && quiet_text(&args[1]) && quiet_text(&args[2]),
        _ => false,
    }
}
fn body(ss: &[Stmt], scope: &mut Locals, leaf: Option<(&str, usize)>, top: bool) -> Result<(), &'static str> {
    for s in ss {
        match s {
            Stmt::Local(_, n, Expr::Nil) if top && !scope.contains_key(n) => { scope.insert(n.clone(), Value::Unset); }
            Stmt::Assign(_, n, e) => {
                let v = expr(e, scope, leaf, false, false)?;
                *scope.get_mut(n).ok_or(LIMIT)? = v;
            }
            Stmt::Print(_, es, _) => { for e in es { if expr(e, scope, leaf, true, false)? == Value::Text && !quiet_text(e) { return Err(LIMIT) } } }
            Stmt::If(_, e, yes, no) => {
                if expr(e, scope, leaf, false, false)? != Value::Logical { return Err(LIMIT) }
                let mut a = scope.clone(); let mut b = scope.clone();
                body(yes, &mut a, leaf, false)?; body(no, &mut b, leaf, false)?;
                // Scalar emitter keeps classifications in traversal order.
                // Do not let conditional stores make them path-dependent.
                if a != *scope || b != *scope || arms_store(yes) || arms_store(no) { return Err(LIMIT) }
            }
            _ => return Err(LIMIT),
        }
    }
    Ok(())
}
fn arms_store(ss: &[Stmt]) -> bool {
    let mut found = false;
    super::visit_stmts_ref(ss, &mut |s| found |= matches!(s, Stmt::Assign(..)), &mut |_| {});
    found || ss.iter().any(|s| match s {
        Stmt::Print(_, es, _) => es.iter().any(has_store),
        Stmt::If(_, c, a, b) => has_store(c) || arms_store(a) || arms_store(b),
        _ => false,
    })
}
pub(super) fn validate(funcs: &[Func]) -> Result<(), &'static str> {
    let [main, rest @ ..] = funcs else { return Err(LIMIT) };
    if main.name != "main" || main.init || !main.params.is_empty() { return Err(LIMIT) }
    let leaf = match rest {
        [] => None,
        [f] if !f.init && !f.params.is_empty() && matches!(f.stmts.as_slice(), [Stmt::Ret(_, None)]) => Some((f.name.as_str(), f.params.len())),
        _ => return Err(LIMIT),
    };
    let Some((Stmt::Ret(_, None), ss)) = main.stmts.split_last() else { return Err(LIMIT) };
    body(ss, &mut Locals::new(), leaf, true)
}
