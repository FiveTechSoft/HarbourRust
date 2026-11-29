#include "hbclass.ch"
CREATE CLASS Bag
   DATA arr INIT {1, 2, 3}
   DATA n INIT 0
   METHOD Sum()
ENDCLASS
METHOD Sum() CLASS Bag
   LOCAL i, t := 0
   FOR i := 1 TO Len(::arr)
      t += ::arr[i]
   NEXT
RETURN t
FUNCTION Main()
   LOCAL o := Bag():New()
   ? o:Sum()
   o:arr[2] := 20
   ? o:arr[2], o:Sum(), Len(o:arr)
RETURN NIL
