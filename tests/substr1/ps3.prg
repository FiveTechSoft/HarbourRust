FUNCTION Cut( cS, nPos )
   RETURN SubStr( cS, nPos + 1, 4 )
PROCEDURE Main()
   LOCAL cT := "0123456789abcdef", i, cAcc := ""
   FOR i := 0 TO 5
      cAcc := cAcc + Cut( cT, i * 2 ) + "|"
   NEXT
   cT := SubStr( cT, 3, 6 )
   OutStd( cAcc + cT + hb_eol() )
   RETURN
