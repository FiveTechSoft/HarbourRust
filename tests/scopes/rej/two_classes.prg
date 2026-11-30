#include "hbclass.ch"
CREATE CLASS A
   HIDDEN:
   VAR h INIT 1
   EXPORTED:
   VAR e INIT 5
ENDCLASS
CREATE CLASS B
   EXPORTED:
   VAR h INIT 2
   VAR e INIT 6
ENDCLASS
FUNCTION Rd( o )
RETURN o:h
PROCEDURE Main()
   QOut( Rd( B():New() ) )
   BEGIN SEQUENCE WITH {| e | Break( e ) }
      QOut( Rd( A():New() ) )
   RECOVER USING e
      QOut( "err", e:description, e:operation )
   END SEQUENCE
RETURN
