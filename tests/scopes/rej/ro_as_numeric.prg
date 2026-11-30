#include "hbclass.ch"
CREATE CLASS T
   VAR x AS NUMERIC READONLY
ENDCLASS
PROCEDURE Main()
   LOCAL t := T():New()
   BEGIN SEQUENCE WITH {| e | Break( e ) }
      t:x := 9
   RECOVER USING e
      QOut( "err", e:description, e:operation )
   END SEQUENCE
   QOut( t:x )
RETURN
