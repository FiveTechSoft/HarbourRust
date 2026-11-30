PROCEDURE Main()
   LOCAL b := {|| Round( 10, 2 ) }
   LOCAL y := Eval( b ) * 2
   QOut( y )
RETURN
