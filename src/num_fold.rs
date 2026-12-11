// Numeric-literal helpers, extracted from hbc.rs in round 15 (2026-12-08).
// Second split of src/hbc.rs, same method as round 14 (float_lit): the
// compile-time constant-fold cluster — inkey_literal_ms, num_lit and
// fold_num_bin — moved verbatim, comments included. Free variables are
// only Expr and float_lit::harbour_parse_f64; no Ty, no compiler-global
// state. Callers use the qualified path num_fold::... (repo convention).
use super::{Expr, float_lit};

pub(crate) fn inkey_literal_ms(e: &Expr) -> Option<u64> {
    let (v, _) = num_lit(e)?;
    if !v.is_finite() || v < 0.01 || v > 86400.0 { return None; }
    Some((v * 1000.0).round() as u64)
}
pub(crate) fn num_lit(e: &Expr) -> Option<(f64, u8)> {
    match e {
        Expr::Int(v) => v.parse::<i64>().ok().map(|k| (k as f64, 0)),
        Expr::Float(txt, dec) => float_lit::harbour_parse_f64(txt).map(|v| (v, *dec)),
        Expr::FloatV(bits, dec) => Some((f64::from_bits(*bits), *dec)),
        _ => None,
    }
}

// Harbour compile-time fold of a constant numeric binary op
// (oracles hk291/hk296/hk298).
// LONG x LONG: exact +,-,* fold to LONG; on i64 overflow they fold to a
// dec-0 DOUBLE like the VM's non-exact path (oracle hk340). / folds to
// LONG only when exact, otherwise to a DOUBLE whose dec is the current
// SET DECIMALS (the folded decimals follow the
// runtime setting, fixed at 2 in this PoC). With any DOUBLE operand the
// result is a DOUBLE with dec = max(+,-) / sum(*) / SET DECIMALS (2) for
// /. Returns None when Harbour itself would not fold (a zero divisor or
// unrepresentable int division): the runtime path handles those.
pub(crate) fn fold_num_bin(op: char, a: &Expr, b: &Expr) -> Option<Expr> {
    let ia = if let Expr::Int(v) = a { v.parse::<i64>().ok() } else { None };
    let ib = if let Expr::Int(v) = b { v.parse::<i64>().ok() } else { None };
    if let (Some(x), Some(y)) = (ia, ib) {
        match op {
            '+' => return Some(match x.checked_add(y) {
                Some(r) => Expr::Int(r.to_string()),
                None => Expr::FloatV((x as f64 + y as f64).to_bits(), 0),
            }),
            '-' => return Some(match x.checked_sub(y) {
                Some(r) => Expr::Int(r.to_string()),
                None => Expr::FloatV((x as f64 - y as f64).to_bits(), 0),
            }),
            '*' => return Some(match x.checked_mul(y) {
                Some(r) => Expr::Int(r.to_string()),
                None => Expr::FloatV((x as f64 * y as f64).to_bits(), 0),
            }),
            '/' => {
                if y != 0 && !(x == i64::MIN && y == -1) {
                    if x % y == 0 {
                        return Some(Expr::Int((x / y).to_string()));
                    }
                    // inexact: dec = runtime SET DECIMALS -> defer
                    return None;
                }
                return None;
            }
            // the compile-time fold: a nonzero divisor folds int%int to a
            // LONG (dec 0; oracle hk340); zero defers to the runtime
            // (EG_ZERODIV substitution -> 0, oracle hk343).
            '%' => {
                if y != 0 { return Some(Expr::Int(x.checked_rem(y)?.to_string())); }
                return None;
            }
            // compile-time fold: literal ^ folds to a DOUBLE with
            // dec = SET DECIMALS (2) ALWAYS - unlike %,
            // no integer-preserving case (oracle hk350: 2^3 prints 8.00).
            // Harbour's fold calls C pow; this fold calls the same libm
            // powf, so folded literals track Harbour's fold.
            // NOTE: this fold uses libm powf while the runtime emits an
            // x87 fyl2x/f2xm1/fscale core - two DIFFERENT routes whose
            // agreement is only oracle-verified on the measured cases
            // (hk350-hk356), not a proven general bit-equality (63zj).
            '^' => return Some(Expr::FloatV((x as f64).powf(y as f64).to_bits(), 2)),
            _ => return None,
        }
    }
    let (va, da) = num_lit(a)?;
    let (vb, db) = num_lit(b)?;
    let (v, d) = match op {
        '+' => (va + vb, da.max(db)),
        '-' => (va - vb, da.max(db)),
        '*' => {
            // The folded dec lives in a u8 (FloatV); a sum that does not
            // fit DEFERS to the runtime path (63zd: saturating silently
            // printed the wrong dec; the runtime computes the real sum
            // and applies the 435-dec frontier guard).
            let s = da as u16 + db as u16;
            if s > 255 { return None; }
            (va * vb, s as u8)
        }
        '/' => {
            if vb == 0.0 { return None; }
            // dec = runtime SET DECIMALS -> defer
            return None;
        }
        // fmod fold, dec = SET DECIMALS (2) like the runtime
        // (hk345); zero divisor defers (hk344).
        '%' => {
            if vb == 0.0 { return None; }
            (va % vb, 2)
        }
        '^' => (va.powf(vb), 2),
        _ => return None,
    };
    Some(Expr::FloatV(v.to_bits(), d))
}
