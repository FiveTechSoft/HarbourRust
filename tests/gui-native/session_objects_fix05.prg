// No database required: direct callback captures a local alias of Self,
// reads/writes a typed object-valued DATA, and closes a modal on tick 2.
#include "hbbuilder.ch"
#include "hbbuilder_session.ch"

FUNCTION Main()
   LOCAL oTest := TObjectSessionProbe():New()
   LOCAL nResult := 0
   nResult := oTest:Run()
   IF nResult == 7
      MsgInfo("PASS Fix05: objetos de sesion y ACTION")
      RETURN 0
   ENDIF
   MsgStop("FAIL Fix05: resultado incorrecto")
RETURN 1

CLASS TObjectSessionProbe
   DATA oLabel
   DATA nTicks INIT 0
   METHOD New() CONSTRUCTOR
   METHOD Run()
   METHOD Tick()
ENDCLASS

METHOD New() CLASS TObjectSessionProbe
RETURN Self

METHOD Run() CLASS TObjectSessionProbe
   LOCAL oCtx := Self
   LOCAL oDlg, oLabel, oTimer
   LOCAL nResult := 0
   DEFINE DIALOG oDlg TITLE "Fix05: objetos de sesion" SIZE 350,150
   @ 18,18 SAY oLabel PROMPT "Inicial" OF oDlg SIZE 300,30
   ::oLabel := oLabel
   DEFINE TIMER oTimer INTERVAL 150 OF oDlg ;
      ACTION IIf(oCtx:Tick() == 2, (oDlg:End(7),0),0)
   ACTIVATE DIALOG oDlg CENTERED RESULT nResult
   ::oLabel := NIL
   IF Int(::nTicks) != 2
      RETURN 0
   ENDIF
RETURN nResult

METHOD Tick() CLASS TObjectSessionProbe
   ::nTicks := Int(::nTicks)+1
   ::oLabel:SetText("Actualizado")
RETURN Int(::nTicks)
