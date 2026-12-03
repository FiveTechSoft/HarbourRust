PROCEDURE Main()
   LOCAL h := {=>}, k
   h["q"] := 1
   h[2] := 2
   hb_HDel(h, "q")
   hb_HDelAt(h, 1)
   k := hb_HKeys(h)
   ? Len(k)
RETURN
