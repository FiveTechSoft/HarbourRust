PROCEDURE Main()
   LOCAL h := {=>}, v
   h["s1"] := "a"
   h[7] := "b"
   v := hb_HValues(h)
   ? Len(v), v[1], v[2]
RETURN
