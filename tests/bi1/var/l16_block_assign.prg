PROCEDURE Main()
   LOCAL n := 1234567890
   LOCAL b := {|| n := n * 3 }
   Eval( b )
   QOut( Str( n ) )
RETURN
