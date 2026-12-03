PROCEDURE Main()
   LOCAL h := {=>}, v
   h["a"] := "x"
   h["b"] := "y"
   v := hb_HValues(h)
   ? Len(v), v[1], v[2]
RETURN
