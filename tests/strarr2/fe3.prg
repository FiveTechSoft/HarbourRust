PROCEDURE Main()
   LOCAL aM := { "alfa", "beta", "gamma" }, m, nC := 0
   FOR EACH m IN aM
      ? m + "|", Len( m )
      nC := nC + 1
      IF m == "beta"
         LOOP
      ENDIF
      ?? "ok"
   NEXT
   ? nC
   RETURN
