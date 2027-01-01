// HarbourBuilder native ADO forms: reusable viewer and ODBC profiles.
#include "hbclass.ch"
#include "hbbuilder.ch"

// Visor ADO reutilizable: controles, navegacion y estado propios.
CLASS TADOViewer FROM TForm
   DATA nConnected INIT 0
   DATA oConnection
   DATA nPage INIT 0
   DATA nSize INIT 10
   DATA nCountValid INIT 0
   DATA nQueries INIT 0
   DATA nShownPage INIT 0
   DATA nTotal INIT 0
   DATA nLastPage INIT 0
   DATA nBaseSel INIT 0
   DATA nTableSel INIT 0
   DATA nBusy INIT 0
   DATA nPendingSelection INIT 0
   DATA oSelectionTimer
   DATA nDashLastValid INIT 0
   DATA nDashLastTotal INIT 0
   DATA nInViewer INIT 0
   DATA oBases
   DATA oTables
   DATA oData
   DATA oStatus
   DATA oSizeEdit
   DATA oViewerDatabase
   METHOD BeginConnectedViewer(oDb, nQueries, nLastValid, nLastTotal)
   METHOD RunConnectedViewer()
   METHOD CloseConnectedViewer()
   METHOD PopulateDatabases(oDb)
   METHOD OpenBase()
   METHOD LoadPage()
   METHOD OpenTable()
   METHOD BaseChanged()
   METHOD TableChanged()
   METHOD QueueSelection()
   METHOD CancelSelection()
   METHOD FlushSelection()
   METHOD FirstPage()
   METHOD LastPage()
   METHOD NextPage()
   METHOD PrevPage()
   METHOD ResetViewerSession()
   METHOD SafeOpenBase()
   METHOD SafeOpenTable()
   METHOD SafeLoadPage()
   METHOD SafeFirstPage()
   METHOD SafeLastPage()
   METHOD SafeNextPage()
   METHOD SafePrevPage()
   METHOD ApplySize()
   METHOD CloseRecordset(rs)
   METHOD CloseSession()
ENDCLASS


// The calling form supplies only its layout. The modal lifecycle owns the
// connection on every path, including failed listing, X and WM_QUIT.
METHOD BeginConnectedViewer(oDb, nQueries, nLastValid, nLastTotal) CLASS TADOViewer
   IF Int(::nInViewer) == 1
      RETURN 0
   ENDIF
   ::nQueries := Int(nQueries)
   ::nDashLastValid := Int(nLastValid)
   ::nDashLastTotal := Int(nLastTotal)
   ::nInViewer := 1
   ::ResetViewerSession()
   ::oConnection := TADOConnection():New()
   ::oConnection:Adopt(Int(oDb))
   IF !::IsValid()
      ::nInViewer := 0
      ::CloseSession()
      MsgStop("No se pudo abrir el visor ADO")
      RETURN 0
   ENDIF
RETURN 1

METHOD RunConnectedViewer() CLASS TADOViewer
   LOCAL nModalResult := 0
   // A selection notification arms this timer; no periodic SQL polling.
   // Its ACTION frame lives for the entire modal loop.
   DEFINE TIMER ::oSelectionTimer INTERVAL 600 OF Self ACTION ::FlushSelection()
   ::CancelSelection()
   IF ::PopulateDatabases(Int(::oConnection:pHandle)) == 0
      ::Destroy()
      ::CloseSession()
      ::nInViewer := 0
      MsgStop("Conexion abierta, pero no se pudieron listar las bases de datos.")
      RETURN 0
   ENDIF
   ::Center()
   ::AutoLayout()
   ::Maximize()
   nModalResult := ::ShowModal()
   IF Int(::nCountValid) == 1
      ::nDashLastValid := 1
      ::nDashLastTotal := Int(::nTotal)
   ENDIF
   ::nPendingSelection := 0
   ::CloseSession()
   ::nBusy := 0
   ::nInViewer := 0
RETURN 1

METHOD CloseConnectedViewer() CLASS TADOViewer
   IF Int(::nBusy) == 0 .AND. Int(::nInViewer) == 1
      ::CancelSelection()
      ::End(0)
   ENDIF
RETURN 0

METHOD PopulateDatabases(oDb) CLASS TADOViewer
   LOCAL cMsg := ""
   LOCAL rs, fields, fld, v, k := 0, cSql := ""
   cSql := "SHOW DATABASES"
   ::oBases:Clear()
   rs := ComCall(oDb,"Execute",cSql)
   IF rs == NIL
      cMsg := "Error SQL al consultar el servidor"
      ::oStatus:SetText( cMsg)
      RETURN 0
   ENDIF
   fields := ComGet(rs,"Fields")
   IF fields == NIL
      ::oStatus:SetText("ADO no devolvio los campos de las bases.")
      ::CloseRecordset(rs)
      RETURN 0
   ENDIF
   fld := ComGet(fields,"Item",0)
   IF fld == NIL
      ::oStatus:SetText("ADO no devolvio el nombre de la base.")
      ComRelease(fields)
      ::CloseRecordset(rs)
      RETURN 0
   ENDIF
   DO WHILE ! ComGet(rs,"EOF") .AND. k < 10000
      v := ComGet(fld,"Value")
      IF ValType(v) == "C"
         ::oBases:SetCell(k,0,v)
      ENDIF
      k := k + 1
      ComCall(rs,"MoveNext")
   ENDDO
   ComRelease(fld)
   ComRelease(fields)
   ::CloseRecordset(rs)
   IF k > 0
      ::oBases:Select(-1)
   ENDIF
   ::nConnected := 1
   cMsg := "Bases disponibles: " + AllTrim(Str(k))
   ::oStatus:SetText( cMsg)
RETURN 1

METHOD OpenBase() CLASS TADOViewer
   LOCAL cMsg := "", cBaseLabel := ""
   LOCAL rs, fields, fld, v, k := 0, cSql := ""
   LOCAL i := Int(::oBases:Selected())
   LOCAL oDb, cSchema := "", cIdent := ""
   IF Int(::nConnected) == 0 .OR. i < 0
      RETURN 0
   ENDIF
   ::nBaseSel := i
   ::nTableSel := -1
   ::nTotal := 0
   ::nCountValid := 0
   ::nLastPage := 0
   cSchema := HB_CStr(::oBases:GetCell(i,0))
   oDb := Int(::oConnection:pHandle)
   IF Int(::oConnection:pHandle) == 0
      RETURN 0
   ENDIF
   ::oViewerDatabase:SetText("Base de datos: sin seleccionar")
   ::oData:Clear()
   ::nPage := 0
   cIdent := StrTran(cSchema,"`","``")
   cSql := "SHOW TABLES FROM `" + cIdent
   cSql := cSql + "`"
   ::oTables:Clear()
   rs := ComCall(oDb,"Execute",cSql)
   IF rs == NIL
      cMsg := "Error SQL al consultar el servidor"
      ::oStatus:SetText( cMsg)
      RETURN 0
   ENDIF
   fields := ComGet(rs,"Fields")
   IF fields == NIL
      ::CloseRecordset(rs)
      ::oStatus:SetText("ADO no devolvio los campos de las tablas.")
      RETURN 0
   ENDIF
   fld := ComGet(fields,"Item",0)
   IF fld == NIL
      ComRelease(fields)
      ::CloseRecordset(rs)
      ::oStatus:SetText("ADO no devolvio el nombre de la tabla.")
      RETURN 0
   ENDIF
   DO WHILE ! ComGet(rs,"EOF") .AND. k < 10000
      v := ComGet(fld,"Value")
      IF ValType(v) == "C"
         ::oTables:SetCell(k,0,v)
      ENDIF
      k := k + 1
      ComCall(rs,"MoveNext")
   ENDDO
   ComRelease(fld)
   ComRelease(fields)
   ::CloseRecordset(rs)
   IF k > 0
      ::oTables:Select(-1)
      ::nTableSel := -1
   ENDIF
   cBaseLabel := "Base de datos: " + cSchema
   ::oViewerDatabase:SetText(cBaseLabel)
   cMsg := "Tablas disponibles: " + AllTrim(Str(k))
   ::oStatus:SetText( cMsg)
RETURN 0

METHOD LoadPage() CLASS TADOViewer
   LOCAL cMsg := "", cFrom := "", cHead := "", cValue := ""
   LOCAL rs, fs, fld, n := 0, j := 0, i := 0, v, sql := "", nCols := 0, nStart := 0, nEnd := 0, nPages := 0
   LOCAL oDb, cSchema := "", cTable := ""
   LOCAL cSchemaId := "", cTableId := "", cDetail := "", cDiag := ""
   LOCAL oErrors, oError, vErrCount, vErrDesc, vSchema, vTable
   LOCAL aFields := Array(128), nHeld := 0, nField := 0, k := 0
   LOCAL cAsc := "", cDesc := "", cKey := "", cMeta := "", nTake := 0, nBack := 0
   LOCAL ib := Int(::nBaseSel)
   LOCAL it := Int(::nTableSel)
   IF Int(::nConnected) == 0 .OR. ib < 0 .OR. it < 0
      RETURN 0
   ENDIF
   vSchema := ::oBases:GetCell(ib,0)
   vTable := ::oTables:GetCell(it,0)
   IF ValType(vSchema) != "C" .OR. ValType(vTable) != "C"
      ::oStatus:SetText("Seleccione nuevamente la base y la tabla")
      RETURN 0
   ENDIF
   cSchema := HB_CStr(vSchema)
   cTable := HB_CStr(vTable)
   IF Empty(cSchema) .OR. Empty(cTable)
      ::oStatus:SetText("Nombre de base o tabla vacio; seleccione de nuevo")
      RETURN 0
   ENDIF
   oDb := Int(::oConnection:pHandle)
   IF Int(::oConnection:pHandle) == 0
      RETURN 0
   ENDIF
   // Keep identifier escapes and concatenation in typed owned locals.
   cSchemaId := StrTran(cSchema,"`","``")
   cTableId := StrTran(cTable,"`","``")
   cFrom := " FROM `" + cSchemaId
   cFrom := cFrom + "`.`"
   cFrom := cFrom + cTableId
   cFrom := cFrom + "`"
   IF Int(::nCountValid) == 0
      sql := "SELECT CAST(COUNT(*) AS CHAR) AS hr_count" + cFrom
      ::nQueries := Int(::nQueries)+1
      rs := ComCall(oDb,"Execute",sql)
      IF rs == NIL
         // Preserve the HRESULT before further COM calls clear it.
         cMsg := "Error COUNT: " + HB_CStr(ComError())
         // ADO provides the underlying provider/MySQL error via Errors.
         oErrors := ComGet(oDb,"Errors")
         IF oErrors != NIL
            vErrCount := ComGet(oErrors,"Count")
            IF ValType(vErrCount) == "N"
               IF Int(vErrCount) > 0
                  oError := ComGet(oErrors,"Item",0)
                  IF oError != NIL
                     vErrDesc := ComGet(oError,"Description")
                     IF ValType(vErrDesc) == "C"
                        cDetail := HB_CStr(vErrDesc)
                     ENDIF
                     ComRelease(oError)
                  ENDIF
               ENDIF
            ENDIF
            ComRelease(oErrors)
         ENDIF
         cDiag := HB_CStr(cMsg)
         cDiag := cDiag + Chr(13) + Chr(10)
         cDiag := cDiag + sql
         IF ! Empty(cDetail)
            cDiag := cDiag + Chr(13) + Chr(10)
            cDiag := cDiag + cDetail
            cMsg := "Error COUNT: " + cDetail
         ENDIF
         ? cDiag
         ::oStatus:SetText(cMsg)
         MsgStop(cDiag)
         ::nPage := Int(::nShownPage)
         RETURN 0
      ENDIF
      fs := ComGet(rs,"Fields")
      IF fs == NIL
         ::CloseRecordset(rs)
         ::oStatus:SetText("ADO no devolvio los campos de COUNT.")
         RETURN 0
      ENDIF
      fld := ComGet(fs,"Item",0)
      IF fld == NIL
         ComRelease(fs)
         ::CloseRecordset(rs)
         ::oStatus:SetText("ADO no devolvio el campo COUNT.")
         RETURN 0
      ENDIF
      v := ComGet(fld,"Value")
      IF ValType(v) != "C"
         ::oStatus:SetText("Error: COUNT no devolvio texto")
         ComRelease(fld)
         ComRelease(fs)
         ::CloseRecordset(rs)
         RETURN 0
      ENDIF
      cValue := HB_CStr(v)
      IF Empty(cValue)
         ::oStatus:SetText("Error: COUNT vacio")
         ComRelease(fld)
         ComRelease(fs)
         ::CloseRecordset(rs)
         RETURN 0
      ENDIF
      ::nTotal := 0
      FOR j := 1 TO Len(cValue)
         ::nTotal := Int(::nTotal)*10 + Asc(SubStr(cValue,j,1))-48
      NEXT
      ComRelease(fld)
      ComRelease(fs)
      ::CloseRecordset(rs)
      ::nCountValid := 1
      ::nDashLastValid := 1
      ::nDashLastTotal := Int(::nTotal)
   ENDIF
   ::nLastPage := 0
   IF Int(::nTotal) > 0
      ::nLastPage := Max(0,Int(::nTotal)-Int(::nSize))
   ENDIF
   IF Int(::nPage) < 0
      ::nPage := 0
   ENDIF
   IF Int(::nPage) > Int(::nLastPage)
      ::nPage := Int(::nLastPage)
   ENDIF
   // SHOW INDEX accepts escaped identifiers, without dynamic SubStr.
   cMeta := "SHOW INDEX"+cFrom+" WHERE Key_name = 'PRIMARY'"
   ::nQueries := Int(::nQueries)+1
   rs := ComCall(oDb,"Execute",cMeta)
   IF rs == NIL
      cMsg := "Error clave primaria: "+HB_CStr(ComError())
      ::oStatus:SetText(cMsg)
      ::nPage := Int(::nShownPage)
      RETURN 0
   ENDIF
   fs := ComGet(rs,"Fields")
   IF fs == NIL
      ::CloseRecordset(rs)
      ::nPage := Int(::nShownPage)
      ::oStatus:SetText("ADO no devolvio los campos de la clave primaria.")
      RETURN 0
   ENDIF
   fld := ComGet(fs,"Item",4)
   IF fld == NIL
      ComRelease(fs)
      ::CloseRecordset(rs)
      ::nPage := Int(::nShownPage)
      ::oStatus:SetText("ADO no devolvio el campo de la clave primaria.")
      RETURN 0
   ENDIF
   DO WHILE ! ComGet(rs,"EOF")
      cKey := "`"+StrTran(HB_CStr(ComGet(fld,"Value")),"`","``")+"`"
      IF ! Empty(cAsc)
         cAsc := cAsc+","
         cDesc := cDesc+","
      ENDIF
      cAsc := cAsc+cKey+" ASC"
      cDesc := cDesc+cKey+" DESC"
      ComCall(rs,"MoveNext")
   ENDDO
   ComRelease(fld)
   ComRelease(fs)
   ::CloseRecordset(rs)
   nTake := Min(Int(::nSize),Max(0,Int(::nTotal)-Int(::nPage)))
   IF Empty(cAsc)
      IF Int(::nPage) > 0
         ::oStatus:SetText("Sin clave primaria: navegacion estable no disponible")
         ::nPage := Int(::nShownPage)
         RETURN 0
      ENDIF
      sql := "SELECT *"+cFrom+" LIMIT "+AllTrim(Str(nTake))
   ELSE
      nBack := Max(0,Int(::nTotal)-Int(::nPage)-nTake)
      IF nBack < Int(::nPage)
         sql := "SELECT * FROM (SELECT *"+cFrom+" ORDER BY "+cDesc+" LIMIT "+AllTrim(Str(nTake))+" OFFSET "+AllTrim(Str(nBack))+") AS hr_page ORDER BY "+cAsc
      ELSE
         sql := "SELECT *"+cFrom+" ORDER BY "+cAsc+" LIMIT "+AllTrim(Str(nTake))+" OFFSET "+AllTrim(Str(Int(::nPage)))
      ENDIF
   ENDIF
   ::nQueries := Int(::nQueries)+1
   rs := ComCall(oDb,"Execute",sql)
   IF rs == NIL
      cMsg := "Error SELECT: "+HB_CStr(ComError())
      ::oStatus:SetText(cMsg)
      ::nPage := Int(::nShownPage)
      RETURN 0
   ENDIF
   fs := ComGet(rs,"Fields")
   IF fs == NIL
      ::CloseRecordset(rs)
      ::nPage := Int(::nShownPage)
      ::oStatus:SetText("ADO no devolvio los campos de SELECT.")
      RETURN 0
   ENDIF
   n := Int(ComGet(fs,"Count"))
   nCols := Int(::oData:ColCount())
   ::oData:BeginUpdate()
   ::oData:Clear()
   FOR j := 0 TO Min(n,128)-1
      fld := ComGet(fs,"Item",j)
      IF fld == NIL
         FOR k := 1 TO nHeld
            nField := Int(aFields[k])
            ComRelease(nField)
         NEXT
         ComRelease(fs)
         ::CloseRecordset(rs)
         ::oData:Clear()
         ::oData:EndUpdate()
         ::nPage := Int(::nShownPage)
         ::oStatus:SetText("ADO no devolvio el encabezado del campo.")
         RETURN 0
      ENDIF
      // Keep one owned Field handle per column for the life of this page.
      // The Value property follows the current Recordset row.
      aFields[j+1] := Int(fld)
      nHeld := nHeld + 1
      cHead := HB_CStr(ComGet(fld,"Name"))
      IF j >= nCols
         ::oData:AddColumn(cHead,"",130,0)
      ELSE
         ::oData:SetHeader(j,cHead)
         ::oData:SetColProp(j,"nWidth",130)
      ENDIF
   NEXT
   FOR j := n TO nCols-1
      ::oData:SetHeader(j,"")
      ::oData:SetColProp(j,"nWidth",1)
   NEXT
   DO WHILE ! ComGet(rs,"EOF") .AND. i < Int(::nSize)
      FOR j := 0 TO Min(n,128)-1
         nField := Int(aFields[j+1])
         v := ComGet(nField,"Value")
         cValue := ""
         IF v == NIL
            cValue := HB_CStr(ComError())
            IF Empty(cValue)
               cValue := "NULL"
            ELSE
               cValue := "[Error COM]"
            ENDIF
         ELSE
            IF ValType(v) == "C"
               cValue := HB_CStr(v)
            ELSE
               IF ValType(v) == "N" .OR. ValType(v) == "D"
                  cValue := HB_CStr(v)
               ELSE
                  IF ValType(v) == "L"
                     IF v
                        cValue := "TRUE"
                     ELSE
                        cValue := "FALSE"
                     ENDIF
                  ELSE
                     cValue := "[" + ValType(v) + "]"
                  ENDIF
               ENDIF
            ENDIF
         ENDIF
         ::oData:SetCell(i,j,cValue)
      NEXT
      i := i+1
      ComCall(rs,"MoveNext")
   ENDDO
   FOR k := 1 TO nHeld
      nField := Int(aFields[k])
      ComRelease(nField)
   NEXT
   ComRelease(fs)
   ::CloseRecordset(rs)
   ::oData:EndUpdate()
   ::nShownPage := Int(::nPage)
   nStart := 0
   nEnd := 0
   nPages := 0
   IF Int(::nTotal) > 0
      nPages := Int((Int(::nTotal)-1)/Int(::nSize))+1
   ENDIF
   IF i > 0
      nStart := Int(::nPage)+1
      nEnd := Int(::nPage)+i
   ENDIF
   cMsg := cSchema+" / "+cTable+" | Registros: "+AllTrim(Str(nStart))+"-"+AllTrim(Str(nEnd))+" de "+AllTrim(Str(Int(::nTotal)))+" | Bloque de "+AllTrim(Str(Int(::nSize)))
   IF n > 128
      cMsg := cMsg+" | Limite GUI: 128 campos"
   ENDIF
   cMsg := cMsg+" | SQL: "+AllTrim(Str(Int(::nQueries)))
   ::oStatus:SetText(cMsg)
RETURN 0

METHOD OpenTable() CLASS TADOViewer
   LOCAL i := Int(::oTables:Selected())
   IF i >= 0
      ::nTableSel := i
      ::nCountValid := 0
      ::nShownPage := 0
      ::nPage := 0
      ::LoadPage()
   ENDIF
RETURN 0

METHOD FirstPage() CLASS TADOViewer
   ::nPage := 0
   ::LoadPage()
RETURN 0

METHOD LastPage() CLASS TADOViewer
   ::nPage := Int(::nLastPage)
   ::LoadPage()
RETURN 0

METHOD NextPage() CLASS TADOViewer
   IF Int(::nPage) < Int(::nLastPage)
      ::nPage := Min(Int(::nLastPage),Int(::nPage)+Int(::nSize))
      ::LoadPage()
   ENDIF
RETURN 0

METHOD PrevPage() CLASS TADOViewer
   IF Int(::nPage) > 0
      ::nPage := Max(0,Int(::nPage)-Int(::nSize))
      ::LoadPage()
   ENDIF
RETURN 0


METHOD ResetViewerSession() CLASS TADOViewer
   // The previous modal destroyed its controls and released COM handles.
   ::nConnected := 0
   ::nPage := 0
   ::nShownPage := 0
   ::nSize := 10
   ::nTotal := 0
   ::nCountValid := 0
   ::nLastPage := 0
   ::nBaseSel := -1
   ::nTableSel := -1
   ::nBusy := 0
   ::nPendingSelection := 0
RETURN 0

// Profile registry: one versioned value, no stored passwords.
// Record: name 64, driver 128, host 128, port 5, user 64 = 389 bytes.
METHOD SafeOpenBase() CLASS TADOViewer
   IF Int(::nBusy) == 0
      ::CancelSelection()
      ::nBusy := 1
      ::OpenBase()
      ::nBusy := 0
   ENDIF
RETURN 0

METHOD SafeOpenTable() CLASS TADOViewer
   IF Int(::nBusy) == 0
      ::CancelSelection()
      IF Int(::oBases:Selected()) != Int(::nBaseSel)
         // Never open a table from the previous base while a new one is pending.
         ::SafeOpenBase()
         RETURN 0
      ENDIF
      ::nBusy := 1
      ::OpenTable()
      ::nBusy := 0
   ENDIF
RETURN 0

METHOD SafeLoadPage() CLASS TADOViewer
   IF Int(::nBusy) == 0
      ::nBusy := 1
      ::nCountValid := 0
      ::LoadPage()
      ::nBusy := 0
   ENDIF
RETURN 0

METHOD SafeFirstPage() CLASS TADOViewer
   IF Int(::nBusy) == 0
      ::nBusy := 1
      ::FirstPage()
      ::nBusy := 0
   ENDIF
RETURN 0

METHOD SafeLastPage() CLASS TADOViewer
   IF Int(::nBusy) == 0
      ::nBusy := 1
      ::LastPage()
      ::nBusy := 0
   ENDIF
RETURN 0

METHOD SafeNextPage() CLASS TADOViewer
   IF Int(::nBusy) == 0
      ::nBusy := 1
      ::NextPage()
      ::nBusy := 0
   ENDIF
RETURN 0

METHOD SafePrevPage() CLASS TADOViewer
   IF Int(::nBusy) == 0
      ::nBusy := 1
      ::PrevPage()
      ::nBusy := 0
   ENDIF
RETURN 0

METHOD ApplySize() CLASS TADOViewer
   LOCAL c := AllTrim(HB_CStr(::oSizeEdit:cText))
   LOCAL k := 0, j := 0, d := 0
   IF Int(::nBusy) != 0
      RETURN 0
   ENDIF
   IF Len(c) == 0 .OR. Len(c) > 3
      ::oStatus:SetText("Indique entre 1 y 500 registros")
      RETURN 0
   ENDIF
   FOR j := 1 TO Len(c)
      d := Asc(SubStr(c,j,1))-48
      IF d < 0 .OR. d > 9
         ::oStatus:SetText("Indique un numero entero")
         RETURN 0
      ENDIF
      k := k*10+d
   NEXT
   IF k < 1 .OR. k > 500
      ::oStatus:SetText("Indique entre 1 y 500 registros")
      RETURN 0
   ENDIF
   ::nSize := Int(k)
   ::nPage := 0
   ::nShownPage := 0
   ::nBusy := 1
   ::LoadPage()
   ::nBusy := 0
RETURN 0
METHOD CloseRecordset(rs) CLASS TADOViewer
   IF rs != NIL
      ComCall(rs,"Close")
      ComRelease(rs)
   ENDIF
RETURN 0

METHOD CloseSession() CLASS TADOViewer
   ::oConnection:Close()
   ::nConnected := 0
RETURN 0

// Native Browse OnChange only schedules work. Rapid letters/arrows reset
// the one-shot timer; SQL runs after selection settles, never in OnChange.
METHOD BaseChanged() CLASS TADOViewer
   ::QueueSelection()
RETURN 0

METHOD TableChanged() CLASS TADOViewer
   ::QueueSelection()
RETURN 0

METHOD QueueSelection() CLASS TADOViewer
   IF Int(::nConnected) == 1 .AND. Int(::nBusy) == 0
      IF ::oSelectionTimer:IsValid()
         ::nPendingSelection := 1
         ::oSelectionTimer:RestartTimer()
      ENDIF
   ENDIF
RETURN 0

METHOD CancelSelection() CLASS TADOViewer
   ::nPendingSelection := 0
   IF ::oSelectionTimer:IsValid()
      ::oSelectionTimer:StopTimer()
   ENDIF
RETURN 0

METHOD FlushSelection() CLASS TADOViewer
   LOCAL nPending := Int(::nPendingSelection)
   LOCAL ib := -1, it := -1
   // Disarm before doing synchronous ADO. Never leave a periodic timer.
   ::CancelSelection()
   IF nPending == 0 .OR. Int(::nConnected) == 0 .OR. Int(::nBusy) != 0
      RETURN 0
   ENDIF
   ib := Int(::oBases:Selected())
   IF ib < 0
      RETURN 0
   ENDIF
   IF ib != Int(::nBaseSel)
      ::SafeOpenBase()
      RETURN 0
   ENDIF
   it := Int(::oTables:Selected())
   IF it >= 0 .AND. it != Int(::nTableSel)
      ::SafeOpenTable()
   ENDIF
RETURN 0

// Componente de perfiles ADO/ODBC, sin dependencia de VMYSL.
CLASS TADOProfiles FROM TForm
   DATA nQueries INIT 0
   DATA nDashLastValid INIT 0
   DATA nDashLastTotal INIT 0
   DATA nInViewer INIT 0
   DATA nProfileSelected INIT 0
   DATA nProfileBusy INIT 0
   DATA nCatalogSeen INIT 0
   DATA cCatalogKey INIT ""
   DATA oProfileCombo
   DATA oProfileName
   DATA oProfileDriver
   DATA oProfileDriverCombo
   DATA oProfileDsnCombo
   DATA oProfileDsn
   DATA oProfileHost
   DATA oProfilePort
   DATA oProfileUser
   DATA oProfilePass
   DATA oProfileStatus
   METHOD CloseProfiles()
   METHOD BuildDsnConnection()
   METHOD OpenConnectionFor()
   METHOD ProfileReadCatalog()
   METHOD ProfileWriteCatalog(cValue)
   METHOD ProfileRefreshOdbc()
   METHOD ProfileReload()
   METHOD ProfileDriverSelect()
   METHOD ProfileDsnSelect()
   METHOD ProfileBlank()
   METHOD ProfileSelect()
   METHOD ProfileRefresh(nSelect)
   METHOD ProfileValidate()
   METHOD ProfileRecord()
   METHOD ProfileSave(nMode)
   METHOD ProfileDelete()
ENDCLASS


METHOD CloseProfiles() CLASS TADOProfiles
   IF Int(::nProfileBusy) == 0
      ::End(0)
   ENDIF
RETURN 0

METHOD BuildDsnConnection() CLASS TADOProfiles
   LOCAL cDsn := AllTrim(HB_CStr(::oProfileDsn:cText))
   LOCAL cUser := AllTrim(HB_CStr(::oProfileUser:cText))
   LOCAL cPass := HB_CStr(::oProfilePass:cText)
   LOCAL cConn := ""
   cConn := "DSN={"+StrTran(cDsn,"}","}}")+"};"
   IF !Empty(cUser)
      cConn := cConn + "UID={"+StrTran(cUser,"}","}}")+"};"
   ENDIF
   IF !Empty(cPass)
      cConn := cConn + "PWD={"+StrTran(cPass,"}","}}")+"};"
   ENDIF
RETURN cConn

METHOD OpenConnectionFor() CLASS TADOProfiles
   LOCAL oDb := TADOConnection():New()
   LOCAL nOpen := 0
   LOCAL c := AllTrim(HB_CStr(::oProfileDriver:cText))
   LOCAL cServer := AllTrim(HB_CStr(::oProfileHost:cText))
   LOCAL cPort := AllTrim(HB_CStr(::oProfilePort:cText))
   LOCAL cUser := AllTrim(HB_CStr(::oProfileUser:cText))
   LOCAL cPass := HB_CStr(::oProfilePass:cText)
   LOCAL cConn := "", cMsg := ""
   IF !Empty(AllTrim(HB_CStr(::oProfileDsn:cText)))
      cConn := HB_CStr(::BuildDsnConnection())
   ELSE
      IF Empty(c) .OR. Empty(cServer) .OR. Empty(cPort) .OR. Empty(cUser)
         ::oProfileStatus:SetText( "Complete controlador, servidor, puerto y usuario")
         RETURN 0
      ENDIF
      cConn := "DRIVER={"+StrTran(c,"}","}}")+"};SERVER={"+StrTran(cServer,"}","}}")+"};PORT={"+StrTran(cPort,"}","}}")+"};UID={"+StrTran(cUser,"}","}}")+"};PWD={"+StrTran(cPass,"}","}}")+"};SSLMODE=PREFERRED;"
   ENDIF
   nOpen := oDb:OpenConnection(cConn)
   IF nOpen == -1
      cMsg := "CreateObject ADO: " + HB_CStr(ComError())
      ::oProfileStatus:SetText(cMsg)
      RETURN 0
   ENDIF
   IF nOpen == -2
      ::oProfileStatus:SetText("ADO no devolvio el estado de conexion")
      RETURN 0
   ENDIF
   IF nOpen != 1
      ::oProfileStatus:SetText("No se pudo conectar. Revise servidor, controlador y credenciales.")
      RETURN 0
   ENDIF
RETURN oDb:Detach()

METHOD ProfileReadCatalog() CLASS TADOProfiles
   LOCAL shell, v
   LOCAL cData := ""
   IF Empty(HB_CStr(::cCatalogKey))
      RETURN "!"
   ENDIF
   shell := CreateObject("WScript.Shell")
   IF shell == NIL
      RETURN "!"
   ENDIF
   v := ComCall(shell,"RegRead",HB_CStr(::cCatalogKey))
   ComRelease(shell)
   IF v == NIL
      IF Int(::nCatalogSeen) == 1
         RETURN "!"
      ENDIF
      cData := "VMYSL1:"
      cData := cData + PadR("MySQL local",64)
      cData := cData + PadR("MySQL ODBC 26.10 Unicode Driver",128)
      cData := cData + PadR("localhost",128)
      cData := cData + PadR("3306",5)
      cData := cData + PadR("root",64)
      RETURN cData
   ENDIF
   IF ValType(v) != "C"
      RETURN "!"
   ENDIF
   cData := HB_CStr(v)
   IF Len(cData) < 7 .OR. Len(cData) > 12455
      RETURN "!"
   ENDIF
   IF SubStr(cData,1,7) != "VMYSL1:" .OR. Len(cData) != 7+389*Int((Len(cData)-7)/389)
      RETURN "!"
   ENDIF
   ::nCatalogSeen := 1
RETURN cData

METHOD ProfileWriteCatalog(cValue) CLASS TADOProfiles
   LOCAL shell, v
   LOCAL cData := HB_CStr(cValue), cRead := ""
   IF Empty(HB_CStr(::cCatalogKey))
      RETURN 0
   ENDIF
   shell := CreateObject("WScript.Shell")
   IF shell == NIL
      RETURN 0
   ENDIF
   ComCall(shell,"RegWrite",HB_CStr(::cCatalogKey),HB_CStr(cData),"REG_SZ")
   v := ComCall(shell,"RegRead",HB_CStr(::cCatalogKey))
   ComRelease(shell)
   IF ValType(v) != "C"
      RETURN 0
   ENDIF
   cRead := HB_CStr(v)
   IF !(cRead == cData)
      RETURN 0
   ENDIF
   ::nCatalogSeen := 1
RETURN 1

// Discovery lists are independent from the saved VMYSL profile catalog.
METHOD ProfileRefreshOdbc() CLASS TADOProfiles
   LOCAL n := 0, m := 0, i := 0, cItem := ""
   ::oProfileDriverCombo:Clear()
   ::oProfileDsnCombo:Clear()
   ::oProfileDsnCombo:AddItem("Sin DSN (captura manual)")
   n := Int(ODBCDriverCount())
   FOR i := 1 TO n
      cItem := HB_CStr(ODBCDriverName(i))
      IF !Empty(cItem)
         ::oProfileDriverCombo:AddItem(cItem)
      ENDIF
   NEXT
   m := Int(ODBCDataSourceCount())
   FOR i := 1 TO m
      cItem := HB_CStr(ODBCDataSourceName(i))
      IF !Empty(cItem)
         ::oProfileDsnCombo:AddItem(cItem)
      ENDIF
   NEXT
   IF n < 0 .OR. m < 0
      RETURN 0
   ENDIF
RETURN 1

METHOD ProfileReload() CLASS TADOProfiles
   LOCAL nOk := Int(::ProfileRefreshOdbc())
   ::ProfileRefresh(1)
   IF nOk == 0
      ::oProfileStatus:SetText("No se pudo enumerar todo ODBC. La captura manual sigue disponible.")
   ENDIF
RETURN 0

METHOD ProfileDriverSelect() CLASS TADOProfiles
   LOCAL i := Int(::oProfileDriverCombo:Value)
   IF i > 0
      ::oProfileDriver:SetText(HB_CStr(::oProfileDriverCombo:Item(i)))
      ::oProfileDsn:SetText("")
      ::oProfileDsnCombo:SetIndex(1)
      ::oProfileStatus:SetText("Controlador seleccionado. Capture servidor, puerto y usuario.")
   ENDIF
RETURN 0

METHOD ProfileDsnSelect() CLASS TADOProfiles
   LOCAL i := Int(::oProfileDsnCombo:Value)
   IF i == 1
      ::oProfileDsn:SetText("")
      ::oProfileStatus:SetText("Captura manual de servidor habilitada.")
   ELSEIF i > 1
      ::oProfileDsn:SetText(HB_CStr(::oProfileDsnCombo:Item(i)))
      ::oProfileDriver:SetText("")
      ::oProfileDriverCombo:SetIndex(0)
      ::oProfileUser:SetText("")
      ::oProfilePass:Clear()
      ::oProfileStatus:SetText("DSN seleccionado. Se usara su configuracion de Windows.")
   ENDIF
RETURN 0

METHOD ProfileBlank() CLASS TADOProfiles
   ::nProfileSelected := 0
   ::oProfileDriverCombo:SetIndex(0)
   ::oProfileDsnCombo:SetIndex(1)
   ::oProfileDsn:SetText("")
   ::oProfileCombo:SetIndex(0)
   ::oProfileName:SetText("")
   ::oProfileDriver:SetText("MySQL ODBC 26.10 Unicode Driver")
   ::oProfileHost:SetText("localhost")
   ::oProfilePort:SetText("3306")
   ::oProfileUser:SetText("root")
   ::oProfilePass:Clear()
   ::oProfileStatus:SetText("Escriba los datos y pulse Agregar.")
RETURN 0

METHOD ProfileSelect() CLASS TADOProfiles
   LOCAL cData := "", cName := "", cItem := "", cDriver := ""
   LOCAL n := 0, i := 0, p := 0
   IF Int(::nProfileBusy) == 1
      RETURN 0
   ENDIF
   i := Int(::oProfileCombo:Value)
   IF i < 1
      ::ProfileBlank()
      RETURN 0
   ENDIF
   cData := HB_CStr(::ProfileReadCatalog())
   IF cData == "!"
      ::oProfileStatus:SetText("No se pudo leer el catalogo. Cierre y vuelva a abrir.")
      ::nProfileSelected := 0
      RETURN 0
   ENDIF
   n := Int((Len(cData)-7)/389)
   IF i > n
      ::ProfileBlank()
      RETURN 0
   ENDIF
   p := 8+(i-1)*389
   cName := AllTrim(SubStr(cData,p,64))
   cItem := HB_CStr(::oProfileCombo:Item(i))
   IF !(cName == cItem)
      ::ProfileBlank()
      ::oProfileStatus:SetText("El catalogo cambio. Pulse Actualizar lista.")
      RETURN 0
   ENDIF
   ::nProfileSelected := i
   ::oProfileName:SetText(cName)
   cDriver := AllTrim(SubStr(cData,p+64,128))
   ::oProfileDriverCombo:SetIndex(0)
   ::oProfileDsnCombo:SetIndex(0)
   IF Left(cDriver,5) == "@DSN:"
      ::oProfileDsn:SetText(SubStr(cDriver,6,Len(cDriver)-5))
      ::oProfileDriver:SetText("")
   ELSE
      ::oProfileDsn:SetText("")
      ::oProfileDriver:SetText(cDriver)
   ENDIF
   ::oProfileHost:SetText(AllTrim(SubStr(cData,p+192,128)))
   ::oProfilePort:SetText(AllTrim(SubStr(cData,p+320,5)))
   ::oProfileUser:SetText(AllTrim(SubStr(cData,p+325,64)))
   ::oProfilePass:Clear()
   ::oProfileStatus:SetText("Perfil seleccionado. Escriba la clave y pulse Conectar.")
RETURN 0

METHOD ProfileRefresh(nSelect) CLASS TADOProfiles
   LOCAL cData := "", cName := ""
   LOCAL n := 0, i := 0, p := 0
   ::nProfileBusy := 1
   ::oProfileCombo:Clear()
   cData := HB_CStr(::ProfileReadCatalog())
   IF cData == "!"
      ::nProfileBusy := 0
      ::ProfileBlank()
      ::oProfileStatus:SetText("Catalogo no disponible. No se guardaran cambios.")
      RETURN 0
   ENDIF
   n := Int((Len(cData)-7)/389)
   FOR i := 1 TO n
      p := 8+(i-1)*389
      cName := AllTrim(SubStr(cData,p,64))
      ::oProfileCombo:AddItem(cName)
   NEXT
   ::nProfileBusy := 0
   IF n > 0 .AND. nSelect > 0
      ::oProfileCombo:SetIndex(Min(n,nSelect))
      ::ProfileSelect()
   ELSE
      ::ProfileBlank()
   ENDIF
RETURN 0

METHOD ProfileValidate() CLASS TADOProfiles
   LOCAL cName := AllTrim(HB_CStr(::oProfileName:cText))
   LOCAL cDsn := AllTrim(HB_CStr(::oProfileDsn:cText))
   LOCAL cDriver := AllTrim(HB_CStr(::oProfileDriver:cText))
   LOCAL cHost := AllTrim(HB_CStr(::oProfileHost:cText))
   LOCAL cPort := AllTrim(HB_CStr(::oProfilePort:cText))
   LOCAL cUser := AllTrim(HB_CStr(::oProfileUser:cText))
   LOCAL i := 0, d := 0, nPortValue := 0
   IF Empty(cName)
      MsgStop("Capture un nombre para la conexion.")
      RETURN 0
   ENDIF
   IF Len(cName)>64 .OR. Len(cDriver)>128 .OR. Len(cHost)>128 .OR. Len(cPort)>5 .OR. Len(cUser)>64 .OR. Len(cDsn)>32
      MsgStop("Longitud maxima: nombre y usuario 64, controlador y servidor 128, puerto 5, DSN 32.")
      RETURN 0
   ENDIF
   IF !Empty(cDsn)
      RETURN 1
   ENDIF
   IF Empty(cDriver) .OR. Empty(cHost) .OR. Empty(cPort) .OR. Empty(cUser)
      MsgStop("Complete controlador, servidor, puerto y usuario, o seleccione un DSN.")
      RETURN 0
   ENDIF
   IF Left(cDriver,5) == "@DSN:"
      MsgStop("Use el campo DSN para conexiones registradas en Windows.")
      RETURN 0
   ENDIF
   FOR i := 1 TO Len(cPort)
      d := Asc(SubStr(cPort,i,1))-48
      IF d < 0 .OR. d > 9
         MsgStop("El puerto debe ser un numero entre 1 y 65535.")
         RETURN 0
      ENDIF
      nPortValue := nPortValue*10+d
   NEXT
   IF nPortValue < 1 .OR. nPortValue > 65535
      MsgStop("El puerto debe ser un numero entre 1 y 65535.")
      RETURN 0
   ENDIF
RETURN 1

METHOD ProfileRecord() CLASS TADOProfiles
   LOCAL cRecord := "", cDsn := AllTrim(HB_CStr(::oProfileDsn:cText))
   LOCAL cDriver := ""
   cRecord := PadR(AllTrim(HB_CStr(::oProfileName:cText)),64)
   IF !Empty(cDsn)
      cDriver := "@DSN:" + cDsn
      cRecord := cRecord + PadR(cDriver,128)
   ELSE
      cRecord := cRecord + PadR(AllTrim(HB_CStr(::oProfileDriver:cText)),128)
   ENDIF
   cRecord := cRecord + PadR(AllTrim(HB_CStr(::oProfileHost:cText)),128)
   cRecord := cRecord + PadR(AllTrim(HB_CStr(::oProfilePort:cText)),5)
   cRecord := cRecord + PadR(AllTrim(HB_CStr(::oProfileUser:cText)),64)
RETURN cRecord

METHOD ProfileSave(nMode) CLASS TADOProfiles
   LOCAL cData := "", cRecord := "", cNew := "", cName := "", cOther := "", cItem := ""
   LOCAL n := 0, i := 0, p := 0, nTarget := 0
   IF ::ProfileValidate() == 0
      RETURN 0
   ENDIF
   cData := HB_CStr(::ProfileReadCatalog())
   IF cData == "!"
      MsgStop("No se pudo leer el catalogo. No se guardaron cambios.")
      RETURN 0
   ENDIF
   n := Int((Len(cData)-7)/389)
   IF nMode == 1
      IF n >= 32
         MsgStop("Limite de 32 perfiles de conexion.")
         RETURN 0
      ENDIF
      nTarget := n+1
   ELSE
      nTarget := Int(::nProfileSelected)
      IF nTarget < 1 .OR. nTarget > n
         MsgStop("Seleccione primero la conexion que desea modificar.")
         RETURN 0
      ENDIF
      p := 8+(nTarget-1)*389
      cItem := HB_CStr(::oProfileCombo:Item(nTarget))
      cOther := AllTrim(SubStr(cData,p,64))
      IF !(cOther == cItem)
         MsgStop("El catalogo cambio. Pulse Actualizar lista.")
         RETURN 0
      ENDIF
   ENDIF
   cName := AllTrim(HB_CStr(::oProfileName:cText))
   FOR i := 1 TO n
      IF i != nTarget
         p := 8+(i-1)*389
         cOther := AllTrim(SubStr(cData,p,64))
         IF Upper(cOther) == Upper(cName)
            MsgStop("Ya existe una conexion con ese nombre.")
            RETURN 0
         ENDIF
      ENDIF
   NEXT
   cRecord := HB_CStr(::ProfileRecord())
   IF Len(cRecord) != 389
      MsgStop("No se pudo codificar el perfil. Revise los datos.")
      RETURN 0
   ENDIF
   IF nMode == 1
      cNew := cData + cRecord
   ELSE
      p := 8+(nTarget-1)*389
      cNew := Left(cData,p-1)+cRecord
      IF nTarget < n
         cNew := cNew + SubStr(cData,p+389,Len(cData)-p-388)
      ENDIF
   ENDIF
   IF ::ProfileWriteCatalog(cNew) == 0
      MsgStop("No se pudo guardar el perfil en el registro de Windows.")
      RETURN 0
   ENDIF
   ::ProfileRefresh(nTarget)
   ::oProfileStatus:SetText("Conexion guardada. La clave no se almacena.")
RETURN 0

METHOD ProfileDelete() CLASS TADOProfiles
   LOCAL cData := "", cNew := "", cItem := "", cName := ""
   LOCAL i := Int(::nProfileSelected), n := 0, p := 0
   cData := HB_CStr(::ProfileReadCatalog())
   IF cData == "!"
      MsgStop("No se pudo leer el catalogo.")
      RETURN 0
   ENDIF
   n := Int((Len(cData)-7)/389)
   IF i < 1 .OR. i > n
      MsgStop("Seleccione la conexion que desea borrar.")
      RETURN 0
   ENDIF
   p := 8+(i-1)*389
   cItem := HB_CStr(::oProfileCombo:Item(i))
   cName := AllTrim(SubStr(cData,p,64))
   IF !(cName == cItem)
      MsgStop("El catalogo cambio. Pulse Actualizar lista.")
      RETURN 0
   ENDIF
   IF !MsgYesNo("Borrar este perfil de conexion? No se borraran bases ni tablas.")
      RETURN 0
   ENDIF
   cNew := Left(cData,p-1)
   IF i < n
      cNew := cNew + SubStr(cData,p+389,Len(cData)-p-388)
   ENDIF
   IF ::ProfileWriteCatalog(cNew) == 0
      MsgStop("No se pudo guardar el cambio.")
      RETURN 0
   ENDIF
   ::ProfileRefresh(Min(i,n-1))
   ::oProfileStatus:SetText("Perfil eliminado del catalogo.")
RETURN 0
