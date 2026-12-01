#pragma -w0
#pragma -w1
#pragma -w2
#pragma -w3
#pragma WARNINGLEVEL=0
#pragma WARNINGLEVEL=1
#pragma WARNINGLEVEL=2
#pragma WARNINGLEVEL=3
#pragma EXITSEVERITY=0
#pragma TEXTHIDDEN=0
#pragma EXITSEVERITY=1
#pragma TEXTHIDDEN=1
#pragma EXITSEVERITY=2
#pragma TEXTHIDDEN=2
#pragma EXITSEVERITY=3
#pragma TEXTHIDDEN=3
#pragma EXITSEVERITY=4
#pragma TEXTHIDDEN=4
#pragma EXITSEVERITY=5
#pragma TEXTHIDDEN=5
#pragma EXITSEVERITY=6
#pragma TEXTHIDDEN=6
#pragma EXITSEVERITY=7
#pragma TEXTHIDDEN=7
#pragma EXITSEVERITY=8
#pragma TEXTHIDDEN=8
#pragma EXITSEVERITY=9
#pragma TEXTHIDDEN=9
#pragma EXITSEVERITY=10
#pragma TEXTHIDDEN=10
#pragma RECURSELEVEL=1
#pragma RECURSELEVEL=2
#pragma RECURSELEVEL=5
#pragma RECURSELEVEL=9
#pragma RECURSELEVEL=10
#pragma RECURSELEVEL=100
#pragma RECURSELEVEL=1000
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
