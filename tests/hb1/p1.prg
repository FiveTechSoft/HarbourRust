PROCEDURE Main()
   LOCAL d, n, e, v
   LOCAL paths := { "/usr/bin/test.prg", "file.ext", "file", ".hidden", "dir/file", "a.b.c", "", "dir/", "file.", "x.tar.gz", "./rel/path.txt", "../up.prg" }
   LOCAL i
   FOR i := 1 TO Len(paths)
      d := NIL; n := NIL; e := NIL; v := NIL
      hb_FNameSplit(paths[i], @d, @n, @e, @v)
      ? i
      ? d
      ? n
      ? e
      ? v
   NEXT
   d := "x"; n := "y"; e := "z"; v := "w"
   hb_FNameSplit("file.ext", @d, @n, @e)
   ? d
   ? n
   ? e
   ? v
   d := "x"; n := "y"; e := "z"; v := "w"
   hb_FNameSplit("file.ext", @d, @n)
   ? d
   ? n
   ? e
   ? v
RETURN
