// Class-declaration header parser, extracted from hbc.rs in round 42 (2026-12-08).
// Eighteenth split of src/hbc.rs, same method as rounds 14-41 (float_lit,
// num_fold, block_ret, visit, tok_shape, tokenizer, Tok, scan_line,
// parse_send, self_slot, parse_params, expr_levels, expr_low, expr_shape,
// factor, factor_primary, ident_check, builtin_names): parse_class_header
// moved verbatim, comments included, as pub(crate). Free variables are only
// Tok and check_global_ident (re-exported at the crate root from
// ident_check.rs, called via super:: — same pattern as parse_params.rs,
// which calls check_ident via super::). No Ty, no Expr, no ClassDecl, no
// compiler-global state, no thread-locals. Callers use the qualified path
// class_header::... (repo convention). The single call site is the CREATE
// CLASS / CLASS branch of parse_program in hbc.rs.
// Deliberately NOT moved with it: the class-body loop (DATA / METHOD /
// INLINE / ACCESS / ASSIGN / scope marks, ~270 lines sharing `decl`,
// `marks`, `ro_names`, `classes`, `methods`, `i` and the SCOPES
// thread-local with the rest of parse_program) and the METHOD
// implementation-header parse below it; each is a bigger step for a later
// round.
use super::{check_global_ident, Tok};

// CREATE CLASS Name [INHERIT Base] ... ENDCLASS header, both surface
// forms, one grammar: `CREATE CLASS Name [INHERIT Base]` (what
// hbclass.ch translates) and the standard `CLASS Name [FROM|INHERIT
// Base]`. Returns (class name, optional parent name). The `return Err`
// arms return from this function exactly as they returned from
// parse_program before the move; the Ok arms yield the tuple, wrapped
// by the outer Ok.
pub(crate) fn parse_class_header(toks: &[Tok], n: usize) -> Result<(String, Option<String>), String> {
    Ok(match toks {
        [Tok::KwCreate, Tok::KwClass, Tok::Ident(c)] | [Tok::KwClass, Tok::Ident(c)] => { check_global_ident(c, n)?; (c.clone(), None) }
        [Tok::KwCreate, Tok::KwClass, Tok::Ident(c), Tok::KwInherit, Tok::Ident(b)]
        | [Tok::KwClass, Tok::Ident(c), Tok::KwInherit, Tok::Ident(b)] => {
            check_global_ident(c, n)?; check_global_ident(b, n)?; (c.clone(), Some(b.clone()))
        }
        [Tok::KwClass, Tok::Ident(c), Tok::Ident(f), Tok::Ident(b)]
        | [Tok::KwCreate, Tok::KwClass, Tok::Ident(c), Tok::Ident(f), Tok::Ident(b)] if f.eq_ignore_ascii_case("from") => {
            check_global_ident(c, n)?; check_global_ident(b, n)?; (c.clone(), Some(b.clone()))
        }
        [Tok::KwCreate, Tok::KwClass, Tok::Ident(_), Tok::KwInherit, Tok::Ident(_), Tok::Comma, ..]
        | [Tok::KwClass, Tok::Ident(_), Tok::KwInherit, Tok::Ident(_), Tok::Comma, ..] => {
            return Err(format!("line {}: multiple inheritance is not in this increment (oracle cl21: Harbour accepts it)", n));
        }
        _ => return Err(format!("line {}: expected `CLASS Name [FROM Base]` (or `CREATE CLASS Name [INHERIT Base]`)", n)),
    })
}
