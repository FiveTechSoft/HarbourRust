PROCEDURE Main()
   LOCAL a, x := 0, r
   a := {{1, 2}, {3, 4}}
   ASize(a, 4)
      ? Len(a[3])
      ? "no error"
   ? "after"
RETURN
