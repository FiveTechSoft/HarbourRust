#include "hbbuilder.ch"

// Formulario principal: sus controles y estadisticas pertenecen a la instancia.
CLASS TVmyslMenu FROM TForm
   DATA nQueries INIT 0
   DATA nDashLastValid INIT 0
   DATA nDashLastTotal INIT 0
   DATA nInManager INIT 0
   DATA nInViewer INIT 0
   DATA oMainMenu
   DATA oMenuOptions
   DATA oMenuHelp
   DATA oDashTotal
   DATA oDashQueries
   DATA oDashState
   METHOD ShowDashboard()
   METHOD RefreshDashboard()
   METHOD CanClose()
   METHOD OpenAdoViewer()
   METHOD ViewerStatus(nActive, nQueries, nLastValid, nLastTotal)
   METHOD About()
   METHOD Exit()
ENDCLASS

METHOD ShowDashboard() CLASS TVmyslMenu
   IF !Self:IsValid()
      MsgStop("No se pudo crear el menu principal")
      RETURN 0
   ENDIF
   SET THEME OF Self TO HR_THEME_MODERN
   DEFINE MENUBAR ::oMainMenu OF Self
   DEFINE POPUP ::oMenuOptions PROMPT "&Opciones" OF ::oMainMenu
   MENUITEM "&Visor ADO" OF ::oMenuOptions ACTION ::OpenAdoViewer()
   MENUSEPARATOR OF ::oMenuOptions
   MENUITEM "&Salir" OF ::oMenuOptions ACTION ::Exit()
   DEFINE POPUP ::oMenuHelp PROMPT "&Ayuda" OF ::oMainMenu
   MENUITEM "&Acerca de HarbourRust" OF ::oMenuHelp ACTION ::About()

   // Controles declarativos con el tema Modern existente.
   @ 14,24 SAY "VMYSL  /  HARBOURRUST" OF Self SIZE 570,28
   @ 14,647 SAY "Sesion de demostracion: admin" OF Self SIZE 242,28
   @ 47,24 SAY "Centro de herramientas" OF Self SIZE 850,27

   @ 86,24 GROUPBOX " Modulos " OF Self SIZE 208,360
   @ 122,43 BUTTON "Visor ADO" OF Self SIZE 170,49 ACTION ::OpenAdoViewer()
   @ 184,43 BUTTON "Acerca de" OF Self SIZE 170,38 ACTION ::About()
   @ 253,43 SAY "Acceso de demostracion" OF Self SIZE 170,26
   @ 390,43 BUTTON "Salir" OF Self SIZE 170,34 ACTION ::Exit()

   @ 86,250 GROUPBOX " Resumen de la sesion " OF Self SIZE 644,150
   @ 119,271 SAY "Registros de la ultima tabla" OF Self SIZE 276,24
   @ 158,271 SAY ::oDashTotal PROMPT "Sin consultar" OF Self SIZE 270,35
   @ 119,575 SAY "Consultas SQL de datos" OF Self SIZE 285,24
   @ 158,575 SAY ::oDashQueries PROMPT "0" OF Self SIZE 275,35

   @ 250,250 GROUPBOX " Visor ADO " OF Self SIZE 644,196
   @ 282,271 SAY "Explora bases y tablas de MySQL / MariaDB." OF Self SIZE 598,24
   @ 316,271 SAY "Consulta de registros en bloques y solo lectura." OF Self SIZE 598,24
   @ 357,271 BUTTON "Abrir visor ADO" OF Self SIZE 306,49 ACTION ::OpenAdoViewer()
   @ 457,24 SAY ::oDashState PROMPT "Listo para abrir el visor ADO." OF Self SIZE 866,28
   ::RefreshDashboard()
   ACTIVATE WINDOW Self CENTERED MAXIMIZED AUTOLAYOUT
RETURN 0

METHOD RefreshDashboard() CLASS TVmyslMenu
   LOCAL cTotal := "", cQueries := ""
   cTotal := "Sin consultar"
   IF Int(::nDashLastValid) == 1
      cTotal := AllTrim(Str(Int(::nDashLastTotal)))
   ENDIF
   cQueries := AllTrim(Str(Int(::nQueries)))
   ::oDashTotal:SetText(cTotal)
   ::oDashQueries:SetText(cQueries)
   IF Int(::nInViewer) == 1
      ::oDashState:SetText("Visor ADO abierto.")
   ELSEIF Int(::nInManager) == 1
      ::oDashState:SetText("Administrador de conexiones abierto.")
   ELSE
      ::oDashState:SetText("Sesion activa | Listo para abrir el visor ADO")
   ENDIF
RETURN 0

METHOD CanClose() CLASS TVmyslMenu
RETURN Int(::nInViewer) == 0 .AND. Int(::nInManager) == 0

METHOD About() CLASS TVmyslMenu
   MsgInfo(e"HarbourRust / VMYSL\r\nCompilador Harbour nativo desarrollado en Rust.\r\nGUI Win32, ADO/ODBC y visor de solo lectura.\r\nDemostracion de integracion - FiveTechSoft.")
RETURN 0

METHOD Exit() CLASS TVmyslMenu
   IF ::CanClose()
      ::Close()
   ENDIF
RETURN 0

METHOD OpenAdoViewer() CLASS TVmyslMenu
   LOCAL oManager
   IF !::CanClose()
      RETURN 0
   ENDIF
   ::nInManager := 1
   ::RefreshDashboard()
   DEFINE DIALOG oManager CLASS TVmyslConexion TITLE "VMYSL | Administrador de conexiones" SIZE 820,660
   oManager:OpenProfiles(Self, Int(::nQueries), Int(::nDashLastValid), Int(::nDashLastTotal))
   ::nQueries := Int(oManager:nQueries)
   ::nDashLastValid := Int(oManager:nDashLastValid)
   ::nDashLastTotal := Int(oManager:nDashLastTotal)
   ::nInViewer := 0
   ::nInManager := 0
   ::RefreshDashboard()
RETURN 0

METHOD ViewerStatus(nActive, nQueries, nLastValid, nLastTotal) CLASS TVmyslMenu
   ::nInViewer := Int(nActive)
   ::nQueries := Int(nQueries)
   ::nDashLastValid := Int(nLastValid)
   ::nDashLastTotal := Int(nLastTotal)
   ::RefreshDashboard()
RETURN 0
