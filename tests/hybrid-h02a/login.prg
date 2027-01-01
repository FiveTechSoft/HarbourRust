#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oLogin, nResult := 0
   DEFINE DIALOG oLogin CLASS TLogin TITLE "Hybrid H02A" SIZE 410,310
   oLogin:lShowPassword := .T.
   oLogin:lRememberUser := .T.
   oLogin:lRecovery := .T.
   oLogin:cMode := "WEB"
   oLogin:nPort := 8080
   nResult := oLogin:Run()
RETURN nResult
