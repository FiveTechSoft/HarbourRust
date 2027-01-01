// Regression for the literal/owned method argument inference.
// Test the actual inherited TControl method, without a database or a timer.
#include "hbbuilder.ch"

FUNCTION Main()
   LOCAL oDlg, oLabel
   LOCAL cTotal := "", cQueries := ""
   DEFINE DIALOG oDlg TITLE "Fix06b: cadenas" SIZE 360,120
   IF !oDlg:IsValid()
      MsgStop("FAIL Fix06b: formulario")
      RETURN 1
   ENDIF
   @ 12,12 SAY oLabel PROMPT "Inicial" OF oDlg SIZE 320,30
   oLabel:SetText("literal")
   cTotal := AllTrim(Str(49))
   cQueries := AllTrim(Str(3))
   oLabel:SetText(cTotal)
   IF HB_CStr(oLabel:cText) != "49" .OR. cTotal != "49"
      oDlg:Destroy()
      MsgStop("FAIL Fix06b: cadena local")
      RETURN 1
   ENDIF
   // A second owned input and an owned temporary must both survive the
   // inference merge, and a literal must still work afterwards.
   oLabel:SetText(cQueries)
   IF HB_CStr(oLabel:cText) != "3" .OR. cQueries != "3"
      oDlg:Destroy()
      MsgStop("FAIL Fix06b: segundo valor")
      RETURN 1
   ENDIF
   oLabel:SetText(AllTrim(Str(17)))
   IF HB_CStr(oLabel:cText) != "17"
      oDlg:Destroy()
      MsgStop("FAIL Fix06b: temporal")
      RETURN 1
   ENDIF
   oLabel:SetText("final")
   IF HB_CStr(oLabel:cText) != "final"
      oDlg:Destroy()
      MsgStop("FAIL Fix06b: literal final")
      RETURN 1
   ENDIF
   oDlg:Destroy()
   MsgInfo("PASS Fix06b: cadenas literales y calculadas en metodos")
RETURN 0
