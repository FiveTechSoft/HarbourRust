#pragma -W1
#pragma -V-
#pragma -A-
#pragma -Z-
#pragma -w3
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
