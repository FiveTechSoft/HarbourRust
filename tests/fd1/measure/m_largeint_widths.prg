PROCEDURE Main()
   LOCAL a := 1
   LOCAL x
   x := 2147483647 * 1
   QOut( "a", Len( Str( x ) ), Str( x ) )
   x := 2147483648 * 1
   QOut( "b", Len( Str( x ) ), Str( x ) )
   x := 99999999999 * 1
   QOut( "c", Len( Str( x ) ), Str( x ) )
   x := 9007199254740991 * a
   QOut( "d", Len( Str( x ) ), Str( x ) )
   x := 9007199254740993 * a
   QOut( "e", Len( Str( x ) ), Str( x ) )
   x := 3000000000 * 3000000000
   QOut( "f", Len( Str( x ) ), Str( x ) )
   x := 3000000000 + 3000000000
   QOut( "g", Len( Str( x ) ), Str( x ) )
   x := 212662833398867 * 1000
   QOut( "h", Len( Str( x ) ), Str( x ) )
   x := 9007199254740993 + a
   QOut( "i", Len( Str( x ) ), Str( x ) )
RETURN
