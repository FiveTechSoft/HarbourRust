// Mirrors the original VMYSL error: a literal ACTION reads numeric statics.
#include "hrgui.ch"
STATIC nLoginPass := 0
STATIC nLoginToggle := 0
FUNCTION Main()
   LOCAL f, nResult := 0
   DEFINE DIALOG f TITLE "Fix03 STATIC" SIZE 340,160
   @ 15,15 GET nLoginPass VALUE "abc" PASSWORD OF f SIZE 130,25
   @ 15,155 BUTTON nLoginToggle PROMPT "Mostrar" OF f SIZE 106,25 HANDLE ACTION GuiTogglePassword(nLoginPass,nLoginToggle)
   @ 60,15 BUTTON "Salir" OF f SIZE 100,25 ACTION CloseTest()
   ACTIVATE DIALOG f CENTERED RESULT nResult
RETURN 0

FUNCTION CloseTest()
   EndDialog(Int(HrGuiActiveForm()),0)
RETURN 0
#include "../../gui/logincontrols.prg"
