PROCEDURE Main()
   ? Foo(1, 2)
   ? Foo("x", "y")
   ? "before"
   ? Foo(1, "A")
   ? "after"
RETURN

FUNCTION Foo(a, b)
   LOCAL r := a == b
RETURN r
