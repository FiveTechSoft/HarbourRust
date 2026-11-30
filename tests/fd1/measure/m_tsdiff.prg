PROCEDURE Main()
   LOCAL t1 := hb_STOT( "20200101100000" )
   LOCAL t2 := hb_STOT( "20200102100000" )
   LOCAL x := t2 - t1
   QOut( x )
   QOut( ValType( x ) )
   QOut( x * 2 )
RETURN
