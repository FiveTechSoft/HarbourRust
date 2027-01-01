#include "hbbuilder.ch"

// Formulario VMYSL: solo la presentacion. ADO y paginacion
// pertenecen a la clase reutilizable TADOViewer.
CLASS TVmyslVisor FROM TADOViewer
   METHOD ShowConnectedViewer(oDb, cProfile, nQueries, nLastValid, nLastTotal)
ENDCLASS

METHOD ShowConnectedViewer(oDb, cProfile, nQueries, nLastValid, nLastTotal) CLASS TVmyslVisor
   LOCAL cHeader := ""
   IF ::BeginConnectedViewer(Int(oDb), Int(nQueries), Int(nLastValid), Int(nLastTotal)) == 0
      RETURN 0
   ENDIF
   SET THEME OF Self TO HR_THEME_KMANAGER
   cHeader := "Conexion: " + HB_CStr(cProfile)
   @ 12,12 SAY cHeader OF Self SIZE 460,30
   @ 12,480 SAY ::oViewerDatabase PROMPT "Base de datos: sin seleccionar" OF Self SIZE 380,30
   @ 12,880 BUTTON "Volver a conexiones" OF Self SIZE 210,32 ACTION ::CloseConnectedViewer()
   @ 55,12 SAY "Bases de datos" OF Self SIZE 520,25
   @ 55,560 SAY "Tablas" OF Self SIZE 520,25
   @ 82,12 BROWSE ::oBases OF Self SIZE 530,150 ON CHANGE ::BaseChanged()
   @ 82,560 BROWSE ::oTables OF Self SIZE 530,150 ON CHANGE ::TableChanged()
   ADD COLUMN "Base de datos" OF ::oBases DATA "" WIDTH 500 ALIGN 0
   ADD COLUMN "Tabla" OF ::oTables DATA "" WIDTH 500 ALIGN 0
   @ 240,12 BUTTON "Abrir base" OF Self SIZE 180,32 ACTION ::SafeOpenBase()
   @ 240,560 BUTTON "Abrir tabla" OF Self SIZE 180,32 ACTION ::SafeOpenTable()
   @ 280,12 SAY "Registros (solo lectura)" OF Self SIZE 1000,25
   @ 307,12 BROWSE ::oData OF Self SIZE 1078,338
   ADD COLUMN "Campo" OF ::oData DATA "" WIDTH 130 ALIGN 0
   @ 655,12 BUTTON "Inicio" OF Self SIZE 150,32 ACTION ::SafeFirstPage()
   @ 655,175 BUTTON "Anterior" OF Self SIZE 150,32 ACTION ::SafePrevPage()
   @ 655,340 BUTTON "Siguiente" OF Self SIZE 150,32 ACTION ::SafeNextPage()
   @ 655,505 BUTTON "Final" OF Self SIZE 150,32 ACTION ::SafeLastPage()
   @ 655,670 BUTTON "Actualizar" OF Self SIZE 150,32 ACTION ::SafeLoadPage()
   @ 655,835 SAY "Por pagina" OF Self SIZE 85,28
   @ 655,920 GET ::oSizeEdit VALUE "10" OF Self SIZE 55,28
   @ 655,985 BUTTON "Aplicar" OF Self SIZE 105,32 ACTION ::ApplySize()
   @ 695,12 SAY ::oStatus PROMPT "Use una cuenta MySQL de solo lectura" OF Self SIZE 1078,28
RETURN ::RunConnectedViewer()
