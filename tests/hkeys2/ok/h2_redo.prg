PROCEDURE Main()
   LOCAL h := {=>}, k, n
   h["a"] := 1
   h[42] := 2
   h["b"] := 3
   k := hb_HKeys(h)
   ? Len(k), k[1], k[2], k[3]
   hb_HDel(h, "a")
   h[8] := 4
   k := hb_HKeys(h)
   ? Len(k), k[1], k[2], k[3]
   FOR n := 1 TO 3
      k := hb_HKeys(h)
      ? n, Len(k), ValType(k[3]), k[3]
      IF n == 1; h[100] := n; ENDIF
   NEXT
RETURN
