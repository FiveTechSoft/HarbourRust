PROCEDURE Main() // Reusing a borrowed and owned source must copy each cell.
   LOCAL owned := Replicate("x", 2)
   LOCAL pooled := "borrowed"
   LOCAL items := { pooled, owned, owned, Chr(0) + "" }
   owned := "replacement"
   items[2] := "overwritten"
   ? items[1], items[2], items[3], Len(items[4]), owned
   RETURN
