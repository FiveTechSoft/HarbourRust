#include "hbclass.ch"
CREATE CLASS P
   VAR t INIT "x"
   ACCESS s INLINE ::t + "!"
   ASSIGN s(v) INLINE ::t := v
ENDCLASS
FUNCTION Main()
   LOCAL o := P():New()
   o:s := "ab"
   ? o:s
   o:s := o:s + "?"
   ? o:s, o:t
RETURN NIL
