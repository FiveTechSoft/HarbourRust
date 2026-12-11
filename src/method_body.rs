// METHOD-implementation body + shared closing-return helper, extracted
// from hbc.rs in round 46 (2026-12-08). Twenty-first split of src/hbc.rs,
// same method as rounds 14-45: the code moved verbatim, comments included,
// as pub(crate) free functions.
//
// Separability audit (before touching anything): the METHOD body branch's
// only shared state with the rest of parse() is `lines` (read-only), `i`
// (cursor, advanced past the closing return line), `methods` (the finished
// MethodDef is pushed) and the values `mname`/`params`/`cname` — all passed
// as parameters, so no struct or signature change was needed. The
// PARSE_MEMVARS thread-local stays in hbc.rs (parse() clears it for every
// body) and is accessed via super::, same pattern as SCOPES in class_body.rs
// (round 44) and AMP_STRINGS in factor_primary.rs (round 34). parse_stmts
// and parse_ret_expr resolve via super::. The closing-return `match`
// appeared verbatim at three sites in parse() — METHOD body, implicit-main
// body and the FUNCTION body's explicit_return arm — so it is extracted once
// as closing_ret() and shared by all three, keeping the three bodies in
// agreement. Deliberately NOT moved with it: the unknown-class check (reads
// parse()'s `classes` before the call), the FUNCTION body branch (its header
// parsing shares variadic/init/exit locals, and its closing logic adds the
// boundary + check_init rules — a separate, larger study), and the
// implicit-main body itself (only its closing-return match is shared via
// the helper). dbf_scan_expand is closed since round 45.
use super::{Func, MethodDef, Stmt, Tok};

/// The closing `return` line shared by the METHOD body, the implicit-main
/// body and the FUNCTION body: bare `return` / `return NIL` -> Ret(None),
/// anything else -> parse_ret_expr.
pub(crate) fn closing_ret(rt: &[Tok], rn: usize) -> Result<Stmt, String> {
    match rt.len() {
        1 => Ok(Stmt::Ret(rn, None)),
        2 if rt[1] == Tok::KwNil => Ok(Stmt::Ret(rn, None)),
        _ => super::parse_ret_expr(rt[1..].to_vec(), rn),
    }
}

/// Body of a `METHOD Name(params) CLASS CName` implementation: parses the
/// statements up to the closing `return`, appends the return statement and
/// pushes the MethodDef. Called from parse() after the header parse
/// (method_header.rs, round 43) and the unknown-class check. `i` is
/// advanced past the closing return line.
pub(crate) fn parse_method_body(lines: &[(usize, Vec<Tok>)], i: &mut usize, mname: &str, params: Vec<String>, cname: String, methods: &mut Vec<MethodDef>) -> Result<(), String> {
    super::PARSE_MEMVARS.with(|c| c.borrow_mut().clear());
    let mut f = Func { init: false, name: format!("{}__{}", cname, mname), params, ret: None, stmts: Vec::new(), dyn_names: std::collections::HashSet::new() };
    super::parse_stmts(lines, i, &mut f.stmts, 0)?;
    if *i >= lines.len() || lines[*i].1[0] != Tok::KwReturn {
        return Err(format!("method `{}` of `{}` without closing return", mname, cname));
    }
    let (rn, rt) = &lines[*i];
    let stmt = closing_ret(rt, *rn)?;
    f.stmts.push(stmt);
    methods.push(MethodDef { class_name: cname, f });
    *i += 1;
    Ok(())
}
