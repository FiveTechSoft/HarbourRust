PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|e| Break(e)}
      r := Foo("abc")
      ? "seedS", ValType(r), r
   RECOVER USING r
      ? "seedS caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      r := Foo(1)
      ? "seedI", ValType(r), r
   RECOVER USING r
      ? "seedI caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      r := Foo(1.5)
      ? "res", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN

FUNCTION Foo(a)
   LOCAL r := Right(a, 2)
RETURN r
