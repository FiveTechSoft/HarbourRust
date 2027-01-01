// Compatibility probe in the style of HarbourBuilder Form1.prg.
// No database, test two independent inherited form instances and a modal timer.
#include "hbbuilder.ch"

FUNCTION Main()
   LOCAL oFirst, oSecond
   LOCAL nFirst := 0, nSecond := 0
   DEFINE DIALOG oFirst CLASS TFormProbe06 TITLE "Fix06 - instancia 1" SIZE 390,210
   nFirst := oFirst:Run()
   DEFINE DIALOG oSecond CLASS TFormProbe06 TITLE "Fix06 - instancia 2" SIZE 390,210
   nSecond := oSecond:Run()
   IF nFirst == 7 .AND. nSecond == 7 .AND. Int(oFirst:nTicks) == 2 .AND. Int(oSecond:nTicks) == 2
      MsgInfo("PASS Fix06: herencia, DATA propios, controles y ACTION")
      RETURN 0
   ENDIF
   MsgStop("FAIL Fix06: revise herencia y propiedad del formulario")
RETURN 1

CLASS TFormProbe06 FROM TForm
   DATA oLabel
   DATA oCombo
   DATA oBrowse
   DATA nTicks INIT 0
   METHOD Run()
   METHOD Tick()
ENDCLASS

METHOD Run() CLASS TFormProbe06
   LOCAL oCtx := Self
   LOCAL oTimer
   LOCAL nResult := 0
   IF !::IsValid()
      RETURN 0
   ENDIF
   // Direct component DATA and OF Self, as in the upstream generated forms.
   @ 12,12 SAY ::oLabel PROMPT "Inicial" OF Self SIZE 350,26
   @ 48,12 COMBOBOX ::oCombo OF Self SIZE 350,110
   @ 90,12 BROWSE ::oBrowse OF Self SIZE 350,70
   ::oLabel:nWidth := 340
   IF Int(::oLabel:nWidth) != 340
      ::Destroy()
      RETURN 0
   ENDIF
   ::oCombo:AddItem("A")
   ::oCombo:AddItem("B")
   ::oCombo:SetIndex(1)
   IF Int(::oCombo:Value) != 1
      ::Destroy()
      RETURN 0
   ENDIF
   ADD COLUMN "Campo" OF ::oBrowse DATA "" WIDTH 120 ALIGN 0
   ::oBrowse:SetCell(0,0,"fila")
   IF HB_CStr(::oBrowse:GetCell(0,0)) != "fila"
      ::Destroy()
      RETURN 0
   ENDIF
   DEFINE TIMER oTimer INTERVAL 150 OF Self ACTION IIf(oCtx:Tick() == 2, (oCtx:End(7),0),0)
   ACTIVATE DIALOG oCtx CENTERED RESULT nResult
   ::oLabel := NIL
   ::oCombo := NIL
   ::oBrowse := NIL
RETURN nResult

METHOD Tick() CLASS TFormProbe06
   ::nTicks := Int(::nTicks)+1
   ::oLabel:SetText("Actualizado")
RETURN Int(::nTicks)
