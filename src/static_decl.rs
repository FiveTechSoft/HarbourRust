// THREAD STATIC / module STATIC branches of `parse()`, extracted from
// hbc.rs in round 52 (2026-12-08). Twenty-eighth split of src/hbc.rs,
// same method as rounds 14-51: the code moved verbatim, comments included,
// as two pub(crate) free functions. This closes the STATIC cluster of
// parse(): the `thread static` prefix strip and the module STATIC
// declaration branch (restricted constant-i64 route). The STATIC
// FUNCTION visibility strip (3 lines) stays in parse(): it only records
// `funcs.len()` in STATIC_FN_IDX and returns the `&toks[1..]` slice as
// part of the `let toks = if ...` expression, so there is no body to move.
//
// Separability audit (before touching anything):
// - `strip_thread_static_prefix`: the check reads the original line
//   tokens (`toks[0]` is `thread`, `toks[1]` is `static`, both
//   case-insensitive) and the only mutation is `init_header.remove(0)`.
//   The check is done on `toks`, not on `init_header`, exactly as in
//   parse(): for INIT/EXIT lines `toks[0]` is KwInit/KwExit so the
//   condition is false either way, and for ordinary lines `init_header`
//   is `toks.to_vec()`. The THREADSTATIC_LINES thread-local stays in
//   hbc.rs (the post-parse guard at the `ts_lines` site reads it too)
//   and is accessed via `super::`, same pattern as SCOPES in
//   class_body.rs (round 44).
// - `parse_module_static`: the only shared state with the rest of
//   parse() is `funcs`/`methods` (read-only `is_empty()` position
//   check) and `module_slots` (duplicate check + push, passed as
//   `&mut`); `parse_stmts` resolves via `super::` and `const_array_init` via `super::const_array_init::const_array_init`,
//   and the thread-locals CURDIR_LINUX_NATIVE, MACRO_CONTEXT and
//   AMP_MEMVARS stay in hbc.rs via `super::`. No other shared state,
//   no calls into the parser beyond parse_stmts on the single rewritten
//   declaration line.
// - The branch always either handles the line or returns Err, so the
//   helper returns `Result<(), String>` and the call site does the
//   `i += 1; continue;` itself, like the file_decls call site in
//   round 50.
//
// Mechanical changes, all forced by the move: 8-space dedent; the
// `i += 1; continue;` tail of the module STATIC branch is dropped (the
// caller does it); the two named `return Err(...)` now return from this
// function instead of from `parse()` — same effect, same messages.
// Deliberately NOT moved with them: the STATIC FUNCTION visibility strip
// (see above) and the post-parse `module_slots` uses
// (`module_static::discover_objects` / `bind`), which belong to the
// post-parse checks, not to the declaration branch.
use super::{const_array_init, parse_stmts, AMP_MEMVARS, CURDIR_LINUX_NATIVE, Expr, MACRO_CONTEXT, Stmt, THREADSTATIC_LINES, Tok};

/// Strip a leading `THREAD STATIC` prefix from a file-scope declaration
/// line: the line is recorded (the post-parse guard still rejects the
/// program when it also starts a thread) and the `thread` token is
/// removed so the line rides the plain module STATIC route below
/// (TSTATIC-2, probes u1/u2). `toks` is the original line; `init_header`
/// is the working copy that loses the prefix. No-op for any other line.
pub(crate) fn strip_thread_static_prefix(toks: &[Tok], init_header: &mut Vec<Tok>, n: usize) {
    if matches!(&toks[0], Tok::Ident(id) if id.eq_ignore_ascii_case("thread")) && matches!(toks.get(1), Some(Tok::Ident(id2)) if id2.eq_ignore_ascii_case("static")) {
        // TSTATIC-2: the module scope rides the same restricted constant
        // route as a plain module STATIC (probes u1/u2: a module-scope
        // THREAD STATIC integer and string match the oracle byte for
        // byte in a thread-free program). The line is recorded so the
        // post-parse guard still rejects the program when it also starts
        // a thread; a declaration after the first function keeps the
        // plain-static position diagnostic.
        THREADSTATIC_LINES.with(|l| l.borrow_mut().push(n));
        init_header.remove(0);
    }
}

/// Handle one `STATIC name := value, ...` module-scope declaration line:
/// rewrites it as `LOCAL` and parses it with parse_stmts, then validates
/// each initializer through the restricted constant route (folded i64,
/// logical or string scalar, NIL, or a constant array initializer) and
/// records it in `module_slots`. Module STATIC declarations must precede
/// all functions and methods. Called from parse() when the current line
/// starts with `static` (and is not `STATIC FUNCTION`); the caller
/// advances `i` and continues.
/// The position check is per compilation unit: Harbour compiles every
/// --with file as its own module and raises E0004 only when a STATIC
/// follows executable code in the SAME file (oracle probes s1/s3).
/// `units_with_code` holds the units that already own a function,
/// method or implicit Main. The declaration's own unit comes from the
/// emitted-line ranges, so #include and macro-expanded lines count as
/// their including unit.
pub(crate) fn parse_module_static(toks: &[Tok], n: usize, prior_code: bool, units_with_code: &std::collections::HashSet<usize>, module_slots: &mut Vec<(usize, String, Expr, usize)>) -> Result<(), String> {
    let source_unit = super::unit_of_line(n);
    let unit = source_unit.unwrap_or(usize::MAX);
    if units_with_code.contains(&unit) || (prior_code && source_unit.is_none()) {
        return Err(format!("line {}: module STATIC declarations must precede all functions and methods in this increment", n));
    }
    let mut declaration = toks.to_vec();
    declaration[0] = Tok::KwLocal;
    let mut parsed = Vec::new();
    parse_stmts(&[(n, declaration)], &mut 0, &mut parsed, 0)?;
    for st in parsed {
        if let Stmt::Local(line, name, value) = st {
            let array_init = match &value {
                Expr::ArrLit(es) => es.iter().all(const_array_init::const_array_init),
                Expr::DArrNew => true,
                _ => false,
            };
            if matches!(&value,Expr::Bin('/',..)) {return Err(format!("line {}: module STATIC division initializer is not folded in this increment; use a literal float constant",line));}
            if matches!(&value,Expr::Float(..)|Expr::FloatV(..)) && (!CURDIR_LINUX_NATIVE.with(|v|v.get()) || MACRO_CONTEXT.with(|v|v.get())) {return Err(format!("line {}: module STATIC float constants require ordinary Linux without macros",line));}
            let pending_block = matches!(&value, Expr::BlockLit(_, ps, es) if ps.is_empty()
                && matches!(es.as_slice(), [Expr::Call(_, _) | Expr::Var(_)]));
            if pending_block && THREADSTATIC_LINES.with(|lines| lines.borrow().contains(&line)) {
                return Err(super::static_eval::diagnostic(line));
            }
            if !matches!(&value, Expr::Nil | Expr::Log(_) | Expr::Str(_) | Expr::Float(..) | Expr::FloatV(..)) && !matches!(&value, Expr::Int(v) if v.parse::<i64>().is_ok()) && !array_init && !pending_block {
                return Err(format!("line {}: module STATIC requires a folded i64, logical or string scalar or a constant array initializer (i64/logical/string/NIL cells, nested and empty arrays admitted); Date and hash initializers are not in this increment; float slots retain their scalar type", line));
            }
            if let Some((_, _, _, existing_unit)) = module_slots.iter().find(|(_, id, _, _)| id == &name) {
                if *existing_unit == unit {
                    return Err(format!("line {}: duplicate module STATIC `{}`", line, name));
                }
                // Keep homonymous declarations outside this increment;
                // never let one unit's name bind the other's slot.
                return Err(format!("line {}: module STATIC `{}`: the same name already declares a static in another unit (Harbour keeps a separate slot per module); same-named cross-unit statics are not in this increment", line, name));
            }
            AMP_MEMVARS.with(|c| c.borrow_mut().insert(name.to_ascii_uppercase()));
            module_slots.push((line, name, value, unit));
        }
    }
    Ok(())
}
