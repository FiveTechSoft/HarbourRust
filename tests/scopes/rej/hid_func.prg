#include "hbclass.ch"
CREATE CLASS P
   HIDDEN:
   VAR hid INIT 2
ENDCLASS
FUNCTION Z( o )
RETURN o:hid
PROCEDURE Main()
   QOut( Z( P():New() ) )
RETURN
