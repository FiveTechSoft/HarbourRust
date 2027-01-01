// Automatic modal regression: both mutable locals and canonical statics.
// The first registration uses only STATIC. The timer mixes STATIC + LOCAL.
#include "hrgui.ch"
STATIC nForm := 0
STATIC nTotal := 0
FUNCTION Main()
   LOCAL f, timer, nLocal := 0, nResult := 0
   DEFINE DIALOG f TITLE "Fix03: captura ACTION" SIZE 340,160
   nForm := Int(f)
   nTotal := 0
   @ 15,15 BUTTON "STATIC" OF f SIZE 100,25 ACTION ( nTotal := nTotal + 1, 0 )
   DEFINE TIMER timer INTERVAL 70 OF f ACTION ( nLocal := nLocal + 1, nTotal := nTotal + 1, Finish(nLocal,nForm) )
   ACTIVATE DIALOG f CENTERED RESULT nResult
   IF nResult != 7 .OR. nLocal != 3 .OR. nTotal < 3
      ? "FAIL Fix03", nResult, nLocal, nTotal
      RETURN 1
   ENDIF
   ? "PASS Fix03", nResult, nLocal, nTotal
RETURN 0

FUNCTION Finish(nTick,nWindow)
   IF nTick == 3
      EndDialog(nWindow,7)
   ENDIF
RETURN 0
