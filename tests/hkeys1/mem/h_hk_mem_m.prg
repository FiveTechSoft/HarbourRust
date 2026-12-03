PROCEDURE Main()
   LOCAL n
   FOR n := 1 TO 300
      Work(n)
   NEXT
   ? "done"
   ? hb_memcheck()
RETURN
PROCEDURE Work(n)
   LOCAL h := {=>}, k, v, i
   h["alpha"] := n
   h["beta"] := NIL
   h["gamma"] := .T.
   k := hb_HKeys(h)
   v := hb_HValues(h)
   h["delta"] := n + 1
   k := hb_HKeys(h)
   v := hb_HValues(h)
   i := Len(k) + Len(v)
   IF n == 300
      ? "last", Len(k), Len(v), k[4], v[4], i
   ENDIF
RETURN
