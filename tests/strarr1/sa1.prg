PROCEDURE Main()
   LOCAL aNom := { "rio", "montana", "", "valle" }, i, nTot := 0
   FOR i := 1 TO Len( aNom )
      nTot := nTot + Len( aNom[ i ] )
   NEXT
   OutStd( hb_ntos( nTot ) + " " + hb_ntos( Len( aNom[ 2 ] ) ) + " " + hb_ntos( Len( aNom[ 3 ] ) ) + hb_eol() )
   RETURN
