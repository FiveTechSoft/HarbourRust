FUNCTION Main()
   ? "before"
   ? f( "A" )
   ? f( 5 )
   ? "after"
   RETURN NIL
FUNCTION f( x )
   IF ValType( x ) == "N"
      ? "num"
   ENDIF
   RETURN Asc( x )
