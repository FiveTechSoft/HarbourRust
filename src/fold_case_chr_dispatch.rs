// fold_case_chr_dispatch,
// extracted from hbc.rs in round
// 329 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-328: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// fold_case_chr, one level
// shallower here). The inverse
// check in move329.py re-indents
// and compares 0 lines different,
// before writing hbc.rs. No blank
// or exempt lines in the body.
// Third round of batch 327-336,
// accumulated uncommitted on
// b6d86578 plus rounds 327-328
// (push-prep10; rounds 317-326
// plus the Blood roadmap section
// confirmed pushed as remote
// main 07d8b75, tree identical
// to b6d86578).
// Re-measured on that tree plus
// rounds 327-328 (hbc.rs 10,028
// lines; census329.log in
// ~/workspace/hr-gate329/):
// below the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, five whole bodies tie at
// 27 lines: win_thread_helpers,
// val_quiet_arg, operr_rewrite,
// fold_case_chr and
// compute_int_only.
// fold_case_chr goes first as
// the smallest blast radius of
// the five: a pure predicate
// over a token slice with no
// shared state, no helper calls
// and one call site, where
// val_quiet_arg recurses through
// two helpers, operr_rewrite
// mutates the emitted output
// and mints labels,
// compute_int_only touches
// thread-locals and unsafe, and
// win_thread_helpers embeds
// thread helper text in emitted
// programs.
// What it does: it folds a
// SWITCH CASE label made of
// string literals and
// Chr(<int literal>) segments
// joined by '+', requiring at
// least one Chr segment. A
// string segment containing
// '&' is deferred (Harbour can
// treat the join as macro
// text); a Chr byte must parse
// as u8, be ASCII and not be
// '&' itself, so the folded
// text fits the existing UTF-8
// string label representation
// byte-for-byte, embedded NUL
// included. Anything else -
// a variable, an expression, a
// second argument, a trailing
// or doubled '+', a non-ASCII
// or out-of-range byte -
// returns None and the caller
// falls back to the Asc,
// integer and array folds or
// the E0055 rejection; the
// caller also owns the
// 255-byte limit (E0056),
// duplicate detection (E0070)
// and the CASE_CHR_SITE mark
// that later rejects an
// EXTERNAL Chr declaration.
// AUDIT: the return type is
// Option<String>. Every exit
// is an explicit return inside
// the loop (the folded text
// via saw_chr.then_some when
// the tokens run out, None on
// any segment or separator
// that does not match, None
// from the '?' on the u8 parse
// of a Chr argument), so the
// wrapper tail call returns
// exactly what the original
// returned on every path. No
// break or continue anywhere
// in the body; the loop only
// advances the token slice.
// No thread-local or static is
// read or written and no
// declaration moves; the only
// free name is the type Tok,
// through super:: (the
// pub(crate) re-export in
// hbc.rs), matched in the same
// order as before. The one
// call site, in the SWITCH arm
// of parse_stmt_for_while_
// switch_if (reached only after
// the plain string-join fold
// has failed), keeps calling
// the hbc.rs wrapper with name
// and signature exact, so the
// caller is unchanged.
// DESIGN (whole body as one
// helper): the segment match
// and the separator match are
// one two-state walk over the
// label tokens; splitting the
// Chr segment from the string
// segment would publish half a
// grammar for no gain. The
// whole-body input is already
// exactly the caller's: the
// label tokens in, the folded
// text or None out.
// EQUIVALENCE: the same label
// tokens fold to the same text,
// or the same None, as before.

use super::Tok;

pub(crate) fn fold_case_chr_dispatch(tokens: &[Tok]) -> Option<String> {
let mut text = String::new();
let mut saw_chr = false;
let mut rest = tokens;
loop {
    rest = match rest {
        [Tok::Str(s), tail @ ..] if !s.contains('&') => {
            text.push_str(s);
            tail
        }
        [Tok::Ident(id), Tok::LParen, Tok::Int(value), Tok::RParen, tail @ ..]
            if id.eq_ignore_ascii_case("chr") => {
            let byte = value.parse::<u8>().ok()?;
            if !byte.is_ascii() || byte == b'&' { return None; }
            saw_chr = true;
            text.push(char::from(byte));
            tail
        }
        _ => return None,
    };
    match rest {
        [] => return saw_chr.then_some(text),
        [Tok::Plus, tail @ ..] => rest = tail,
        _ => return None,
    }
}
}
