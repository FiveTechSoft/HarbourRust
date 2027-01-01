#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oLogin, nResult := 0
   DEFINE DIALOG oLogin CLASS TLogin TITLE "Hybrid H01A - acceso" SIZE 410,240
   oLogin:lShowPassword := .T.
   nResult := oLogin:Run()
   IF nResult != 0
      RETURN 1
   ENDIF
   ? "PASS: login cerrado sin autenticar"
RETURN 0
