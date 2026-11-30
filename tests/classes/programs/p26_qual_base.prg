#include "hbclass.ch"
CREATE CLASS A
   VAR x INIT 1
   METHOD Hello( s )
   METHOD Tag()
ENDCLASS
METHOD Hello( s ) CLASS A
   RETURN "A:" + s
METHOD Tag() CLASS A
   RETURN "a" + ::Hello( "t" )
CREATE CLASS B FROM A
   METHOD Hello( s )
ENDCLASS
METHOD Hello( s ) CLASS B
   RETURN "B:" + ::Super:Hello( s )
CREATE CLASS C FROM B
   METHOD Hello( s )
   METHOD Both()
ENDCLASS
METHOD Hello( s ) CLASS C
   RETURN "C:" + s
METHOD Both() CLASS C
   RETURN ::A:Hello( "1" ) + "|" + ::B:Hello( "2" ) + "|" + ::Super:Hello( "3" ) + "|" + ::A:Tag()
FUNCTION Main()
   LOCAL o := C():New()
   ? o:Hello( "0" )
   ? o:Both()
RETURN NIL
