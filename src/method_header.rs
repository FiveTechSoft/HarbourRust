// Method-implementation header parser, extracted from hbc.rs in round 43 (2026-12-08).
// Nineteenth split of src/hbc.rs, same method as rounds 14-42 (float_lit,
// num_fold, block_ret, visit, tok_shape, tokenizer, Tok, scan_line,
// parse_send, self_slot, parse_params, class_header, expr_levels, expr_low,
// expr_shape, factor, factor_primary, ident_check, builtin_names):
// parse_method_header moved verbatim, comments included, as pub(crate).
// Free variables are only Tok, check_ident (re-exported at the crate root
// from ident_check.rs, called via super:: — same pattern as parse_params.rs
// and class_header.rs) and parse_param_names (sibling module, called via
// super::parse_params::). No Ty, no Expr, no ClassDecl, no MethodDef, no
// compiler-global state, no thread-locals. Callers use the qualified path
// method_header::... (repo convention). The single call site is the METHOD
// branch of parse_program in hbc.rs.
// Deliberately NOT moved with it: the unknown-class check that follows
// (it reads parse_program's `classes` vec), the method-body parse
// (parse_stmts + closing-return handling, shared with FUNCTION bodies),
// and the class-body loop (~270 lines sharing `decl`, `marks`,
// `ro_names`, `classes`, `methods`, `i` and the SCOPES thread-local with
// the rest of parse_program). dbf_scan_expand + its thread-locals
// (SCAN_SEQ, LAST_LOCATE, SCAN_ST) remains the other deferred major cluster.
use super::{check_ident, Tok};

// METHOD Name(params) CLASS ClassName ... return ... implementation
// header, all three surface spellings, one grammar: `METHOD Name(params)
// CLASS Class` (the usual form), `METHOD FUNCTION Name(params) CLASS
// Class` (hbclass two-word spelling; oracle mf1), and `METHOD
// Class:Name(params)` (hbclass's other spelling, same meaning).
// Returns (method name, parameter names, class name). The `return Err`
// arm returns from this function exactly as it returned from
// parse_program before the move; the Ok arms yield the tuple, wrapped
// by the outer Ok.
pub(crate) fn parse_method_header(toks: &[Tok], n: usize) -> Result<(String, Vec<String>, String), String> {
    Ok(match toks {
        [Tok::KwMethod, Tok::Ident(m), Tok::LParen, rest @ .., Tok::RParen, Tok::KwClass, Tok::Ident(c)] => {
            check_ident(m, n)?; check_ident(c, n)?;
            (m.clone(), super::parse_params::parse_param_names(rest, n)?, c.clone())
        }
        // Harbour also accepts the two-word METHOD FUNCTION
        // spelling of a method implementation (hbclass; oracle
        // mf1: METHOD FUNCTION run() CLASS MFC prints 7).
        [Tok::KwMethod, Tok::KwFunction, Tok::Ident(m), Tok::LParen, rest @ .., Tok::RParen, Tok::KwClass, Tok::Ident(c)] => {
            check_ident(m, n)?; check_ident(c, n)?;
            (m.clone(), super::parse_params::parse_param_names(rest, n)?, c.clone())
        }
        // `METHOD Class:Name(params)` is hbclass's other spelling of the
        // implementation header (same meaning as `METHOD Name(params) CLASS Class`).
        [Tok::KwMethod, Tok::Ident(c), Tok::Colon, Tok::Ident(m), Tok::LParen, rest @ .., Tok::RParen] => {
            check_ident(m, n)?; check_ident(c, n)?;
            (m.clone(), super::parse_params::parse_param_names(rest, n)?, c.clone())
        }
        _ => return Err(format!("line {}: expected `METHOD Name(params) CLASS ClassName`", n)),
    })
}
