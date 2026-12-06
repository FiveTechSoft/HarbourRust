PROCEDURE Main()
   LOCAL aW := {}, i := 0, nL := 0
   DO WHILE i < 6
      i := i + 1
      IF i % 2 == 0
         AAdd( aW, Replicate( "p", i ) )
      ELSE
         AAdd( aW, "s" + hb_ntos( i ) )
      ENDIF
   ENDDO
   FOR i := 1 TO Len( aW )
      nL := nL * 10 + Len( aW[ i ] )
   NEXT
   OutStd( hb_ntos( nL ) + " " + aW[ 2 ] + " " + aW[ 5 ] + hb_eol() )
   RETURN
