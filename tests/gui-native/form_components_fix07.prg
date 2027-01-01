// Two independent forms; DATA declared in base and created in derived;
// direct Self and ::ACTION are scoped to the activation, without aliases.
#include "hbbuilder.ch"

FUNCTION Main()
   LOCAL oFirst, oSecond
   LOCAL nFirst := 0, nSecond := 0
   DEFINE DIALOG oFirst CLASS TFormDerived07 TITLE "Fix07 - uno" SIZE 390,210
   nFirst := oFirst:Run()
   DEFINE DIALOG oSecond CLASS TFormDerived07 TITLE "Fix07 - dos" SIZE 390,210
   nSecond := oSecond:Run()
   IF nFirst == 7 .AND. nSecond == 7 .AND. Int(oFirst:nTicks) == 2 .AND. Int(oSecond:nTicks) == 2
      MsgInfo("PASS Fix07: herencia, componentes, menu y ACTION Self")
      RETURN 0
   ENDIF
   MsgStop("FAIL Fix07: formulario/componentes")
RETURN 1

CLASS TFormBase07 FROM TForm
   DATA nTicks INIT 0
   DATA oLabel
   METHOD Tick()
ENDCLASS

METHOD Tick() CLASS TFormBase07
   ::nTicks := Int(::nTicks)+1
   ::oLabel:SetText("Actualizado")
RETURN Int(::nTicks)

CLASS TFormDerived07 FROM TFormBase07
   DATA oMainMenu
   METHOD Run()
ENDCLASS

METHOD Run() CLASS TFormDerived07
   LOCAL oPopup, oTimer, nResult := 0
   IF !::IsValid()
      RETURN 0
   ENDIF
   SET THEME OF Self TO HR_THEME_MODERN
   DEFINE MENUBAR ::oMainMenu OF Self
   DEFINE POPUP oPopup PROMPT "&Prueba" OF ::oMainMenu
   MENUITEM "&Salir" OF oPopup ACTION ::End(0)
   MENUSEPARATOR OF oPopup
   @ 12,12 SAY ::oLabel PROMPT "Inicial" OF Self SIZE 350,26
   DEFINE TIMER oTimer INTERVAL 150 OF Self ACTION IIf(::Tick() == 2, (Self:End(7),0),0)
   ACTIVATE DIALOG Self CENTERED RESULT nResult
RETURN nResult
