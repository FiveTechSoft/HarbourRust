PROCEDURE Main()
   LOCAL h := {=>}, k, v, n, i
   h["x"] := 1
   h["y"] := 2
   FOR n := 1 TO 3
      k := hb_HKeys(h)
      v := hb_HValues(h)
      ? "round", n, Len(k), Len(v), k[Len(k)], v[Len(v)]
      h["k" + hb_NToS(n)] := n * 10
   NEXT
   IF Len(h) > 3
      k := hb_HKeys(h)
      ? "branch", Len(k)
   ENDIF
   i := 1
   DO WHILE i <= 2
      v := hb_HValues(h)
      ? "loop", i, v[2]
      i++
   ENDDO
RETURN
