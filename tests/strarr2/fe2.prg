PROCEDURE Main()
   LOCAL aT := { "t7", "t14", "t700", "t28", "t350", "t70000", "t84" }, t, nA := 0, nH := 0
   FOR EACH t IN aT
      nA := nA + Asc( t ) + Len( t )
      IF t == "t700"
         nH := nH + 1
      ENDIF
      IF Len( t ) > 5
         EXIT
      ENDIF
   NEXT
   OutStd( hb_ntos( nA ) + " " + hb_ntos( nH ) + hb_eol() )
   RETURN
