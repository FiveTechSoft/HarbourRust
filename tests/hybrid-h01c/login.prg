#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oLogin, nResult := 0
   DEFINE DIALOG oLogin CLASS TLogin TITLE "Hybrid H01C - acceso" SIZE 410,310
   oLogin:lShowPassword := .T.
   oLogin:lRememberUser := .T.
   oLogin:lRecovery := .T.
   oLogin:cRememberFile := "hybrid-h01b-user.json"
   nResult := oLogin:Run()
   IF nResult != 0
      RETURN 1
   ENDIF
   ? "PASS: login cerrado sin autenticar"
RETURN 0
