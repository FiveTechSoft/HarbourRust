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

const PRELUDE: &str = r#"STATIC hbc_sc_1 := "W/N"
STATIC hbc_sc_2 := "N/W"
STATIC hbc_sc_3 := "N/N"
STATIC hbc_sc_4 := "N/N"
STATIC hbc_sc_5 := "N/W"
FUNCTION hbc_sc_fail( m )
   OutErr( "hbc SetColor: " + m + Chr( 10 ) )
   QUIT
   RETURN NIL
FUNCTION hbc_sc_nm( s )
   IF Len( s ) == 0
      RETURN "N"
   ENDIF
   IF s == "RB"
      RETURN "BR"
   ENDIF
   IF s == "GB"
      RETURN "BG"
   ENDIF
   IF s == "RG"
      RETURN "GR"
   ENDIF
   IF s $ "N B G BG R BR GR W"
      IF Len( s ) < 3
         RETURN s + ""
      ENDIF
   ENDIF
   hbc_sc_fail( "a colour name outside N B G BG R BR GR W (RB GB RG accepted) in a colour string is not modelled" )
   RETURN ""
FUNCTION hbc_sc_ent( e )
   LOCAL i := 0, c := "", fg := "", bg := "", sl := 0, pl := 0, st := 0, seal := 0
   IF Len( e ) == 0
      RETURN ""
   ENDIF
   FOR i := 1 TO Len( e )
      c := SubStr( e, i, 1 )
      IF c == "/"
         sl := sl + 1
         seal := 0
         IF sl > 1
            hbc_sc_fail( "a colour entry with more than one slash is not modelled" )
         ENDIF
      ELSEIF c == "+"
         pl := 1
         IF sl == 0 .AND. Len( fg ) > 0
            seal := 1
         ENDIF
         IF sl == 1 .AND. Len( bg ) > 0
            seal := 1
         ENDIF
      ELSEIF c == "*"
         st := 1
         IF sl == 0 .AND. Len( fg ) > 0
            seal := 1
         ENDIF
         IF sl == 1 .AND. Len( bg ) > 0
            seal := 1
         ENDIF
      ELSEIF c $ "NBGRW"
         IF seal == 1
            hbc_sc_fail( "letters split by + or * in a colour entry are not modelled" )
         ENDIF
         IF sl == 0
            fg := fg + c
         ELSE
            bg := bg + c
         ENDIF
      ELSE
         hbc_sc_fail( "a character other than N B G R W / + * , or a space in a colour string is not modelled" )
      ENDIF
   NEXT
   fg := hbc_sc_nm( fg ) + ""
   bg := hbc_sc_nm( bg ) + ""
   IF pl == 1
      fg := fg + "+"
   ENDIF
   IF st == 1
      bg := bg + "*"
   ENDIF
   RETURN fg + "/" + bg
FUNCTION hbc_sc_get()
   RETURN hbc_sc_1 + "," + hbc_sc_2 + "," + hbc_sc_3 + "," + hbc_sc_4 + "," + hbc_sc_5
FUNCTION hbc_sc_set( a )
   LOCAL old := "", o2 := "", e1 := "", e2 := "", e3 := "", e4 := "", e5 := "", i := 0, k := 1, c := "", r := ""
   IF ValType( a ) != "C"
      RETURN hbc_sc_get()
   ENDIF
   IF Len( a ) == 0
      o2 := hbc_sc_get() + ""
      hbc_sc_1 := "W/N"
      hbc_sc_2 := "N/W"
      hbc_sc_3 := "N/N"
      hbc_sc_4 := "N/N"
      hbc_sc_5 := "N/W"
      RETURN o2
   ENDIF
   old := hbc_sc_get() + ""
   FOR i := 1 TO Len( a )
      c := Upper( SubStr( a, i, 1 ) )
      IF c == ","
         k := k + 1
         IF k > 5
            hbc_sc_fail( "a colour string with more than five entries is not modelled" )
         ENDIF
      ELSEIF c != " "
         IF k == 1
            e1 := e1 + c
         ELSEIF k == 2
            e2 := e2 + c
         ELSEIF k == 3
            e3 := e3 + c
         ELSEIF k == 4
            e4 := e4 + c
         ELSE
            e5 := e5 + c
         ENDIF
      ENDIF
   NEXT
   e1 := hbc_sc_ent( e1 ) + ""
   e2 := hbc_sc_ent( e2 ) + ""
   e3 := hbc_sc_ent( e3 ) + ""
   e4 := hbc_sc_ent( e4 ) + ""
   e5 := hbc_sc_ent( e5 ) + ""
   IF Len( e1 ) > 0
      hbc_sc_1 := e1 + ""
   ENDIF
   IF Len( e2 ) > 0
      hbc_sc_2 := e2 + ""
   ENDIF
   IF Len( e3 ) > 0
      hbc_sc_3 := e3 + ""
   ENDIF
   IF Len( e4 ) > 0
      hbc_sc_4 := e4 + ""
   ENDIF
   IF Len( e5 ) > 0
      hbc_sc_5 := e5 + ""
   ELSEIF Len( e2 ) > 0
      hbc_sc_5 := e2 + ""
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
        for i in 0..t.len() {
            if is_word(&t[i], "setcolor") && matches!(t.get(i + 1), Some(Tok::LParen))
                && !matches!(o.last(), Some(Tok::Colon) | Some(Tok::ColonColon) | Some(Tok::KwFunction))
                && !o.last().map_or(false, |k| is_word(k, "method") || is_word(k, "procedure")) {
                o.push(Tok::Ident("hbc_sc_set".into()));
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
        let t = crate::tokenize(raw, n)?;
        if t.is_empty() { continue; }
        if raw.starts_with("STATIC ") { head.push((n, t)); } else { out.push((n, t)); }
    }
    head.extend(out);
    Ok(head)
}
