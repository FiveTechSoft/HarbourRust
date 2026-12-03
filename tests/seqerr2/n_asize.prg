PROCEDURE Main()
   LOCAL a, x := 0, r
   a := {{1}, {2}}
   ASize(a, 3)
      ASize(a[3], 2)
      ? "no error"
   ? "after"
RETURN
