PROCEDURE Main()
   LOCAL a, x := 0, r
   a := {{1, 2}, {3, 4}}
   ASize(a, 4)
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? Len(a[3])
      ? "no error"
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN
