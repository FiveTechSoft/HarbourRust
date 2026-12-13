PROCEDURE Main()
LOCAL a := {|| OutStd( "block" ) }
Eval( a )
RETURN

FUNCTION Eval( x )
OutStd( "shadow" )
RETURN NIL
