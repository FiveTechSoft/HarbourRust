PROCEDURE Main()
   LOCAL h := {=>}, g := {=>}, a, b
   h["one"] := 1
   g["two"] := 2
   g["three"] := 3
   a := hb_HKeys(h)
   b := hb_HKeys(g)
   ? Len(a), Len(b), a[1], b[1], b[2]
   a := hb_HKeys(g)
   ? Len(a), a[2]
RETURN
