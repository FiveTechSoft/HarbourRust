// Windows x64: compile + optional interactive smoke test.
#include "hrgui.ch"

STATIC nDemoForm := 0
STATIC nDemoGet := 0
STATIC nDemoPass := 0
STATIC nDemoCombo := 0
STATIC nDemoStatus := 0

FUNCTION Main()
   LOCAL f, b, cName := "admin", cPass := "123", nResult := 0, nGrid := 0
   DEFINE DIALOG f TITLE "GUI declarativa" SIZE 490,360
   IF f == NIL
      RETURN 0
   ENDIF
   nDemoForm := Int(f)
   SET THEME OF f TO 1
   @ 15,15 GROUPBOX "Acceso" OF f SIZE 440,130
   @ 40,30 SAY "Usuario" OF f SIZE 100,25
   @ 40,135 GET nDemoGet VAR cName OF f SIZE 280,28
   @ 80,30 SAY "Clave" OF f SIZE 100,25
   @ 80,135 GET nDemoPass VAR cPass PASSWORD OF f SIZE 280,28
   @ 156,15 COMBOBOX nDemoCombo OF f SIZE 220,100 ON CHANGE DemoChange()
   ComboAddItem(nDemoCombo,"MySQL local")
   ComboSetIndex(nDemoCombo,1)
   @ 195,15 BROWSE nGrid OF f SIZE 440,76
   ADD COLUMN "Campo" OF nGrid DATA "" WIDTH 400 ALIGN 0
   @ 280,15 SAY nDemoStatus PROMPT "Listo" OF f SIZE 200,28
   @ 280,225 BUTTON b PROMPT "Aceptar" OF f SIZE 108,30 ACTION DemoAccept()
   @ 280,340 BUTTON b PROMPT "Cancelar" OF f SIZE 108,30 ACTION EndDialog(nDemoForm,0)
   ACTIVATE DIALOG f CENTERED RESULT nResult
RETURN 0

FUNCTION DemoChange()
   ControlSet(nDemoStatus,"cText","Conexion seleccionada")
RETURN 0

FUNCTION DemoAccept()
   LOCAL cName := "", cPass := ""
   READ GET nDemoGet INTO cName
   READ GET nDemoPass INTO cPass
   IF cName == "admin" .AND. cPass == "123"
      EndDialog(nDemoForm,1)
   ELSE
      MsgStop("Credenciales incorrectas")
   ENDIF
RETURN 0
