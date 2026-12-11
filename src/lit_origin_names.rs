// lit_origin_names, extracted from hbc.rs in round 203
// (2026-12-11). Split of src/hbc.rs, same method as rounds
// 14-202: the code moved verbatim. This is the whole top-level
// function (61 lines) plus the BI1b comment that describes it
// (6 lines, moved with the fn -- round-201 precedent): the
// text-level analysis that fills the LIT_ORIGIN set -- names
// declared only as `LOCAL name := <digits>` (one name per
// statement) and otherwise used only as a by-value operand.
// The set is consumed by lit_origin (round 202); when a name
// is in it, Str()/CStr() skip the +-999999999 range check.
// FREE NAMES: none -- the fn uses only std types and its own
// locals, so the module needs no `use super::{...}`. The two
// `return res;` are early value-returns from this fn itself
// and the two `continue` belong to the inner token loop, which
// sits wholly inside the span -- all move verbatim. The two
// closures `|c: u8|` (isid) and `|c|` (in all()) are pure
// functions of their parameter and capture nothing, so they
// move verbatim (round-120 lesson).
// NAME SHARING: the module is named the same as the fn, so the
// one call site qualifies to the module path (round-160
// lesson (2)): lit_origin_names::lit_origin_names(src) in
// parse(), which fills LIT_ORIGIN from the post-preprocessor
// source text. The LIT_ORIGIN
// thread_local! stays in hbc.rs; the BI1 comment moved with
// str_origin_asm in round 204.
// No `.L` labels in the span.

// BI1b: names whose every appearance in the program text is provably read-only: declared only as
// `LOCAL name := <digits>` (one name per statement) and otherwise used only as a by-value operand
// (call argument or arithmetic/comparison operand). Text-level and conservative: any other appearance (parameter,
// loop variable, `@name`, `name :=`, `name++`, `name +=`, STATIC/PRIVATE/PUBLIC/MEMVAR/FIELD/FOR/DO/RECOVER lines,
// `o:name`, `name[`, in a string or comment) removes the name; a `&` anywhere or a preprocessor directive other than
// #include disables the whole analysis. Such a variable keeps the literal width rule of Str() (max(10, digits+1)).
pub(crate) fn lit_origin_names(src: &str) -> std::collections::HashSet<String> {
    let mut res = std::collections::HashSet::new();
    let l = src.to_lowercase();
    if l.contains('&') { return res; }
    // any directive other than `#include "hbclass.ch"` (handled natively) disables the analysis: an included header or a
    // macro could declare or assign the name in text this scan does not see.
    for ln in l.lines() { let t = ln.trim_start(); if t.starts_with('#') && !(t.starts_with("#include") && t.replace(' ', "").trim_end() == "#include\"hbclass.ch\"") { return res; } }
    let b = l.as_bytes();
    let isid = |c: u8| c.is_ascii_alphanumeric() || c == b'_';
    let mut decl: std::collections::HashSet<String> = std::collections::HashSet::new();
    let mut bad: std::collections::HashSet<String> = std::collections::HashSet::new();
    // line start offsets
    let mut off = 0usize;
    for ln in l.split('\n') {
        let lb = ln.as_bytes();
        let mut i = 0; while i < lb.len() && (lb[i] == b' ' || lb[i] == b'\t') { i += 1; }
        let fs = i; while i < lb.len() && isid(lb[i]) { i += 1; }
        let first = &ln[fs..i];
        // exact declaration?
        let mut exact: Option<String> = None;
        if first == "local" {
            let rest = ln[i..].trim();
            if let Some((nm, v)) = rest.split_once(":=") {
                let nm = nm.trim(); let v = v.trim();
                if !nm.is_empty() && nm.bytes().all(isid) && !nm.as_bytes()[0].is_ascii_digit() && !v.is_empty() && v.bytes().all(|c| c.is_ascii_digit()) { exact = Some(nm.to_string()); }
            }
        }
        let declarative = matches!(first, "local" | "function" | "procedure" | "method" | "for" | "static" | "private" | "public" | "memvar" | "field"
            | "parameters" | "do" | "recover" | "catch" | "data" | "var" | "class" | "create" | "declare" | "request" | "external" | "init" | "exit" | "with" | "foreach" | "begin" | "try");
        // every identifier token in the line
        let mut j = 0;
        while j < lb.len() {
            if lb[j].is_ascii_alphabetic() || lb[j] == b'_' {
                let st = j; while j < lb.len() && isid(lb[j]) { j += 1; }
                let name = &ln[st..j];
                if exact.as_deref() == Some(name) && st > fs + 4 && ln[..st].trim_end().ends_with("local") { decl.insert(name.to_string()); continue; }
                if declarative { bad.insert(name.to_string()); continue; }
                // previous non-blank char
                let mut p = st; while p > 0 && (lb[p-1] == b' ' || lb[p-1] == b'\t') { p -= 1; }
                let pc = if p > 0 { lb[p-1] } else { b'\n' };
                let pc2 = if p > 1 { lb[p-2] } else { b'\n' };
                let prev_ok = matches!(pc, b'(' | b',' | b'+' | b'-' | b'*' | b'%' | b'<' | b'>' | b'=') && !((pc == b'+' || pc == b'-') && pc2 == pc);
                let mut q = j; while q < lb.len() && (lb[q] == b' ' || lb[q] == b'\t') { q += 1; }
                let c0 = if q < lb.len() { lb[q] } else { b'\n' };
                let c1 = if q + 1 < lb.len() { lb[q+1] } else { b'\n' };
                let next_ok = match c0 {
                    b')' | b',' | b'\n' | b'\r' | b'<' | b'>' => true,
                    b'+' | b'-' | b'*' => c1 != c0 && c1 != b'=',
                    b'%' => c1 != b'=',
                    b'=' => c1 == b'=',
                    _ => false,
                };
                if !(prev_ok && next_ok) { bad.insert(name.to_string()); }
            } else { j += 1; }
        }
        let _ = off; off += ln.len() + 1;
    }
    let _ = b;
    for d in decl { if !bad.contains(&d) { res.insert(d); } }
    res
}
