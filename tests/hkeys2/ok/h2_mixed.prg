PROCEDURE Main()
   LOCAL h := {=>}, k, v
   h["s1"] := 10
   h[7] := 20
   h["s2"] := 30
   h[3] := 40
   k := hb_HKeys(h)
   v := hb_HValues(h)
   ? Len(k), ValType(k[1]), k[1], ValType(k[2]), k[2], ValType(k[3]), k[3], ValType(k[4]), k[4]
   ? v[1], v[2], v[3], v[4]
RETURN
