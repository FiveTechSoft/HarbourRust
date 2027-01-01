#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oLogin
   DEFINE DIALOG oLogin CLASS TLogin TITLE "HarbourRust Android" SIZE 410,310
   oLogin:cMode := "NATIVE"
   oLogin:lShowPassword := .T.
   oLogin:lRememberUser := .T.
   oLogin:lRecovery := .T.
   oLogin:nMaxAttempts := 3
   oLogin:Run()
RETURN NIL
