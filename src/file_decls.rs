// File-level declaration lines of `parse()`, extracted from hbc.rs in
// round 50 (2026-12-08). Twenty-sixth split of src/hbc.rs, same method as
// rounds 14-49: the MEMVAR / ANNOUNCE / REQUEST / EXTERNAL branches moved
// verbatim, comments included, as one pub(crate) function. Free variables
// are only `Tok` and the two output vectors (`requests`, `externs`); no
// thread-locals, no calls into the parser, no other shared state. The only
// mechanical change: `i += 1; continue;` becomes `return Ok(true);` and the
// two named `return Err(...)` now return from this function instead of
// from `parse()` — same effect, same messages. Callers use the qualified
// path file_decls::... (repo convention). The single call site is the top
// of the dispatch loop of `parse()` in hbc.rs.
// Deliberately NOT moved with them: the THREAD STATIC / module STATIC
// branches (they share `module_slots`, `funcs`, `methods` and call
// `parse_stmts`) and the implicit-main body (shares `funcs`, `classes`,
// `methods`, `lines` and `i` with the rest of `parse()`); each is a
// bigger step for a later round.
use super::Tok;

/// Handle one file-level declaration line, if `toks` is one.
///
/// Returns `Ok(true)` when the line was a declaration (MEMVAR, ANNOUNCE,
/// REQUEST or EXTERNAL) and the caller should advance past it; `Ok(false)`
/// when it is not a declaration line; `Err` on a malformed REQUEST or
/// EXTERNAL list (the named rejection, unchanged).
pub(crate) fn parse_file_decl(
    toks: &[Tok],
    n: usize,
    requests: &mut Vec<(usize, String)>,
    externs: &mut Vec<(usize, String)>,
) -> Result<bool, String> {
    if matches!(&toks[0], Tok::Ident(id) if id.eq_ignore_ascii_case("memvar")) {
        // Declaration only: it creates NO storage. Any later memvar
        // reference still fails with the usual unknown-variable error,
        // so accepting the line can never fabricate a working memvar.
        return Ok(true);
    }
    // ANNOUNCE <name> (file scope): declares the module's own link-time name; it has no runtime effect
    // (oracle probes: accepted before, between and after functions, repeated, same name as a function,
    // case-insensitive, trailing // comment). Malformed forms (no name, a comma list, a non-identifier name)
    // keep the generic rejection, as the oracle rejects them too. ANNOUNCE inside a procedure body is
    // accepted by the oracle but not here (declared limit, test announce_in_proc).
    if toks.len() == 2 && matches!(&toks[0], Tok::Ident(id) if id.eq_ignore_ascii_case("announce")) && matches!(&toks[1], Tok::Ident(_)) {
        return Ok(true);
    }
    if matches!(&toks[0], Tok::Ident(id) if id.eq_ignore_ascii_case("request")) {
        // REQUEST pulls a module (and its init code) into the link.
        // This subset has no module linking, so the only REQUEST that
        // is genuinely inert names a function defined in this same
        // file; anything else would silently skip a required effect.
        // Validated after the whole file is parsed.
        // D3: a comma list is accepted (oracle probe r3); each symbol is validated
        // alone below. The malformed shapes keep the old named message.
        let mut k = 1usize;
        let mut ok = toks.len() >= 2;
        let mut syms: Vec<String> = Vec::new();
        while ok && k < toks.len() {
            match toks.get(k) {
                Some(Tok::Ident(sym)) => { syms.push(sym.to_lowercase()); k += 1; }
                _ => { ok = false; break; }
            }
            match toks.get(k) {
                None => break,
                Some(Tok::Comma) => { k += 1; if k >= toks.len() { ok = false; } }
                _ => { ok = false; }
            }
        }
        if !ok { return Err(format!("line {}: REQUEST with a symbol list is not in this increment (the subset has no module linking)", n)); }
        for sym in syms { requests.push((n, sym)); }
        return Ok(true);
    }
    if matches!(&toks[0], Tok::Ident(id) if id.eq_ignore_ascii_case("external")) {
        // EXTERNAL names a function resolved at LINK time through the
        // Extend-System bridge (docs/EXTEND-BRIDGE.md): the symbol is
        // provided by a C object (HB_FUNC) and called with Dyn
        // casillas. Comma-separated symbol list, like Harbour.
        if toks.len() == 1 {
            return Err(format!("line {}: EXTERNAL expects at least one symbol", n));
        }
        let mut k = 1;
        while k < toks.len() {
            match &toks[k] {
                Tok::Ident(sym) => externs.push((n, sym.clone())),
                Tok::Comma if k > 1 && k + 1 < toks.len() => {}
                _ => return Err(format!("line {}: EXTERNAL expects a comma-separated symbol list", n)),
            }
            k += 1;
        }
        return Ok(true);
    }
    Ok(false)
}
