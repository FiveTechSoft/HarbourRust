PROCEDURE Main()
   LOCAL a, x := 0, r
   a := {{1, 2}}
   ASize(a, 2)
      FOR EACH x IN a[2]
         ? x
      NEXT
      ? "no error"
   ? "after"
RETURN
