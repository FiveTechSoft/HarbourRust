PROCEDURE Main()
   LOCAL n
   FOR n := 1 TO 300
      Work(n)
   NEXT
   ? "done"
   ? hb_memcheck()
RETURN
PROCEDURE Work(n)
   LOCAL h := {=>}, k, i
   h["alpha"] := n
   h[7] := n + 1
   h["gamma"] := n + 2
   k := hb_HKeys(h)
   h[3] := n
   k := hb_HKeys(h)
   i := Len(k)
   IF n == 300
      ? i, ValType(k[2]), k[2], ValType(k[4]), k[4]
   ENDIF
RETURN
