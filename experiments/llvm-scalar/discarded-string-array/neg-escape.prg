PROCEDURE Main()
   Consume( MakeArr() )
   RETURN
FUNCTION Consume( x )
   ? x
   RETURN NIL
FUNCTION MakeArr()
   RETURN { "aaa", "bbb" }
