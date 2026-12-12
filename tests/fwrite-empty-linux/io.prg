PROCEDURE Main( action ) // fd 9 is a disposable descriptor from the harness.
   LOCAL before, written
   before := FCreate( "missing-parent/never-created" )
   ? before, FError()
   IF action == "empty"
      written := FWrite( 9, "" )
   ELSE
      written := FWrite( 9, "XY" )
   ENDIF
   ? written, FError()
   RETURN
