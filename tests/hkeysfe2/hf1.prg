PROCEDURE Main()
   LOCAL hQ := { "pan" => 2, "leche" => 6, "huevo" => 12 }, k, nU := 0, nL := 0
   FOR EACH k IN hb_HKeys( hQ )
      nU := nU + hQ[ k ]
      nL := nL + Len( k )
   NEXT
   OutStd( hb_ntos( nU ) + "/" + hb_ntos( nL ) + hb_eol() )
   RETURN
