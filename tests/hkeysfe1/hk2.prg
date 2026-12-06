PROCEDURE Main()
   LOCAL hP := { "a" => 3, "bb" => 5, "ccc" => 7 }, aK, k, nW := 0, nBig := 0
   aK := hb_HKeys( hP )
   FOR EACH k IN aK
      nW := nW + hP[ k ] * Len( k )
      IF hP[ k ] > 4
         nBig := nBig + 1
      ENDIF
   NEXT
   ? hb_ntos( nW ), nBig
   RETURN
