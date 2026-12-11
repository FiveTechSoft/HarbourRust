// Class-body loop, extracted from hbc.rs in round 44 (2026-12-08).
// Twentieth split of src/hbc.rs, same method as rounds 14-43: the loop
// moved verbatim, comments included, as a pub(crate) free function.
// Separability audit (before touching anything): the loop's only shared
// state with the rest of parse() is `i` (line cursor, advanced past
// ENDCLASS), `lines` (read-only), `decl` (the ClassDecl being built,
// taken by value and returned), `classes` (read-only parent walk in the
// SCOPES post-processing block) and `methods` (inline/ACCESS/ASSIGN
// MethodDefs are pushed) — all passed as parameters, so no struct or
// signature change was needed. `marks` and `ro_names` are loop-local.
// The SCOPES thread-local stays in hbc.rs (codegen reads it too, line
// ~5987) and is accessed via super::, same pattern as AMP_STRINGS in
// factor_primary.rs (round 34). Free functions resolve via super:::
// parse_expr_tokens and check_ident (as in parse_send.rs) and
// parse_params::parse_param_names. The loop's `return Err(...)` arms now
// return from this function; the caller propagates with `?`, so error
// behaviour is identical. Deliberately NOT moved with it: the CREATE
// CLASS header parse (class_header.rs, round 42), the METHOD
// implementation-header parse (method_header.rs, round 43), and
// dbf_scan_expand + its thread-locals (still deferred).
use super::parse_params;
use super::{check_ident, parse_expr_tokens, ClassDecl, Expr, Func, MethodDef, SCOPES, Stmt, Tok};

pub(crate) fn parse_class_body(
    lines: &[(usize, Vec<Tok>)],
    i: &mut usize,
    mut decl: ClassDecl,
    classes: &[ClassDecl],
    methods: &mut Vec<MethodDef>,
) -> Result<ClassDecl, String> {
    // scope sections: (datas.len(), methods.len(), code) at each `HIDDEN:` style line
    let mut marks: Vec<(usize, usize, u8)> = vec![(0, 0, 0)];
    let mut ro_names: std::collections::HashSet<String> = std::collections::HashSet::new();
    loop {
        if *i >= lines.len() { return Err(format!("class `{}` without ENDCLASS", decl.name)); }
        let (ln, lt) = &lines[*i];
        let ln = *ln;
        let lt_clean: Vec<Tok>;
        let lt: &Vec<Tok> = if matches!(lt.last(), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("readonly") || w.eq_ignore_ascii_case("ro"))
            && (matches!(lt.first(), Some(Tok::KwData)) || matches!(lt.first(), Some(Tok::Ident(v)) if v.eq_ignore_ascii_case("var")))
            && (lt.len() == 3 || (lt.len() > 4 && lt[2] == Tok::KwInit && matches!(lt[lt.len() - 2], Tok::Int(_) | Tok::Str(_) | Tok::Float(..) | Tok::LogT | Tok::LogF | Tok::KwNil | Tok::RParen | Tok::RBrace | Tok::RBracket))) {
            let nm = match lt.get(1) { Some(Tok::Ident(x)) => x.to_lowercase(), _ => return Err(format!("line {}: READONLY needs a single DATA name", ln)) };
            ro_names.insert(nm);
            lt_clean = lt[..lt.len() - 1].to_vec();
            &lt_clean
        } else { lt };
        // INLINE is a single return expression with the same implicit
        // Self and parameter handling as an out-of-line method.
        if let [Tok::KwMethod, Tok::Ident(name), Tok::LParen, rest @ ..] = lt.as_slice() {
            if let Some(end) = rest.iter().position(|t| *t == Tok::RParen) {
                if matches!(rest.get(end + 1), Some(Tok::Ident(word)) if word.eq_ignore_ascii_case("inline")) {
                    check_ident(name, ln)?;
                    let params = parse_params::parse_param_names(&rest[..end], ln)?;
                    // INLINE-ASSIGN: `::m := e` as the body stores and returns the NEW
                    // slot value (oracle: Setn(7) prints 7, Bump() prints 8).
                    let body = &rest[end + 2..];
                    let stmts = match body {
                        [Tok::ColonColon, Tok::Ident(m), Tok::Assign, r @ ..] if !r.is_empty() => vec![
                            Stmt::SelfSet(ln, m.clone(), parse_expr_tokens(r.to_vec(), ln)?),
                            Stmt::Ret(ln, Some(Expr::SelfGet(m.clone()))),
                        ],
                        _ => vec![Stmt::Ret(ln, Some(parse_expr_tokens(body.to_vec(), ln)?))],
                    };
                    decl.methods.push((name.clone(), params.clone(), false));
                    decl.inline_methods.push(name.to_lowercase());
                    methods.push(MethodDef { class_name: decl.name.clone(), f: Func {
                        init: false, name: format!("{}__{}", decl.name, name), params,
                        ret: None, stmts,
                        dyn_names: std::collections::HashSet::new(),
                    }});
                    *i += 1;
                    continue;
                }
            }
        }
        // VAR is the native hbclass alias for DATA. A bare list
        // declares independent NIL-initialized slots, not one name.
        if matches!(lt.first(), Some(Tok::KwData)) || matches!(lt.first(), Some(Tok::Ident(v)) if v.eq_ignore_ascii_case("var")) {
            if lt[1..].iter().all(|t| matches!(t, Tok::Ident(_) | Tok::Comma)) && !lt[1..].iter().any(|t| matches!(t, Tok::Ident(a) if a.eq_ignore_ascii_case("as"))) {
                if matches!(lt.last(), Some(Tok::Comma)) { return Err(format!("line {}: trailing comma in DATA list", ln)); }
                let names = parse_params::parse_param_names(&lt[1..], ln).map_err(|m| m.replace("parameter", "DATA name"))?;
                if names.is_empty() { return Err(format!("line {}: empty DATA list", ln)); }
                for name in names { decl.datas.push((name, None)); }
                *i += 1;
                continue;
            }
        }
        // `VAR x AS NUMERIC|CHARACTER|STRING|LOGICAL [INIT e]` (oracle t1):
        // NUMERIC defaults to 0, LOGICAL to .F., the others to NIL. Harbour also
        // raises BASE/44 when a value of another type is assigned; that run-time
        // check is NOT implemented (declared gap). A mismatching INIT literal is
        // accepted by Harbour without error (oracle n2 prints it) and so here.
        if matches!(lt.first(), Some(Tok::KwData)) || matches!(lt.first(), Some(Tok::Ident(v)) if v.eq_ignore_ascii_case("var")) {
            if let Some(ap) = lt.iter().position(|t| matches!(t, Tok::Ident(a) if a.eq_ignore_ascii_case("as"))) {
                let (ty, rest) = match lt.get(ap + 1..) {
                    Some([Tok::Ident(ty), rest @ ..]) => (ty, rest),
                    _ => return Err(format!("line {}: expected a type after AS", ln)),
                };
                if ap < 2 || !lt[1..ap].iter().all(|t| matches!(t, Tok::Ident(_) | Tok::Comma)) {
                    return Err(format!("line {}: unsupported DATA ... AS declaration", ln));
                }
                if matches!(lt[ap - 1], Tok::Comma) { return Err(format!("line {}: trailing comma in DATA list", ln)); }
                let names = parse_params::parse_param_names(&lt[1..ap], ln).map_err(|m| m.replace("parameter", "DATA name"))?;
                let tl = ty.to_ascii_lowercase();
                if !matches!(tl.as_str(), "numeric" | "character" | "string" | "logical") {
                    return Err(format!("line {}: `AS {}` is not in this increment (only NUMERIC, CHARACTER, STRING, LOGICAL)", ln, ty));
                }
                let init = match rest {
                    [] => match tl.as_str() { "numeric" => Some(Expr::Int("0".to_string())), "logical" => Some(Expr::Log(false)), _ => None },
                    [Tok::KwInit, e @ ..] if names.len() == 1 => Some(parse_expr_tokens(e.to_vec(), ln)?),
                    [Tok::KwInit, ..] => return Err(format!("line {}: `VAR a, b AS {} INIT ...` (INIT on a list) is not in this increment", ln, ty)),
                    _ => return Err(format!("line {}: `VAR ... AS {}` with other clauses is not in this increment", ln, ty)),
                };
                for d in names {
                    decl.datas.push((d, init.clone()));
                }
                *i += 1;
                continue;
            }
        }
        // SETGET (oracle sg_* grid): ACCESS/ASSIGN declare a virtual
        // member. A read routes to the getter message (default the
        // member name), a write routes to the setter message
        // (default "_"+name). INLINE defines the routed method in
        // place; the METHOD clause names an out-of-line method.
        if matches!(lt.first(), Some(Tok::Ident(a)) if a.eq_ignore_ascii_case("access") || a.eq_ignore_ascii_case("assign")) {
            let is_access = matches!(lt.first(), Some(Tok::Ident(a)) if a.eq_ignore_ascii_case("access"));
            let word = if is_access { "ACCESS" } else { "ASSIGN" };
            let (name, via_method, inline_body, params) = match lt.as_slice() {
                [Tok::Ident(_), Tok::Ident(nm), Tok::Ident(k), rest @ ..] if is_access && k.eq_ignore_ascii_case("inline") => {
                    if rest.is_empty() { return Err(format!("line {}: `ACCESS {} INLINE` needs a body expression", ln, nm)); }
                    (nm.clone(), None, Some(rest.to_vec()), Vec::new())
                }
                [Tok::Ident(_), Tok::Ident(nm), Tok::LParen, Tok::Ident(p), Tok::RParen, Tok::Ident(k), rest @ ..] if !is_access && k.eq_ignore_ascii_case("inline") => {
                    if rest.is_empty() { return Err(format!("line {}: `ASSIGN {}({}) INLINE` needs a body expression", ln, nm, p)); }
                    (nm.clone(), None, Some(rest.to_vec()), vec![p.clone()])
                }
                [Tok::Ident(_), Tok::Ident(nm), Tok::LParen, ..] if is_access => {
                    return Err(format!("line {}: `ACCESS {}(...)` with parameters is outside this increment (Harbour routes the read with arguments; oracle sg_apar)", ln, nm));
                }
                [Tok::Ident(_), Tok::Ident(nm)] => (nm.clone(), None, None, Vec::new()),
                [Tok::Ident(_), Tok::Ident(nm), Tok::KwMethod, Tok::Ident(m)] => (nm.clone(), Some(m.clone()), None, Vec::new()),
                _ => return Err(format!("line {}: `{}` line not in this increment (`{1} name`, `{1} name METHOD m`, `{2}`)", ln, word, if is_access { "ACCESS name INLINE e" } else { "ASSIGN name(x) INLINE e" })),
            };
            check_ident(&name, ln)?;
            let lname = name.to_lowercase();
            if decl.datas.iter().any(|(d, _)| d.eq_ignore_ascii_case(&name)) {
                return Err(format!("line {}: `{} {}` collides with a DATA of the same name (the oracle build accepts the redeclaration, probe sgb6; named rejection)", ln, word, name));
            }
            let routed = match (&via_method, &inline_body) {
                (Some(m), None) => m.to_lowercase(),
                _ => if is_access { lname.clone() } else { format!("_{}", lname) },
            };
            if let Some(body) = inline_body {
                if decl.methods.iter().any(|(m, _, _)| m.eq_ignore_ascii_case(&routed)) {
                    return Err(format!("line {}: `{} {}` routes to method `{}`, already declared in this class", ln, word, name, routed));
                }
                let stmts = match body.as_slice() {
                    // `::m := e` is a statement, not an expression:
                    // generate the store, like a one-line method body.
                    [Tok::ColonColon, Tok::Ident(m), Tok::Assign, r @ ..] if !is_access => {
                        vec![Stmt::SelfSet(ln, m.clone(), parse_expr_tokens(r.to_vec(), ln)?), Stmt::Ret(ln, Some(Expr::Nil))]
                    }
                    _ => vec![Stmt::Ret(ln, Some(parse_expr_tokens(body, ln)?))],
                };
                decl.methods.push((routed.clone(), params.clone(), false));
                methods.push(MethodDef { class_name: decl.name.clone(), f: Func {
                    init: false, name: format!("{}__{}", decl.name, routed), params,
                    ret: None, stmts,
                    dyn_names: std::collections::HashSet::new(),
                }});
                decl.inline_methods.push(routed.clone());
            }
            let cur_code = marks.last().map(|m| m.2).unwrap_or(0);
            let route = (routed, via_method.is_some());
            match decl.virtuals.iter_mut().find(|(n, _, _, _)| *n == lname) {
                Some(v) => {
                    let side = if is_access { &mut v.1 } else { &mut v.2 };
                    if side.is_some() { return Err(format!("line {}: duplicate `{} {}` in class `{}`", ln, word, name, decl.name)); }
                    *side = Some(route);
                }
                None => {
                    let (g, s) = if is_access { (Some(route), None) } else { (None, Some(route)) };
                    decl.virtuals.push((lname, g, s, cur_code));
                }
            }
            *i += 1;
            continue;
        }
        match lt.as_slice() {
            [Tok::Ident(v), Tok::Ident(d), Tok::KwInit, rest @ ..] if v.eq_ignore_ascii_case("var") => {
                check_ident(d, ln)?;
                decl.datas.push((d.clone(), Some(parse_expr_tokens(rest.to_vec(), ln)?)));
                *i += 1;
            }
            [Tok::KwEndclass] => { *i += 1; break; }
            // Harbour also accepts the two-word END CLASS spelling
            // (hbclass; oracle ec1/ec2).
            [Tok::Ident(e), Tok::KwClass] if e.eq_ignore_ascii_case("end") => { *i += 1; break; }
            [Tok::KwData, Tok::Ident(d)] => { check_ident(d, ln)?; decl.datas.push((d.clone(), None)); *i += 1; }
            [Tok::KwData, Tok::Ident(d), Tok::KwInit, rest @ ..] => {
                check_ident(d, ln)?;
                decl.datas.push((d.clone(), Some(parse_expr_tokens(rest.to_vec(), ln)?)));
                *i += 1;
            }
            [Tok::KwMethod, Tok::Ident(m), Tok::LParen, rest @ .., Tok::RParen] => {
                check_ident(m, ln)?;
                let ps = parse_params::parse_param_names(rest, ln)?;
                decl.methods.push((m.clone(), ps, false));
                *i += 1;
            }
            // SETGET method: one out-of-line method serves as both the ACCESS and
            // the ASSIGN route of a same-named virtual member (oracle: read calls
            // it with no argument, `o:m := v` calls it with v).
            [Tok::KwMethod, Tok::Ident(m), Tok::LParen, rest @ .., Tok::RParen, Tok::Ident(k)] if k.eq_ignore_ascii_case("setget") => {
                check_ident(m, ln)?;
                let ps = parse_params::parse_param_names(rest, ln)?;
                let lname = m.to_lowercase();
                if decl.datas.iter().any(|(d, _)| d.eq_ignore_ascii_case(m)) || decl.virtuals.iter().any(|(n, _, _, _)| *n == lname) {
                    return Err(format!("line {}: `METHOD {} SETGET` collides with a DATA or virtual member of the same name", ln, m));
                }
                decl.methods.push((m.clone(), ps, false));
                let cur_code = marks.last().map(|m| m.2).unwrap_or(0);
                decl.virtuals.push((lname.clone(), Some((lname.clone(), true)), Some((lname, true)), cur_code));
                *i += 1;
            }
            [Tok::KwMethod, Tok::Ident(m), Tok::LParen, rest @ .., Tok::RParen, Tok::KwConstructor] => {
                check_ident(m, ln)?;
                let ps = parse_params::parse_param_names(rest, ln)?;
                decl.methods.push((m.clone(), ps, true));
                *i += 1;
            }
            // EXPORT:/EXPORTED: is the default scope; accepting it changes nothing.
            [Tok::Ident(scope), Tok::Colon] if matches!(scope.to_ascii_lowercase().as_str(), "export" | "exported") => { marks.push((decl.datas.len(), decl.methods.len(), 0)); *i += 1; }
            [Tok::Ident(scope), Tok::Colon] if matches!(scope.to_ascii_lowercase().as_str(), "protected" | "hidden") => {
                marks.push((decl.datas.len(), decl.methods.len(), if scope.eq_ignore_ascii_case("hidden") { 2 } else { 1 }));
                *i += 1;
            }
            [Tok::Ident(scope)] if matches!(scope.to_ascii_lowercase().as_str(), "protected" | "hidden" | "exported") => {
                return Err(format!("line {}: class scopes ({}:, ...) are not in this increment - Harbour enforces them at runtime (oracle cl8)", ln, scope));
            }
            _ => return Err(format!("line {}: class member line not in the subset (DATA / METHOD / ENDCLASS)", ln)),
        }
    }
    {
        let cl = decl.name.to_lowercase();
        let mut codes: Vec<(String, u8)> = Vec::new();
        for (mi, (dn, _)) in decl.datas.iter().enumerate() {
            let c = marks.iter().rev().find(|m| m.0 <= mi).map(|m| m.2).unwrap_or(0);
            let ro = if ro_names.contains(&dn.to_lowercase()) { 4 } else { 0 };
            codes.push((dn.to_lowercase(), c | ro));
        }
        for (mi, (mn, _, _)) in decl.methods.iter().enumerate() {
            let c = marks.iter().rev().find(|m| m.1 <= mi).map(|m| m.2).unwrap_or(0);
            codes.push((mn.to_lowercase(), c));
        }
        for (vn, _, _, code) in &decl.virtuals {
            codes.push((vn.clone(), *code));
        }
        for (nm, code) in &codes {
            // a scoped member redeclared across a parent/child pair would need two cells
            let mut par = decl.parent.clone();
            while let Some(pn) = par {
                let pl = pn.to_lowercase();
                if let Some(pc) = SCOPES.with(|m| m.borrow().get(&(pl.clone(), nm.clone())).copied()) {
                    if pc != 0 || *code != 0 { return Err(format!("class `{}`: member `{}` redeclares a parent member and a scope or READONLY applies; not in this increment", decl.name, nm)); }
                }
                par = classes.iter().find(|c| c.name.eq_ignore_ascii_case(&pl)).and_then(|c| c.parent.clone());
            }
        }
        for (nm, code) in codes { SCOPES.with(|m| m.borrow_mut().insert((cl.clone(), nm), code)); }
    }
    Ok(decl)
}
