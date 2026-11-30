#include "hbclass.ch"
CREATE CLASS Leaf
   VAR v INIT 3
ENDCLASS
CREATE CLASS Mid
   VAR q
   METHOD Mk()
ENDCLASS
METHOD Mk() CLASS Mid
   LOCAL t := Leaf():New()
   ::q := t
   RETURN Self
CREATE CLASS Box
   VAR o
   VAR p
   METHOD Fill()
   METHOD Put()
   METHOD Cp()
ENDCLASS
METHOD Fill() CLASS Box
   LOCAL m := Mid():New()
   m:Mk()
   ::o := m
   RETURN Self
METHOD Put() CLASS Box
   LOCAL t := Leaf():New()
   ::p := t
   RETURN Self
METHOD Cp() CLASS Box
   ::p := ::o:q
   RETURN Self
FUNCTION Main()
   LOCAL full := Box():New(), empty := Box():New(), i, s := 0
   full:Fill()
   full:Cp()
   FOR i := 1 TO 100000
      empty:Put()
      BEGIN SEQUENCE WITH {|e| Break( e ) }
         empty:Cp()
      RECOVER
         s++
      END SEQUENCE
   NEXT
   ? s, full:p:v
RETURN NIL
