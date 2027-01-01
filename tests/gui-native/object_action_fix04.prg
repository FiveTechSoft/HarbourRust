// Manual: initial wrong password; click Ingresar -> message, mask reset.
// Enter abc and click Ingresar -> return 7. Cancel/X -> return 0.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oDlg, oPass, oStatus, nResult := 0, nClicks := 0
   DEFINE DIALOG oDlg TITLE "Fix04 - ACTION con objetos" SIZE 460,230
   IF !oDlg:IsValid()
      RETURN 1
   ENDIF
   @ 20,20 GET oPass VALUE "wrong" PASSWORD REVEAL OF oDlg SIZE 240,30
   @ 60,20 SAY oStatus PROMPT "Escribe abc" OF oDlg SIZE 410,28
   @ 110,20 BUTTON "Ingresar" OF oDlg SIZE 180,32 ;
      ACTION (nClicks := nClicks + 1, ;
              IIf(oPass:Value == "abc", ;
                  (oPass:Clear(), oDlg:End(7), 0), ;
                  (oStatus:SetText("Intenta de nuevo"), oPass:Clear(), ;
                   MsgStop("Intenta de nuevo"), oPass:SetFocus(), 0)))
   @ 110,220 BUTTON "Cancelar" OF oDlg SIZE 180,32 ACTION oDlg:End(0)
   ACTIVATE DIALOG oDlg CENTERED RESULT nResult
   ? nResult, nClicks
RETURN nResult
