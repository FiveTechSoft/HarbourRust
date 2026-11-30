PROCEDURE Main()
   LOCAL d, n, e, v, r
   LOCAL paths := { "C:\dir\file.ext", "C:file.ext", "C:\file", "\\server\share\f.txt", "a\b\c", "a/b\c.d", ".", "..", "/", "x/", "na me.prg", ".prg", "a .prg" }
   LOCAL i
   FOR i := 1 TO Len(paths)
      d := ""; n := ""; e := ""; v := ""
      r := hb_FNameSplit(paths[i], @d, @n, @e, @v)
      ? i, "|" + d + "|" + n + "|" + e + "|" + v + "|", ValType(r)
   NEXT
   d := "" ; n := ""; e := ""; v := ""
   hb_FNameSplit("onlypath.prg")
   ? "1arg ok"
RETURN
