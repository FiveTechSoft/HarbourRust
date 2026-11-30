// own probe: END CLASS two-word class close (never from Harbour sources)
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := ECHolder():new( 7 )
   ? o:v
   ? o:inc( 5 )
   ? o:v
RETURN NIL

CREATE CLASS ECHolder
   DATA v INIT 0
   METHOD new( n )
   METHOD inc( d )
END CLASS

METHOD new( n ) CLASS ECHolder
   ::v := n
RETURN Self

METHOD inc( d ) CLASS ECHolder
   ::v := ::v + d
RETURN ::v
