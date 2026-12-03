PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|e| Break(e)}
      r := Foo("abc")
      ? "seedS", ValType(r)
   RECOVER USING r
      ? "seedS caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      r := Foo(1)
      ? "seedI", ValType(r)
   RECOVER USING r
      ? "seedI caught"
   END SEQUENCE
   BEGIN SEQUENCE WITH {|e| Break(e)}
      r := Foo(2.5)
      ? "res", ValType(r)
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN

FUNCTION Foo(a)
   LOCAL r := SubStr(a, 1, 1)
RETURN r
