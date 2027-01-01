// Regressions for native wrappers with local numeric indexes and
// owned strings from a typed local and a tagged native property.
#include "hbbuilder.ch"

FUNCTION Main()
   LOCAL oDlg, oCombo, oBrowse, oLabel, v
   LOCAL i := 1, nRow := 0, nCol := 0
   LOCAL cText := "", cActual := ""
   DEFINE DIALOG oDlg TITLE "Fix06d - argumentos" SIZE 380,210
   IF !oDlg:IsValid()
      MsgStop("FAIL Fix06d: formulario")
      RETURN 1
   ENDIF
   @ 12,12 COMBOBOX oCombo OF oDlg SIZE 340,110
   @ 49,12 BROWSE oBrowse OF oDlg SIZE 340,100
   @ 155,12 SAY oLabel PROMPT "dinamico" OF oDlg SIZE 340,28
   oCombo:AddItem("primero")
   oCombo:AddItem("segundo")
   // Item has no literal index at any call site in this probe.
   cActual := HB_CStr(oCombo:Item(i))
   IF cActual != "primero"
      oDlg:Destroy()
      MsgStop("FAIL Fix06d: Item con indice local")
      RETURN 1
   ENDIF
   ADD COLUMN "Campo" OF oBrowse DATA "" WIDTH 150 ALIGN 0
   cText := AllTrim(Str(49))
   oBrowse:SetCell(nRow,nCol,cText)
   cActual := HB_CStr(oBrowse:GetCell(nRow,nCol))
   IF cActual != "49"
      oDlg:Destroy()
      MsgStop("FAIL Fix06d: celda de cadena propia")
      RETURN 1
   ENDIF
   // A property returns Dyn. SetCell's other caller establishes StrOwn.
   v := oLabel:cText
   IF ValType(v) != "C"
      oDlg:Destroy()
      MsgStop("FAIL Fix06d: propiedad")
      RETURN 1
   ENDIF
   oBrowse:SetCell(nRow,nCol,v)
   cActual := HB_CStr(oBrowse:GetCell(nRow,nCol))
   IF cActual != "dinamico" .OR. HB_CStr(v) != "dinamico"
      oDlg:Destroy()
      MsgStop("FAIL Fix06d: copia de cadena dinamica")
      RETURN 1
   ENDIF
   oDlg:Destroy()
   MsgInfo("PASS Fix06d: indices locales y cadenas en controles")
RETURN 0
