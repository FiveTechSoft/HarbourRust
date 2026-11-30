PROCEDURE Main()
   LOCAL d, n, e, v
   LOCAL long := Replicate("a", 200) + "/" + Replicate("b", 100) + ".ext"
   d := NIL; n := NIL; e := NIL; v := NIL
   hb_FNameSplit("file..ext", @d, @n, @e, @v)
   ? "|" + d + "|" + n + "|" + e + "|"
   hb_FNameSplit("dir.with.dots/file", @d, @n, @e, @v)
   ? "|" + d + "|" + n + "|" + e + "|"
   hb_FNameSplit("a/b.c/d", @d, @n, @e, @v)
   ? "|" + d + "|" + n + "|" + e + "|"
   hb_FNameSplit(long, @d, @n, @e, @v)
   ? Len(d), Len(n), Len(e)
   ? "|" + Left(d, 8) + "|" + Right(d, 4) + "|" + Left(n, 8) + "|" + Right(n, 4) + "|"
   hb_FNameSplit(Replicate("c", 300), @d, @n, @e, @v)
   ? Len(d), Len(n), Len(e)
   ? "|" + Left(n, 8) + "|" + Right(n, 4) + "|"
RETURN
