#include "hbclass.ch"
CREATE CLASS Cnt
   VAR n INIT 0
   METHOD Add( k )
   METHOD Twice( k )
   METHOD Total()
   METHOD Label( s )
   METHOD Reset()
ENDCLASS
METHOD Add( k ) CLASS Cnt
   ::n += k
RETURN Self
METHOD Twice( k ) CLASS Cnt
RETURN k * 2
METHOD Total() CLASS Cnt
RETURN ::n
METHOD Label( s ) CLASS Cnt
RETURN "<" + s + ">"
METHOD Reset() CLASS Cnt
   ::n := 0
RETURN ::n

CREATE CLASS Sub FROM Cnt
   METHOD Triple( k )
ENDCLASS
METHOD Triple( k ) CLASS Sub
RETURN k * 3

PROCEDURE Main()
   LOCAL o := Cnt():New(), s := Sub():New(), m := "Add", t := "total", x
   o:&m( 5 )
   o:&( "ADD" )( 7 )
   o:&("a" + "dd")( 1 )
   ? o:n
   ? o:&t()
   x := o:&( "Twice" )( 21 )
   ? x
   ? o:&( "label" )( "hi" )
   ? Len( o:&( "Label" )( "abc" ) )
   s:&m( 4 )
   ? s:&t()
   ? s:&( "TRIPLE" )( 5 )
   ? s:&( "twice" )( 5 ) + s:&( "Triple" )( 1 )
   o:&( "reset" )()
   ? o:n
   m := "twice"
   o:&m( 8 )
   ? o:&("Twice")( 8 ) + 1
RETURN
