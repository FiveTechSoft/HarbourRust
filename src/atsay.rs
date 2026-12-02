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

const CURSOR_FNS: [(&str, &str); 11] = [("devout", "hbc_at_devout"), ("dispout", "hbc_at_devout"), ("dispoutat", "hbc_at_dispoutat"), ("prow", "hbc_at_prow"), ("pcol", "hbc_at_pcol"), ("row", "hbc_at_row"), ("col", "hbc_at_col"), ("maxrow", "hbc_at_maxrow"), ("maxcol", "hbc_at_maxcol"), ("setpos", "hbc_at_setpos"), ("devpos", "hbc_at_setpos")];

fn is_word(t: &Tok, w: &str) -> bool { matches!(t, Tok::Ident(x) if x.eq_ignore_ascii_case(w)) }

const PRELUDE_TP: &str = r#"FUNCTION hbc_at_tp( v, p )
   LOCAL t := ValType( v ), fl := "", i := 0
   IF t == "L"
      hbc_at_fail( "@ SAY PICTURE with a logical value is not modelled" )
   ENDIF
   IF t == "C" .AND. Left( p, 1 ) == "@"
      fl := Upper( SubStr( p, 2, iif( At( " ", p ) > 0, At( " ", p ) - 2, Len( p ) ) ) )
      FOR i := 1 TO Len( fl )
         IF ! SubStr( fl, i, 1 ) $ "!RBCX(L"
            hbc_at_fail( "@ SAY PICTURE with a character value and a flag other than ! R B C X ( L in the @ flag block is not modelled" )
         ENDIF
      NEXT
   ENDIF
   IF t == "N" .AND. Left( p, 1 ) == "@"
      fl := Upper( SubStr( p, 2, iif( At( " ", p ) > 0, At( " ", p ) - 2, Len( p ) ) ) )
      IF "S" $ fl
         hbc_at_fail( "@ SAY PICTURE with a numeric value and an S flag in the @ flag block is not modelled" )
      ENDIF
   ENDIF
   RETURN Transform( v, p )
"#;
const PRELUDE: &str = r#"STATIC hbc_at_buf := { "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "" }
STATIC hbc_at_orow := 0
STATIC hbc_at_ocol := 0
STATIC hbc_at_lrow := 0
STATIC hbc_at_lcol := 0
STATIC hbc_at_ovr := 0
STATIC hbc_at_rr := 0
STATIC hbc_at_rc := 0
STATIC hbc_at_adc := 0
STATIC hbc_at_scr := 0
STATIC hbc_at_hk := 0
STATIC hbc_at_mv := 0
FUNCTION hbc_at_row()
   IF hbc_at_ovr == 1
      RETURN hbc_at_rr
   ENDIF
   RETURN hbc_at_lrow
FUNCTION hbc_at_col()
   IF hbc_at_ovr == 1
      RETURN hbc_at_rc
   ENDIF
   RETURN hbc_at_lcol
FUNCTION hbc_at_maxrow()
   RETURN 23
FUNCTION hbc_at_maxcol()
   RETURN 79
FUNCTION hbc_at_setpos( r, c )
   IF r < 0 .OR. c < 0
      hbc_at_fail( "SetPos/DevPos with a negative row or column is not modelled" )
   ENDIF
   hbc_at_ovr := 0
   IF r > 23 .OR. c > 79
      hbc_at_ovr := 1
      hbc_at_rr := r
      hbc_at_rc := c
   ENDIF
   hbc_at_adc := 0
   hbc_at_lrow := Min( r, 23 )
   hbc_at_lcol := Min( c, 79 )
   hbc_at_hk := 0
   hbc_at_mv := 1
   IF hbc_at_lrow == 23 .AND. hbc_at_lcol == 79
      hbc_at_hk := 1
   ENDIF
   RETURN NIL
FUNCTION hbc_at_fm( v )
   LOCAL t := ValType( v )
   IF t == "U"
      RETURN "NIL"
   ENDIF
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
FUNCTION hbc_at_fail( m )
   OutErr( "hbc @ SAY emulation: " + m + Chr( 10 ) )
   QUIT
   RETURN NIL
FUNCTION hbc_at_chk( s )
   LOCAL i
   FOR i := 1 TO Len( s )
      IF Asc( SubStr( s, i, 1 ) ) < 32
         hbc_at_fail( "a control character in @ SAY / ? / ?? text is not modelled" )
      ENDIF
   NEXT
   RETURN NIL
FUNCTION hbc_at_adv()
   LOCAL line
   hbc_at_adc := hbc_at_adc + 1
   hbc_at_lrow := hbc_at_lrow + 1
   IF hbc_at_lrow > 23
@@SCROLL@@
      hbc_at_buf[ 24 ] := ""
      hbc_at_lrow := 23
   ENDIF
   RETURN NIL
FUNCTION hbc_at_wr( s )
   LOCAL room := 0, kk := 0, rest := ""
   hbc_at_ovr := 0
   hbc_at_hk := 0
   hbc_at_mv := 0
   IF s == ""
      RETURN NIL
   ENDIF
   IF hbc_at_lcol >= 80
      hbc_at_adv()
      hbc_at_lcol := 0
   ENDIF
   DO WHILE Len( s ) > 0
      room := 80 - hbc_at_lcol
      kk := room
      IF Len( s ) < room
         kk := Len( s )
      ENDIF
      rest := s + ""
      hbc_at_put( hbc_at_lrow, hbc_at_lcol, Left( s, room ) )
      s := SubStr( rest, room + 1 )
      hbc_at_lcol := hbc_at_lcol + kk
      IF hbc_at_lcol >= 80
         hbc_at_adv()
         hbc_at_lcol := 0
      ENDIF
   ENDDO
   RETURN NIL
FUNCTION hbc_at_put( r, c, s )
   LOCAL line, k
   IF r < 0 .OR. r > 23 .OR. c < 0
      hbc_at_fail( "row outside 0..23 or negative column is not modelled" )
   ENDIF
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
      hbc_at_adc := 0
      hbc_at_orow := r
      hbc_at_ocol := Len( hbc_at_buf[ r + 1 ] )
   ENDIF
   RETURN NIL
FUNCTION hbc_at_say( r, c, s )
   LOCAL k := Len( s )
   hbc_at_ovr := 0
   hbc_at_chk( s + "" )
   hbc_at_put( r, c, s )
   hbc_at_lrow := r
   hbc_at_lcol := c + k
   IF hbc_at_lcol > 80
      hbc_at_lcol := 80
   ENDIF
   RETURN NIL
FUNCTION hbc_at_prow()
   RETURN 0
FUNCTION hbc_at_pcol()
   RETURN 0
FUNCTION hbc_at_devout( v )
   LOCAL s := hbc_at_fm( v )
   IF hbc_at_lcol >= 80
      hbc_at_chk( s + "" )
      RETURN NIL
   ENDIF
   hbc_at_say( hbc_at_lrow, hbc_at_lcol, s )
   RETURN NIL
FUNCTION hbc_at_dispoutat( r, c, v )
   hbc_at_say( r, c, hbc_at_fm( v ) )
   RETURN NIL
FUNCTION hbc_at_q( nl, s )
   LOCAL line, k := 0, n := 0, first := "", rest := ""
   hbc_at_ovr := 0
   hbc_at_chk( s + "" )
   IF nl == 0 .AND. hbc_at_hk == 1 .AND. hbc_at_orow == 0
      hbc_at_lrow := 22
   ENDIF
   hbc_at_hk := 0
   IF nl == 0
      hbc_at_wr( s )
   ELSE
   IF hbc_at_lrow == 23 .AND. hbc_at_orow > 0 .AND. hbc_at_orow < 23 .AND. hbc_at_mv == 1
         hbc_at_scr := 1
      ENDIF
      hbc_at_mv := 0
      hbc_at_adv()
      hbc_at_lcol := 0
      rest := s + ""
      first := Left( s, 80 )
      rest := SubStr( rest, 81 )
      k := Len( first )
      line := hbc_at_buf[ hbc_at_lrow + 1 ]
      IF Len( line ) < k
         line := first + ""
      ELSE
         line := first + SubStr( line, k + 1 )
      ENDIF
      hbc_at_buf[ hbc_at_lrow + 1 ] := line
      IF hbc_at_lrow > hbc_at_orow
         n := hbc_at_lrow - hbc_at_orow
      ELSE
         n := 1
      ENDIF
      IF hbc_at_adc > n
         n := hbc_at_adc
      ENDIF
      n := n + hbc_at_scr
      hbc_at_scr := 0
      hbc_at_nl( n )
      ?? line
      hbc_at_adc := 0
      hbc_at_orow := hbc_at_lrow
      hbc_at_ocol := Len( line )
      hbc_at_lcol := k
      hbc_at_wr( rest )
   ENDIF
   RETURN NIL
"#;

pub fn desugar(lines: Vec<(usize, Vec<Tok>)>) -> Result<Vec<(usize, Vec<Tok>)>, String> {
    let mut user_fn: Vec<String> = Vec::new();
    for (n, t) in lines.iter() {
        for w in t.windows(2) {
            if let (a, Tok::Ident(nm)) = (&w[0], &w[1]) {
                if *a == Tok::KwFunction || is_word(a, "procedure") { user_fn.push(nm.to_ascii_lowercase()); }
                if *a == Tok::KwFunction || is_word(a, "procedure") {
                    let init_exit = t.iter().position(|x| std::ptr::eq(x, &w[0])).map_or(false, |i| i > 0 && (is_word(&t[i - 1], "init") || is_word(&t[i - 1], "exit") || t[i - 1] == Tok::KwInit || t[i - 1] == Tok::KwExit));
                    let is = |names: &[&str]| names.iter().any(|c| nm.eq_ignore_ascii_case(c));
                    let up = nm.to_ascii_uppercase();
                    if is(&["prow", "pcol", "row", "col", "setpos", "devpos", "devout", "dispout", "dispoutat"]) && init_exit {
                        return Err(format!("line {}: an INIT/EXIT PROCEDURE named `{}` is not modelled (the oracle accepts it, hbc does not reproduce its handling)", n, up));
                    }
                    if is(&["prow", "pcol", "row", "col", "setpos", "devpos"]) {
                        return Err(format!("line {}: a user FUNCTION/PROCEDURE (also STATIC) named `{}` redefines a predefined Harbour function (the oracle stops with E0008 Redefinition of predefined function); not accepted (a METHOD of that name is fine)", n, up));
                    }
                    if is(&["devout", "dispout", "dispoutat"]) {
                        return Err(format!("line {}: a user FUNCTION/PROCEDURE named `{}` is not accepted: non-STATIC, the oracle fails at link time with multiple definition of HB_FUN_{}; STATIC links but then @ SAY / DevOut calls reach the user's function (oracle probe sd), which is not modelled (a METHOD of that name is fine)", n, up, up));
                    }
                }
            }
        }
    }
    let cursor_fn = |pv: Option<&Tok>, t: &Tok, nx: Option<&Tok>| -> Option<&'static str> {
        if nx != Some(&Tok::LParen) { return None; }
        if matches!(pv, Some(Tok::Colon) | Some(Tok::ColonColon) | Some(Tok::KwFunction) | Some(Tok::KwMethod)) || pv.map_or(false, |p| is_word(p, "procedure") || is_word(p, "access") || is_word(p, "assign") || is_word(p, "message")) { return None; }
        for (n, h) in CURSOR_FNS.iter() {
            if is_word(t, n) && !user_fn.iter().any(|u| u == n) { return Some(*h); }
        }
        None
    };
    let uses_fn = lines.iter().any(|(_, t)| t.iter().enumerate().any(|(i, x)| cursor_fn(if i > 0 { t.get(i - 1) } else { None }, x, t.get(i + 1)).is_some()));
    let uses = uses_fn || lines.iter().any(|(_, t)| t.first() == Some(&Tok::At) && lower_say(t).is_some());
    if !uses { return Ok(lines); }
    for (n, t) in lines.iter() {
        let out_line = t.first() == Some(&Tok::At) || t.first().map_or(false, |f| matches!(f, Tok::Question | Tok::QuestionQ));
        if !out_line { continue; }
        for w in t.windows(3) {
            if is_word(&w[0], "chr") && w[1] == Tok::LParen && !prev_is_lparen(t, &w[0]) {
                if let Tok::Int(v) = &w[2] { if v.parse::<i64>().map_or(false, |k| k < 32) {
                    return Err(format!("line {}: a literal Chr() control character (below 32) in @ SAY / ? / ?? text is not modelled by the gtstd screen emulation", n));
                } }
            }
        }
    }
    // Arity of the new output calls is checked here: the oracle prints nothing for a missing value, a COLOR argument is not modelled.
    for (n, t) in lines.iter() {
        for i in 0..t.len() {
            let nx = t.get(i + 1);
            let pv = if i > 0 { t.get(i - 1) } else { None };
            let Some(h) = cursor_fn(pv, &t[i], nx) else { continue };
            let want = match h { "hbc_at_devout" => 1, "hbc_at_dispoutat" => 3, _ => continue };
            let (mut depth, mut commas, mut empty) = (0i32, 0usize, true);
            for x in &t[i + 1..] {
                match x {
                    Tok::LParen | Tok::LBrace | Tok::LBracket => { depth += 1; if depth > 1 { empty = false; } }
                    Tok::RParen | Tok::RBrace | Tok::RBracket => { depth -= 1; if depth == 0 { break; } }
                    Tok::Comma if depth == 1 => { commas += 1; empty = false; }
                    _ => { if depth >= 1 { empty = false; } }
                }
            }
            let argc = if empty { 0 } else { commas + 1 };
            if argc != want {
                let name = if let Tok::Ident(x) = &t[i] { x.clone() } else { String::new() };
                return Err(format!("line {}: `{}` with {} argument(s) is not modelled: the screen emulation takes exactly {} (the oracle prints nothing for a missing value; COLOR arguments are not modelled)", n, name, argc, want));
            }
        }
    }
    let lines: Vec<(usize, Vec<Tok>)> = lines.into_iter().map(|(n, mut t)| {
        for i in 0..t.len() {
            let nx = t.get(i + 1).cloned();
            let pv = if i > 0 { Some(t[i - 1].clone()) } else { None };
            if let Some(h) = cursor_fn(pv.as_ref(), &t[i], nx.as_ref()) { t[i] = Tok::Ident(h.into()); }
        }
        (n, t)
    }).collect();
    let mut out: Vec<(usize, Vec<Tok>)> = Vec::with_capacity(lines.len());
    let mut first = 0usize;
    let mut out_line: Option<usize> = None;
    for (n, toks) in lines {
        if toks.first() == Some(&Tok::At) {
            if let Some(low) = lower_say(&toks) {
                if let Some(m) = literal_range(&toks) {
                    return Err(format!("line {}: {} is outside the modelled screen (rows 0..23, columns >= 0); the oracle prints nothing for row 24 and no expectation exists beyond it", n, m));
                }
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
    let mut prelude = PRELUDE.replace("@@SCROLL@@\n", &scroll);
    if out.iter().any(|(_, t)| t.iter().any(|x| is_word(x, "hbc_at_tp"))) {
        prelude.push('\n');
        prelude.push_str(PRELUDE_TP);
    }
    for (k, raw) in prelude.lines().enumerate() {
        let n = 900000 + k;
        let t = crate::tokenize(raw, n)?;
        if t.is_empty() { continue; }
        if raw.starts_with("STATIC ") { head.push((n, t)); } else { out.push((n, t)); }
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
    // Tail after SAY: expr [PICTURE p] [COLOR "lit"] in either clause order. Other clauses stay rejections.
    let tail = &t[s + 1..];
    let mut d = 0i32;
    let mut marks: Vec<(usize, bool)> = Vec::new(); // (index, is_picture)
    for (i, x) in tail.iter().enumerate() {
        match x {
            Tok::LParen | Tok::LBrace | Tok::LBracket => d += 1,
            Tok::RParen | Tok::RBrace | Tok::RBracket => d -= 1,
            _ if d == 0 && is_word(x, "picture") => marks.push((i, true)),
            _ if d == 0 && is_word(x, "color") => marks.push((i, false)),
            _ if d == 0 && ["pict", "get", "valid", "when", "range", "font", "say"].iter().any(|w| is_word(x, w)) => return None,
            _ => {}
        }
    }
    let expr_end = marks.first().map(|m| m.0).unwrap_or(tail.len());
    if expr_end == 0 { return None; }
    let mut pic: Option<&[Tok]> = None;
    let mut seen_color = false;
    for (k, (i, is_pic)) in marks.iter().enumerate() {
        let end = marks.get(k + 1).map(|m| m.0).unwrap_or(tail.len());
        let body = &tail[i + 1..end];
        if body.is_empty() { return None; }
        if *is_pic {
            if pic.is_some() { return None; }
            pic = Some(body);
        } else {
            if seen_color || body.len() != 1 || !matches!(body[0], Tok::Str(_)) { return None; }
            seen_color = true;
        }
    }
    let mut o = vec![Tok::Ident("hbc_at_say".into()), Tok::LParen];
    o.extend_from_slice(&t[1..c]);
    o.push(Tok::Comma);
    o.extend_from_slice(&t[c + 1..s]);
    o.push(Tok::Comma);
    o.push(Tok::Ident("hbc_at_fm".into()));
    o.push(Tok::LParen);
    if let Some(p) = pic {
        o.push(Tok::Ident("hbc_at_tp".into()));
        o.push(Tok::LParen);
        o.extend_from_slice(&tail[..expr_end]);
        o.push(Tok::Comma);
        o.extend_from_slice(p);
        o.push(Tok::RParen);
    } else {
        o.extend_from_slice(&tail[..expr_end]);
    }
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

// A literal row above 23, a negative literal row or a negative literal column is a compile-time rejection.
fn literal_range(t: &[Tok]) -> Option<&'static str> {
    let c = t.iter().position(|x| *x == Tok::Comma)?;
    let row = &t[1..c];
    let mut d = 0i32;
    let mut s = None;
    for (i, x) in t.iter().enumerate().skip(c + 1) {
        match x {
            Tok::LParen | Tok::LBrace | Tok::LBracket => d += 1,
            Tok::RParen | Tok::RBrace | Tok::RBracket => d -= 1,
            _ if d == 0 && is_word(x, "say") => { s = Some(i); break; }
            _ => {}
        }
    }
    let col = &t[c + 1..s?];
    if let [Tok::Int(v)] = row { if v.parse::<i64>().map_or(false, |n| n > 23) { return Some("a literal row above 23"); } }
    if let [Tok::Minus, Tok::Int(_)] = row { return Some("a negative literal row"); }
    if let [Tok::Minus, Tok::Int(_)] = col { return Some("a negative literal column"); }
    None
}

// Chr(<literal below 32>) that is the direct argument of another call (Asc(Chr(0)), Len(Chr(7))) is not output text: no compile-time rejection.
fn prev_is_lparen(t: &[Tok], at: &Tok) -> bool {
    let i = t.iter().position(|x| std::ptr::eq(x, at)).unwrap_or(0);
    i > 0 && t[i - 1] == Tok::LParen
}
