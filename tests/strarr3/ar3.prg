PROCEDURE Main()
   LOCAL aW := Array( 20000 ), i, nT := 0
   FOR i := 1 TO 20000
      aW[ i ] := "w" + hb_ntos( i )
   NEXT
   FOR i := 1 TO 20000 STEP 3
      aW[ i ] := Left( aW[ i ], 3 )
   NEXT
   FOR i := 1 TO Len( aW )
      nT := nT + Len( aW[ i ] )
   NEXT
   OutStd( aW[ 1 ] + " " + aW[ 20000 ] + " " + hb_ntos( nT ) + hb_eol() )
   RETURN
