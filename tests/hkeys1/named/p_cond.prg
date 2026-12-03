PROCEDURE Main()
   LOCAL h := {=>}, k
   h["a"] := 1
   IF Len(h) > 5
      k := hb_HKeys(h)
   ENDIF
   ? ValType(k)
RETURN
