PROCEDURE Main()
   ? Foo("01/02/2020")
   ? Foo(1)
   ? "after"
RETURN
FUNCTION Foo(a)
RETURN DToC(CToD(a))
