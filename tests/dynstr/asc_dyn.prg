FUNCTION Main()
   ? f( "A" ), f( "" ), f( "xyz" ), f( Chr( 200 ) ), f( Chr( 0 ) + "q" ), f( 5 ), f( NIL ), f( .T. )
   RETURN NIL
FUNCTION f( x )
   IF ValType( x ) == "C"
      RETURN Asc( x )
   ENDIF
   RETURN -1
