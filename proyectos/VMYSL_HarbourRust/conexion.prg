#include "hbbuilder.ch"

// Formulario de conexiones VMYSL. Hereda el catalogo y las
// operaciones ADO/ODBC de TADOProfiles; solo integra menu y visor.
CLASS TVmyslConexion FROM TADOProfiles
   DATA oMenu
   METHOD OpenProfiles(oMenu, nQueries, nLastValid, nLastTotal)
   METHOD ProfileConnect()
ENDCLASS

METHOD OpenProfiles(oMenu, nQueries, nLastValid, nLastTotal) CLASS TVmyslConexion
   LOCAL nResult := 0
   ::nQueries := Int(nQueries)
   ::nDashLastValid := Int(nLastValid)
   ::nDashLastTotal := Int(nLastTotal)
   IF !Self:IsValid()
      MsgStop("No se pudo abrir el administrador de conexiones.")
      RETURN 0
   ENDIF
   ::oMenu := oMenu
   ::cCatalogKey := "HKCU\Software\HarbourRust\VMYSL\ConnectionsV1"
   SET THEME OF Self TO HR_THEME_MODERN
   @ 14,24 SAY "CONEXIONES  /  VISOR ADO" OF Self SIZE 750,28
   @ 47,24 SAY "Seleccione un perfil, un DSN de Windows o capture un servidor MySQL / MariaDB." OF Self SIZE 750,25
   @ 90,24 SAY "Conexiones registradas" OF Self SIZE 220,26
   @ 85,250 COMBOBOX ::oProfileCombo OF Self SIZE 360,220 ON CHANGE ::ProfileSelect()
   @ 85,622 BUTTON "Actualizar lista" OF Self SIZE 152,32 ACTION ::ProfileReload()
   @ 132,24 GROUPBOX " Datos de conexion " OF Self SIZE 750,385
   @ 163,44 SAY "Nombre del perfil" OF Self SIZE 172,26
   @ 159,226 GET ::oProfileName VALUE "" OF Self SIZE 525,30
   @ 201,44 SAY "ODBC instalados" OF Self SIZE 172,26
   @ 197,226 COMBOBOX ::oProfileDriverCombo OF Self SIZE 525,225 ON CHANGE ::ProfileDriverSelect()
   @ 239,44 SAY "Controlador ODBC" OF Self SIZE 172,26
   @ 235,226 GET ::oProfileDriver VALUE "" OF Self SIZE 525,30
   @ 277,44 SAY "DSN de Windows" OF Self SIZE 172,26
   @ 273,226 COMBOBOX ::oProfileDsnCombo OF Self SIZE 525,225 ON CHANGE ::ProfileDsnSelect()
   @ 315,44 SAY "DSN (opcional)" OF Self SIZE 172,26
   @ 311,226 GET ::oProfileDsn VALUE "" OF Self SIZE 525,30
   @ 353,44 SAY "Servidor" OF Self SIZE 172,26
   @ 349,226 GET ::oProfileHost VALUE "" OF Self SIZE 325,30
   @ 353,568 SAY "Puerto" OF Self SIZE 65,26
   @ 349,635 GET ::oProfilePort VALUE "" OF Self SIZE 116,30
   @ 391,44 SAY "Usuario (DSN opcional)" OF Self SIZE 172,26
   @ 387,226 GET ::oProfileUser VALUE "" OF Self SIZE 525,30
   @ 429,44 SAY "Clave del servidor" OF Self SIZE 172,26
   @ 425,226 GET ::oProfilePass VALUE "" PASSWORD OF Self SIZE 525,30
   @ 463,226 SAY "DSN lleno: usa su configuracion. Vacio: usa servidor y puerto." OF Self SIZE 525,22
   @ 486,226 SAY "La clave se solicita al conectar. No se guarda." OF Self SIZE 525,22
   @ 530,24 BUTTON "Nuevo" OF Self SIZE 108,36 ACTION ::ProfileBlank()
   @ 530,141 BUTTON "Agregar" OF Self SIZE 108,36 ACTION ::ProfileSave(1)
   @ 530,258 BUTTON "Modificar" OF Self SIZE 108,36 ACTION ::ProfileSave(2)
   @ 530,375 BUTTON "Borrar" OF Self SIZE 108,36 ACTION ::ProfileDelete()
   @ 530,504 BUTTON "Conectar" OF Self SIZE 155,36 ACTION ::ProfileConnect()
   @ 530,668 BUTTON "Volver" OF Self SIZE 106,36 ACTION ::CloseProfiles()
   @ 579,24 SAY ::oProfileStatus PROMPT "" OF Self SIZE 750,28
   ::ProfileReload()
   ACTIVATE DIALOG Self CENTERED RESULT nResult
RETURN 0

METHOD ProfileConnect() CLASS TVmyslConexion
   LOCAL oDb, oViewer
   LOCAL nResult := 0
   LOCAL cProfile := ""
   IF Int(::nProfileBusy) == 1 .OR. Int(::nInViewer) == 1
      RETURN 0
   ENDIF
   IF ::ProfileValidate() == 0
      RETURN 0
   ENDIF
   ::nProfileBusy := 1
   ::oProfileStatus:SetText("Conectando al servidor...")
   oDb := ::OpenConnectionFor()
   IF Int(oDb) == 0
      ::nProfileBusy := 0
      MsgStop("No se pudo conectar. Revise los datos y la clave.")
      ::oProfilePass:SetFocus()
      RETURN 0
   ENDIF
   ::oProfilePass:Clear()
   ::oProfileStatus:SetText("Conexion correcta. Abriendo visor ADO.")
   cProfile := AllTrim(HB_CStr(::oProfileName:cText))
   ::nInViewer := 1
   ::oMenu:ViewerStatus(1, Int(::nQueries), Int(::nDashLastValid), Int(::nDashLastTotal))
   DEFINE DIALOG oViewer CLASS TVmyslVisor TITLE "VMYSL - Visor ADO / HarbourRust" SIZE 1120,800
   nResult := oViewer:ShowConnectedViewer(Int(oDb), cProfile, Int(::nQueries), Int(::nDashLastValid), Int(::nDashLastTotal))
   ::nQueries := Int(oViewer:nQueries)
   ::nDashLastValid := Int(oViewer:nDashLastValid)
   ::nDashLastTotal := Int(oViewer:nDashLastTotal)
   ::nInViewer := 0
   ::oMenu:ViewerStatus(0, Int(::nQueries), Int(::nDashLastValid), Int(::nDashLastTotal))
   IF nResult == 1
      ::oProfileStatus:SetText("Visor cerrado. Seleccione otra conexion o vuelva al menu.")
   ELSE
      ::oProfileStatus:SetText("No se pudo abrir el visor. Revise la conexion.")
   ENDIF
   ::nProfileBusy := 0
RETURN 0
