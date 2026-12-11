// Lower precedence levels of the expression parser P, extracted from hbc.rs
// in round 27 (2026-12-08). Thirteenth split of src/hbc.rs, same method as
// rounds 14-26: the cluster moved verbatim, comments included, as a third
// inherent `impl P` block in this child module (inherent impls for a type
// defined in the parent module may live in any module of the same crate,
// and a child module sees the parent's private items, so `P`'s fields,
// `Tok`/`Expr` and the `factor()` level that stays in hbc.rs need no new
// visibility or parameters).
//
// What moved (lines 936-1000 of the old hbc.rs, 65 lines): expr (the
// `+`/`-` level), term (the `*`/`/`/`%` level) and power (the `^`/`**`
// level). They form one tight chain -- expr -> term -> power -> factor --
// so they move together, exactly as the top levels did in round 26;
// moving any one alone would have meant passing the rest as callbacks.
// Free variables are only P's own fields (toks/pos/n) plus Tok/Expr,
// self.factor() (still in hbc.rs) and num_fold::fold_num_bin.
// Deliberately NOT moved with it: factor (uses the AIDX_USED/AIDX_NAME
// and DYN_SEND_ID thread-locals, check_ident, macro_m1::limit and
// cell_increment) and factor_primary (~513 lines: macros, literals,
// calls, arrays, codeblocks). The whole of impl P is still one logical
// parser split across three files.
// Non-verbatim changes, both forced by the module split (E0624, as in
// round 26): the three methods are `pub(crate)` here, because an
// inherent method's visibility is fixed by the module holding its `impl`
// block and hbc.rs / expr_levels.rs still call them; and `use
// super::num_fold;` so the `num_fold::fold_num_bin` paths in the moved
// bodies resolve from this child module. Bodies and comments are verbatim.
use super::{num_fold, Expr, Tok, P};

impl P {
    pub(crate) fn expr(&mut self) -> Result<Expr, String> {
        let mut lhs = self.term()?;
        loop {
            let op = match self.peek() {
                Some(Tok::Plus) => {
                    self.pos += 1;
                    '+'
                }
                Some(Tok::Minus) => {
                    self.pos += 1;
                    '-'
                }
                _ => break,
            };
            let rhs = self.term()?;
            // Harbour compile-time fold (probes hk291/hk296/hk298; fold_num_bin).
            if let Some(f) = num_fold::fold_num_bin(op, &lhs, &rhs) {
                lhs = f;
            } else {
                lhs = Expr::Bin(op, Box::new(lhs), Box::new(rhs));
            }
        }
        Ok(lhs)
    }
    pub(crate) fn power(&mut self) -> Result<Expr, String> {
        // Harbour `^` / `**` (oracles hk350-hk356): LEFT-associative
        // (2^3^2 = 64.00, hk353) and binds LOOSER than unary minus
        // (-2^2 = 4.00, hk351), so the operands are factor-level.
        // Always a DOUBLE with dec = SET(2), literal or runtime
        // (observed in probes hk350-hk356).
        let mut lhs = self.factor()?;
        while self.peek() == Some(&Tok::Caret) {
            self.pos += 1;
            let rhs = self.factor()?;
            if let Some(f) = num_fold::fold_num_bin('^', &lhs, &rhs) {
                lhs = f;
            } else {
                lhs = Expr::Bin('^', Box::new(lhs), Box::new(rhs));
            }
        }
        Ok(lhs)
    }
    pub(crate) fn term(&mut self) -> Result<Expr, String> {
        let mut lhs = self.power()?;
        loop {
            let op = match self.peek() {
                Some(Tok::Star) => '*',
                Some(Tok::Slash) => '/',
                Some(Tok::Pct) => '%',
                _ => break,
            };
            self.pos += 1;
            let rhs = self.power()?;
            // Harbour compile-time fold of constant numeric arithmetic
            // (oracles hk291/hk296/hk298): see fold_num_bin. A zero divisor is NOT
            // folded (runtime EG_ZERODIV); i64::MIN / -1 takes the
            // runtime double path (oracle hk293).
            if let Some(f) = num_fold::fold_num_bin(op, &lhs, &rhs) {
                lhs = f;
            } else {
                lhs = Expr::Bin(op, Box::new(lhs), Box::new(rhs));
            }
        }
        Ok(lhs)
    }
}
