PROCEDURE Main()
   ? Foo(1, 2)
   ? Foo("x", "y")
   BEGIN SEQUENCE WITH {|e| Break(e)}
      ? Foo("A", 1)
   RECOVER
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN

FUNCTION Foo(a, b)
   LOCAL r := a != b
RETURN r
