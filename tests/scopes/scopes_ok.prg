#include "hbclass.ch"
CREATE CLASS P
   VAR pub INIT 1
   HIDDEN:
   VAR hid INIT 2
   METHOD Hm()
   PROTECTED:
   VAR pro INIT 3
   METHOD Pm()
   EXPORTED:
   VAR ex INIT 4
   VAR ro INIT 5 READONLY
   METHOD Sum()
   METHOD SetH( n )
   METHOD Cmp( o )
   METHOD Bump()
ENDCLASS
METHOD Hm() CLASS P
RETURN 7
METHOD Pm() CLASS P
RETURN 8
METHOD Sum() CLASS P
RETURN ::pub + ::hid + ::pro + ::ex + ::Hm() + ::Pm() + ::ro
METHOD SetH( n ) CLASS P
   ::hid := n
RETURN Self
METHOD Cmp( o ) CLASS P
RETURN o:hid + o:pro + o:Hm()
METHOD Bump() CLASS P
   ::ro := ::ro + 1
RETURN ::ro
CREATE CLASS Q INHERIT P
   METHOD Peek()
   METHOD Poke()
   METHOD Peek2( o )
ENDCLASS
METHOD Peek() CLASS Q
RETURN ::pro + ::Pm()
METHOD Poke() CLASS Q
   ::ro := 40
   ::pro := 11
RETURN ::ro + ::pro
METHOD Peek2( o ) CLASS Q
RETURN o:pro
PROCEDURE Main()
   LOCAL o := P():New()
   LOCAL q := Q():New()
   QOut( o:Sum(), o:pub, o:ex, o:ro, q:Peek() )
   o:SetH( 10 )
   o:pub := 20
   QOut( o:Sum(), o:Cmp( o ), o:Bump(), q:Poke(), q:Peek2( q ), q:ro )
RETURN
