// Object header, existing TPasswordEdit and inherited cText.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oDlg, oPass, oLabel, nResult := 0
   DEFINE DIALOG oDlg TITLE "Fix03 - Clases" SIZE 460,180
   @ 20,15 SAY oLabel PROMPT "Clave" OF oDlg SIZE 100,25
   @ 20,115 GET oPass VALUE "abc" PASSWORD REVEAL OF oDlg SIZE 180,28
   @ 75,15 SAY oLabel PROMPT "Mostrar/Ocultar y cerrar con X" OF oDlg SIZE 410,30
   ACTIVATE DIALOG oDlg CENTERED RESULT nResult
RETURN nResult
