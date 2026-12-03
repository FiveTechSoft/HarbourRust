PROCEDURE Main()
   LOCAL h := {=>}, v, i
   v := hb_HValues(h)
   ? "empty", ValType(v), Len(v)
   h["a"] := 5
   h["b"] := NIL
   h["c"] := .T.
   h["d"] := -7
   h["e"] := .F.
   v := hb_HValues(h)
   ? "vals", ValType(v), Len(v)
   FOR i := 1 TO Len(v)
      ? i, v[i], ValType(v[i])
   NEXT
   h["a"] := 6
   v := hb_HValues(h)
   ? "overwrite", Len(v), v[1]
   hb_HDel(h, "b")
   v := hb_HValues(h)
   ? "del", Len(v), v[1], v[2], v[3], v[4]
   v[1] := 99
   ? "indep", v[1], h["a"], Len(h)
RETURN
