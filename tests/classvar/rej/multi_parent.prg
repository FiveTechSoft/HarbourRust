#include "hbclass.ch"
CREATE CLASS A
   CLASS VAR n INIT 1
   METHOD Get() INLINE ::n
ENDCLASS
CREATE CLASS B
   VAR z INIT 2
ENDCLASS
CREATE CLASS C FROM B, A
ENDCLASS
PROCEDURE Main()
   LOCAL o := C():New()
   o:n := 9
   QOut( o:Get(), A():n, o:z )
RETURN
