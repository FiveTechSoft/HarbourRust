PROCEDURE Main()
   ? Foo("abc")
   ? Foo(1)
   ? "after"
RETURN
FUNCTION Foo(a)
RETURN Left(a,1)
