// CLASS VAR / CLASS DATA (single-cell subset), a token-level desugar run
// before the class parser. Harbour (oracle captures in tests/classvar):
// one cell per class shared by all instances; a SUBCLASS gets its own copy
// initialised from the declared INIT. Only classes WITHOUT subclasses are
// accepted (one cell = one hidden module STATIC); a hierarchy is a named
// rejection. The receiver class of `obj:name` is NOT verified.
use crate::Tok;

fn lower(s: &str) -> String { s.to_ascii_lowercase() }
fn is_word(t: &Tok, w: &str) -> bool { matches!(t, Tok::Ident(x) if x.eq_ignore_ascii_case(w)) }

struct Cv { class: String, name: String, hidden: String, init: Vec<Tok>, line: usize }

pub fn desugar(lines: Vec<(usize, Vec<Tok>)>) -> Result<Vec<(usize, Vec<Tok>)>, String> {
    // pass 1: classes, parents, class variables, DATA and METHOD names
    let mut cvs: Vec<Cv> = Vec::new();
    let mut parents: Vec<(String, Option<String>)> = Vec::new();
    let mut member_names: std::collections::HashSet<String> = std::collections::HashSet::new();
    let mut cur: Option<String> = None;
    let mut skip: Vec<bool> = vec![false; lines.len()];
    for (i, (n, t)) in lines.iter().enumerate() {
        if t.is_empty() { continue; }
        let hdr = matches!(t.as_slice(), [Tok::KwCreate, Tok::KwClass, Tok::Ident(_), ..] | [Tok::KwClass, Tok::Ident(_), ..]) && cur.is_none();
        if hdr {
            let at = if t[0] == Tok::KwCreate { 2 } else { 1 };
            if let Tok::Ident(c) = &t[at] {
                let parent = match t.get(at + 1) {
                    Some(Tok::KwInherit) => if let Some(Tok::Ident(b)) = t.get(at + 2) { Some(lower(b)) } else { None },
                    Some(Tok::Ident(f)) if f.eq_ignore_ascii_case("from") => if let Some(Tok::Ident(b)) = t.get(at + 2) { Some(lower(b)) } else { None },
                    _ => None,
                };
                cur = Some(lower(c));
                parents.push((lower(c), parent));
            }
            continue;
        }
        if let Some(c) = cur.clone() {
            if t[0] == Tok::KwEndclass { cur = None; continue; }
            let is_cv = matches!(t.as_slice(), [Tok::KwClass, Tok::Ident(_), ..]) && is_word(&t[1], "var") && matches!(t.get(2), Some(Tok::Ident(_)));
            if is_cv {
                let name = match t.get(2) { Some(Tok::Ident(x)) => x.clone(), _ => return Err(format!("line {}: CLASS VAR needs a name", n)) };
                let init = match t.get(3) {
                    None => Vec::new(),
                    Some(k) if (is_word(k, "init") || *k == Tok::KwInit) && t.len() > 4 => t[4..].to_vec(),
                    _ => return Err(format!("line {}: CLASS VAR supports `CLASS VAR name [INIT expr]` only in this increment (lists, AS types and scopes are not modelled)", n)),
                };
                if init_has_clause(&init) { return Err(format!("line {}: CLASS VAR scope/READONLY/SHARED clauses are not in this increment", n)); }
                if t[4.min(t.len())..].iter().any(|x| matches!(x, Tok::Ident(a) if a.eq_ignore_ascii_case("as"))) { return Err(format!("line {}: CLASS VAR ... AS type is not in this increment", n)); }
                cvs.push(Cv { hidden: format!("__cv_{}_{}", c, lower(&name)), class: c, name: lower(&name), init, line: *n });
                skip[i] = true;
                continue;
            }
            // DATA / VAR / METHOD names of any class (outside access guard)
            match t.as_slice() {
                [Tok::KwData, Tok::Ident(d), ..] => { member_names.insert(lower(d)); }
                [Tok::Ident(v), Tok::Ident(d), ..] if v.eq_ignore_ascii_case("var") => { member_names.insert(lower(d)); }
                [Tok::KwMethod, Tok::Ident(m), ..] => { member_names.insert(lower(m)); }
                _ => {}
            }
        }
    }
    if cvs.is_empty() { return Ok(lines); }
    // validation: no subclasses, unique per class, no clash with DATA/METHOD
    for cv in &cvs {
        if parents.iter().any(|(_, p)| p.as_deref() == Some(cv.class.as_str())) {
            return Err(format!("line {}: CLASS VAR in class `{}` which has a subclass is not in this increment (Harbour gives each subclass its own copy of the cell, initialised from the declared INIT; one shared cell would be wrong)", cv.line, cv.class));
        }
        if cvs.iter().filter(|o| o.class == cv.class && o.name == cv.name).count() > 1 { return Err(format!("line {}: duplicate CLASS VAR `{}`", cv.line, cv.name)); }
        if member_names.contains(&cv.name) { return Err(format!("line {}: CLASS VAR `{}` shares its name with a DATA or METHOD in this program (not in this increment)", cv.line, cv.name)); }
    }
    // pass 2: rewrite
    let mut out: Vec<(usize, Vec<Tok>)> = Vec::new();
    for cv in &cvs {
        let mut st = vec![Tok::Ident("static".to_string()), Tok::Ident(cv.hidden.clone()), Tok::Assign];
        if cv.init.is_empty() { st.push(Tok::KwNil); } else { st.extend(cv.init.iter().cloned()); }
        out.push((cv.line, st));
    }
    let outside_names: Vec<&Cv> = cvs.iter().filter(|c| cvs.iter().filter(|o| o.name == c.name).count() == 1).collect();
    let spans = fn_spans(&lines);
    let mut method_class: Option<String> = None;
    let mut body_class: Option<String> = None;
    let all_lines = lines.clone();
    for (i, (n, t)) in lines.into_iter().enumerate() {
        if skip[i] { continue; }
        if body_class.is_none() && !t.is_empty() && matches!(t.as_slice(), [Tok::KwCreate, Tok::KwClass, Tok::Ident(_), ..] | [Tok::KwClass, Tok::Ident(_), ..]) {
            let at = if t[0] == Tok::KwCreate { 2 } else { 1 };
            if let Tok::Ident(c) = &t[at] { body_class = Some(lower(c)); method_class = body_class.clone(); }
            out.push((n, t)); continue;
        }
        if body_class.is_some() && t.first() == Some(&Tok::KwEndclass) { body_class = None; method_class = None; out.push((n, t)); continue; }
        if body_class.is_some() { /* INLINE bodies inside the class body */ } else {
        // top-level method implementation header: METHOD name(...) CLASS X
        let is_header = matches!(t.first(), Some(Tok::KwMethod) | Some(Tok::KwFunction) | Some(Tok::KwCreate)) || matches!(t.first(), Some(Tok::KwClass)) && matches!(t.get(1), Some(Tok::Ident(_)));
        if is_header {
            method_class = None;
            if t.first() == Some(&Tok::KwMethod) {
                if let Some(p) = t.iter().position(|x| *x == Tok::KwClass) { if let Some(Tok::Ident(c)) = t.get(p + 1) { method_class = Some(lower(c)); } }
            }
        }
        }
        let mut nt: Vec<Tok> = Vec::with_capacity(t.len());
        let mut k = 0;
        while k < t.len() {
            // ::name and Self:name inside a method of the owning class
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
                                continue;
                            }
                        }
                    }
                }
            }
            // var:name and Class():name outside the owning class's own ::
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
                                    if !receiver_ok(&all_lines[a..b], &v, &cv.class) { return Err(format!("line {}: `{}:{}` is a CLASS VAR access; the receiver `{}` must be a local assigned only from `{}():New()` in this function (otherwise Harbour may raise a runtime error this compiler would not reproduce)", n, v, cv.name, v, cv.class)); }
                                } else if let Tok::Ident(c0) = &t[k] { if lower(c0) != cv.class { return Err(format!("line {}: `{}():{}` names a class that does not declare CLASS VAR `{}`", n, c0, cv.name, cv.name)); } }
                                nt.push(Tok::Ident(cv.hidden.clone()));
                                k += recv_len + 2;
                                continue;
                            }
                        }
                    }
                }
            }
            nt.push(t[k].clone());
            k += 1;
        }
        out.push((n, nt));
    }
    Ok(out)
}

fn init_has_clause(init: &[Tok]) -> bool {
    init.iter().any(|x| matches!(x, Tok::Ident(a) if ["hidden","protected","exported","export","visible","readonly","ro","shared","persistent","sync","as"].contains(&a.to_ascii_lowercase().as_str())))
}

fn is_header_line(t: &[Tok]) -> bool {
    matches!(t.first(), Some(Tok::KwFunction) | Some(Tok::KwMethod))
        || (matches!(t.first(), Some(Tok::Ident(w)) if ["static","init","exit"].contains(&w.to_ascii_lowercase().as_str())) && t.get(1) == Some(&Tok::KwFunction))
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

// Every assignment to `v` in the span is `v := Owner():New(...)`, there is at
// least one, `v` is not a parameter, not by-ref, not a FOR EACH variable.
fn receiver_ok(span: &[(usize, Vec<Tok>)], v: &str, owner: &str) -> bool {
    let mut assigns = 0;
    for (_, t) in span {
        let is_v = |x: &Tok| matches!(x, Tok::Ident(a) if a.eq_ignore_ascii_case(v));
        if is_header_line(t) && t.iter().any(|x| is_v(x)) { return false; }
        for k in 0..t.len() {
            if !is_v(&t[k]) { continue; }
            if k > 0 && t[k - 1] == Tok::KwEach { return false; }
            if k > 0 && matches!(t[k - 1], Tok::Colon | Tok::ColonColon) { continue; }
            if k > 0 && t[k - 1] == Tok::At { return false; }
            match t.get(k + 1) {
                Some(Tok::Assign) => {
                    let ok = matches!((t.get(k + 2), t.get(k + 3), t.get(k + 4), t.get(k + 5), t.get(k + 6)),
                        (Some(Tok::Ident(c)), Some(Tok::LParen), Some(Tok::RParen), Some(Tok::Colon), Some(Tok::Ident(m))) if c.eq_ignore_ascii_case(owner) && m.eq_ignore_ascii_case("new"));
                    if !ok { return false; }
                    assigns += 1;
                }
                _ => {}
            }
        }
    }
    assigns > 0
}
