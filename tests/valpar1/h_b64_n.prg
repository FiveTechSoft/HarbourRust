PROCEDURE Main()
   LOCAL r
   BEGIN SEQUENCE WITH {|e| Break(e)}
      r := Foo("aGVsbG8=")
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
      r := Foo(NIL)
      ? "res", ValType(r), "[" + r + "]"
   RECOVER USING r
      ? "caught"
   END SEQUENCE
   ? "after"
RETURN

FUNCTION Foo(a)
   LOCAL r := hb_base64Decode(a)
RETURN r
