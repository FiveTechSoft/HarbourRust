// `@ row, col SAY expr` on the gtstd console: a token-level lowering to a
// small emulation written in the compiler's own subset and appended to the
// module. Model derived from oracle probes (tests/atsay1): a per-row text
// buffer (24 rows, 80 columns), a physical output position (row, col), and
// these rules. Same row and col >= output col: pad with spaces then write.
// Otherwise newlines for the row distance (one newline when the row is not
// below), then the target row's buffer is re-emitted from column 0. Text at
// col >= 80 is not printed; text crossing col 80 is clipped. An empty SAY on
// the same row at a col behind the output position prints nothing.
// SAY of a date is a named rejection (a date cannot be passed to the tagged parameter).
// Declared limits (named rejections, never silent): mixing with `?`/`??`/
// QOut/OutStd output, PICTURE/COLOR/GET clauses, and runtime rows outside
// 0..23 or negative cols (array-bound failure, no oracle expectation).
use crate::Tok;

fn is_word(t: &Tok, w: &str) -> bool { matches!(t, Tok::Ident(x) if x.eq_ignore_ascii_case(w)) }

const PRELUDE: &str = r#"STATIC hbc_at_buf := { "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "" }
STATIC hbc_at_orow := 0
STATIC hbc_at_ocol := 0
FUNCTION hbc_at_fm( v )
   LOCAL t := ValType( v )
   IF t == "N"
      RETURN Str( v )
   ENDIF
   IF t == "L"
      IF v
         RETURN "T"
      ENDIF
      RETURN "F"
   ENDIF
   IF t == "?"
      RETURN iif( v, "", "" )
   ENDIF
   RETURN hb_CStr( v )
FUNCTION hbc_at_say( r, c, s )
   LOCAL line, i, k
   IF c >= 80
      RETURN NIL
   ENDIF
   s := Left( s, 80 - c )
   k := Len( s )
   IF k > 0
      line := hbc_at_buf[ r + 1 ]
      IF Len( line ) < c
         line := line + Space( c - Len( line ) )
      ENDIF
      line := Left( line, c ) + s + SubStr( line, c + k + 1 )
      hbc_at_buf[ r + 1 ] := line
   ENDIF
   IF r == hbc_at_orow .AND. c >= hbc_at_ocol
      ?? Space( c - hbc_at_ocol )
      ?? s
      hbc_at_ocol := c + k
   ELSEIF r == hbc_at_orow .AND. k == 0
      RETURN NIL
   ELSE
      IF r > hbc_at_orow
         k := r - hbc_at_orow
      ELSE
         k := 1
      ENDIF
      IF hbc_at_ocol >= 80
         k := k - 1
      ENDIF
      FOR i := 1 TO k
         ?? Chr( 10 )
      NEXT
      ?? hbc_at_buf[ r + 1 ]
      hbc_at_orow := r
      hbc_at_ocol := Len( hbc_at_buf[ r + 1 ] )
   ENDIF
   RETURN NIL
"#;

pub fn desugar(lines: Vec<(usize, Vec<Tok>)>) -> Result<Vec<(usize, Vec<Tok>)>, String> {
    let mut out: Vec<(usize, Vec<Tok>)> = Vec::with_capacity(lines.len());
    let mut used = false;
    let mut first = 0usize;
    let mut out_line: Option<usize> = None;
    for (n, toks) in lines {
        if toks.first() == Some(&Tok::At) {
            if let Some(low) = lower_say(&toks) {
                if !used { first = n; }
                used = true;
                out.push((n, low));
                continue;
            }
        }
        if out_line.is_none() && toks.iter().any(|t| matches!(t, Tok::Question | Tok::QuestionQ)
            || is_word(t, "qout") || is_word(t, "qqout") || is_word(t, "outstd") || is_word(t, "outerr")) {
            out_line = Some(n);
        }
        out.push((n, toks));
    }
    if !used { return Ok(out); }
    if let Some(m) = out_line {
        return Err(format!("line {}: `?`/`??`/QOut/OutStd output mixed with `@ r,c SAY` (first @ SAY at line {}) is not in this increment: gtstd keeps one logical cursor shared by both and only @ SAY alone is modelled", m, first));
    }
    let mut head: Vec<(usize, Vec<Tok>)> = Vec::new();
    for (k, raw) in PRELUDE.lines().enumerate() {
        let n = 900000 + k;
        let t = crate::tokenize(raw, n)?;
        if t.is_empty() { continue; }
        if k < 3 { head.push((n, t)); } else { out.push((n, t)); }
    }
    head.extend(out);
    let out = head;
    Ok(out)
}

fn lower_say(t: &[Tok]) -> Option<Vec<Tok>> {
    let mut depth = 0i32;
    let mut comma = None;
    let mut say = None;
    for (i, x) in t.iter().enumerate().skip(1) {
        match x {
            Tok::LParen | Tok::LBrace | Tok::LBracket => depth += 1,
            Tok::RParen | Tok::RBrace | Tok::RBracket => depth -= 1,
            Tok::Comma if depth == 0 && comma.is_none() => comma = Some(i),
            _ if depth == 0 && comma.is_some() && is_word(x, "say") => { say = Some(i); break; }
            _ => {}
        }
    }
    let (c, s) = (comma?, say?);
    if c < 2 || s < c + 2 || s + 1 >= t.len() { return None; }
    let mut d = 0i32;
    for x in &t[s + 1..] {
        match x {
            Tok::LParen | Tok::LBrace | Tok::LBracket => d += 1,
            Tok::RParen | Tok::RBrace | Tok::RBracket => d -= 1,
            _ if d == 0 && ["picture", "pict", "color", "get", "valid", "when", "range", "font", "say"].iter().any(|w| is_word(x, w)) => return None,
            _ => {}
        }
    }
    let mut o = vec![Tok::Ident("hbc_at_say".into()), Tok::LParen];
    o.extend_from_slice(&t[1..c]);
    o.push(Tok::Comma);
    o.extend_from_slice(&t[c + 1..s]);
    o.push(Tok::Comma);
    o.push(Tok::Ident("hbc_at_fm".into()));
    o.push(Tok::LParen);
    o.extend_from_slice(&t[s + 1..]);
    o.push(Tok::RParen);
    o.push(Tok::RParen);
    Some(o)
}
