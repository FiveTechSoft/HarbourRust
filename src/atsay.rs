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
STATIC hbc_at_gen := 0
STATIC hbc_at_ovr := 0
STATIC hbc_at_rr := 0
STATIC hbc_at_rc := 0
STATIC hbc_at_adc := 0
STATIC hbc_at_frc := 0
STATIC hbc_at_sil := 0
STATIC hbc_at_wrp := 0
STATIC hbc_at_scr := 0
STATIC hbc_at_pw := 0
STATIC hbc_at_nc := 0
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
FUNCTION hbc_at_fml( v )
   hbc_at_nc := 1
   RETURN v + ""
FUNCTION hbc_at_fm( v )
   LOCAL t := ValType( v )
   IF t == "U"
      RETURN "NIL"
   ENDIF
   IF t == "N"
      hbc_at_nc := 1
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
   FOR i := 1 TO n
      OutStd( Chr( 10 ) )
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
      hbc_at_lcol := 79
   ENDIF
   DO WHILE Len( s ) > 0
      room := 80 - hbc_at_lcol
      kk := room
      IF Len( s ) < room
         kk := Len( s )
      ENDIF
      rest := s + ""
      IF hbc_at_lcol + kk >= 80
         hbc_at_wrp := 1
      ENDIF
      hbc_at_put( hbc_at_lrow, hbc_at_lcol, Left( s, room ) )
      hbc_at_wrp := 0
      s := SubStr( rest, room + 1 )
      hbc_at_lcol := hbc_at_lcol + kk
      IF hbc_at_lcol >= 80
         IF hbc_at_lrow == 23 .AND. hbc_at_orow > 0
            hbc_at_orow := hbc_at_orow - 1
         ENDIF
         hbc_at_adv()
         hbc_at_lcol := 0
      ENDIF
   ENDDO
   RETURN NIL
FUNCTION hbc_at_put( r, c, s )
   LOCAL line, k, chg, nbo, old := "", tl := "", rs := "", rl := ""
   IF r < 0 .OR. r > 23 .OR. c < 0
      hbc_at_fail( "row outside 0..23 or negative column is not modelled" )
   ENDIF
   IF c >= 80
      RETURN NIL
   ENDIF
   s := Left( s, 80 - c )
   k := Len( s )
   rs := s + ""
   IF k > 0 .AND. Right( rs, 1 ) == " "
      rs := RTrim( rs )
   ENDIF
   chg := .T.
   nbo := .F.
   IF k > 0
      line := hbc_at_buf[ r + 1 ]
      nbo := Len( RTrim( line + "" ) ) > 0
      IF Len( line ) < c
         line := line + Space( c - Len( line ) )
      ENDIF
      IF hbc_at_frc == 0 .AND. ( nbo .OR. Len( rs ) == 0 )
         chg := .NOT. ( RTrim( SubStr( line + "", Int( c ) + 1, Int( k ) ) ) == rs )
      ENDIF
      IF hbc_at_frc == 1 .OR. ( hbc_at_wrp == 1 .AND. .NOT. nbo .AND. Len( rs ) == 0 )
         chg := .T.
      ENDIF
      IF r == hbc_at_orow .AND. c < hbc_at_ocol
         old := line + Space( Max( 0, hbc_at_ocol - Len( line ) ) )
      ENDIF
      line := Left( line, c ) + s + SubStr( line, c + k + 1 )
      hbc_at_buf[ r + 1 ] := line
   ENDIF
   IF hbc_at_sil == 1
      RETURN NIL
   ENDIF
   IF k > 0 .AND. .NOT. chg
      RETURN NIL
   ENDIF
   IF k > 0 .AND. ( nbo .OR. hbc_at_wrp == 0 ) .AND. Len( rs ) == 0 .AND. Len( RTrim( hbc_at_buf[ r + 1 ] + "" ) ) == 0
      RETURN NIL
   ENDIF
   IF r == hbc_at_orow .AND. c >= hbc_at_ocol
      IF Len( rs ) > 0
         OutStd( Space( c - hbc_at_ocol ) )
         OutStd( rs )
         hbc_at_ocol := c + Len( rs )
      ENDIF
   ELSEIF r == hbc_at_orow .AND. k == 0
      RETURN NIL
   ELSEIF r == hbc_at_orow .AND. c < hbc_at_ocol .AND. k > hbc_at_ocol - c .AND. SubStr( old, c + 1, hbc_at_ocol - c ) == Left( s, hbc_at_ocol - c ) .AND. Len( RTrim( SubStr( s, hbc_at_ocol - c + 1 ) ) ) > 0
      tl := RTrim( SubStr( s, hbc_at_ocol - c + 1 ) )
      OutStd( tl )
      hbc_at_ocol := hbc_at_ocol + Len( tl )
   ELSE
      IF r > hbc_at_orow
         IF hbc_at_wrp == 1 .AND. r == 23 .AND. hbc_at_orow == 0
            hbc_at_nl( r - hbc_at_orow - 1 )
         ELSE
            hbc_at_nl( r - hbc_at_orow )
         ENDIF
      ELSE
         hbc_at_nl( 1 )
      ENDIF
      rl := RTrim( hbc_at_buf[ r + 1 ] + "" )
      OutStd( rl )
      hbc_at_adc := 0
      hbc_at_orow := r
      hbc_at_ocol := Len( rl )
   ENDIF
   RETURN NIL
FUNCTION hbc_at_say( r, c, s )
   hbc_at_chk( s + "" )
   hbc_at_say2( r, c, s )
   RETURN NIL
FUNCTION hbc_at_say2( r, c, s )
   LOCAL k := Len( s )
   hbc_at_pw := 0
   hbc_at_ovr := 0
   hbc_at_put( r, c, s )
   hbc_at_lrow := r
   hbc_at_lcol := c + k
   IF hbc_at_lcol > 80
      hbc_at_lcol := 80
   ENDIF
   RETURN NIL
FUNCTION hbc_at_pre( r, c )
   hbc_at_pw := 0
   IF r < 0 .OR. r > 23 .OR. c < 0
      hbc_at_fail( "row outside 0..23 or negative column is not modelled" )
   ENDIF
   hbc_at_gen := hbc_at_gen + 1
   IF c > 79
      RETURN hbc_at_gen * 100000 + Int( r ) * 1000 + Int( Min( c, 999 ) ) + 1
   ENDIF
   hbc_at_ovr := 0
   hbc_at_lrow := Int( r )
   hbc_at_lcol := Int( c )
   RETURN hbc_at_gen * 100000 + Int( r ) * 1000 + Int( c ) + 1
FUNCTION hbc_at_sayp( pk, s )
   LOCAL rr := 0, cc := 0, gg := 0, mv := 0, nc := hbc_at_nc
   hbc_at_nc := 0
   IF nc == 0
      hbc_at_chk( s + "" )
   ENDIF
   gg := Int( Int( pk ) / 100000 )
   rr := Int( ( Int( pk ) - gg * 100000 - 1 ) / 1000 )
   cc := Int( pk ) - gg * 100000 - 1 - rr * 1000
   IF cc > 79 .AND. gg == hbc_at_gen
      hbc_at_say2( rr, cc, s + "" )
      RETURN NIL
   ENDIF
   IF cc > 79 .OR. hbc_at_lrow != rr .OR. hbc_at_lcol != cc
      IF hbc_at_lcol >= 80
         RETURN NIL
      ENDIF
      hbc_at_say2( hbc_at_lrow, hbc_at_lcol, s + "" )
      RETURN NIL
   ENDIF
   hbc_at_say2( rr, cc, s + "" )
   RETURN NIL
FUNCTION hbc_at_prow()
   RETURN 0
FUNCTION hbc_at_pcol()
   RETURN 0
FUNCTION hbc_at_devout( v )
   LOCAL s := hbc_at_fm( v )
   hbc_at_nc := 0
   IF hbc_at_lcol >= 80
      hbc_at_chk( s + "" )
      RETURN NIL
   ENDIF
   hbc_at_say( hbc_at_lrow, hbc_at_lcol, s )
   RETURN NIL
FUNCTION hbc_at_dispoutat( r, c, v )
   LOCAL s := hbc_at_fm( v )
   hbc_at_nc := 0
   hbc_at_say( r, c, s )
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
      hbc_at_pw := 0
      hbc_at_wr( s )
   ELSE
      IF hbc_at_pw == 1 .AND. hbc_at_lrow == 23 .AND. Len( s ) == 0
         hbc_at_scr := 1
      ENDIF
      hbc_at_pw := 0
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
         IF k == 80 .AND. hbc_at_lrow == 23 .AND. hbc_at_orow == 0
            n := n - 1
         ENDIF
      ELSEIF k == 0
         n := 0
      ELSE
         n := 1
      ENDIF
      IF hbc_at_adc > n .AND. k > 0
         n := hbc_at_adc
      ENDIF
      n := n + hbc_at_scr
      hbc_at_scr := 0
      hbc_at_nl( n )
      IF k > 0
         OutStd( line )
         hbc_at_ocol := Len( line )
      ELSEIF n > 0
         hbc_at_ocol := 0
      ENDIF
      hbc_at_adc := 0
      hbc_at_orow := hbc_at_lrow
      hbc_at_lcol := k
      IF hbc_at_lcol >= 80
         IF hbc_at_lrow == 23 .AND. hbc_at_orow > 0
            hbc_at_orow := hbc_at_orow - 1
         ENDIF
         hbc_at_adv()
         hbc_at_lcol := 0
         IF hbc_at_lrow == 23
            hbc_at_pw := 1
         ENDIF
      ENDIF
      hbc_at_wr( rest )
   ENDIF
   RETURN NIL
FUNCTION hbc_at_same( r, c, s )
   LOCAL line := hbc_at_buf[ Int( r ) + 1 ] + "", ss := s + "", n := Len( ss ), cc := Int( c )
   IF cc + n > 80
      RETURN .F.
   ENDIF
   IF Len( line ) < cc + n
      RETURN .F.
   ENDIF
   RETURN SubStr( line, cc + 1, n ) == ss
FUNCTION hbc_at_brow( kind, l, r, ch, fl )
   LOCAL a := "", m := "", z := "", n, rb := Min( r, 79 )
   n := Int( rb - l + 1 )
   IF n <= 0
      RETURN ""
   ENDIF
   IF kind == 4
      m := m + SubStr( ch, 2, 1 )
      RETURN Replicate( m + "", Int( n ) )
   ENDIF
   IF kind == 2
      a := a + SubStr( ch, 8, 1 )
      m := m + fl
      z := z + SubStr( ch, 4, 1 )
   ELSEIF kind == 1
      a := a + SubStr( ch, 1, 1 )
      m := m + SubStr( ch, 2, 1 )
      z := z + SubStr( ch, 3, 1 )
   ELSE
      a := a + SubStr( ch, 7, 1 )
      m := m + SubStr( ch, 6, 1 )
      z := z + SubStr( ch, 5, 1 )
   ENDIF
   IF n == 1
      RETURN a + ""
   ENDIF
   IF r <= rb
      RETURN a + "" + Replicate( m + "", Int( n - 2 ) ) + z
   ENDIF
   RETURN a + "" + Replicate( m + "", Int( n - 1 ) )
FUNCTION hbc_at_bput( r, c, s )
   IF hbc_at_same( Int( r ), Int( c ), s + "" )
      RETURN NIL
   ENDIF
   hbc_at_put( Int( r ), Int( c ), s + "" )
   RETURN NIL
FUNCTION hbc_at_bpair( r, cl, sl, cr, sr )
   LOCAL chl, chr
   IF cr >= 80
      hbc_at_bput( r, cl, sl + "" )
      RETURN NIL
   ENDIF
   chl := .NOT. hbc_at_same( Int( r ), Int( cl ), sl + "" )
   chr := .NOT. hbc_at_same( Int( r ), Int( cr ), sr + "" )
   IF chr
      hbc_at_sil := 1
      hbc_at_put( Int( r ), Int( cr ), sr + "" )
      hbc_at_sil := 0
   ENDIF
   IF chl
      hbc_at_put( Int( r ), Int( cl ), sl + "" )
      IF chr .AND. .NOT. ( hbc_at_orow == r .AND. hbc_at_ocol > cr )
         hbc_at_frc := 1
         hbc_at_put( Int( r ), Int( cr ), sr + "" )
         hbc_at_frc := 0
      ENDIF
   ELSEIF chr
      hbc_at_frc := 1
      hbc_at_put( Int( r ), Int( cr ), sr + "" )
      hbc_at_frc := 0
   ENDIF
   RETURN NIL
FUNCTION hbc_at_bxd( r1, c1, r2, c2, ch, fl, dr )
   LOCAL t, b, l, r, i, ir1, ic1, ir2, ic2
   hbc_at_ovr := 0
   IF r1 < 0 .OR. c1 < 0 .OR. r2 < 0 .OR. c2 < 0
      hbc_at_fail( "@ TO / @ BOX with a negative coordinate is not modelled" )
   ENDIF
   IF r1 >= 23
      hbc_at_fail( "@ TO / @ BOX with a first row of 23 or more leaves the cursor past the last screen row and the oracle scrolls; not modelled" )
   ENDIF
   ir1 := Int( r1 )
   ic1 := Int( c1 )
   ir2 := Int( r2 )
   ic2 := Int( c2 )
   t := Int( Min( ir1, ir2 ) )
   b := Int( Max( ir1, ir2 ) )
   l := Int( Min( ic1, ic2 ) )
   r := Int( Max( ic1, ic2 ) )
   IF dr == 1
      IF t == b .AND. l == r
         IF t <= 23
            hbc_at_bput( Int( t ), Int( l ), SubStr( ch, 2, 1 ) + "" )
         ENDIF
      ELSEIF t == b
         IF t <= 23
            hbc_at_bput( Int( t ), Int( l ), hbc_at_brow( 4, Int( l ), Int( r ), ch + "", fl + "" ) )
         ENDIF
      ELSEIF l == r
         i := t
         DO WHILE i <= Min( b, 23 )
            hbc_at_bput( Int( i ), Int( l ), SubStr( ch, 4, 1 ) + "" )
            i := i + 1
         ENDDO
      ELSE
         hbc_at_bput( Int( t ), Int( l ), hbc_at_brow( 1, Int( l ), Int( r ), ch + "", fl + "" ) )
         i := t + 1
         DO WHILE i <= Min( b - 1, 23 )
            IF fl == ""
               hbc_at_bpair( Int( i ), Int( l ), SubStr( ch, 8, 1 ) + "", Int( r ), SubStr( ch, 4, 1 ) + "" )
            ELSE
               hbc_at_bput( Int( i ), Int( l ), hbc_at_brow( 2, Int( l ), Int( r ), ch + "", fl + "" ) )
            ENDIF
            i := i + 1
         ENDDO
         IF b <= 23
            hbc_at_bput( Int( b ), Int( l ), hbc_at_brow( 3, Int( l ), Int( r ), ch + "", fl + "" ) )
         ENDIF
      ENDIF
   ENDIF
   hbc_at_lrow := Int( ir1 ) + 1
   hbc_at_lcol := Int( Min( ic1 + 1, 80 ) )
   RETURN NIL
FUNCTION hbc_at_box( r1, c1, r2, c2, sty )
   LOCAL ch
   IF sty == 2
      ch := "" + Chr( 201 ) + Chr( 205 ) + Chr( 187 ) + Chr( 186 ) + Chr( 188 ) + Chr( 205 ) + Chr( 200 ) + Chr( 186 )
   ELSE
      ch := "" + Chr( 218 ) + Chr( 196 ) + Chr( 191 ) + Chr( 179 ) + Chr( 217 ) + Chr( 196 ) + Chr( 192 ) + Chr( 179 )
   ENDIF
   hbc_at_bxd( r1, c1, r2, c2, ch + "", "", 1 )
   RETURN NIL
FUNCTION hbc_at_boxstr( r1, c1, r2, c2, s )
   LOCAL ch := "", i, p, fl := "", dr := 1
   IF ValType( s ) != "C"
      hbc_at_fail( "@ BOX with a non-character BOX string is not modelled" )
   ENDIF
   IF Len( s ) == 0
      dr := 0
   ELSE
      FOR i := 1 TO 8
         p := Int( i )
         IF p > Len( s )
            p := Int( Len( s ) )
         ENDIF
         ch := ch + SubStr( s, Int( p ), 1 )
      NEXT
      IF Len( s ) >= 9
         fl := SubStr( s, 9, 1 )
      ENDIF
   ENDIF
   hbc_at_bxd( r1, c1, r2, c2, ch + "", fl + "", dr )
   RETURN NIL
FUNCTION hbc_at_emit( r )
   IF r > hbc_at_orow
      hbc_at_nl( r - hbc_at_orow )
   ELSE
      hbc_at_nl( 1 )
   ENDIF
   OutStd( hbc_at_buf[ r + 1 ] )
   hbc_at_adc := 0
   hbc_at_orow := r
   hbc_at_ocol := Len( hbc_at_buf[ r + 1 ] )
   RETURN NIL
FUNCTION hbc_at_clear( r1, c1, r2, c2 )
   LOCAL t, b, l, r, i, k, line, ir1, ic1, ir2, ic2, old
   hbc_at_ovr := 0
   IF r1 < 0 .OR. c1 < 0 .OR. r2 < 0 .OR. c2 < 0
      hbc_at_fail( "@ CLEAR TO with a negative coordinate is not modelled" )
   ENDIF
   IF r1 > 23
      hbc_at_fail( "@ CLEAR TO with a first row above 23 leaves the cursor off the screen; not modelled" )
   ENDIF
   ir1 := Int( r1 )
   ic1 := Int( c1 )
   ir2 := Int( r2 )
   ic2 := Int( c2 )
   t := Int( Min( ir1, ir2 ) )
   b := Int( Max( ir1, ir2 ) )
   l := Int( Min( ic1, ic2 ) )
   r := Int( Max( ic1, ic2 ) )
   i := Int( t )
   DO WHILE i <= Int( Min( b, 23 ) )
      line := hbc_at_buf[ i + 1 ]
      old := RTrim( line + "" )
      k := Int( l )
      DO WHILE k <= Int( Min( r, 79 ) )
         IF k < Len( line )
            line := Left( line, Int( k ) ) + " " + SubStr( line, Int( k ) + 2 )
         ENDIF
         k := k + 1
      ENDDO
      DO WHILE Len( line ) > 0 .AND. Right( line, 1 ) == " "
         line := Left( line, Len( line ) - 1 )
      ENDDO
      hbc_at_buf[ i + 1 ] := line
      IF .NOT. ( old == RTrim( line + "" ) ) .AND. Len( RTrim( line + "" ) ) > 0
         hbc_at_emit( Int( i ) )
      ENDIF
      i := i + 1
   ENDDO
   hbc_at_lrow := Int( ir1 )
   hbc_at_lcol := Int( Min( ic1, 80 ) )
   RETURN NIL
FUNCTION hbc_at_xf()
   LOCAL i := 1
   IF hbc_at_ovr == 0 .AND. hbc_at_lrow > hbc_at_orow
      DO WHILE i <= hbc_at_lrow - hbc_at_orow
         OutStd( Chr( 10 ) )
         i := i + 1
      ENDDO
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
    // A CLS that is the first statement of Main (only LOCAL declarations without a value before it, no INIT / EXIT PROCEDURE in the file) runs on the initial blank screen with the cursor at 0,0: it changes nothing and stays a no-op, so a program that mixes it with QOut / OutStd keeps compiling.
    let lone_cls = |t: &Vec<Tok>| t.len() == 1 && is_word(&t[0], "cls");
    let has_init = lines.iter().any(|(_, t)| matches!(t.first(), Some(x) if is_word(x, "init") || is_word(x, "exit") || *x == Tok::KwInit || *x == Tok::KwExit) && matches!(t.get(1), Some(y) if is_word(y, "procedure") || is_word(y, "function") || *y == Tok::KwFunction));
    let mut lead_cls: Vec<usize> = Vec::new();
    for (idx, (n, t)) in lines.iter().enumerate() {
        if !lone_cls(t) || has_init { continue; }
        let mut j = idx;
        while j > 0 {
            j -= 1;
            let pt = &lines[j].1;
            if lone_cls(pt) || (pt.first() == Some(&Tok::KwLocal) && !pt.iter().any(|x| *x == Tok::Assign)) { continue; }
            if pt.len() >= 2 && (pt[0] == Tok::KwFunction || is_word(&pt[0], "procedure") || is_word(&pt[0], "function")) && matches!(&pt[1], Tok::Ident(x) if x.eq_ignore_ascii_case("main")) { lead_cls.push(*n); }
            break;
        }
    }
    let uses_cls = lines.iter().any(|(n, t)| lone_cls(t) && !lead_cls.contains(n));
    let uses_at = lines.iter().any(|(_, t)| t.first() == Some(&Tok::At) && (lower_say(t).is_some() || !matches!(lower_box(0, t), Ok(None))));
    // A CLS (not first in Main) in a program whose only screen-related output is plain `?` / `??` / QOut / QQOut / OutStd / OutErr: such a program stays on the plain path (CLS a no-op, as before) when the oracle prints the same bytes, and is refused otherwise. Measured against the oracle (tests/wrap80c/README.md): after CLS the plain path is wrong exactly when the first `?`-form executed afterwards (OutStd / OutErr do not count) is a bare `?`, `? ""`, `QOut()`, `??` or QQOut(); when it is a `?` / QOut with text, everything after it is right (950 random programs, 0 wrong). So the check is: the CLS (one only, in Main and not inside a loop, no EXIT PROCEDURE in the file) must be followed, in text order (IF blocks branch by branch), by only OutStd / OutErr calls and call-free assignments / LOCALs until a `?` / QOut line whose first item is not empty and whose items call no user function; reaching the end of Main first is accepted when the file has no EXIT PROCEDURE.
    if uses_cls && !uses_fn && !uses_at {
        let verdict: Result<(), String> = (|| {
            let is_def = |t: &Vec<Tok>| -> Option<bool> {
                let k0 = if matches!(t.first(), Some(x) if is_word(x, "static") || is_word(x, "init") || is_word(x, "exit") || *x == Tok::KwInit || *x == Tok::KwExit) { 1 } else { 0 };
                match t.get(k0) { Some(x) if *x == Tok::KwFunction || *x == Tok::KwMethod || is_word(x, "procedure") || is_word(x, "method") || is_word(x, "function") => Some(k0 == 0 && matches!(t.get(1), Some(Tok::Ident(m)) if m.eq_ignore_ascii_case("main"))), _ => None }
            };
            const PURE: [&str; 51] = ["empty", "valtype", "type", "file", "inkey", "lastkey", "nextkey", "isalpha", "isdigit", "isupper", "islower", "day", "month", "year", "dow", "cmonth", "cdow", "hb_ticktime", "seconds", "time", "date", "dtoc", "dtos", "chr", "asc", "at", "round", "min", "max", "mod", "sqrt", "str", "left", "right", "substr", "upper", "lower", "len", "val", "replicate", "space", "alltrim", "ltrim", "rtrim", "trim", "transform", "padl", "padr", "padc", "int", "abs"];
            let has_call = |t: &[Tok]| -> bool { (0..t.len()).any(|i| matches!(&t[i], Tok::Ident(w) if t.get(i + 1) == Some(&Tok::LParen) && !(PURE.iter().any(|q| w.eq_ignore_ascii_case(q)) && !user_fn.iter().any(|u| u.eq_ignore_ascii_case(w))))) };
            let has_exit_proc = lines.iter().any(|(_, t)| matches!(t.first(), Some(x) if is_word(x, "exit") || *x == Tok::KwExit) && matches!(t.get(1), Some(y) if is_word(y, "procedure") || is_word(y, "function") || *y == Tok::KwFunction));
            let fail = |n: usize, why: &str| -> Result<(), String> {
                Err(format!("line {}: CLS (not the first statement of Main) in a program whose only output is plain `?` / `??` / QOut / QQOut / OutStd / OutErr: {}; the oracle homes the cursor at CLS, so the plain output may print a different number of newlines. Not modelled", n, why))
            };
            let mut in_main = false;
            let mut cls_at: Vec<(usize, usize)> = Vec::new();
            let mut main_loop = false;
            let mut loop_depth = 0i32;
            for (idx, (n, t)) in lines.iter().enumerate() {
                if let Some(m) = is_def(t) { in_main = m; continue; }
                if lone_cls(t) && !lead_cls.contains(n) {
                    if !in_main { return fail(*n, "the CLS is not in Main"); }
                    cls_at.push((idx, *n));
                }
                if in_main {
                    let f0 = t.first();
                    let opens = f0 == Some(&Tok::KwFor) || f0 == Some(&Tok::KwWhile) || (matches!(f0, Some(x) if is_word(x, "do")) && matches!(t.get(1), Some(y) if *y == Tok::KwWhile || is_word(y, "while")));
                    if opens { loop_depth += 1; }
                    if lone_cls(t) && !lead_cls.contains(n) && loop_depth > 0 { main_loop = true; }
                    let closes = f0 == Some(&Tok::KwNext) || f0 == Some(&Tok::KwEnddo) || matches!(f0, Some(x) if is_word(x, "next") || is_word(x, "enddo")) || (matches!(f0, Some(x) if is_word(x, "end")) && t.len() == 1);
                    if closes && loop_depth > 0 { loop_depth -= 1; }
                }
            }
            if main_loop { return fail(cls_at[0].1, "the CLS is inside a loop"); }
            // Bare output (`?`, `? ""`, `QOut()`) repeated in a loop before the CLS (measured: a loop of bare `?` before the CLS, then a text `?`, differs from the plain path); refused. A bare `?` outside a loop before the CLS was measured right (matrix r2).
            if let Some((ci, cn)) = cls_at.first() {
                let mut m = false;
                let mut ld = 0i32;
                for (idx, (_, t)) in lines.iter().enumerate().take(*ci) {
                    if let Some(d) = is_def(t) { m = d; ld = 0; continue; }
                    if !m { continue; }
                    let f0 = t.first();
                    if f0 == Some(&Tok::KwFor) || f0 == Some(&Tok::KwWhile) || (matches!(f0, Some(x) if is_word(x, "do")) && matches!(t.get(1), Some(y) if *y == Tok::KwWhile || is_word(y, "while"))) { ld += 1; }
                    if (f0 == Some(&Tok::KwNext) || f0 == Some(&Tok::KwEnddo) || (matches!(f0, Some(x) if is_word(x, "end")) && t.len() == 1)) && ld > 0 { ld -= 1; }
                    if ld == 0 { continue; }
                    let bare_q = t.first() == Some(&Tok::Question) && (t.len() == 1 || matches!(t.get(1), Some(Tok::Comma)) || matches!(t.get(1), Some(Tok::Str(e)) if e.is_empty()));
                    let bare_qout = matches!(t.first(), Some(x) if is_word(x, "qout")) && t.get(1) == Some(&Tok::LParen) && (t.get(2) == Some(&Tok::RParen) || t.get(2) == Some(&Tok::Comma) || matches!(t.get(2), Some(Tok::Str(e)) if e.is_empty()));
                    if (bare_q || bare_qout) && idx < *ci { return fail(*cn, "a bare `?` / QOut() inside a loop runs before it"); }
                }
            }
            if cls_at.len() > 1 { return fail(cls_at[1].1, "it has more than one such CLS"); }
            // Walks the statements after the CLS in text order. Outcome: Ok(true) every path from here has its first `?`-form as a `?` / QOut with text (or ends without printing); Ok(false) the walk reached `stop` (end of a branch) without deciding; Err the form is not provable. IF / ELSEIF / ELSE / ENDIF blocks are followed branch by branch (a missing ELSE is an empty branch); the condition may call only the pure builtins.
            struct Cx<'a> { lines: &'a Vec<(usize, Vec<Tok>)>, has_call: &'a dyn Fn(&[Tok]) -> bool, is_def: &'a dyn Fn(&Vec<Tok>) -> Option<bool>, has_exit_proc: bool }
            fn scan(cx: &Cx, mut k: usize) -> Result<(bool, usize), ()> {
                let lines = cx.lines;
                while k < lines.len() {
                    let t = &lines[k].1;
                    let w0 = t.first();
                    if w0 == Some(&Tok::KwReturn) && t.len() > 1 && (cx.has_call)(&t[1..]) { return Err(()); }
                    if (cx.is_def)(t).is_some() || w0 == Some(&Tok::KwReturn) { return if cx.has_exit_proc { Err(()) } else { Ok((true, k)) }; }
                    if matches!(w0, Some(Tok::KwElseif) | Some(Tok::KwElse) | Some(Tok::KwEndif)) { return Ok((false, k)); }
                    if t.len() == 1 && matches!(w0, Some(x) if is_word(x, "cls")) { k += 1; continue; }
                    if matches!(w0, Some(x) if is_word(x, "outstd") || is_word(x, "outerr")) && t.get(1) == Some(&Tok::LParen) { if (cx.has_call)(&t[2..]) { return Err(()); } k += 1; continue; }
                    if matches!(w0, Some(Tok::Ident(_))) && t.get(1) == Some(&Tok::Assign) && !(cx.has_call)(&t[2..]) { k += 1; continue; }
                    if w0 == Some(&Tok::KwLocal) && !(cx.has_call)(&t[1..]) { k += 1; continue; }
                    let text_q = (w0 == Some(&Tok::Question) && t.len() > 1 && !matches!(t.get(1), Some(Tok::Comma)) && !matches!(t.get(1), Some(Tok::Str(e)) if e.is_empty()) && !(cx.has_call)(&t[1..]))
                        || (matches!(w0, Some(x) if is_word(x, "qout")) && t.get(1) == Some(&Tok::LParen) && t.get(2) != Some(&Tok::RParen) && t.get(2) != Some(&Tok::Comma) && !matches!(t.get(2), Some(Tok::Str(e)) if e.is_empty()) && !(cx.has_call)(&t[2..]));
                    if text_q { return Ok((true, k)); }
                    if w0 == Some(&Tok::KwIf) {
                        if (cx.has_call)(&t[1..]) { return Err(()); }
                        let mut all_resolved = true;
                        let mut has_else = false;
                        let mut j = k + 1;
                        loop {
                            let (r, mut e) = scan(cx, j)?;
                            if !r { all_resolved = false; }
                            // A resolved branch stops at its deciding statement: skip to the end of the branch.
                            let mut depth = 0i32;
                            while e < lines.len() {
                                let f = lines[e].1.first();
                                if depth == 0 && matches!(f, Some(Tok::KwElseif) | Some(Tok::KwElse) | Some(Tok::KwEndif)) { break; }
                                if f == Some(&Tok::KwIf) { depth += 1; }
                                if f == Some(&Tok::KwEndif) { depth -= 1; }
                                e += 1;
                            }
                            if e >= lines.len() { return Err(()); }
                            let te = &lines[e].1;
                            match te.first() {
                                Some(Tok::KwEndif) => { k = e + 1; break; }
                                Some(Tok::KwElseif) => { if has_else || (cx.has_call)(&te[1..]) { return Err(()); } j = e + 1; }
                                Some(Tok::KwElse) => { if has_else { return Err(()); } has_else = true; j = e + 1; }
                                _ => return Err(()),
                            }
                        }
                        if !has_else { all_resolved = false; }
                        if all_resolved { return Ok((true, k)); }
                        continue;
                    }
                    return Err(());
                }
                Ok((true, k))
            }
            for (idx, n) in cls_at.iter() {
                let cx = Cx { lines: &lines, has_call: &has_call, is_def: &is_def, has_exit_proc };
                match scan(&cx, *idx + 1) {
                    Ok((true, _)) => {}
                    _ => return fail(*n, "the first `?` / QOut after it is not a plain statement with text, or code that may print runs before it"),
                }
            }
            Ok(())
        })();
        // Not provably harmless: refused on every target (the screen emulation exists on Linux only, and does not model QOut / OutStd).
        return match verdict { Ok(()) => Ok(lines), Err(e) => Err(e) };
    }
    let uses = uses_fn || uses_cls || uses_at;
    if !uses { return Ok(lines); }
    // A `?` / `??` line with more than one item over box damage makes the oracle repaint
    // the row once per QOut item (probes c1/c5): not modelled, a named rejection.
    let has_box_stmt = lines.iter().any(|(_, t)| t.first() == Some(&Tok::At) && matches!(lower_box(0, t), Ok(Some(_))));
    if has_box_stmt {
        for (n, t) in lines.iter() {
            if t.len() > 1 && matches!(t.first(), Some(Tok::Question) | Some(Tok::QuestionQ)) {
                let mut d = 0i32;
                let mut items = 1usize;
                for x in &t[1..] {
                    match x {
                        Tok::LParen | Tok::LBrace | Tok::LBracket => d += 1,
                        Tok::RParen | Tok::RBrace | Tok::RBracket => d -= 1,
                        Tok::Comma if d == 0 => items += 1,
                        _ => {}
                    }
                }
                if items > 1 {
                    return Err(format!("line {}: `?` / `??` with multiple items in a program with @ TO / @ BOX / @ CLEAR TO is not modelled (the oracle repaints a damaged row once per QOut item)", n));
                }
            }
        }
    }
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
        // CLS: the oracle clears the screen and homes the cursor (it writes no bytes); the same state change as @ 0,0 CLEAR TO 23,79.
        if toks.len() == 1 && is_word(&toks[0], "cls") && !lead_cls.contains(&n) {
            out.push((n, vec![Tok::Ident("hbc_at_clear".into()), Tok::LParen, Tok::Int("0".into()), Tok::Comma, Tok::Int("0".into()), Tok::Comma, Tok::Int("23".into()), Tok::Comma, Tok::Int("79".into()), Tok::RParen]));
            continue;
        }
        if toks.first() == Some(&Tok::At) {
            if let Some(low) = lower_say(&toks) {
                if let Some(m) = literal_range(&toks) {
                    return Err(format!("line {}: {} is outside the modelled screen (rows 0..23, columns >= 0); the oracle prints nothing for row 24 and no expectation exists beyond it", n, m));
                }
                if first == 0 { first = n; }
                out.push((n, low));
                continue;
            }
            match lower_box(n, &toks) {
                Ok(Some(low)) => {
                    if first == 0 { first = n; }
                    out.push((n, low));
                    continue;
                }
                Ok(None) => {}
                Err(e) => return Err(e),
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
        if first == 0 {
            return Err(format!("line {}: this output form is mixed with the screen emulation (the program uses SetPos / DevOut / DispOutAt / Row / Col, a box or a CLS that is not the first statement of Main, but no @ SAY) and is not in this increment: only `? items` and `?? items` (comma-separated, non-empty for ??) share the gtstd cursor with the emulation; QOut/QQOut/OutStd/OutErr calls, `?` inside a compound line and a bare `??` keep their rejection", m));
        }
        return Err(format!("line {}: this output form mixed with `@ r,c SAY` (first @ SAY at line {}) is not in this increment: only `? items` and `?? items` (comma-separated, non-empty for ??) share the gtstd cursor with @ SAY; QOut/QQOut/OutStd/OutErr calls, `?` inside a compound line and a bare `??` keep their rejection", m, first));
    }
    // Program exit: the oracle ends the open cursor row with one newline per row the cursor sits below the
    // output row (probes b8, e11, f1-f3). Main's RETURNs call the flush (an EXIT PROCEDURE is not usable here).
    if uses {
        let mut in_main = false;
        let mut o2: Vec<(usize, Vec<Tok>)> = Vec::with_capacity(out.len() + 4);
        let main_has_rv = |lines: &Vec<(usize, Vec<Tok>)>| -> bool {
            let mut inm = false; let mut any = false;
            for (_, t) in lines.iter() {
                let k0 = if matches!(t.first(), Some(x) if is_word(x, "static") || is_word(x, "init") || is_word(x, "exit") || *x == Tok::KwInit || *x == Tok::KwExit) { 1 } else { 0 };
                let def = match t.get(k0) { Some(x) => *x == Tok::KwFunction || *x == Tok::KwMethod || is_word(x, "procedure") || is_word(x, "method"), None => false };
                if def { inm = k0 == 0 && (is_word(&t[0], "function") | is_word(&t[0], "procedure") | (t[0] == Tok::KwFunction)) && matches!(t.get(1), Some(Tok::Ident(x)) if x.eq_ignore_ascii_case("main")); }
                if inm && t.first() == Some(&Tok::KwReturn) && t.len() > 1 { any = true; }
            }
            any
        };
        let need_rv = main_has_rv(&out);
        for (n, t) in out.into_iter() {
            // Any line that starts a callable (FUNCTION / PROCEDURE / METHOD, optionally STATIC / INIT / EXIT) ends the
            // previous body; only a plain `FUNCTION Main` / `PROCEDURE Main` starts Main's.
            let k0 = if matches!(t.first(), Some(x) if is_word(x, "static") || is_word(x, "init") || is_word(x, "exit") || *x == Tok::KwInit || *x == Tok::KwExit) { 1 } else { 0 };
            let def = match t.get(k0) { Some(x) => *x == Tok::KwFunction || *x == Tok::KwMethod || is_word(x, "procedure") || is_word(x, "method"), None => false };
            let mut add_rv = false;
            if def {
                in_main = k0 == 0 && is_word(&t[0], "function") | is_word(&t[0], "procedure") | (t[0] == Tok::KwFunction)
                    && matches!(t.get(1), Some(Tok::Ident(x)) if x.eq_ignore_ascii_case("main"));
                add_rv = in_main && need_rv;
            }
            let xf = |n: usize| (n, vec![Tok::Ident("hbc_at_xf".into()), Tok::LParen, Tok::RParen]);
            if in_main && t.first() == Some(&Tok::KwReturn) && t.len() == 1 {
                o2.push(xf(n));
            } else if in_main && t.first() == Some(&Tok::KwReturn) {
                // RETURN <expr> in Main: evaluate the expression into a static, flush, then return the value
                // (the flush must run after the expression, whose side effects may print).
                let mut asg = vec![Tok::Ident("hbc_at_rv".into()), Tok::Assign];
                asg.extend(t[1..].iter().cloned());
                o2.push((n, asg));
                o2.push(xf(n));
                o2.push((n, vec![Tok::KwReturn, Tok::Ident("hbc_at_rv".into())]));
                continue;
            } else if t.len() == 1 && is_word(&t[0], "quit") {
                o2.push(xf(n));
            } else if t.iter().skip(1).any(|x| is_word(x, "quit")) && !t.iter().any(|x| matches!(x, Tok::Str(_))) {
                return Err(format!("line {}: QUIT that is not a statement on its own line is not modelled in a program with @ SAY / @ BOX output (the exit newline flush needs a plain QUIT statement)", n));
            }
            o2.push((n, t));
            if add_rv { o2.push((n, vec![Tok::KwLocal, Tok::Ident("hbc_at_rv".into())])); }
        }
        out = o2;
    }
    // PUBLIC / PRIVATE / macro (&) in a program that also uses the gtstd screen emulation: the oracle accepts it
    // (probes m1, m4, k5), but the memvar/macro runtime and the emulation prelude do not combine yet. Named rejection
    // after the other desugar checks (so a more specific rejection of the same program is reported first), instead of the generic "Dyn string slices" error with a synthetic line number.
    for (n, t) in out.iter() {
        if matches!(t.first(), Some(Tok::KwPrivate) | Some(Tok::KwPublic)) || t.iter().any(|x| *x == Tok::Macro) {
            return Err(format!("line {}: PUBLIC / PRIVATE / macro (&) in a program that also uses @ SAY / @ TO / @ BOX / Row() / Col() is not modelled (the oracle accepts it; hbc cannot yet combine the memvar/macro runtime with the screen emulation; other limits of the program may also apply)", n));
        }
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
        let mut t = crate::tokenizer::tokenize(raw, n)?;
        if t.is_empty() { continue; }
        // The prelude's own Str( calls get the internal callee, so typing keeps their provenance.
        for i in 0..t.len().saturating_sub(1) {
            if matches!(&t[i], Tok::Ident(w) if w.eq_ignore_ascii_case("str")) && t[i + 1] == Tok::LParen {
                t[i] = Tok::Ident(crate::INTERNAL_STR_PRELUDE.to_string());
            }
        }
        if raw.starts_with("STATIC ") { head.push((n, t)); } else { out.push((n, t)); }
    }
    head.extend(out);
    let out = head;
    Ok(out)
}

// `@ r, c TO r2, c2 [DOUBLE] [COLOR "lit"]`, `@ r, c CLEAR TO r2, c2 [COLOR "lit"]` and
// `@ r, c, r2, c2 BOX s [COLOR "lit"]` on the gtstd console, lowered to the emulation
// prelude (tests/atsay5 probes). `@ .. TO .. BOX s` is the oracle's E0030 syntax error:
// a named rejection. Literal first-row >= 23 (the cursor lands past the last row and the
// oracle scrolls) and negative literal coordinates are named compile-time rejections.
fn lower_box(n: usize, t: &[Tok]) -> Result<Option<Vec<Tok>>, String> {
    let mut depth = 0i32;
    let mut commas: Vec<usize> = Vec::new();
    let (mut to_p, mut clear_p, mut box_p, mut double_p, mut color_p) = (None, None, None, None, None);
    for (i, x) in t.iter().enumerate().skip(1) {
        match x {
            Tok::LParen | Tok::LBrace | Tok::LBracket => depth += 1,
            Tok::RParen | Tok::RBrace | Tok::RBracket => depth -= 1,
            Tok::Comma if depth == 0 => commas.push(i),
            Tok::KwTo if depth == 0 && to_p.is_none() => to_p = Some(i),
            _ if depth == 0 && is_word(x, "clear") && clear_p.is_none() => clear_p = Some(i),
            _ if depth == 0 && is_word(x, "box") && box_p.is_none() => box_p = Some(i),
            _ if depth == 0 && is_word(x, "double") && double_p.is_none() => double_p = Some(i),
            _ if depth == 0 && is_word(x, "color") && color_p.is_none() => color_p = Some(i),
            _ => {}
        }
    }
    if box_p.is_some() && to_p.is_some() {
        return Err(format!("line {}: `@ ... TO ... BOX` is not accepted (the oracle stops with E0030 Syntax error at '@'); the BOX string form is `@ r, c, r2, c2 BOX s`", n));
    }
    let lit = |p: &[Tok]| -> Option<i64> { if let [Tok::Int(v)] = p { v.parse::<i64>().ok() } else { None } };
    let neg = |p: &[Tok]| matches!(p, [Tok::Minus, Tok::Int(_)]);
    let chk = |row: &[Tok], col: &[Tok], row2: &[Tok], col2: &[Tok], plus_one: bool| -> Result<(), String> {
        if neg(row) || neg(col) || neg(row2) || neg(col2) {
            return Err("a negative literal coordinate in @ TO / @ BOX / @ CLEAR TO is not modelled".into());
        }
        if let Some(v) = lit(row) {
            if (plus_one && v >= 23) || (!plus_one && v > 23) {
                return Err("a literal first row of 23 or more in @ TO / @ BOX leaves the cursor past the last screen row and the oracle scrolls; not modelled".into());
            }
        }
        Ok(())
    };
    let tail_ok = |tail: &[Tok], allow_double: bool| -> bool {
        let mut i = 0usize;
        if allow_double && i < tail.len() && is_word(&tail[i], "double") { i += 1; }
        if i < tail.len() && is_word(&tail[i], "color") {
            return i + 2 == tail.len() && matches!(tail[i + 1], Tok::Str(_));
        }
        i == tail.len()
    };
    let call = |fname: &str, parts: &[&[Tok]], extra: &[Tok]| -> Vec<Tok> {
        let mut o = vec![Tok::Ident(fname.into()), Tok::LParen];
        for (k, p) in parts.iter().enumerate() {
            if k > 0 { o.push(Tok::Comma); }
            o.extend_from_slice(p);
        }
        o.extend_from_slice(extra);
        o.push(Tok::RParen);
        o
    };
    if let Some(bp) = box_p {
        if commas.len() != 3 || commas[2] > bp { return Ok(None); }
        let (c0, c1, c2) = (commas[0], commas[1], commas[2]);
        let (row, col, row2, col2) = (&t[1..c0], &t[c0 + 1..c1], &t[c1 + 1..c2], &t[c2 + 1..bp]);
        let send = color_p.unwrap_or(t.len());
        let s = &t[bp + 1..send.min(t.len())];
        if row.is_empty() || col.is_empty() || row2.is_empty() || col2.is_empty() || s.is_empty() { return Ok(None); }
        if color_p.map_or(false, |cp| cp < bp) || !tail_ok(&t[send.min(t.len())..], false) { return Ok(None); }
        if let Err(m) = chk(row, col, row2, col2, true) { return Err(format!("line {}: {}", n, m)); }
        let mut extra = vec![Tok::Comma];
        extra.extend_from_slice(s);
        return Ok(Some(call("hbc_at_boxstr", &[row, col, row2, col2], &extra)));
    }
    if let Some(tp) = to_p {
        let is_clear = clear_p.is_some();
        if is_clear && clear_p != Some(tp.wrapping_sub(1)) { return Ok(None); }
        let cstart = if is_clear { clear_p.unwrap() } else { tp };
        if commas.len() != 2 || commas[0] > cstart || commas[1] < tp { return Ok(None); }
        let (c0, c1) = (commas[0], commas[1]);
        let send = [double_p, color_p].into_iter().flatten().min().unwrap_or(t.len());
        if send < c1 { return Ok(None); }
        let (row, col, row2, col2) = (&t[1..c0], &t[c0 + 1..cstart], &t[tp + 1..c1], &t[c1 + 1..send]);
        if row.is_empty() || col.is_empty() || row2.is_empty() || col2.is_empty() { return Ok(None); }
        if !tail_ok(&t[send..], !is_clear) { return Ok(None); }
        if let Err(m) = chk(row, col, row2, col2, !is_clear) { return Err(format!("line {}: {}", n, m)); }
        if is_clear {
            return Ok(Some(call("hbc_at_clear", &[row, col, row2, col2], &[])));
        }
        let sty = if double_p.is_some() { "2" } else { "1" };
        return Ok(Some(call("hbc_at_box", &[row, col, row2, col2], &[Tok::Comma, Tok::Int(sty.into())])));
    }
    Ok(None)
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
    let mut o = vec![Tok::Ident("hbc_at_sayp".into()), Tok::LParen, Tok::Ident("hbc_at_pre".into()), Tok::LParen];
    o.extend_from_slice(&t[1..c]);
    o.push(Tok::Comma);
    o.extend_from_slice(&t[c + 1..s]);
    o.push(Tok::RParen);
    o.push(Tok::Comma);
    // A literal string with no control character cannot fail the control-character check, and a numeric value formats to digits only: those skip the per-character scan.
    let lit_ok = pic.is_none() && expr_end == 1 && matches!(&tail[0], Tok::Str(l) if l.bytes().all(|b| b >= 32));
    o.push(Tok::Ident(if lit_ok { "hbc_at_fml" } else { "hbc_at_fm" }.into()));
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
