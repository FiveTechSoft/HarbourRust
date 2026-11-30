#include "hbclass.ch"
CREATE CLASS P
   HIDDEN:
   VAR hid INIT 2
   METHOD Hm()
   PROTECTED:
   VAR pro INIT 3
   EXPORTED:
   VAR ex INIT 4
   METHOD Cmp( o )
   METHOD GetHid()
ENDCLASS
METHOD Hm() CLASS P
RETURN 7
METHOD GetHid() CLASS P
RETURN ::hid
METHOD Cmp( o ) CLASS P
RETURN o:hid + o:pro + o:Hm()
CREATE CLASS Q INHERIT P
   METHOD A()
   METHOD B()
   METHOD C()
   METHOD D( o )
   METHOD E()
   VAR hid INIT 99
ENDCLASS
METHOD A() CLASS Q
RETURN ::hid
METHOD B() CLASS Q
RETURN ::pro
METHOD C() CLASS Q
RETURN ::Hm()
METHOD D( o ) CLASS Q
RETURN o:pro
METHOD E() CLASS Q
   ::pro := 11
RETURN ::pro
FUNCTION F( o )
RETURN o:ex
PROCEDURE Main()
   LOCAL p := P():New()
   LOCAL q := Q():New()
   LOCAL r
   QOut( p:Cmp( P():New() ), p:GetHid(), q:GetHid(), q:A(), q:B(), q:E(), F( q ) )
   r := {| o | o:pro }
   BEGIN SEQUENCE WITH {| e | Break( e ) }
      QOut( q:C() )
   RECOVER USING e
      QOut( "errC", e:description, e:operation )
   END SEQUENCE
   BEGIN SEQUENCE WITH {| e | Break( e ) }
      QOut( q:D( q ) )
   RECOVER USING e
      QOut( "errD", e:description, e:operation )
   END SEQUENCE
   BEGIN SEQUENCE WITH {| e | Break( e ) }
      QOut( p:Cmp( q ) )
   RECOVER USING e
      QOut( "errCmp", e:description, e:operation )
   END SEQUENCE
RETURN
