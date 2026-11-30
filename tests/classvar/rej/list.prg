#include "hbclass.ch"
CREATE CLASS Box
   CLASS VAR a, b
   METHOD Init() INLINE Self
ENDCLASS
PROCEDURE Main()
   LOCAL x := Box():New()
   QOut( ValType( x:a ) )
RETURN
