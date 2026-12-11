// Implicit-main body of parse(), extracted from hbc.rs in round 51
// (2026-12-08). Twenty-seventh split of src/hbc.rs, same method as
// rounds 14-50: the code moved verbatim, comments included, as one
// pub(crate) free function. This closes parse(): with the class, method
// and function bodies (rounds 42-47), the file-level declarations
// (round 50) and now the implicit main, parse() keeps only the dispatch
// loop and the post-parse checks.
//
// Separability audit (before touching anything): the implicit-main branch's
// only shared state with the rest of parse() is `lines` (read-only), `i`
// (cursor, advanced past the closing return line), `n` (the line number,
// used for the default return), `funcs` (the finished Func is pushed),
// `classes` / `methods` (read-only, only for the first-group guard) — all
// passed as parameters, so no struct or signature change was needed. The
// PARSE_MEMVARS thread-local stays in hbc.rs (parse() clears it for every
// body) and is accessed via super::, same pattern as SCOPES in
// class_body.rs (round 44) and AMP_STRINGS in factor_primary.rs (round 34).
// parse_stmts resolves via super:: and the closing return reuses
// method_body::closing_ret (round 46). The `continue` at the end of the
// branch becomes a plain return, and the named `return Err(...)` (code
// outside a function) now returns from this function instead of from
// parse() — same effect, same message, propagated by `?` at the call site.
//
// Mechanical changes, all forced by the move: 8-space dedent; `i` arrives
// as `&mut usize`, so `i += 1` -> `*i += 1` (1 site), `i < lines.len()` ->
// `*i < lines.len()` (1 site), `lines[i]` -> `lines[*i]` (2 sites), and
// `parse_stmts(&lines, &mut i, ...)` -> `parse_stmts(lines, i, ...)`.
// Deliberately NOT moved with it: the THREAD STATIC / module STATIC
// branches (they share `module_slots`, `funcs`, `methods` and call
// `parse_stmts` before the dispatch reaches this branch), which stay in
// parse().
use super::{parse_stmts, ClassDecl, Func, MethodDef, Stmt, Tok};

/// The FIRST group of top-level statements as the module entry, when the
/// file declares no explicit `main` and no class/method yet: parses the
/// statements into a synthetic `main` Func and pushes it. When a class,
/// method or function already exists, top-level statements are the named
/// rejection instead (Harbour silently drops them — hk247c/hk247f).
/// Called from parse() when the current line does not start with
/// `Tok::KwFunction`. `i` is advanced past the closing return line.
pub(crate) fn parse_implicit_main(lines: &[(usize, Vec<Tok>)], i: &mut usize, n: usize, funcs: &mut Vec<Func>, classes: &[ClassDecl], methods: &[MethodDef]) -> Result<(), String> {
    if funcs.is_empty() && classes.is_empty() && methods.is_empty() {
        // Implicit main (oracle hk247a): the FIRST group of
        // top-level statements is the module entry when the file
        // declares no explicit `main`. Later groups are silently
        // dropped by Harbour (hk247c/hk247f) - this increment
        // rejects them by name below instead, and an explicit
        // `function main()` after an implicit group trips the
        // duplicate-function check (Harbour silently prefers the
        // explicit one, hk247e).
        super::PARSE_MEMVARS.with(|c| c.borrow_mut().clear()); let mut f = Func { init: false, name: "main".to_string(), params: Vec::new(), ret: None, stmts: Vec::new(), dyn_names: std::collections::HashSet::new() };
        parse_stmts(lines, i, &mut f.stmts, 0)?;
        if *i < lines.len() && lines[*i].1[0] == Tok::KwReturn {
            let (rn, rt) = &lines[*i];
            let stmt = super::method_body::closing_ret(rt, *rn)?;
            f.stmts.push(stmt);
            *i += 1;
        } else {
            f.stmts.push(Stmt::Ret(n, None));
        }
        funcs.push(f);
        return Ok(());
    }
    Err(format!("line {}: code outside a function (Harbour silently drops top-level statements after the first group - hk247c/hk247f; this increment rejects them by name)", n))
}
