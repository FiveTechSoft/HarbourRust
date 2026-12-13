PROCEDURE Main()
LOCAL a := {|| OutStd( "first" ) }
a := {|| OutStd( "second" ) }
Eval( a )
RETURN
