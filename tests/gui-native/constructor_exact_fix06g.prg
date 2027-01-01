// Exact factory receivers can use different constructor ABI signatures.
// The negative companion adds a New() send on a base-typed LOCAL.
#include "hbbuilder.ch"

FUNCTION Main()
   LOCAL oBase := TExactBase06g():New(3)
   LOCAL oChild := TExactChild06g():New("xy")
   LOCAL oLeaf := TExactLeaf06g():New("abc")
#ifdef FIX06G_POLYMORPHIC
   // The compiler must keep the ordinary conservative override guard.
   oBase:New(5)
#endif
   IF Int(oBase:nValue) == 4 .AND. Int(oChild:nValue) == 2 .AND. Int(oLeaf:nValue) == 3
      MsgInfo("PASS Fix06g: New exacto, sobrecarga e herencia")
      RETURN 0
   ENDIF
   MsgStop("FAIL Fix06g: constructor exacto")
RETURN 1

CLASS TExactBase06g
   DATA nValue INIT 0
   METHOD New(nNumber) CONSTRUCTOR
ENDCLASS

METHOD New(nNumber) CLASS TExactBase06g
   ::nValue := nNumber+1
RETURN Self

CLASS TExactChild06g FROM TExactBase06g
   METHOD New(cText) CONSTRUCTOR
ENDCLASS

METHOD New(cText) CLASS TExactChild06g
   ::nValue := Len(AllTrim(cText))
RETURN Self

CLASS TExactLeaf06g FROM TExactChild06g
ENDCLASS
