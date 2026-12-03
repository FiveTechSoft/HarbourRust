PROCEDURE Main()
   LOCAL h := {=>}, k
   h["a"] := 1
   h["b"] := 2
   k := hb_HKeys(h)
   Show(k)
RETURN
PROCEDURE Show(a)
   ? Len(a), a[1], a[2]
RETURN
