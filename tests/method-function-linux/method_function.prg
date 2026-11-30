// own fixture S11: METHOD FUNCTION two-word implementation spelling (foreach2 line 102; oracle mf1)
#include "hbclass.ch"
FUNCTION Main()
   LOCAL o := MFC():new()
   ? o:run()
RETURN NIL
CREATE CLASS MFC
   DATA v INIT 7
   METHOD run()
ENDCLASS
METHOD FUNCTION run() CLASS MFC
RETURN ::v
