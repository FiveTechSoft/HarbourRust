// memory_builtin_source_dispatch,
// extracted from hbc.rs in round
// 335 (2026-12-15). Split of
// src/hbc.rs, same method as
// rounds 14-334: the code moved
// verbatim, modulo a uniform
// four-space dedent (the span was
// the whole body of
// memory_builtin_source, one
// level shallower here). The
// inverse check in move335.py
// re-indents and compares 0 lines
// different, before writing
// hbc.rs. No blank or exempt
// lines in the body.
// Ninth round of batch 327-336,
// accumulated uncommitted on
// b6d86578 plus rounds 327-334
// (push-prep10; rounds 317-326
// plus the Blood roadmap section
// confirmed pushed as remote
// main 07d8b75, tree identical to
// b6d86578).
// Re-measured on that tree plus
// rounds 327-334 (hbc.rs 9,892
// lines; census335.log in
// ~/workspace/hr-gate335/): below
// the pending giants
// emit_asm_inner 3,379,
// check_stmts 970 and real_main
// 447, compute_int_only stands
// alone at 27, expr_mentions at
// 26, and three whole bodies tie
// at 25: memory_builtin_source,
// data_store_check and
// alias_prepare.
// memory_builtin_source goes
// first as the smaller blast
// radius: compute_int_only
// writes four thread-locals the
// checker reads program-wide and
// dereferences raw pointers
// under unsafe; expr_mentions is
// called from all over the
// checker and codegen;
// data_store_check writes the
// DATA_OBJ thread-local and
// alias_prepare writes
// ALIAS_INFO. This scan is pure:
// exactly one caller (in
// real_main, after preprocessing,
// before parsing), which appends
// the returned source when there
// is some; the scan itself reads
// and writes no shared state.
// What it does: decide whether
// the program calls the Harbour
// Memory() builtin without
// defining its own. Each source
// line containing "memory"
// (case-insensitive) is checked:
// a METHOD line (method among
// the first two words) is
// skipped; a definition line
// ([STATIC|INIT|EXIT]
// FUNCTION|PROCEDURE Memory,
// keyword at word index at most
// 1) returns None at once; any
// other such line is tokenized,
// and an Ident Memory directly
// followed by a left parenthesis
// and not preceded by a colon
// (a message send) marks a call.
// Lines that fail to tokenize are
// skipped. With no call it
// returns None; otherwise it
// returns an ordinary Harbour
// FUNCTION Memory(n, a2, a3, a4,
// a5) holding the pinned
// constant table: 0..4 and
// 101..104 give 9999, 1003 gives
// 200, 1004 gives 6400, 1005
// gives 10, anything else 0,
// with non-numbers acting as 0
// and numbers truncated by Int.
// Measured quirks, kept as they
// are: a bare string line
// "FUNCTION Memory" also reads
// as a definition and suppresses
// injection (the call then
// fails as unknown), while a
// comment line does not, because
// preprocessing has already
// removed it; a call split
// across lines is not seen.
// AUDIT: the return type is
// Option<String>; the two early
// returns (definition found, no
// call) and the final Some move
// whole with the body, so the
// wrapper tail call returns
// exactly what the original
// returned on every path. The
// three continue statements sit
// inside the line loop and move
// whole with it; no break
// anywhere. No thread-local or
// static is read or written and
// no declaration moves: the one
// caller keeps appending the
// returned source exactly as
// before. The only outside call
// is tokenizer::tokenize, once
// per candidate line in line
// order, as before. Free names
// via super::: the tokenizer
// module and the Tok type. The
// one call site keeps calling
// the hbc.rs wrapper with name
// and signature exact, so the
// caller is unchanged.
// DESIGN (whole body as one
// helper): the definition scan,
// the call scan and the injected
// table are one decision over
// one source text; splitting the
// table from the scan would
// publish a constant for no
// gain. The whole-body input is
// already exactly the caller's:
// the source in, the optional
// extra source out.
// EQUIVALENCE: the same lines
// are examined in the same
// order, the same definition and
// call tests decide, and the
// same optional source is
// returned for appending,
// exactly as before.

use super::{tokenizer, Tok};

pub(crate) fn memory_builtin_source_dispatch(src: &str) -> Option<String> {
let mut called = false;
for (idx, raw) in src.lines().enumerate() {
    let low = raw.to_ascii_lowercase();
    if !low.contains("memory") { continue; }
    // a definition line: [STATIC|INIT|EXIT] FUNCTION|PROCEDURE Memory
    let words: Vec<&str> = low.split(|c: char| !(c.is_ascii_alphanumeric() || c == '_')).filter(|w| !w.is_empty()).collect();
    // METHOD Memory(...) declares/defines a class member, not a call (S16b).
    if words.iter().take(2).any(|w| *w == "method") { continue; }
    let kw = words.iter().position(|w| *w == "function" || *w == "procedure");
    if let Some(k) = kw {
        if k <= 1 && words.get(k + 1) == Some(&"memory") { return None; }
    }
    let toks = match tokenizer::tokenize(raw, idx + 1) { Ok(t) => t, Err(_) => continue };
    for (i, t) in toks.iter().enumerate() {
        if let Tok::Ident(id) = t {
            // `o:Memory(` is a message send, not the function (S16b).
            if id.eq_ignore_ascii_case("memory") && matches!(toks.get(i + 1), Some(Tok::LParen))
                && !(i > 0 && toks[i - 1] == Tok::Colon) { called = true; }
        }
    }
}
if !called { return None; }
Some("\nFUNCTION Memory(n, a2, a3, a4, a5)\n   LOCAL m := 0\n   IF ValType(n) == \"N\"\n      m := Int(n)\n   ENDIF\n   IF m >= 0 .AND. m <= 4\n      RETURN 9999\n   ENDIF\n   IF m >= 101 .AND. m <= 104\n      RETURN 9999\n   ENDIF\n   IF m == 1003\n      RETURN 200\n   ENDIF\n   IF m == 1004\n      RETURN 6400\n   ENDIF\n   IF m == 1005\n      RETURN 10\n   ENDIF\nRETURN 0\n".to_string())
}
