PROCEDURE Main()
LOCAL a := {|| OutStd( "block" ) }
OutStd( ValType( a ) )
Eval( a )
RETURN
