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
STATIC hbc_at_lrow := 0
STATIC hbc_at_lcol := 0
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
FUNCTION hbc_at_qf( v )
   LOCAL t := ValType( v )
   IF t == "N"
      RETURN Str( v )
   ENDIF
   IF t == "L"
      IF v
         RETURN ".T."
      ENDIF
      RETURN ".F."
   ENDIF
   IF t == "?"
      RETURN iif( v, "", "" )
   ENDIF
   RETURN hb_CStr( v )
FUNCTION hbc_at_nl( n )
   LOCAL i
   IF hbc_at_ocol >= 80
      n := n - 1
   ENDIF
   FOR i := 1 TO n
      ?? Chr( 10 )
   NEXT
   RETURN NIL
FUNCTION hbc_at_put( r, c, s )
   LOCAL line, k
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
         hbc_at_nl( r - hbc_at_orow )
      ELSE
         hbc_at_nl( 1 )
      ENDIF
      ?? hbc_at_buf[ r + 1 ]
      hbc_at_orow := r
      hbc_at_ocol := Len( hbc_at_buf[ r + 1 ] )
   ENDIF
   RETURN NIL
FUNCTION hbc_at_say( r, c, s )
   LOCAL k := Len( s )
   hbc_at_put( r, c, s )
   hbc_at_lrow := r
   hbc_at_lcol := c + k
   RETURN NIL
FUNCTION hbc_at_q( nl, s )
   LOCAL line, k := Len( s )
   IF nl == 0
      hbc_at_put( hbc_at_lrow, hbc_at_lcol, s )
      hbc_at_lcol := hbc_at_lcol + k
   ELSE
      hbc_at_lrow := hbc_at_lrow + 1
      IF hbc_at_lrow > 23
@@SCROLL@@
         hbc_at_buf[ 24 ] := ""
         hbc_at_lrow := 23
      ENDIF
      s := Left( s, 80 )
      k := Len( s )
      line := hbc_at_buf[ hbc_at_lrow + 1 ]
      IF Len( line ) < k
         line := s
      ELSE
         line := s + SubStr( line, k + 1 )
      ENDIF
      hbc_at_buf[ hbc_at_lrow + 1 ] := line
      hbc_at_nl( 1 )
      ?? line
      hbc_at_orow := hbc_at_lrow
      hbc_at_ocol := Len( line )
      hbc_at_lcol := k
   ENDIF
   RETURN NIL
"#;

pub fn desugar(lines: Vec<(usize, Vec<Tok>)>) -> Result<Vec<(usize, Vec<Tok>)>, String> {
    let uses = lines.iter().any(|(_, t)| t.first() == Some(&Tok::At) && lower_say(t).is_some());
    if !uses { return Ok(lines); }
    let mut out: Vec<(usize, Vec<Tok>)> = Vec::with_capacity(lines.len());
    let mut first = 0usize;
    let mut out_line: Option<usize> = None;
    for (n, toks) in lines {
        if toks.first() == Some(&Tok::At) {
            if let Some(low) = lower_say(&toks) {
                if first == 0 { first = n; }
                out.push((n, low));
                continue;
            }
        }
        if matches!(toks.first(), Some(Tok::Question) | Some(Tok::QuestionQ)) {
            if let Some(low) = lower_q(&toks) {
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
    if let Some(m) = out_line {
        return Err(format!("line {}: this output form mixed with `@ r,c SAY` (first @ SAY at line {}) is not in this increment: only `? items` and `?? items` (comma-separated, non-empty for ??) share the gtstd cursor with @ SAY; QOut/QQOut/OutStd/OutErr calls, `?` inside a compound line and a bare `??` keep their rejection", m, first));
    }
    let mut head: Vec<(usize, Vec<Tok>)> = Vec::new();
    let scroll: String = (1..24).map(|i| format!("         line := hbc_at_buf[ {} ]\n         hbc_at_buf[ {} ] := line\n", i + 1, i)).collect();
    let prelude = PRELUDE.replace("@@SCROLL@@\n", &scroll);
    for (k, raw) in prelude.lines().enumerate() {
        let n = 900000 + k;
        let t = crate::tokenize(raw, n)?;
        if t.is_empty() { continue; }
        if k < 5 { head.push((n, t)); } else { out.push((n, t)); }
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

// `? a, b` -> hbc_at_q(1, qf(a) + " " + qf(b)); `??` likewise with 0; a bare `?` prints an empty line. A bare
// `??` and any malformed item list keep the rejection.
fn lower_q(t: &[Tok]) -> Option<Vec<Tok>> {
    let nl = t[0] == Tok::Question;
    let mut items: Vec<&[Tok]> = Vec::new();
    let mut depth = 0i32;
    let mut start = 1usize;
    for (i, x) in t.iter().enumerate().skip(1) {
        match x {
            Tok::LParen | Tok::LBrace | Tok::LBracket => depth += 1,
            Tok::RParen | Tok::RBrace | Tok::RBracket => depth -= 1,
            Tok::Question | Tok::QuestionQ | Tok::At => return None,
            Tok::Comma if depth == 0 => { items.push(&t[start..i]); start = i + 1; }
            _ => {}
        }
    }
    if t.len() > 1 { items.push(&t[start..]); }
    if depth != 0 || items.iter().any(|it| it.is_empty()) { return None; }
    if items.is_empty() && !nl { return None; }
    let mut o = vec![Tok::Ident("hbc_at_q".into()), Tok::LParen, Tok::Int(if nl { "1" } else { "0" }.into()), Tok::Comma];
    if items.is_empty() {
        o.push(Tok::Str(String::new()));
    }
    for (k, it) in items.iter().enumerate() {
        if k > 0 { o.push(Tok::Plus); o.push(Tok::Str(" ".into())); o.push(Tok::Plus); }
        o.push(Tok::Ident("hbc_at_qf".into()));
        o.push(Tok::LParen);
        o.extend_from_slice(it);
        o.push(Tok::RParen);
    }
    o.push(Tok::RParen);
    Some(o)
}
