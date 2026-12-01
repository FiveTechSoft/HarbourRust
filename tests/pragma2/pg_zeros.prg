#pragma EXITSEVERITY=0010
#pragma TEXTHIDDEN=007
#pragma RECURSELEVEL=0001
#pragma RECURSELEVEL=01000
#pragma WARNINGLEVEL=03
#pragma WARNINGLEVEL=00
#pragma EXITSEVERITY=00
STATIC s_n := 0
STATIC FUNCTION Side()
   s_n++
RETURN .T.

PROCEDURE Main()
   LOCAL c := "a\tb\\n"
   ? ProcName(), ProcLine()
   ? c, Len( c )
   IF .F. .AND. Side()
      ? "no"
   ENDIF
   IF .T. .OR. Side()
      ? "yes"
   ENDIF
   ? s_n
RETURN
