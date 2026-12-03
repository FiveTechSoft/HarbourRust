PROCEDURE Main()
   ? Foo("abc")
   ? Foo(1)
   ? "after"
RETURN
FUNCTION Foo(a)
RETURN SubStr(a,1,1)
