PROCEDURE Main()
   LOCAL a, x := 0, r
   a := {{1, 2}}
   ASize(a, 2)
   BEGIN SEQUENCE WITH {|e| Break(e)}
      FOR EACH x IN a[2]
         ? x
      NEXT
      ? "no error"
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN
