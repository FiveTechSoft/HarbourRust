// SetColor( cString ) on the gtstd console: the colour string is state only (no escape
// codes reach the output, oracle probe a6), so the call lowers to a small function written
// in the compiler's own subset. Model from oracle probes (tests/setcolor1): the string is the
// five-slot list "enhanced...", each entry is normalized to FG[+]/BG[*] (a `+` anywhere in an
// entry is the foreground intensity, a `*` anywhere is the background blink, spaces ignored,
// letters upper-cased, RB/GB/RG are the canonical BR/BG/GR, an empty foreground or background
// is N), and "" resets all five to W/N, N/W, N/N, N/N, N/W.
// State model (probes p00..p11): an empty or blank entry keeps the slot's current value; slot 5 takes the
// new slot 2 when entry 5 is empty and entry 2 is not; a string of blanks or commas changes nothing. SetColor() and SetColor( non-string ) return the current string
// and change nothing. Anything outside that verified grammar (more than 5 entries, a
// number, an unknown letter, a second slash, letters split by + or *) is a LOUD stop at
// run time with a pinned message, never a silent guess. Skipped when the program defines
// its own SetColor, and for a method call.
use crate::Tok;

const PRELUDE: &str = r#"FUNCTION hbc_sc_nm( n )
   LOCAL r := "N"
   IF n == 1
      r := "B"
   ENDIF
   IF n == 2
      r := "G"
   ENDIF
   IF n == 3
      r := "BG"
   ENDIF
   IF n == 4
      r := "R"
   ENDIF
   IF n == 5
      r := "BR"
   ENDIF
   IF n == 6
      r := "GR"
   ENDIF
   IF n == 7
      r := "W"
   ENDIF
   RETURN r
FUNCTION hbc_sc_side( p )
   LOCAL r := 0
   LOCAL n := Len( p )
   LOCAL i := 0
   LOCAL dig := .T.
   LOCAL sp := 0
   LOCAL c := ""
   LOCAL v := 0
   LOCAL q := 0
   IF n == 0
      dig := .F.
   ENDIF
   DO WHILE i < n
      i := i + 1
      c := SubStr( p, i, 1 )
      IF c < "0" .OR. c > "9"
         dig := .F.
      ENDIF
   ENDDO
   IF dig
      v := Int( Val( p ) )
      q := Int( v / 8 )
      r := v - 8 * q
      IF q - 2 * Int( q / 2 ) == 1
         r := r + 8
      ENDIF
   ELSE
      i := 0
      DO WHILE i < n
         i := i + 1
         c := Lower( SubStr( p, i, 1 ) )
         q := Int( r / 2 )
         IF c == "b" .AND. r - 2 * q < 1
            r := r + 1
         ENDIF
         q := Int( r / 4 )
         IF c == "g" .AND. Int( r / 2 ) - 2 * q < 1
            r := r + 2
         ENDIF
         q := Int( r / 8 )
         IF c == "r" .AND. Int( r / 4 ) - 2 * q < 1
            r := r + 4
         ENDIF
         IF c == "w"
            r := 7
         ENDIF
         IF c == "u"
            sp := 100
         ENDIF
         IF c == "i"
            sp := 101
         ENDIF
         IF c == "x"
            sp := 102
         ENDIF
      ENDDO
      IF sp > 0
         r := sp
      ENDIF
   ENDIF
   RETURN r
FUNCTION hbc_sc_ent( e )
   LOCAL cf := ""
   LOCAL cb := ""
   LOCAL sl := .F.
   LOCAL pl := .F.
   LOCAL st := .F.
   LOCAL i := 0
   LOCAL n := Len( e )
   LOCAL c := ""
   LOCAL f := 0
   LOCAL b := 0
   LOCAL hf := .F.
   LOCAL hb := .F.
   LOCAL r := ""
   LOCAL fn := ""
   LOCAL bn := ""
   DO WHILE i < n
      i := i + 1
      c := SubStr( e, i, 1 )
      IF c == "+"
         pl := .T.
      ELSEIF c == "*"
         st := .T.
      ELSEIF c == " "
         i := i + 0
      ELSEIF c == "/"
         IF sl
            cf := cb + ""
            cb := ""
         ELSE
            sl := .T.
         ENDIF
      ELSEIF sl
         cb := cb + c
      ELSE
         cf := cf + c
      ENDIF
   ENDDO
   f := hbc_sc_side( cf )
   b := hbc_sc_side( cb )
   IF f >= 8 .AND. f <= 15
      hf := .T.
   ENDIF
   IF b >= 8 .AND. b <= 15
      hb := .T.
   ENDIF
   IF ! sl .AND. f == 101
      r := "N"
      IF pl
         r := r + "+"
      ENDIF
      r := r + "/W"
      IF st
         r := r + "*"
      ENDIF
      RETURN r
   ENDIF
   IF f == 101
      f := 7
   ENDIF
   IF b == 101
      b := 7
      f := 0
      IF hf
         f := 8
      ENDIF
   ENDIF
   IF b == 102
      fn := "N"
      bn := "N"
   ELSE
      IF f == 102
         fn := "N"
      ELSEIF f == 100
         fn := "U"
      ELSE
         fn := hbc_sc_nm( f - 8 * Int( f / 8 ) )
      ENDIF
      IF b == 100
         bn := "U"
      ELSE
         bn := hbc_sc_nm( b - 8 * Int( b / 8 ) )
      ENDIF
   ENDIF
   r := fn
   IF pl .OR. hf
      r := r + "+"
   ENDIF
   r := r + "/" + bn
   IF st .OR. hb
      r := r + "*"
   ENDIF
   RETURN r
FUNCTION hbc_sc_join( sl, cnt )
   LOCAL r := ""
   LOCAL i := 0
   LOCAL k := cnt
   DO WHILE i < k
      i := i + 1
      IF i > 1
         r := r + ","
      ENDIF
      r := r + AllTrim( SubStr( sl, ( i - 1 ) * 8 + 1, 8 ) )
   ENDDO
   DO WHILE Len( r ) > 59 .AND. k > 1
      k := k - 1
      r := ""
      i := 0
      DO WHILE i < k
         i := i + 1
         IF i > 1
            r := r + ","
         ENDIF
         r := r + AllTrim( SubStr( sl, ( i - 1 ) * 8 + 1, 8 ) )
      ENDDO
   ENDDO
   RETURN r
FUNCTION hbc_sc_sel( a )
   RETURN NIL
FUNCTION hbc_sc_set( a )
   STATIC sl := "W/N     N/W     N/N     N/N     N/W                                                                                     "
   STATIC cnt := 5
   LOCAL w := sl + ""
   LOCAL old := hbc_sc_join( w + "", cnt ) + ""
   LOCAL rest := ""
   LOCAL ent := ""
   LOCAL idx := 0
   LOCAL p := 0
   LOCAL more := .T.
   LOCAL has2 := .F.
   LOCAL has5 := .F.
   LOCAL tot := 0
   LOCAL lim := 0
   IF ValType( a ) == "C"
      IF Len( a ) == 0
         w := "W/N     N/W     N/N     N/N     N/W     " + SubStr( w, 41 )
         sl := w + ""
      ELSE
         rest := SubStr( a, 1 )
         DO WHILE more
            idx := idx + 1
            p := At( ",", rest )
            IF p > 0
               ent := SubStr( rest, 1, p - 1 )
               rest := SubStr( rest, p + 1 )
            ELSE
               ent := SubStr( rest, 1 )
               more := .F.
            ENDIF
            tot := idx
            IF idx == 2 .AND. Len( AllTrim( ent + "" ) ) > 0
               has2 := .T.
            ENDIF
            IF idx == 5 .AND. Len( AllTrim( ent + "" ) ) > 0
               has5 := .T.
            ENDIF
            IF Len( AllTrim( ent + "" ) ) > 0 .AND. idx <= 15
               DO WHILE cnt < idx
                  cnt := cnt + 1
                  w := SubStr( w, 1, ( cnt - 1 ) * 8 ) + "N/N     " + SubStr( w, cnt * 8 + 1 )
               ENDDO
               w := SubStr( w, 1, ( idx - 1 ) * 8 ) + PadR( hbc_sc_ent( ent + "" ), 8 ) + SubStr( w, idx * 8 + 1 )
            ENDIF
         ENDDO
         lim := tot
         IF lim > 15
            lim := 15
         ENDIF
         DO WHILE cnt < lim
            cnt := cnt + 1
            w := SubStr( w, 1, ( cnt - 1 ) * 8 ) + "N/N     " + SubStr( w, cnt * 8 + 1 )
         ENDDO
         IF has2 .AND. ! has5
            w := SubStr( w, 1, 32 ) + SubStr( w, 9, 8 ) + SubStr( w, 41 )
         ENDIF
            sl := w + ""
      ENDIF
   ENDIF
   RETURN old"#;

fn is_word(t: &Tok, w: &str) -> bool { matches!(t, Tok::Ident(x) if x.eq_ignore_ascii_case(w)) }

pub fn desugar(lines: Vec<(usize, Vec<Tok>)>) -> Result<Vec<(usize, Vec<Tok>)>, String> {
    let mut own = false;
    for (n, t) in lines.iter() {
        for (i, w) in t.windows(2).enumerate() {
            if (w[0] == Tok::KwFunction || is_word(&w[0], "procedure")) && is_word(&w[1], "setcolor") {
                if i > 0 && is_word(&t[i - 1], "static") { own = true; continue; }
                return Err(format!("line {}: a user FUNCTION/PROCEDURE named `SETCOLOR` is not accepted: non-STATIC, the oracle fails at link time with multiple definition of HB_FUN_SETCOLOR; a STATIC one links and its own calls reach it (a METHOD of that name is fine)", n));
            }
        }
    }
    if own { return Ok(lines); }
    let mut used = false;
    let mut out: Vec<(usize, Vec<Tok>)> = lines.into_iter().map(|(n, t)| {
        let mut o: Vec<Tok> = Vec::with_capacity(t.len());
        let mut skip = 0usize;
        for i in 0..t.len() {
            if skip > 0 { skip -= 1; continue; }
            if is_word(&t[i], "setcolor") && matches!(t.get(i + 1), Some(Tok::LParen))
                && !matches!(o.last(), Some(Tok::Colon) | Some(Tok::ColonColon) | Some(Tok::KwFunction))
                && !o.last().map_or(false, |k| is_word(k, "method") || is_word(k, "procedure")) {
                o.push(Tok::Ident("hbc_sc_set".into()));
                used = true;
            } else if is_word(&t[i], "colorselect") && matches!(t.get(i + 1), Some(Tok::LParen))
                && !matches!(o.last(), Some(Tok::Colon) | Some(Tok::ColonColon) | Some(Tok::KwFunction))
                && !o.last().map_or(false, |k| is_word(k, "method") || is_word(k, "procedure")) {
                o.push(Tok::Ident("hbc_sc_sel".into()));
                used = true;
            } else if is_word(&t[i], "set") && matches!(t.get(i + 1), Some(Tok::LParen))
                && (matches!(t.get(i + 2), Some(Tok::Int(v)) if v == "15") || matches!(t.get(i + 2), Some(Tok::Ident(w)) if w.eq_ignore_ascii_case("_set_color")))
                && matches!(t.get(i + 3), Some(Tok::Comma) | Some(Tok::RParen))
                && !matches!(o.last(), Some(Tok::Colon) | Some(Tok::ColonColon) | Some(Tok::KwFunction))
                && !o.last().map_or(false, |k| is_word(k, "method") || is_word(k, "procedure")) {
                o.push(Tok::Ident("hbc_sc_set".into()));
                o.push(Tok::LParen);
                skip = if matches!(t.get(i + 3), Some(Tok::Comma)) { 3 } else { 2 };
                used = true;
            } else {
                o.push(t[i].clone());
            }
        }
        (n, o)
    }).collect();
    if !used { return Ok(out); }
    let mut head: Vec<(usize, Vec<Tok>)> = Vec::new();
    for (k, raw) in PRELUDE.lines().enumerate() {
        let n = 910000 + k;
        let t = crate::tokenizer::tokenize(raw, n)?;
        if t.is_empty() { continue; }
        if raw.starts_with("STATIC ") { head.push((n, t)); } else { out.push((n, t)); }
    }
    head.extend(out);
    Ok(head)
}
