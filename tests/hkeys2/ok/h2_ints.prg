PROCEDURE Main()
   LOCAL h := {=>}, k, i
   h[5] := 1
   h[-3] := 2
   h[0] := 3
   h[9223372036854775807] := 4
   h[-9223372036854775807] := 5
   k := hb_HKeys(h)
   FOR i := 1 TO Len(k)
      ? i, ValType(k[i]), k[i]
   NEXT
RETURN
