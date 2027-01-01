// Pilot: object properties and native password control, no captured callbacks.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oDlg, oUser, oPass, oLabel, nResult := 0
   DEFINE DIALOG oDlg TITLE "Prueba de clases - Login" SIZE 420,240
   @ 20,20 SAY oLabel PROMPT "Usuario" OF oDlg SIZE 100,25
   @ 20,130 GET oUser VALUE "admin" OF oDlg SIZE 240,30
   @ 65,20 SAY oLabel PROMPT "Clave" OF oDlg SIZE 100,25
   @ 65,130 GET oPass VALUE "" PASSWORD OF oDlg SIZE 240,30
   oPass:cText := "123"
   IF oPass:cText != "123"
      oDlg:Destroy()
      MsgStop("Fallo propiedad cText")
      RETURN 1
   ENDIF
   oPass:TogglePassword()
   oPass:HidePassword()
   oPass:Clear()
   @ 125,20 SAY oLabel PROMPT "Cierra con la X de la ventana" OF oDlg SIZE 360,32
   ACTIVATE DIALOG oDlg CENTERED RESULT nResult
RETURN nResult
