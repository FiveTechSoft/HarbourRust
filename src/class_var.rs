// CLASS VAR (single-cell subset), a token-level desugar run before the class
// parser. Harbour (oracle captures in tests/classvar): one cell per class
// shared by all instances; a SUBCLASS gets its own copy initialised from the
// declared INIT. Only classes WITHOUT subclasses are accepted (one cell = one
// hidden module STATIC); anything not modelled is a named rejection.
use crate::Tok;

fn lower(s: &str) -> String { s.to_ascii_lowercase() }
fn is_word(t: &Tok, w: &str) -> bool { matches!(t, Tok::Ident(x) if x.eq_ignore_ascii_case(w)) }

struct Cv { class: String, name: String, hidden: String, init: Vec<Tok>, line: usize }

fn class_header(t: &[Tok]) -> Option<usize> {
    match t {
        [Tok::KwCreate, Tok::KwClass, Tok::Ident(_), ..] => Some(2),
        [Tok::KwClass, Tok::Ident(_), ..] => Some(1),
        _ => None,
    }
}

fn is_header_line(t: &[Tok]) -> bool {
    matches!(t.first(), Some(Tok::KwFunction) | Some(Tok::KwMethod))
        || (matches!(t.first(), Some(Tok::Ident(w)) if ["static", "init", "exit"].contains(&lower(w).as_str())) && t.get(1) == Some(&Tok::KwFunction))
        || (matches!(t.first(), Some(Tok::Ident(w)) if ["access", "assign", "message"].contains(&lower(w).as_str())) && matches!(t.get(1), Some(Tok::Ident(_))))
}

fn literal_init(init: &[Tok]) -> bool {
    match init {
        [Tok::Int(_)] | [Tok::Str(_)] | [Tok::Float(..)] | [Tok::LogT] | [Tok::LogF] | [Tok::Date(_)] | [Tok::KwNil] => true,
        [Tok::Minus, Tok::Int(_)] | [Tok::Minus, Tok::Float(..)] => true,
        _ => false,
    }
}

pub fn desugar(lines: Vec<(usize, Vec<Tok>)>) -> Result<Vec<(usize, Vec<Tok>)>, String> {
    let mut cvs: Vec<Cv> = Vec::new();
    let mut parents: std::collections::HashSet<String> = std::collections::HashSet::new();
    let mut body_idents: std::collections::HashSet<String> = std::collections::HashSet::new();
    let mut cur: Option<String> = None;
    let mut scoped = false;
    let mut skip: Vec<bool> = vec![false; lines.len()];
    for (i, (n, t)) in lines.iter().enumerate() {
        if t.is_empty() { continue; }
        if cur.is_none() {
            if let Some(at) = class_header(t) {
                if let Tok::Ident(c) = &t[at] { cur = Some(lower(c)); }
                // every identifier after the class name is a parent (FROM a, b included)
                for x in &t[at + 1..] { if let Tok::Ident(p) = x { if !p.eq_ignore_ascii_case("from") { parents.insert(lower(p)); } } }
                continue;
            }
            continue;
        }
        let c = cur.clone().unwrap();
        if t[0] == Tok::KwEndclass { cur = None; scoped = false; continue; }
        if let [Tok::Ident(w), Tok::Colon] = t.as_slice() { scoped = !matches!(lower(w).as_str(), "export" | "exported"); }
        let is_cv = matches!(t.as_slice(), [Tok::KwClass, Tok::Ident(_), ..]) && is_word(&t[1], "var") && matches!(t.get(2), Some(Tok::Ident(_)));
        if is_cv {
            if scoped { return Err(format!("line {}: CLASS VAR after a HIDDEN:/PROTECTED: section is not in this increment (scope would be lost)", n)); }
            let name = match t.get(2) { Some(Tok::Ident(x)) => x.clone(), _ => unreachable!() };
            let init = match t.get(3) {
                None => Vec::new(),
                Some(k) if (is_word(k, "init") || *k == Tok::KwInit) && t.len() > 4 => t[4..].to_vec(),
                _ => return Err(format!("line {}: CLASS VAR supports `CLASS VAR name [INIT literal]` only in this increment (lists, AS types, scopes and clauses are not modelled)", n)),
            };
            if init.iter().any(|x| matches!(x, Tok::Ident(a) if ["hidden","protected","exported","export","visible","readonly","ro","shared","persistent","sync","as"].contains(&lower(a).as_str()))) { return Err(format!("line {}: CLASS VAR scope/READONLY/SHARED/AS clauses are not in this increment", n)); }
            if !init.is_empty() && !literal_init(&init) { return Err(format!("line {}: CLASS VAR INIT must be a literal (Harbour evaluates INIT when the class is created, this compiler at module start; only literals are order-independent)", n)); }
            let idx = cvs.len();
            cvs.push(Cv { hidden: format!("__cv{}_{}", idx, lower(&name)), class: c, name: lower(&name), init, line: *n });
            skip[i] = true;
            continue;
        }
        // every other class-body line: all identifiers are member-ish names
        for (j, x) in t.iter().enumerate() { if let Tok::Ident(w) = x { if j > 0 && matches!(t[j - 1], Tok::ColonColon | Tok::Colon) { continue; } body_idents.insert(lower(w)); } }
    }
    if cvs.is_empty() { return Ok(lines); }
    for (n, t) in &lines { for x in t { if let Tok::Ident(w) = x { if w.to_ascii_lowercase().starts_with("__cv") { return Err(format!("line {}: identifiers starting with __cv are reserved by CLASS VAR", n)); } } } }
    for cv in &cvs {
        if parents.contains(&cv.class) { return Err(format!("line {}: CLASS VAR in class `{}` which has a subclass is not in this increment (Harbour gives each subclass its own copy of the cell, initialised from the declared INIT; one shared cell would be wrong)", cv.line, cv.class)); }
        if cvs.iter().filter(|o| o.class == cv.class && o.name == cv.name).count() > 1 { return Err(format!("line {}: duplicate CLASS VAR `{}`", cv.line, cv.name)); }
        if body_idents.contains(&cv.name) { return Err(format!("line {}: CLASS VAR `{}` shares its name with an identifier used in a class body (DATA, METHOD, ACCESS, ASSIGN, parameter, ...); not in this increment", cv.line, cv.name)); }
    }
    let spans = fn_spans(&lines);
    let mut out: Vec<(usize, Vec<Tok>)> = Vec::new();
    for cv in &cvs {
        let mut st = vec![Tok::Ident("static".to_string()), Tok::Ident(cv.hidden.clone()), Tok::Assign];
        if cv.init.is_empty() { st.push(Tok::KwNil); } else { st.extend(cv.init.iter().cloned()); }
        out.push((cv.line, st));
    }
    let outside_names: Vec<&Cv> = cvs.iter().filter(|c| cvs.iter().filter(|o| o.name == c.name).count() == 1).collect();
    let mut method_class: Option<String> = None;
    let mut body_class: Option<String> = None;
    let mut rewritten_spans: std::collections::HashSet<usize> = std::collections::HashSet::new();
    let all_lines = lines.clone();
    for (i, (n, t)) in lines.into_iter().enumerate() {
        if skip[i] { continue; }
        if body_class.is_none() {
            if let Some(at) = class_header(&t) {
                if let Tok::Ident(c) = &t[at] { body_class = Some(lower(c)); method_class = body_class.clone(); }
                out.push((n, t)); continue;
            }
        } else if t.first() == Some(&Tok::KwEndclass) { body_class = None; method_class = None; out.push((n, t)); continue; }
        if body_class.is_none() && is_header_line(&t) {
            method_class = None;
            if t.first() == Some(&Tok::KwMethod) {
                if let Some(p) = t.iter().position(|x| *x == Tok::KwClass) { if let Some(Tok::Ident(c)) = t.get(p + 1) { method_class = Some(lower(c)); } }
            }
        }
        let mut nt: Vec<Tok> = Vec::with_capacity(t.len());
        let mut k = 0;
        let mut did = false;
        while k < t.len() {
            if let Some(mc) = &method_class {
                let (is_self, name_at) = match (&t[k], t.get(k + 1)) {
                    (Tok::ColonColon, Some(Tok::Ident(_))) => (true, k + 1),
                    (Tok::KwSelfTok, Some(Tok::Colon)) if matches!(t.get(k + 2), Some(Tok::Ident(_))) => (true, k + 2),
                    _ => (false, 0),
                };
                if is_self {
                    if let Tok::Ident(nm) = &t[name_at] {
                        if let Some(cv) = cvs.iter().find(|c| &c.class == mc && c.name == lower(nm)) {
                            if !matches!(t.get(name_at + 1), Some(Tok::LParen)) {
                                nt.push(Tok::Ident(cv.hidden.clone()));
                                k = name_at + 1;
                                did = true;
                                continue;
                            }
                        }
                    }
                }
            }
            if let Tok::Ident(_) = &t[k] {
                let (recv_len, ok) = if matches!(t.get(k + 1), Some(Tok::Colon)) { (1, true) }
                    else if matches!((t.get(k + 1), t.get(k + 2), t.get(k + 3)), (Some(Tok::LParen), Some(Tok::RParen), Some(Tok::Colon))) { (3, true) } else { (0, false) };
                if ok {
                    if let Some(Tok::Ident(nm)) = t.get(k + recv_len + 1) {
                        let prev_colon = k > 0 && matches!(t[k - 1], Tok::Colon | Tok::ColonColon);
                        if !prev_colon && !matches!(t.get(k + recv_len + 2), Some(Tok::LParen)) {
                            if let Some(cv) = outside_names.iter().find(|c| c.name == lower(nm)) {
                                if recv_len == 1 {
                                    let v = if let Tok::Ident(v) = &t[k] { v.clone() } else { String::new() };
                                    let (a, b) = spans[i];
                                    if let Err(why) = receiver_ok(&all_lines[a..b], &v, &cv.class, &all_lines) { return Err(format!("line {}: `{}:{}` is a CLASS VAR access: {}", n, v, cv.name, why)); }
                                } else if let Tok::Ident(c0) = &t[k] { if lower(c0) != cv.class { return Err(format!("line {}: `{}():{}` names a class that does not declare CLASS VAR `{}`", n, c0, cv.name, cv.name)); } }
                                nt.push(Tok::Ident(cv.hidden.clone()));
                                k += recv_len + 2;
                                did = true;
                                continue;
                            }
                        }
                    }
                }
            }
            nt.push(t[k].clone());
            k += 1;
        }
        if did { rewritten_spans.insert(spans[i].0); }
        out.push((n, nt));
    }
    // a macro in a function whose text was rewritten could name the member by string
    for &s0 in &rewritten_spans {
        let (_, e0) = spans[s0];
        for (n, t) in &all_lines[s0..e0] { if t.contains(&Tok::Macro) { return Err(format!("line {}: a macro (&) in a function that uses a CLASS VAR is not in this increment", n)); } }
    }
    Ok(out)
}

// [start, end) line range of the function owning each line.
fn fn_spans(lines: &[(usize, Vec<Tok>)]) -> Vec<(usize, usize)> {
    let mut starts: Vec<usize> = vec![0];
    for (i, (_, t)) in lines.iter().enumerate() { if is_header_line(t) { starts.push(i); } }
    starts.push(lines.len());
    starts.sort(); starts.dedup();
    let mut out = vec![(0, 0); lines.len()];
    for w in starts.windows(2) { for i in w[0]..w[1] { out[i] = (w[0], w[1]); } }
    out
}

// `v` must be declared by `LOCAL v := Owner():New(...)` as the first mention of
// v in the function, with only LOCAL declarations before it, never assigned
// again, never by-ref, never a FOR EACH variable, never a block parameter or a
// function parameter. Owner's New must be the implicit constructor or return Self.
fn receiver_ok(span: &[(usize, Vec<Tok>)], v: &str, owner: &str, all: &[(usize, Vec<Tok>)]) -> Result<(), String> {
    let is_v = |x: &Tok| matches!(x, Tok::Ident(a) if a.eq_ignore_ascii_case(v));
    let mut decl_seen = false;
    for (idx, (_, t)) in span.iter().enumerate() {
        if idx == 0 && is_header_line(t) && t.iter().any(|x| is_v(x)) { return Err(format!("the receiver `{}` is a parameter", v)); }
        // block parameters {| a, b | ...}
        for k in 0..t.len() {
            if t[k] == Tok::LBrace && t.get(k + 1) == Some(&Tok::Pipe) {
                let mut j = k + 2;
                while j < t.len() && t[j] != Tok::Pipe { if is_v(&t[j]) { return Err(format!("the receiver `{}` is also a code block parameter", v)); } j += 1; }
            }
        }
        for k in 0..t.len() {
            if !is_v(&t[k]) { continue; }
            if k > 0 && matches!(t[k - 1], Tok::Colon | Tok::ColonColon) { continue; }
            if k > 0 && t[k - 1] == Tok::KwEach { return Err(format!("`{}` is a FOR EACH variable", v)); }
            if k > 0 && t[k - 1] == Tok::At { return Err(format!("`{}` is passed by reference", v)); }
            if !decl_seen {
                // the first mention must be the declaration
                let ok = t.first() == Some(&Tok::KwLocal) && k == 1 && t.get(2) == Some(&Tok::Assign)
                    && matches!((t.get(3), t.get(4), t.get(5), t.get(6), t.get(7)), (Some(Tok::Ident(c)), Some(Tok::LParen), Some(Tok::RParen), Some(Tok::Colon), Some(Tok::Ident(m))) if c.eq_ignore_ascii_case(owner) && m.eq_ignore_ascii_case("new"))
                    && t.get(8) == Some(&Tok::LParen) && matching_paren(t, 8) == Some(t.len() - 1);
                if !ok { return Err(format!("the receiver `{}` must be declared as `LOCAL {} := {}():New(...)` before any other use", v, v, owner)); }
                // only LOCAL declarations may precede it in the function
                if !span[..idx].iter().skip(1).all(|(_, p)| p.is_empty() || p.first() == Some(&Tok::KwLocal)) { return Err(format!("the declaration of `{}` must come before any statement of the function", v)); }
                decl_seen = true;
                continue;
            }
            if t.get(k + 1) == Some(&Tok::Assign) { return Err(format!("`{}` is assigned more than once", v)); }
            if matches!(t.get(k + 1), Some(Tok::IncTok) | Some(Tok::DecTok)) { return Err(format!("`{}` is modified after its declaration", v)); }
            if t.first() == Some(&Tok::KwLocal) || (matches!(t.first(), Some(Tok::Ident(w)) if ["static", "private", "public", "memvar"].contains(&w.to_ascii_lowercase().as_str()))) { return Err(format!("`{}` is declared twice", v)); }
        }
    }
    if !decl_seen { return Err(format!("the receiver `{}` is not a LOCAL declared in this function", v)); }
    new_returns_self(owner, all)
}

// index of the parenthesis closing the LParen at `open`
fn matching_paren(t: &[Tok], open: usize) -> Option<usize> {
    let mut d = 0i32;
    for (j, x) in t.iter().enumerate().skip(open) {
        match x { Tok::LParen => d += 1, Tok::RParen => { d -= 1; if d == 0 { return Some(j); } } _ => {} }
    }
    None
}

// A user-defined New of the owner must return Self on every path, or the
// receiver type would not be the owner class.
fn new_returns_self(owner: &str, all: &[(usize, Vec<Tok>)]) -> Result<(), String> {
    let mut in_class: Option<String> = None;
    let mut in_new = false;
    for (n, t) in all {
        if t.is_empty() { continue; }
        if let Some(at) = class_header(t) { if in_class.is_none() {
            if let Tok::Ident(c) = &t[at] { in_class = Some(lower(c)); if lower(c) == owner && t.len() > at + 1 { return Err(format!("line {}: class `{}` inherits; its New may come from a parent, which is not proven to return Self", n, owner)); } }
            continue; } }
        if in_class.is_some() && t[0] == Tok::KwEndclass { in_class = None; continue; }
        if in_class.as_deref() == Some(owner) && t[0] == Tok::KwMethod && matches!(t.get(1), Some(Tok::Ident(m)) if m.eq_ignore_ascii_case("new")) {
            // METHOD New(...) INLINE expr
            if let Some(p) = t.iter().position(|x| is_word(x, "inline")) { if t[p + 1..] != [Tok::KwSelfTok] { return Err(format!("line {}: the INLINE New of `{}` must be exactly `Self`", n, owner)); } }
            continue;
        }
        if in_class.is_none() && t[0] == Tok::KwMethod {
            let hn = matches!(t.get(1), Some(Tok::Ident(m)) if m.eq_ignore_ascii_case("new"));
            let hc = t.iter().position(|x| *x == Tok::KwClass).and_then(|p| t.get(p + 1)).map(|x| matches!(x, Tok::Ident(c) if c.eq_ignore_ascii_case(owner))).unwrap_or(false);
            in_new = hn && hc;
            continue;
        }
        if in_class.is_none() && is_header_line(t) { in_new = false; continue; }
        if in_new && t[0] == Tok::KwReturn && t[..] != [Tok::KwReturn, Tok::KwSelfTok] { return Err(format!("line {}: a New of `{}` must return Self on every path (the receiver class must stay `{}`)", n, owner, owner)); }
    }
    Ok(())
}
