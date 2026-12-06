PROCEDURE Main()
   LOCAL hStock := { "tornillo" => 120, "tuerca" => 45, "arandela" => 300, "clavo" => 0 }
   LOCAL aK := hb_HKeys( hStock ), k, nTot := 0, nChars := 0
   FOR EACH k IN aK
      nTot := nTot + hStock[ k ]
      nChars := nChars + Len( k )
   NEXT
   OutStd( hb_ntos( nTot ) + " " + hb_ntos( nChars ) + hb_eol() )
   RETURN
