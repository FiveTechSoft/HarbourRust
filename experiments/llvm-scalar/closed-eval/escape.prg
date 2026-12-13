PROCEDURE Main()
LOCAL a := {|| OutStd( "escaped" ) }
Sink( a )
RETURN

PROCEDURE Sink( x )
Eval( x )
RETURN
