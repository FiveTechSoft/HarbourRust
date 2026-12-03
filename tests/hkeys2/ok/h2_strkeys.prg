PROCEDURE Main()
   LOCAL h := {=>}, k, i
   h["0000000000000007"] := 1
   h[7] := 2
   h["x"] := 3
   k := hb_HKeys(h)
   FOR i := 1 TO Len(k)
      ? i, ValType(k[i]), k[i]
   NEXT
   ? k[2] + 1
RETURN
