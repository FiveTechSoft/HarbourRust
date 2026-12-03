PROCEDURE Main()
   LOCAL h := {=>}, k
   h["a"] := 1
   ? ValType(k)
   k := hb_HKeys(h)
   ? ValType(k), Len(k)
RETURN
