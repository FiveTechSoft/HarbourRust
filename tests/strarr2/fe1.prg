PROCEDURE Main()
   LOCAL aF := { "naranja", "uva", "", "melon", "ciruela" }, f, nL := 0, nV := 0
   FOR EACH f IN aF
      nL := nL + Len( f )
      IF Empty( f )
         nV := nV + 1
      ENDIF
   NEXT
   OutStd( hb_ntos( nL ) + " " + hb_ntos( nV ) + hb_eol() )
   RETURN
