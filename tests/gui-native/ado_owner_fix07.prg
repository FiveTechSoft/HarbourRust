// Real Windows COM probe. Does not connect to a DB or change any registry key.
// Verify that closing an owned ADO reference never clears unrelated COM objects.
#include "hbbuilder.ch"

FUNCTION Main()
   LOCAL oAdo, oOther
   LOCAL oOwner := TADOConnection():New()
   LOCAL oNext := TADOConnection():New()
   LOCAL nHandle := 0
   oAdo := CreateObject("ADODB.Connection")
   oOther := CreateObject("Scripting.Dictionary")
   IF oAdo == NIL .OR. oOther == NIL
      IF oAdo != NIL
         ComRelease(oAdo)
      ENDIF
      IF oOther != NIL
         ComRelease(oOther)
      ENDIF
      MsgStop("FAIL Fix07: ADO/COM no disponible")
      RETURN 1
   ENDIF
   ComCall(oOther,"Add","test",42)
   oOwner:Adopt(Int(oAdo))
   nHandle := oOwner:Detach()
   oNext:Adopt(nHandle)
   oOwner:Close()
   IF oOwner:IsConnected() .OR. !oNext:IsConnected()
      oNext:Close()
      ComRelease(oOther)
      MsgStop("FAIL Fix07: transferencia de propiedad")
      RETURN 1
   ENDIF
   oNext:Close()
   oNext:Close()
   IF oNext:IsConnected() .OR. Int(ComGet(oOther,"Count")) != 1
      ComRelease(oOther)
      MsgStop("FAIL Fix07: cierre ADO afecto otro objeto")
      RETURN 1
   ENDIF
   ComRelease(oOther)
   MsgInfo("PASS Fix07: ADO propietario, transferencia y cierre independiente")
RETURN 0
