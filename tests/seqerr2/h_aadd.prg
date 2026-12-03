PROCEDURE Main()
   LOCAL a, x := 0, r
   a := {{1}, {2}}
   ASize(a, 3)
   BEGIN SEQUENCE WITH {|e| Break(e)}
      AAdd(a[3], 5)
      ? "no error"
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN
