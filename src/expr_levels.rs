// Top precedence levels of the expression parser P, extracted from hbc.rs
// in round 26 (2026-12-08). Twelfth split of src/hbc.rs, same method as
// rounds 14-25: the cluster moved verbatim, comments included, as a second
// inherent `impl P` block in this child module (inherent impls for a type
// defined in the parent module may live in any module of the same crate,
// and a child module sees the parent's private items, so `P`'s fields,
// `Tok`/`Expr`/`CmpOp` and the `expr()` level that stays in hbc.rs need no
// new visibility or parameters).
//
// What moved (lines 1613-1815 of the old hbc.rs, ~203 lines): peek_cmp,
// cmp_expr, and_expr, or_expr, assign_expr, try_index_compound and done.
// One deliberate non-verbatim change: the seven methods are `pub(crate)`
// here, because an inherent method's visibility is fixed by the module
// holding its `impl` block (E0624) and hbc.rs still calls them from
// factor_primary and parse_expr_tokens. Bodies and comments are verbatim.
// Free variables are only P's own fields (toks/pos/n) plus Tok/Expr/CmpOp
// and self.expr() (the +/- level, still in hbc.rs). No thread-locals, no
// other free functions, no Ty, no compiler-global state.
// Deliberately NOT moved with it: expr/term/power/factor/factor_primary
// (the lower levels, mutually recursive with this cluster through
// self.expr()/self.assign_expr()/self.cmp_expr(), and factor_primary alone
// is ~513 lines); they stay in hbc.rs, and the whole of impl P is still
// one logical parser split across two files.
use super::{CmpOp, Expr, Tok, P};

impl P {
    pub(crate) fn peek_cmp(&self) -> Option<CmpOp> {
        match self.peek() {
            Some(Tok::Eq) => Some(CmpOp::Eq),
            Some(Tok::EqEq) => Some(CmpOp::EqEq),
            Some(Tok::Ne) => Some(CmpOp::Ne),
            Some(Tok::Lt) => Some(CmpOp::Lt),
            Some(Tok::Le) => Some(CmpOp::Le),
            Some(Tok::Gt) => Some(CmpOp::Gt),
            Some(Tok::Ge) => Some(CmpOp::Ge),
            Some(Tok::Dollar) => Some(CmpOp::Contains),
            _ => None,
        }
    }
    // Comparison level: at most one comparison, non-associative. Produces a
    // Bool that only `if` accepts (locals/prints/returns reject it later).
    pub(crate) fn cmp_expr(&mut self) -> Result<Expr, String> {
        let lhs = self.expr()?;
        if let Some(op) = self.peek_cmp() {
            self.pos += 1;
            let rhs = self.expr()?;
            return Ok(Expr::Cmp(op, Box::new(lhs), Box::new(rhs)));
        }
        Ok(lhs)
    }
    // Logical level (hk197-hk200): dotted .AND./.OR. (short-circuit in
    // codegen). The bare words AND/OR/NOT are a Harbour syntax error too
    // (E0030, probe hk199) and get a differentiated rejection.
    pub(crate) fn and_expr(&mut self) -> Result<Expr, String> {
        let mut lhs = self.cmp_expr()?;
        while self.peek() == Some(&Tok::LogAnd) {
            self.pos += 1;
            let rhs = self.cmp_expr()?;
            lhs = Expr::LAnd(Box::new(lhs), Box::new(rhs));
        }
        Ok(lhs)
    }
    pub(crate) fn or_expr(&mut self) -> Result<Expr, String> {
        let mut lhs = self.and_expr()?;
        while self.peek() == Some(&Tok::LogOr) {
            self.pos += 1;
            let rhs = self.and_expr()?;
            lhs = Expr::LOr(Box::new(lhs), Box::new(rhs));
        }
        if let Some(Tok::Ident(id)) = self.peek() {
            let l = id.to_ascii_lowercase();
            if l == "and" || l == "or" || l == "not" {
                return Err(format!("line {}: bare `{}` is not an operator in Harbour either (E0030, probe hk199); use the dotted form .AND./.OR./.NOT.", self.n, id));
            }
        }
        Ok(lhs)
    }
    // Indexed compound assignment as an expression (tests/arrayidx.prg,
    // original-contract 20261031): `a[i] op= e` with op in +, -, *. The
    // index is evaluated ONCE and BEFORE the right side (order oracle:
    // a[++index] += Bump(@index) stores into the original cell), the
    // right side once, and the value of the expression is the NEW cell
    // content. Integer cells and an integer right side only: `/=`, `^=`
    // and `%=` yield decimals in Harbour and stay parked with the
    // numeric-cell decision (proposal recorded, not approved).
    pub(crate) fn assign_expr(&mut self) -> Result<Expr, String> {
        let save = self.pos;
        // Inline assignment as an expression (original parexpr.prg; probe
        // px2: Harbour accepts `name := e` wherever an expression is
        // valid, including print items). Right-associative; the value of
        // the expression is the NEW variable content.
        if let Some(Tok::Ident(id)) = self.peek() {
            if self.toks.get(self.pos + 1) == Some(&Tok::Assign) {
                let id = id.clone();
                self.pos += 2;
                let rhs = self.assign_expr()?;
                return Ok(Expr::Set(id, Box::new(rhs)));
            }
            // Compound inline assignment (Harbour: `n += e` is an
            // expression too, valid in codeblock bodies and print items;
            // probes g1-g7): `name op= e` is `name := name op e`, the
            // value is the new content, right-associative like `:=`.
            // The Expr::Set checker keeps its type gates, so integer and
            // Dyn slots behave exactly as the statement form does; a
            // string `+=` stays a named limit of this increment.
            if let Some(op_tok @ (Tok::Plus | Tok::Minus | Tok::Star)) = self.toks.get(self.pos + 1) {
                if self.toks.get(self.pos + 2) == Some(&Tok::Eq) {
                    let id = id.clone();
                    let op = match op_tok { Tok::Plus => '+', Tok::Minus => '-', _ => '*' };
                    self.pos += 3;
                    let rhs = self.assign_expr()?;
                    let cur = Expr::Bin(op, Box::new(Expr::Var(id.clone())), Box::new(rhs));
                    return Ok(Expr::Set(id, Box::new(cur)));
                }
            }
        }
        match self.try_index_compound()? {
            Some(e) => Ok(e),
            None => {
                self.pos = save;
                self.or_expr()
            }
        }
    }
    pub(crate) fn try_index_compound(&mut self) -> Result<Option<Expr>, String> {
        if !matches!(self.peek(), Some(Tok::Ident(_))) || self.toks.get(self.pos + 1) != Some(&Tok::LBracket) {
            return Ok(None);
        }
        // Find the bracket that closes this first index and note whether
        // the index itself uses the multi-dimension comma form.
        let mut depth = 0i32;
        let mut close = None;
        let mut comma_form = false;
        for k in self.pos + 1..self.toks.len() {
            match &self.toks[k] {
                Tok::LBracket | Tok::LParen | Tok::LBrace => depth += 1,
                Tok::RBracket | Tok::RParen | Tok::RBrace => {
                    depth -= 1;
                    if depth == 0 {
                        close = Some(k);
                        break;
                    }
                }
                Tok::Comma if depth == 1 => comma_form = true,
                _ => {}
            }
        }
        let close = match close {
            Some(c) => c,
            None => return Ok(None),
        };
        if self.toks.get(close + 1) == Some(&Tok::LBracket) {
            // a[i][j] op= e and deeper: name the limit rather than
            // failing later with a generic expression error.
            let mut c = close;
            loop {
                let mut d = 0i32;
                let mut nxt = None;
                for k in c + 1..self.toks.len() {
                    match &self.toks[k] {
                        Tok::LBracket | Tok::LParen | Tok::LBrace => d += 1,
                        Tok::RBracket | Tok::RParen | Tok::RBrace => {
                            d -= 1;
                            if d == 0 {
                                nxt = Some(k);
                                break;
                            }
                        }
                        _ => {}
                    }
                }
                match nxt {
                    Some(k) if self.toks.get(k + 1) == Some(&Tok::LBracket) => c = k,
                    Some(k) => {
                        if matches!(self.toks.get(k + 1), Some(Tok::Plus | Tok::Minus | Tok::Star | Tok::Slash | Tok::Caret | Tok::Pct))
                            && self.toks.get(k + 2) == Some(&Tok::Eq)
                        {
                            return Err(format!("line {}: compound assignment on a multi-level index (`a[i][j] op= e`) is not in this increment; the covered lvalue is the one-level a[i]", self.n));
                        }
                        return Ok(None);
                    }
                    None => return Ok(None),
                }
            }
        }
        let is_eq = self.toks.get(close + 2) == Some(&Tok::Eq);
        let op = match self.toks.get(close + 1) {
            Some(Tok::Plus) => '+',
            Some(Tok::Minus) => '-',
            Some(Tok::Star) => '*',
            Some(Tok::Slash) | Some(Tok::Caret) | Some(Tok::Pct) if is_eq => {
                let sym = match self.toks.get(close + 1) {
                    Some(Tok::Slash) => "/",
                    Some(Tok::Caret) => "^",
                    _ => "%",
                };
                return Err(format!("line {}: `a[i] {}= e` is parked: Harbour `{}` always yields decimals (0.80 for 4/5) and the integer array cell cannot hold them until the numeric-cell decision (proposal recorded, not approved)", self.n, sym, sym));
            }
            _ => return Ok(None),
        };
        if !is_eq {
            return Ok(None);
        }
        if comma_form {
            return Err(format!("line {}: `a[i,j] {}= e` (the comma index form) is not in this increment; the covered lvalue is the one-level a[i]", self.n, op));
        }
        let id = match &self.toks[self.pos] {
            Tok::Ident(id) => id.clone(),
            _ => unreachable!("checked"),
        };
        self.pos += 2; // Ident and LBracket
        let idx = self.or_expr()?;
        if self.peek() != Some(&Tok::RBracket) {
            return Err(format!("line {}: expected `]` after the array index", self.n));
        }
        self.pos += 3; // `]`, the operator and `=`
        if self.pos >= self.toks.len() {
            return Err(format!("line {}: missing the right-hand side after `{}=`", self.n, op));
        }
        let rhs = self.assign_expr()?;
        Ok(Some(Expr::IdxCompound(id, Box::new(idx), op, Box::new(rhs))))
    }
    pub(crate) fn done(&self) -> Result<(), String> {
        if self.pos != self.toks.len() {
            Err(format!("line {}: trailing tokens after expression", self.n))
        } else {
            Ok(())
        }
    }
}
