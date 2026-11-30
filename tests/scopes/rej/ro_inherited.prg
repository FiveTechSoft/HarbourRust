#include "hbclass.ch"
CREATE CLASS R
   VAR a INIT 1 READONLY
ENDCLASS
CREATE CLASS Q INHERIT R
   VAR z INIT 2
ENDCLASS
PROCEDURE Main()
   LOCAL q := Q():New()
   BEGIN SEQUENCE WITH {| e | Break( e ) }
      q:a := 5
   RECOVER USING e
      QOut( "err", e:description, e:operation )
   END SEQUENCE
   QOut( q:a, q:z )
RETURN
