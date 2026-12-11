// Message-send postfix level of the expression parser P, extracted from
// hbc.rs in round 31 (2026-12-08). Eighteenth split of src/hbc.rs, same
// method as rounds 14-30: the cluster moved verbatim, comments included,
// as a fourth inherent `impl P` block in this child module (inherent impls
// for a type defined in the parent module may live in any module of the same
// crate, and a child module sees the parent's private items, so `P`'s
// fields, `Tok`/`Expr` and the `factor_primary()` level that stays in
// hbc.rs need no new visibility or parameters).
//
// What moved (lines 942-1041 of the old hbc.rs, 100 lines): factor -- the
// postfix level after factor_primary: `::Method(args)` sends to Self,
// `::slot[i]` indexed member reads, the `o:name` / `o:name(args)` /
// `o:M():N()` message-send chains (oracles cl1/cl2/cl10), dynamic sends
// `o:&m(args)` / `o:&("expr")(args)`, and the trailing `++`/`--` on
// variables and indexed cells. factor_primary (~513 lines: macros,
// literals, calls, arrays, codeblocks) deliberately stays in hbc.rs: it is
// the big risky step, not this one.
//
// The thread-locals move WITH the cluster, the round-30 way (is_builtin /
// USER_FUNC_NAMES): AIDX_USED / AIDX_NAME and DYN_SEND_ID are defined here
// now, as `pub(crate) static` inside `thread_local!`, and hbc.rs re-exports
// the two AIDX ones so their other users resolve unchanged -- factor_primary
// (the `f()[i, j]` call-result indexing, same appended helper) and the
// main compile flow (reset before parse, helper append after parse, lines
// ~46580-46597 of the old hbc.rs). DYN_SEND_ID needs no re-export: factor
// is its only user (the old definition site plus line 1001). DYN_SEND_LOWER
// stays in hbc.rs: it is the lowering cache read by the typer/codegen
// (lines ~13233/20395/27063), not by factor.
// Non-verbatim changes, both forced by the module split (E0624, as in
// rounds 26/27): factor is `pub(crate)` here, because an inherent method's
// visibility is fixed by the module holding its `impl` block and
// expr_low.rs (term) plus factor_primary in hbc.rs still call it; and `use
// super::{...}` so the `check_ident`, `macro_m1::limit` and
// `expr_shape::cell_increment` paths in the moved body resolve from this
// child module. Body and comments are verbatim.
use super::{check_ident, expr_shape, macro_m1, Expr, P, Tok};

thread_local! {
    // Set by factor / factor_primary when a `x[i]` index needs the appended
    // `__hbc_aidx(a, i)` helper; the main flow appends the helper function
    // and re-parses only when this is set.
    pub(crate) static AIDX_USED: std::cell::Cell<bool> = std::cell::Cell::new(false);
    // Name of the appended index helper, picked per program so it cannot
    // collide with a user symbol (`__hbc_aidx[_N]`).
    pub(crate) static AIDX_NAME: std::cell::RefCell<String> = std::cell::RefCell::new(String::from("__hbc_aidx"));
    // Fresh id for each dynamic-send site `o:&m(args)` (`&dyn#N`).
    pub(crate) static DYN_SEND_ID: std::cell::Cell<usize> = std::cell::Cell::new(0);
}

impl P {
    pub(crate) fn factor(&mut self) -> Result<Expr, String> {
        // Message-send postfix (oracles cl1/cl2/cl10): o:name, o:name(args),
        // chains o:M():N(). o:name without parens is ALSO a send - the
        // method wins over a same-named DATA (cl10), DATA read is the
        // fallback; both resolve in codegen, not here.
        let mut e = self.factor_primary()?;
        // ::Method(args) is a send to Self; bare ::Data retains its read path.
        if let Expr::SelfGet(name) = &e {
            if self.peek() == Some(&Tok::LParen) {
                let name = name.clone();
                self.pos += 1;
                let mut args = Vec::new();
                if self.peek() != Some(&Tok::RParen) {
                    loop {
                        if matches!(self.peek(), Some(Tok::Comma | Tok::RParen)) { args.push(Expr::Nil); } else { args.push(self.expr()?); }
                        match self.bump() {
                            Some(Tok::Comma) => continue,
                            Some(Tok::RParen) => break,
                            other => return Err(format!("line {}: expected comma or closing parenthesis in Self send, got {:?}", self.n, other)),
                        }
                    }
                } else { self.pos += 1; }
                e = Expr::Send(Box::new(Expr::SelfObj), name, args);
            } else if self.peek() == Some(&Tok::LBracket) {
                // `::slot[i]` (also `[i, j]` / `[i][j]`): the DATA read is indexed through
                // the same appended helper as `f(args)[i]`, so the shared-array
                // ownership rules of the helper's parameter apply to the temporary.
                while self.peek() == Some(&Tok::LBracket) {
                    self.pos += 1;
                    let mut idx = self.expr()?;
                    loop {
                        AIDX_USED.with(|c| c.set(true));
                        let hn = AIDX_NAME.with(|c| c.borrow().clone());
                        e = Expr::Call(hn, vec![e, idx]);
                        match self.bump() {
                            Some(Tok::RBracket) => break,
                            Some(Tok::Comma) => { idx = self.expr()?; }
                            _ => return Err(format!("line {}: expected `]` after the index of a member read", self.n)),
                        }
                    }
                }
            }
        }
        while self.peek() == Some(&Tok::Colon) {
            self.pos += 1;
            let mut dyn_name: Option<Expr> = None;
            let name = match self.bump() {
                Some(Tok::Ident(id)) => { check_ident(&id, self.n)?; id }
                Some(Tok::Macro) => {
                    // `o:&m(args)` / `o:&("expr")(args)`: dynamic message by name; lowered once the receiver class is known (type_expr).
                    match self.bump() {
                        Some(Tok::Ident(id)) => { check_ident(&id, self.n)?; dyn_name = Some(Expr::Var(id)); }
                        Some(Tok::LParen) => {
                            let ne = self.expr()?;
                            if self.bump() != Some(Tok::RParen) { return Err(format!("line {}: expected `)` after the dynamic message name expression", self.n)); }
                            dyn_name = Some(ne);
                        }
                        _ => return Err(macro_m1::limit(self.n, "dynamic-send context requires a name variable or a parenthesized name expression")),
                    }
                    let id = DYN_SEND_ID.with(|c| { let v = c.get() + 1; c.set(v); v });
                    format!("&dyn#{}", id)
                }
                other => return Err(format!("line {}: expected a member name after `:`, got {:?}", self.n, other)),
            };
            let mut args: Vec<Expr> = Vec::new();
            if self.peek() == Some(&Tok::LParen) {
                self.pos += 1;
                if self.peek() != Some(&Tok::RParen) {
                    loop {
                        if matches!(self.peek(), Some(Tok::Comma | Tok::RParen)) { args.push(Expr::Nil); } else { args.push(self.expr()?); }
                        match self.bump() {
                            Some(Tok::Comma) => continue,
                            Some(Tok::RParen) => break,
                            other => return Err(format!("line {}: expected `,` or `)` in the message arguments, got {:?}", self.n, other)),
                        }
                    }
                } else {
                    self.pos += 1;
                }
            }
            if let Some(dn) = dyn_name {
                if matches!(self.peek(), Some(Tok::Assign)) { return Err(macro_m1::limit(self.n, "dynamic-send assignment (`obj:&name := v`) requires the later evaluator")); }
                args.insert(0, dn);
            }
            e = if matches!(&e, Expr::SelfGet(n) if n.eq_ignore_ascii_case("super")) {
                Expr::Send(Box::new(Expr::SelfObj), format!("@super/{}", name), args)
            } else { Expr::Send(Box::new(e), name, args) };
        }
        if matches!(self.peek(), Some(Tok::IncTok | Tok::DecTok)) {
            let delta = if self.peek() == Some(&Tok::IncTok) { 1 } else { -1 };
            self.pos += 1;
            if matches!(e,Expr::Index(..)|Expr::Index2(..)|Expr::Index3(..)|Expr::Index4(..)){return Ok(expr_shape::cell_increment(e,delta,false));}
            let id = match e {
                Expr::Var(id) => id,
                _ => return Err(format!("line {}: expression ++/-- requires a variable lvalue in this increment", self.n)),
            };
            e = Expr::Inc(id, delta, false);
        }
        Ok(e)
    }
}
