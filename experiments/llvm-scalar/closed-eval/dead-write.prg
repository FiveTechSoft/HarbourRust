PROCEDURE Main()
LOCAL a := {|| OutStd( "first" ) }
IF .F.
a := {|| OutStd( "second" ) }
ENDIF
Eval( a )
RETURN
