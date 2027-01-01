#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oLogin, nResult := 0
   DEFINE DIALOG oLogin CLASS TLogin TITLE "Hybrid H01 - acceso" SIZE 410,210
   nResult := oLogin:Run()
   IF nResult != 0
      MsgStop("FAIL: login base no debe autenticar")
      RETURN 1
   ENDIF
   ? "PASS: login base cerrado sin autenticar"
RETURN 0
