PROCEDURE Main()
   LOCAL hE := { "ana" => 31, "luis" => 27, "eva" => 45 }, v, nSum := 0
   FOR EACH v IN hE
      nSum := nSum + v
   NEXT
   OutStd( hb_ntos( nSum ) + hb_eol() )
   RETURN
