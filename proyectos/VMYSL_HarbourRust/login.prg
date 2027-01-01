#include "hbbuilder.ch"

FUNCTION LoginDemo()
   LOCAL oDlg, oUser, oPass, oStatus, nResult := 0

   DEFINE DIALOG oDlg TITLE "VMYSL | Acceso" SIZE 570,430
   IF !oDlg:IsValid()
      MsgStop("No se pudo crear el acceso")
      RETURN 0
   ENDIF

   SET THEME OF oDlg TO 1
   @ 20,25 SAY "HARBOURRUST  /  VMYSL" OF oDlg SIZE 490,26
   @ 49,25 SAY "Bienvenido" OF oDlg SIZE 490,25
   @ 80,25 SAY "Inicia sesion para acceder a las herramientas." OF oDlg SIZE 490,24
   @ 112,23 GROUPBOX " Acceso a la aplicacion " OF oDlg SIZE 498,208
   @ 143,43 SAY "Usuario" OF oDlg SIZE 105,24
   @ 140,157 GET oUser VALUE "admin" OF oDlg SIZE 342,30
   @ 185,43 SAY "Clave" OF oDlg SIZE 105,24
   @ 182,157 GET oPass VALUE "123" PASSWORD REVEAL OF oDlg SIZE 228,30
   @ 222,43 SAY "Credenciales de demostracion precargadas." OF oDlg SIZE 456,24
   @ 334,25 SAY oStatus PROMPT "Acceso de demostracion" OF oDlg SIZE 498,24
   @ 262,157 BUTTON "Ingresar" OF oDlg SIZE 163,36 ;
      ACTION IIf(oUser:Value == "admin" .AND. oPass:Value == "123", ;
                (oPass:Clear(), oDlg:End(1), 0), ;
                (oStatus:SetText("Usuario o clave incorrectos. Intenta de nuevo."), ;
                 oPass:Clear(), ;
                 MsgStop("Usuario o clave incorrectos"), oPass:SetFocus(), 0))
   @ 262,333 BUTTON "Cancelar" OF oDlg SIZE 166,36 ACTION oDlg:End(0)

   ACTIVATE DIALOG oDlg CENTERED RESULT nResult
RETURN nResult
