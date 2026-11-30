PROCEDURE Main()
   LOCAL d, n, e, v
   LOCAL p := "a" + Chr(0) + "b.txt"
   d := NIL; n := NIL; e := NIL; v := NIL
   hb_FNameSplit(p, @d, @n, @e, @v)
   ? Len(d), Len(n), Len(e)
   ? "|" + d + "|" + n + "|" + e + "|"
RETURN
