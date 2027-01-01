// Automatic: both branches of the object callback execute without clicking.
// The first timer observes a wrong password and writes "abc"; the second
// observes the new value and returns 7. A watchdog result of 8 is failure.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oDlg, oUser, oPass, nTimer
   LOCAL nResult := 0, nTicks := 0, nWrong := 0
   DEFINE DIALOG oDlg TITLE "Fix04b: temporales ACTION" SIZE 450,150
   @ 15,15 GET oUser VALUE "admin" OF oDlg SIZE 230,25
   @ 55,15 GET oPass VALUE "wrong" PASSWORD REVEAL OF oDlg SIZE 230,25
   nTimer := UI_TimerNew(oDlg:hCpp, 150)
   UI_OnEvent(nTimer, "OnTimer", {|| nTicks := nTicks + 1, ;
      IIf(nTicks > 3, (oDlg:End(8), 0), ;
          IIf(oUser:Value == "admin" .AND. oPass:Value == "abc", ;
              (oPass:Clear(), oDlg:End(7), 0), ;
              (nWrong := nWrong + 1, oPass:SetText("abc"), 0))), 0})
   ACTIVATE DIALOG oDlg CENTERED RESULT nResult
   IF nResult == 7 .AND. nTicks == 2 .AND. nWrong == 1
      MsgInfo("PASS Fix04b: 2 ticks, 1 intento incorrecto, resultado 7")
      RETURN 0
   ENDIF
   MsgStop("FAIL Fix04b: resultado o contador incorrecto")
RETURN 1
