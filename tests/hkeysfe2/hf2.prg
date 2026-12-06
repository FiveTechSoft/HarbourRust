PROCEDURE Main()
   LOCAL hM := { "x" => 5, "yy" => 0, "zzz" => 9 }, k, nMax := 0, nZ := 0
   FOR EACH k IN hb_HKeys( hM )
      IF hM[ k ] > nMax
         nMax := hM[ k ]
      ENDIF
      IF hM[ k ] == 0
         nZ := nZ + Len( k )
      ENDIF
   NEXT
   ? hb_ntos( nMax ), nZ
   RETURN
