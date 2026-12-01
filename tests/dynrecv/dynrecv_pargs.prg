#include "hbclass.ch"
CREATE CLASS Dog
   METHOD Speak( n ) INLINE "guau" + Str( n, 2 )
ENDCLASS
CREATE CLASS Cat
   METHOD Speak( n ) INLINE "miau" + Str( n, 2 )
ENDCLASS
FUNCTION Show( x )
   ? x:Speak( 7 )
RETURN NIL
FUNCTION Main()
   Show( Dog():New() )
   Show( Cat():New() )
RETURN NIL
