PROCEDURE Main()
   LOCAL r
   ? Foo("01/02/2020")
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? Foo(.T.)
      ? "res"
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN
FUNCTION Foo(a)
RETURN DToC(CToD(a))
