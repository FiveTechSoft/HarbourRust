// Same constructor called with a TForm and two different derived forms.
// Edit and ComboBox exercise the sibling-only case (no base caller).
#include "hbbuilder.ch"

FUNCTION Main()
   LOCAL oBase, oFirst, oSecond, oLabel
   LOCAL nFirst := 0, nSecond := 0
   DEFINE DIALOG oBase TITLE "Fix06f - base" SIZE 380,210
   IF !oBase:IsValid()
      MsgStop("FAIL Fix06f: formulario base")
      RETURN 1
   ENDIF
   @ 12,12 SAY oLabel PROMPT "Base" OF oBase SIZE 340,25
   IF !oLabel:IsValid() .OR. HB_CStr(oLabel:cText) != "Base"
      oBase:Destroy()
      MsgStop("FAIL Fix06f: padre TForm")
      RETURN 1
   ENDIF
   oBase:Destroy()

   DEFINE DIALOG oFirst CLASS TFormProbe06fA TITLE "Fix06f - A" SIZE 380,210
   nFirst := oFirst:FillA()
   oFirst:Destroy()
   DEFINE DIALOG oSecond CLASS TFormProbe06fB TITLE "Fix06f - B" SIZE 380,210
   nSecond := oSecond:FillB()
   oSecond:Destroy()
   IF nFirst == 1 .AND. nSecond == 1
      MsgInfo("PASS Fix06f: padres base y derivados, controles independientes")
      RETURN 0
   ENDIF
   MsgStop("FAIL Fix06f: padre derivado")
RETURN 1

CLASS TFormProbe06fA FROM TForm
   METHOD FillA()
ENDCLASS

METHOD FillA() CLASS TFormProbe06fA
   LOCAL oDlg := Self
   LOCAL oLabel, oEdit, oCombo
   IF !oDlg:IsValid()
      RETURN 0
   ENDIF
   @ 12,12 SAY oLabel PROMPT "A" OF oDlg SIZE 340,25
   @ 44,12 GET oEdit VALUE "uno" OF oDlg SIZE 340,28
   @ 80,12 COMBOBOX oCombo OF oDlg SIZE 340,100
   oCombo:AddItem("primero")
   IF oLabel:IsValid() .AND. oEdit:IsValid() .AND. oCombo:IsValid()
      IF HB_CStr(oLabel:cText) == "A" .AND. HB_CStr(oEdit:Value) == "uno"
         IF HB_CStr(oCombo:Item(1)) == "primero"
            RETURN 1
         ENDIF
      ENDIF
   ENDIF
RETURN 0

CLASS TFormProbe06fB FROM TForm
   METHOD FillB()
ENDCLASS

METHOD FillB() CLASS TFormProbe06fB
   LOCAL oDlg := Self
   LOCAL oLabel, oEdit, oCombo
   IF !oDlg:IsValid()
      RETURN 0
   ENDIF
   @ 12,12 SAY oLabel PROMPT "B" OF oDlg SIZE 340,25
   @ 44,12 GET oEdit VALUE "dos" OF oDlg SIZE 340,28
   @ 80,12 COMBOBOX oCombo OF oDlg SIZE 340,100
   oCombo:AddItem("segundo")
   IF oLabel:IsValid() .AND. oEdit:IsValid() .AND. oCombo:IsValid()
      IF HB_CStr(oLabel:cText) == "B" .AND. HB_CStr(oEdit:Value) == "dos"
         IF HB_CStr(oCombo:Item(1)) == "segundo"
            RETURN 1
         ENDIF
      ENDIF
   ENDIF
RETURN 0
