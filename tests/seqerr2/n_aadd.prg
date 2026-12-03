PROCEDURE Main()
   LOCAL a, x := 0, r
   a := {{1}, {2}}
   ASize(a, 3)
      AAdd(a[3], 5)
      ? "no error"
   ? "after"
RETURN
