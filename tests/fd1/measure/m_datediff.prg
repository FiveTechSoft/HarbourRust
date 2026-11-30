PROCEDURE Main()
   LOCAL d1 := SToD( "20200101" )
   LOCAL d2 := SToD( "20200111" )
   LOCAL x := d2 - d1
   QOut( x )
   QOut( ValType( x ) )
   QOut( x * 2 )
RETURN
