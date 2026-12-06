PROCEDURE Main()
   LOCAL aC := Array( 3 ), i
   aC[ 1 ] := "rojo"
   aC[ 2 ] := "verde"
   aC[ 3 ] := "azul"
   aC[ 2 ] := "amarillo" + "!"
   aC[ 1 ] := Upper( aC[ 1 ] )
   FOR i := 1 TO 3
      OutStd( aC[ i ] + ";" )
   NEXT
   OutStd( hb_ntos( Len( aC[ 2 ] ) ) + hb_eol() )
   RETURN
