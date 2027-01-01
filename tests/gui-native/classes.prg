// Candidate class / preprocessor integration, not yet validated by hbc.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oForm, oLabel, oButton
   DEFINE FORM oForm TITLE "Clases HarbourBuilder" SIZE 420, 240
   @ 20, 20 SAY oLabel PROMPT "Prueba de clases" OF oForm SIZE 200, 26
   @ 65, 20 BUTTON oButton PROMPT "Aceptar" OF oForm SIZE 120, 32
   ACTIVATE FORM oForm
RETURN NIL
