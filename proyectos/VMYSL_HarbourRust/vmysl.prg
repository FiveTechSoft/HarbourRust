// VMYSL: entry point, no application-wide state object.
#include "hbbuilder.ch"

FUNCTION Main()
   LOCAL nAccess := 0
   LOCAL oMenu

   GuiSetTheme("MODERN")
   nAccess := LoginDemo()
   IF nAccess == 1
      DEFINE WINDOW oMenu CLASS TVmyslMenu TITLE "VMYSL | Centro de herramientas" SIZE 950,580
      oMenu:ShowDashboard()
   ENDIF
RETURN NIL
