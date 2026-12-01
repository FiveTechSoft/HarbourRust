#include "hbclass.ch"
CREATE CLASS TFoo
   METHOD PRow() INLINE 7
   METHOD PCol() INLINE 8
   METHOD DevOut( x ) INLINE x + 1
ENDCLASS
PROCEDURE Main()
   LOCAL o := TFoo():New()
   ? o:PRow(), o:PCol()
   ? o:DevOut( 4 )
   DevOut( "d" )
   ? PCol()
RETURN
