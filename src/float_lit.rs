// Float-literal helpers, extracted from hbc.rs in round 14 (2026-12-08).
// Pilot split of src/hbc.rs: the smallest self-contained chunk — two pure
// functions plus the exact-powers table they share. No dependency on Expr,
// Ty, or any compiler-global state; f64_const / F64_CONSTS stay in hbc.rs
// because the constant table is also cleared and read at emission sites
// there. Callers use the qualified path float_lit::... (repo convention).

// Exact powers of ten for the single division in Harbour's literal parse
// (10^0..=10^22 are exactly representable in f64; the lexer caps written
// decimals at 17).
const P10: [f64; 18] = [
    1e0, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9,
    1e10, 1e11, 1e12, 1e13, 1e14, 1e15, 1e16, 1e17,
];

// Float-literal parse semantics, clean-room from black-box oracles
// hk278-hk289 (measured behaviour only): digits accumulate in an i64
// while they fit, the total converts to f64 and is divided ONCE by
// 10^decimals. This is NOT correct rounding: `9.999999999999999`
// accumulates to 9999999999999999, whose nearest f64 is exactly 1e16,
// so the literal IS 10.0 and prints "10.000000000000000" (oracle
// hk285); Rust's str::parse would give 9.9999999999999982 and print
// "...999999999999998". Own implementation written against oracles.
// Reachability bound, by lexer/frontier rules (not
// hypothesis): the lexer caps written decimals at 17 and the precision
// frontier admits only (a) |x| < 1 with dec <= 17: the literal is "0" +
// "." + <= 17 fraction digits, so at most 18 digits accumulate, worst
// 999999999999999999 < i64::MAX; (b) int <= 14 with int+dec <= 15: <= 15
// digits; (c) int <= 9 with int+dec = 16: <= 16 digits; (d) int <= 2 with
// int+dec = 17: <= 17 digits. The switchover threshold LLIMV ~ 9.2e17 is
// only reachable from a 19th accumulated digit, which no admitted rule can
// produce, so the f64 fallback below (Harbour's overflow path) is
// unreachable from admitted literals; it is kept so the function stays
// total, and literals beyond these rules stay rejected by name.
pub(crate) fn harbour_parse_f64(txt: &str) -> Option<f64> {
    let (neg, s) = match txt.strip_prefix('-') {
        Some(r) => (true, r),
        None => (false, txt),
    };
    const LLIMV: i64 = i64::MAX / 10;
    const LLIMC: i64 = (i64::MAX % 10) as i64;
    let mut lval: i64 = 0;
    let mut dval: f64 = 0.0;
    let mut fdbl = false;
    let mut dec: usize = 0;
    let mut seen_dot = false;
    let mut any = false;
    for &b in s.as_bytes() {
        if b == b'.' && !seen_dot {
            seen_dot = true;
            continue;
        }
        if !b.is_ascii_digit() {
            return None;
        }
        any = true;
        let c = (b - b'0') as i64;
        if fdbl {
            dval = dval * 10.0 + c as f64;
        } else if lval < LLIMV || (lval == LLIMV && c <= LLIMC) {
            lval = lval * 10 + c;
        } else {
            dval = lval as f64 * 10.0 + c as f64;
            fdbl = true;
        }
        if seen_dot {
            dec += 1;
        }
    }
    if !any {
        return None;
    }
    let mut v = if fdbl { dval } else { lval as f64 };
    if dec > 0 {
        if dec >= P10.len() {
            // Clean-room Round increment: literals with more written
            // decimals than the exact table covers (spec G tiny zone,
            // hundreds of decimals) fall back to the correctly rounded
            // standard parse; they are all far below any rounding step.
            return txt.parse::<f64>().ok();
        }
        v /= P10[dec];
    }
    Some(if neg { -v } else { v })
}

// Literal metadata differs from arithmetic result metadata: positive wide
// tokens keep their written integer width; a folded negative uses value width.
pub(crate) fn float_literal_width(text: &str, value: f64) -> u32 {
    if text.starts_with('-') {
        if value > 9999999999.0 || value < -999999999.0 {20} else {10}
    } else {
        let digits=text.split('.').next().unwrap_or("").len() as u32;
        digits.max(10)
    }
}
