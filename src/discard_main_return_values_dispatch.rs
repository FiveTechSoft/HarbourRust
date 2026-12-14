// discard_main_return_values_dispatch,
// extracted from hbc.rs in round 302
// (2026-12-13). Split of src/hbc.rs, same
// method as rounds 14-301: the code moved
// verbatim, modulo a uniform four-space
// dedent (the span was the whole body of
// discard_main_return_values, one level
// shallower here). No blank lines, no
// column-0 lines, no line ending with a
// backslash (so no backslash continuation
// can be touched), no odd-quote lines and
// no raw or multiline string literals.
// The inverse check in move302.py
// re-indents and compares 0 lines
// different, before writing hbc.rs.
// Re-measured on the push-prep6 tree
// (1ae914e plus the uncommitted rounds
// 297-301 patch; rounds 292-296 already
// in remote as 184447a, tree identical
// to 1ae914e): the largest whole bodies
// below the pending giants real_main
// 407, check_stmts 970 and
// emit_asm_inner 3,379 are
// discard_main_return_values and cg_expr
// at 41 lines each, then emit_sarr_desc
// 40, cg_round_discard_arg / cg_hb_at
// 39 and fd1_floaty 38. Chosen over
// cg_expr: this body has one call site
// (real_main_prepare, which keeps
// calling the hbc.rs wrapper, so the
// caller is unchanged), no thread-locals
// or statics and no early return, while
// cg_expr is the 319-call-site central
// dispatcher with two recursive calls,
// two early returns and many free
// helpers. The effect is directly
// probeable: a pure value returned from
// main is dropped (exit code stays 0,
// ErrorLevel still rules), a returned
// call or each call of a returned
// parenthesized list runs in order as a
// statement before the bare return, the
// walk reaches if/else, while and for
// bodies but not for-each bodies, a
// non-main function keeps its value,
// and operator / indexing / concat /
// ALTD() value forms keep their named
// rejections.
// The span is the main-return rewrite:
// in main only, a return of a literal
// or variable becomes a bare return, a
// return of a call becomes that call
// statement plus a bare return, and a
// return of a parenthesized list
// becomes each of its calls in order
// plus a bare return; any other value
// form is left alone for the later
// "main must end with return" check.
// DESIGN (whole body as one helper):
// the pure/parts/walk predicates are
// one rewrite rule in a fixed order;
// splitting by phase would scatter it.
// EQUIVALENCE: every expression is
// evaluated in the original order with
// the same short-circuiting; nothing is
// evaluated in the caller beyond passing
// the same mutable slice. There is no
// return, break or continue in the
// body. The three nested fns pure,
// parts and walk move with the body
// (only the body calls them, plus their
// own recursion; they capture nothing).
// The all() closure captures the parts
// out parameter and the filter closure
// captures nothing, both unchanged. No
// shared state is read or written.
// Free names via super::: types Expr,
// Stmt and Func, and fn is_builtin.

use super::{is_builtin, Expr, Func, Stmt};

pub(crate) fn discard_main_return_values_dispatch(funcs:&mut [Func]) {
fn pure(e:&Expr)->bool {
    matches!(e, Expr::Int(_) | Expr::Float(..) | Expr::FloatV(..) | Expr::Str(_) | Expr::Var(_) | Expr::Log(_) | Expr::Nil)
}
// The value's parts in evaluation order; None when one part is neither
// a plain value nor a call.
fn parts(e:Expr,out:&mut Vec<Expr>)->bool {
    match e {
        Expr::Seq(es) => es.into_iter().all(|x|parts(x,out)),
        // ALTD() stays a statement only (tests/altd-stmt).
        Expr::Call(id,_) if is_builtin(&id,"altd")||is_builtin(&id,"ctinit")||is_builtin(&id,"ctexit") => false,
        Expr::Call(..) => {out.push(e);true}
        e => pure(&e),
    }
}
fn walk(stmts:&mut Vec<Stmt>) {
    let mut i=0;
    while i<stmts.len() {
        match &mut stmts[i] {
            Stmt::If(_,_,t,e) => {walk(t);walk(e);}
            // FOR EACH bodies are left alone: returning the loop
            // variable keeps its borrow diagnostics (t346, t1556).
            Stmt::While(_,_,b) | Stmt::For(_,_,_,_,_,b) => walk(b),
            Stmt::Ret(n,Some(e)) => {
                let n=*n;
                let mut calls=Vec::new();
                if parts(e.clone(),&mut calls) {
                    stmts[i]=Stmt::Ret(n,None);
                    for c in calls {
                        stmts.insert(i,Stmt::CallStmt(n,c));
                        i+=1;
                    }
                }
            }
            _ => {}
        }
        i+=1;
    }
}
for f in funcs.iter_mut().filter(|f|f.name=="main") { walk(&mut f.stmts); }
}
