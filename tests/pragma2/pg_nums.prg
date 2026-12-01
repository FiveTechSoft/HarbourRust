#pragma EXITSEVERITY=10
#pragma TEXTHIDDEN=4
#pragma RECURSELEVEL=1000
#pragma WARNINGLEVEL=3
#pragma WARNINGLEVEL= 0
#pragma RECURSELEVEL=1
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
