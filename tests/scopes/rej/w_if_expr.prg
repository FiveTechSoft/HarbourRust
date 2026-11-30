#include "hbclass.ch"
CREATE CLASS R
   VAR a INIT 1 READONLY
   HIDDEN:
   VAR h INIT 2
   PROTECTED:
   VAR p INIT 3
   EXPORTED:
   METHOD Get()
   METHOD Hm()
ENDCLASS
METHOD Get() CLASS R
RETURN ::a + ::h + ::p
METHOD Hm() CLASS R
RETURN 0
PROCEDURE Main()
   LOCAL r := R():New()
   LOCAL x
   BEGIN SEQUENCE WITH {| e | Break( e ) }
      IF ( r:a := 3 ) > 0
      QOut( 1 )
      ENDIF
   RECOVER USING e
      QOut( "err", e:description, e:operation )
   END SEQUENCE
   QOut( r:Get(), r:a )
RETURN
