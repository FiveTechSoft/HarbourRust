PROCEDURE Main()
   LOCAL a := {{1, 2}, {3, 4}}, r
   ASize(a, 3)
   ? Foo(a[1])
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? Foo(a[3])
      ? "no error"
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN
FUNCTION Foo(b)
   LOCAL i, s := 0
   FOR i := 1 TO Len(b)
      s += b[i]
   NEXT
RETURN s
