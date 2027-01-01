// Native HarbourRust subset of HarbourBuilder TDBFTable (FiveTech, MIT).
// Inherits the existing TDatabase from adoconnection.prg.
// Select() is resolved by the compiler in ordinary functions.
#include "hbclass.ch"
#include "dbinfo.ch"

FUNCTION HrDbCurrentArea()
RETURN Select()

FUNCTION HrDbFindArea(cName)
RETURN Select(HB_CStr(cName))

CLASS TDBFTable FROM TDatabase
   DATA cDriver INIT "DBF"
   DATA cFileName INIT ""
   DATA cIndexFile INIT ""
   DATA cAlias INIT "HRDBF"
   DATA cRDD INIT "DBFCDX"
   DATA cLastError INIT ""
   DATA lReadOnly INIT .T.
   DATA lShared INIT .F.
   DATA nOwned INIT 0
   DATA nWritable INIT 0
   DATA cBoundAlias INIT ""
   ACCESS nArea INLINE Int(::pHandle)
   ACCESS lConnected INLINE ::IsConnected()
   METHOD LastError() INLINE ::cLastError
   METHOD IsConnected()
   METHOD Open()
   METHOD Attach(cName)
   METHOD Close()
   METHOD EnterArea()
   METHOD GoTop()
   METHOD GoBottom()
   METHOD Refresh()
   METHOD Skip(n)
   METHOD GoTo(nRec)
   METHOD RecNo()
   METHOD RecCount()
   METHOD Eof()
   METHOD Bof()
   METHOD FieldGet(nField)
   METHOD FieldCount()
   METHOD FieldPos(cName)
   METHOD FieldName(nField)
   METHOD FieldType(nField)
   METHOD FieldLen(nField)
   METHOD FieldDec(nField)
   METHOD Deleted()
   METHOD Found()
   METHOD Seek(xKey)
   METHOD CreateIndex(cFile, cKey)
   METHOD CreateTag(cFile, cTag, cKey)
#ifdef HR_DBF_ORDER_V0052B
   METHOD ReplaceTag(cFile,cTag,cKey)
   METHOD RetireLastTag(cTag,cBag)
#endif
#ifdef HR_DBF_CUSTOM_ORDERS
   METHOD SetOrderConditions(cFor,lDescending,lCustom)
   METHOD AddOrderKey()
   METHOD DeleteOrderKey()
#endif
#ifdef HR_DBF_ORDER_MANAGEMENT
   METHOD DestroyTag(cTag,cBag)
   METHOD SetOrderDescend(lDesc)
   METHOD KeyCountRaw()
#endif
   METHOD AddIndex(cFile)
   METHOD SetOrder(nOrder)
   METHOD SetTag(cTag)
   METHOD EnterLockArea()
   METHOD RLock()
   METHOD FLock()
   METHOD Unlock()
   METHOD Append()
   METHOD Delete()
   METHOD Recall()
   METHOD FieldPut(nField, xValue)
   METHOD Commit()
   METHOD CheckWritableExclusive()
   // B13: metadata, controlling order, explicit record locks and maintenance.
#ifdef HR_DBF_TRANSFER
   METHOD CopyStructure(cPath)
   METHOD ExportSnapshot(cPath)
#endif
#ifdef HR_DBF_CSV
   METHOD ExportCsv(cPath)
   METHOD ImportCsv(cPath)
#endif
#ifdef HR_DBF_SORTTOTAL
   METHOD SortTo(cPath,cKeys)
   METHOD TotalTo(cPath,cKey,cFields)
#endif
#ifdef HR_DBF_SDF
   METHOD ExportSdf(cPath)
   METHOD ImportSdf(cPath)
#endif
#ifdef HR_DBF_IMPORT
   METHOD AppendFrom(cPath)
#endif
   METHOD Structure()
   METHOD DbInfo(nInfo)
   METHOD RddName()
#ifdef HR_DBF_RDDINFO
   METHOD Dbf()
   METHOD DbDriver() INLINE ::RddName()
   METHOD RddInfo(nInfo)
#endif
#ifdef HR_DBF_RECORDINFO
   METHOD DbFieldInfo(nInfo,nField)
   METHOD DbRecordInfo(nInfo,nRecord)
   METHOD RecSize()
#endif
#ifdef HR_DBF_NETERR
   METHOD Header()
   METHOD LUpdate()
   METHOD NetErr(lNew)
#endif
   METHOD FilterText()
   METHOD Relation(nRelation)
   METHOD RSelect(nRelation)
#ifdef HR_DBF_DATASOURCE_VIRTUAL_QUERY
   METHOD FilterBy(nField,cOperator,xValue)
   METHOD ClearFilter()
#endif
   METHOD OrderName()
   METHOD OrderNumber()
   METHOD OrderCount()
   METHOD OrderBagName()
   METHOD OrderBagExt()
   METHOD IndexKey()
   METHOD OrderFor()
   METHOD OrderIsUnique()
   METHOD OrderDescend()
   METHOD OrderKeyValue()
   METHOD OrderInfo(nInfo)
   METHOD KeyCount()
   METHOD KeyNo()
   METHOD KeyCountFor(xOrder)
   METHOD KeyNoFor(xOrder)
   METHOD KeyGoTo(nKey)
   METHOD SkipUnique(nDirection)
   METHOD Scope(nBoundary)
   METHOD SetScope(nBoundary, xBound)
   METHOD ClearScope(nBoundary)
   METHOD ClearIndexes()
   METHOD LockRecord(nRec)
   METHOD UnlockRecord(nRec)
   METHOD LockList()
   METHOD EnterMaintenanceArea()
   METHOD Pack()
   METHOD Zap()
   METHOD Reindex()
ENDCLASS

METHOD IsConnected() CLASS TDBFTable
   IF Int(::pHandle) == 0
      RETURN .F.
   ENDIF
RETURN HrDbFindArea(::cBoundAlias) == Int(::pHandle)

METHOD Attach(cName) CLASS TDBFTable
   LOCAL nFound := HrDbFindArea(cName)
   IF Int(::pHandle) != 0
      ::cLastError := "Close the current binding first"
      RETURN .F.
   ENDIF
   IF nFound == 0
      ::cLastError := "Alias is not open"
      RETURN .F.
   ENDIF
   ::cAlias := cName
   ::cBoundAlias := cName
   ::pHandle := nFound
   ::lReadOnly := .T.
   ::cLastError := ""
RETURN .T.

METHOD Open() CLASS TDBFTable
   LOCAL cPath := HB_CStr(::cFileName)
   LOCAL cIndex := HB_CStr(::cIndexFile)
   LOCAL cOpenAlias := HB_CStr(::cAlias)
   LOCAL cDriver := Upper(HB_CStr(::cRDD))
   IF Int(::pHandle) != 0
      ::cLastError := "Close the current binding first"
      RETURN .F.
   ENDIF
   IF Len(cPath) == 0
      ::cLastError := "Missing DBF path"
      RETURN .F.
   ENDIF
   IF Len(cOpenAlias) == 0 .OR. Len(cOpenAlias) > 63 .OR. HrDbFindArea(HB_CStr(::cAlias)) != 0
      ::cLastError := "Expected a free alias of 1 to 63 bytes"
      RETURN .F.
   ENDIF
   IF cDriver != "DBFCDX" .AND. cDriver != "DBFNTX"
      ::cLastError := "Expected DBFCDX or DBFNTX"
      RETURN .F.
   ENDIF
   IF ::lShared != .T. .AND. ::lShared != .F.
      ::cLastError := "Expected a logical lShared"
      RETURN .F.
   ENDIF
   IF ::lReadOnly == .T.
      IF cDriver == "DBFCDX"
         IF ::lShared == .T.
            dbUseArea(.T., "DBFCDX", cPath, cOpenAlias, .T., .T.)
         ELSE
            dbUseArea(.T., "DBFCDX", cPath, cOpenAlias, .F., .T.)
         ENDIF
      ELSE
         IF ::lShared == .T.
            dbUseArea(.T., "DBFNTX", cPath, cOpenAlias, .T., .T.)
         ELSE
            dbUseArea(.T., "DBFNTX", cPath, cOpenAlias, .F., .T.)
         ENDIF
      ENDIF
   ELSE
      IF ::lReadOnly != .F.
         ::cLastError := "Expected a logical lReadOnly"
         RETURN .F.
      ENDIF
      IF cDriver == "DBFCDX"
         IF ::lShared == .T.
            dbUseArea(.T., "DBFCDX", cPath, cOpenAlias, .T., .F.)
         ELSE
            dbUseArea(.T., "DBFCDX", cPath, cOpenAlias, .F., .F.)
         ENDIF
      ELSE
         IF ::lShared == .T.
            dbUseArea(.T., "DBFNTX", cPath, cOpenAlias, .T., .F.)
         ELSE
            dbUseArea(.T., "DBFNTX", cPath, cOpenAlias, .F., .F.)
         ENDIF
      ENDIF
      ::nWritable := 1
   ENDIF
   // Use the controlling order of this newly opened work area.
   IF Len(cIndex) > 0
      OrdListAdd(cIndex)
   ENDIF
   ::pHandle := HrDbCurrentArea()
   ::cBoundAlias := ::cAlias
   ::nOwned := 1
   ::cLastError := ""
RETURN .T.

METHOD EnterArea() CLASS TDBFTable
   LOCAL nPrevious := HrDbCurrentArea()
   IF !::IsConnected()
      ::cLastError := "DBF area missing or changed"
      RETURN 0
   ENDIF
   dbSelectArea(Int(::pHandle))
   ::cLastError := ""
RETURN nPrevious

METHOD Close() CLASS TDBFTable
   LOCAL nPrevious := 0
   IF Int(::nOwned) == 1
      nPrevious := ::EnterArea()
      IF nPrevious > 0
         dbCloseArea()
         dbSelectArea(Int(nPrevious))
      ENDIF
   ENDIF
   ::pHandle := 0
   ::nOwned := 0
   ::nWritable := 0
   ::cBoundAlias := ""
RETURN NIL

METHOD GoTop() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      dbGoTop()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD GoBottom() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      dbGoBottom()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD Refresh() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL lResult := .F.
   IF nPrevious > 0
      lResult := dbRefresh()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN lResult

METHOD Skip(n) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      dbSkip(Int(n))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD GoTo(nRec) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      dbGoTo(Int(nRec))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD RecNo() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := RecNo()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD RecCount() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := RecCount()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD Eof() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := .T.
   IF nPrevious > 0
      xResult := Eof()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD Bof() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := .T.
   IF nPrevious > 0
      xResult := Bof()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD FieldGet(nField) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := NIL
   IF nPrevious > 0
      xResult := FieldGet(Int(nField))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD FieldCount() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := FCount()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD FieldPos(cName) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := FieldPos(HB_CStr(cName))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD Deleted() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := .F.
   IF nPrevious > 0
      xResult := Deleted()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD Found() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := .F.
   IF nPrevious > 0
      xResult := Found()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD Seek(xKey) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := .F.
   IF nPrevious > 0
      xResult := dbSeek(xKey)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD CreateIndex(cFile, cKey) CLASS TDBFTable
   LOCAL cPath := HB_CStr(cFile)
   LOCAL cExpr := HB_CStr(cKey)
   LOCAL nPrevious := 0
   IF Int(::nWritable) != 1
      ::cLastError := "Index creation requires an owned writable table"
      RETURN NIL
   ENDIF
   IF Len(cPath) == 0 .OR. Len(cExpr) == 0
      ::cLastError := "Missing index filename or key"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      dbCreateIndex(cPath, cExpr)
      ::cIndexFile := cPath
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD CreateTag(cFile, cTag, cKey) CLASS TDBFTable
   LOCAL cPath := HB_CStr(cFile)
   LOCAL cName := HB_CStr(cTag)
   LOCAL cExpr := HB_CStr(cKey)
   LOCAL nPrevious := 0
   IF Int(::nWritable) != 1
      ::cLastError := "Index creation requires an owned writable table"
      RETURN NIL
   ENDIF
   IF Len(cExpr) == 0
      ::cLastError := "Missing index key"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      OrdCreate(cPath, cName, cExpr)
      ::cIndexFile := cPath
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

#ifdef HR_DBF_ORDER_V0052B
METHOD ReplaceTag(cFile,cTag,cKey) CLASS TDBFTable
   LOCAL nPrevious := 0
   IF Int(::nWritable) != 1
      ::cLastError := "Tag replacement requires an owned writable table"
      RETURN NIL
   ENDIF
   nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      OrdCreate(HB_CStr(cFile),HB_CStr(cTag),HB_CStr(cKey),.T.)
      ::cIndexFile := HB_CStr(cFile)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD RetireLastTag(cTag,cBag) CLASS TDBFTable
   LOCAL nPrevious := 0
   LOCAL lResult := .F.
   IF Int(::nWritable) != 1
      ::cLastError := "Tag retirement requires an owned writable table"
      RETURN .F.
   ENDIF
   nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      lResult := OrdDestroy(HB_CStr(cTag),HB_CStr(cBag),.T.)
      dbSelectArea(Int(nPrevious))
   ENDIF
   IF !lResult
      ::cLastError := "Tag retirement rejected"
   ENDIF
RETURN lResult
#endif

METHOD Append() CLASS TDBFTable
   LOCAL nPrevious := 0
   IF Int(::nWritable) != 1
      ::cLastError := "Writes require an owned writable table"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      dbAppend()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD Delete() CLASS TDBFTable
   LOCAL nPrevious := 0
   IF Int(::nWritable) != 1
      ::cLastError := "Writes require an owned writable table"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      dbDelete()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD Recall() CLASS TDBFTable
   LOCAL nPrevious := 0
   IF Int(::nWritable) != 1
      ::cLastError := "Writes require an owned writable table"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      dbRecall()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD FieldPut(nField, xValue) CLASS TDBFTable
   LOCAL nPrevious := 0
   IF Int(::nWritable) != 1
      ::cLastError := "Writes require an owned writable table"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      FieldPut(Int(nField), xValue)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD Commit() CLASS TDBFTable
   LOCAL nPrevious := 0
   IF Int(::nWritable) != 1
      ::cLastError := "Writes require an owned writable table"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      dbCommit()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

// Validate the live handle, not configurable lShared/lReadOnly DATA.
// This predicate never acquires a lock, changes a record or owns a new area.
METHOD CheckWritableExclusive() CLASS TDBFTable
   LOCAL nPrevious := 0
   LOCAL lResult := .F.
   IF Int(::nOwned) != 1 .OR. Int(::nWritable) != 1
      ::cLastError := "Writes require an owned writable table"
      RETURN .F.
   ENDIF
   nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      IF DbInfo(DBI_ISREADONLY) != .F.
         ::cLastError := "Writes require a writable open area"
      ELSEIF DbInfo(DBI_SHARED) != .F.
         ::cLastError := "Writes require an exclusive table"
      ELSE
         lResult := .T.
      ENDIF
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN lResult

METHOD FieldName(nField) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := FieldName(Int(nField))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD FieldType(nField) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := FieldType(Int(nField))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD FieldLen(nField) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := FieldLen(Int(nField))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD FieldDec(nField) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := FieldDec(Int(nField))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult



METHOD AddIndex(cFile) CLASS TDBFTable
   LOCAL cPath := HB_CStr(cFile)
   LOCAL nPrevious := ::EnterArea()
   LOCAL lResult := .F.
   IF nPrevious > 0
      lResult := OrdListAdd(cPath)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN lResult

METHOD SetOrder(nOrder) CLASS TDBFTable
   LOCAL nPrevious := ::EnterArea()
   IF nPrevious > 0
      dbSetOrder(Int(nOrder))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

METHOD SetTag(cTag) CLASS TDBFTable
   LOCAL cName := HB_CStr(cTag)
   LOCAL nPrevious := ::EnterArea()
   LOCAL xResult := NIL
   IF nPrevious > 0
      xResult := OrdSetFocus(cName)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult


// B15D: a borrowed Attach() object is an observer, not a second lock
// owner. Restore the caller area even when the live handle is read-only.
METHOD EnterLockArea() CLASS TDBFTable
   LOCAL nPrevious := 0
   IF Int(::nOwned)!=1 .OR. Int(::nWritable)!=1
      ::cLastError := "Lock operation requires an owned writable table"
      RETURN 0
   ENDIF
   nPrevious := Int(::EnterArea())
   IF nPrevious>0
      IF DbInfo(DBI_ISREADONLY)!=.F.
         dbSelectArea(Int(nPrevious))
         ::cLastError := "Lock operation requires a writable open area"
         RETURN 0
      ENDIF
   ENDIF
RETURN nPrevious

METHOD RLock() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterLockArea())
   LOCAL lResult := .F.
   IF nPrevious > 0
      lResult := RLock()
      dbSelectArea(Int(nPrevious))
      IF !lResult
         ::cLastError := "Record lock unavailable"
      ENDIF
   ENDIF
RETURN lResult

METHOD FLock() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterLockArea())
   LOCAL lResult := .F.
   IF nPrevious > 0
      lResult := FLock()
      dbSelectArea(Int(nPrevious))
      IF !lResult
         ::cLastError := "File lock unavailable"
      ENDIF
   ENDIF
RETURN lResult

METHOD Unlock() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterLockArea())
   IF nPrevious > 0
      dbUnlock()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

// B13 adapters. All queries address this instance's live alias, not the
// caller's selected area. Explicit Close remains the existing lifetime API.
METHOD Structure() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL aResult := {{"", "", 0, 0}}
   IF nPrevious > 0
      aResult := DbStruct()
      dbSelectArea(Int(nPrevious))
   ELSE
      ASize(aResult, 0)
   ENDIF
RETURN aResult

#ifdef HR_DBF_TRANSFER
// B16D exports only a plain DBF; preserve the caller's area and cursor.
// Destination must not exist. Runtime provides the single-file safety gate.
METHOD CopyStructure(cPath) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL cTarget := HB_CStr(cPath)
   LOCAL lOk := .F.
   IF nPrevious > 0
      lOk := HrDbCopyStructure(cTarget)
      dbSelectArea(Int(nPrevious))
      IF !lOk
         ::cLastError := "DBF structure export rejected or failed"
      ENDIF
   ENDIF
RETURN lOk

METHOD ExportSnapshot(cPath) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL cTarget := HB_CStr(cPath)
   LOCAL lOk := .F.
   IF nPrevious > 0
      lOk := HrDbExportSnapshot(cTarget)
      dbSelectArea(Int(nPrevious))
      IF !lOk
         ::cLastError := "DBF snapshot export rejected or failed"
      ENDIF
   ENDIF
RETURN lOk
#endif

#ifdef HR_DBF_CSV
METHOD ExportCsv(cPath) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL cTarget := HB_CStr(cPath)
   LOCAL lOk := .F.
   IF nPrevious > 0
      lOk := HrDbExportCsv(cTarget)
      dbSelectArea(Int(nPrevious))
      IF !lOk
         ::cLastError := "DBF CSV export rejected or failed"
      ELSE
         ::cLastError := ""
      ENDIF
   ENDIF
RETURN lOk
#endif

#ifdef HR_DBF_SORTTOTAL
METHOD SortTo(cPath,cKeys) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL cTarget := HB_CStr(cPath)
   LOCAL cSpec := HB_CStr(cKeys)
   LOCAL lOk := .F.
   IF nPrevious > 0
      lOk := HrDbSortTo(cTarget,cSpec)
      dbSelectArea(Int(nPrevious))
      IF !lOk
         ::cLastError := "DBF sort rejected or failed"
      ELSE
         ::cLastError := ""
      ENDIF
   ENDIF
RETURN lOk

METHOD TotalTo(cPath,cKey,cFields) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL cTarget := HB_CStr(cPath)
   LOCAL cSpec := HB_CStr(cKey) + "|" + HB_CStr(cFields)
   LOCAL lOk := .F.
   IF nPrevious > 0
      lOk := HrDbTotalTo(cTarget,cSpec)
      dbSelectArea(Int(nPrevious))
      IF !lOk
         ::cLastError := "DBF total rejected or failed"
      ELSE
         ::cLastError := ""
      ENDIF
   ENDIF
RETURN lOk
#endif

#ifdef HR_DBF_SDF
METHOD ExportSdf(cPath) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL cTarget := HB_CStr(cPath)
   LOCAL lOk := .F.
   IF nPrevious > 0
      lOk := HrDbExportSdf(cTarget)
      dbSelectArea(Int(nPrevious))
      IF !lOk
         ::cLastError := "DBF SDF export rejected or failed"
      ELSE
         ::cLastError := ""
      ENDIF
   ENDIF
RETURN lOk
#endif

#ifdef HR_DBF_CSV
METHOD ImportCsv(cPath) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL cSource := HB_CStr(cPath)
   LOCAL lOk := .F.
   IF nPrevious > 0
      lOk := HrDbImportCsv(cSource)
      dbSelectArea(Int(nPrevious))
      IF !lOk
         ::cLastError := "DBF CSV import rejected or failed"
      ELSE
         ::cLastError := ""
      ENDIF
   ENDIF
RETURN lOk
#endif

#ifdef HR_DBF_SDF
METHOD ImportSdf(cPath) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL cSource := HB_CStr(cPath)
   LOCAL lOk := .F.
   IF nPrevious > 0
      lOk := HrDbImportSdf(cSource)
      dbSelectArea(Int(nPrevious))
      IF !lOk
         ::cLastError := "DBF SDF import rejected or failed"
      ELSE
         ::cLastError := ""
      ENDIF
   ENDIF
RETURN lOk
#endif

#ifdef HR_DBF_IMPORT
METHOD AppendFrom(cPath) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL cSource := HB_CStr(cPath)
   LOCAL lOk := .F.
   IF nPrevious > 0
      lOk := HrDbAppendFrom(cSource)
      dbSelectArea(Int(nPrevious))
      IF lOk
         ::cLastError := ""
      ELSE
         ::cLastError := "DBF import rejected or failed"
      ENDIF
   ENDIF
RETURN lOk
#endif

METHOD LockList() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   // Seed a typed dynamic array; no placeholder is exposed.
   LOCAL aResult := {.F.}
   IF nPrevious > 0
      aResult := dbRLockList()
      dbSelectArea(Int(nPrevious))
   ELSE
      ASize(aResult, 0)
   ENDIF
RETURN aResult

METHOD DbInfo(nInfo) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := NIL
   IF nPrevious > 0
      xResult := DbInfo(Int(nInfo))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD RddName() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := RddName()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

#ifdef HR_DBF_RDDINFO
METHOD Dbf() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := Dbf()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD RddInfo(nInfo) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := NIL
   IF nPrevious > 0
      xResult := RddInfo(Int(nInfo), NIL, RddName())
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult
#endif

#ifdef HR_DBF_RECORDINFO
METHOD DbFieldInfo(nInfo,nField) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := NIL
   IF nPrevious > 0
      xResult := DbFieldInfo(Int(nInfo),Int(nField))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD DbRecordInfo(nInfo,nRecord) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := NIL
   IF nPrevious > 0
      IF nRecord == NIL
         xResult := DbRecordInfo(Int(nInfo))
      ELSE
         xResult := DbRecordInfo(Int(nInfo),Int(nRecord))
      ENDIF
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD RecSize() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL nResult := 0
   IF nPrevious > 0
      nResult := RecSize()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN nResult
#endif

#ifdef HR_DBF_NETERR
METHOD Header() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL nResult := 0
   IF nPrevious > 0
      nResult := Header()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN nResult

METHOD LUpdate() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL dResult := StoD("")
   IF nPrevious > 0
      dResult := LUpdate()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN dResult

METHOD NetErr(lNew) CLASS TDBFTable
   IF lNew == .T.
      RETURN NetErr(.T.)
   ELSEIF lNew == .F.
      RETURN NetErr(.F.)
   ENDIF
RETURN NetErr()
#endif

METHOD Relation(nRelation) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := DbRelation(Int(nRelation))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD RSelect(nRelation) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := DbRSelect(Int(nRelation))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD FilterText() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := DbFilter()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

#ifdef HR_DBF_DATASOURCE_VIRTUAL_QUERY
// Build only a bounded, typed predicate accepted by the existing native RDD.
// Arbitrary filter text is deliberately not accepted: invalid native filter
// expressions are process-fatal, and a UI search needs recoverable rejection.
METHOD FilterBy(nField,cOperator,xValue) CLASS TDBFTable
   LOCAL cName := HB_CStr(""), cType := HB_CStr(""), cOp := HB_CStr("")
   LOCAL cExpr := HB_CStr(""), cValue := HB_CStr(""), cChar := HB_CStr("")
   LOCAL cQuote := HB_CStr(""), nWidth := 0, nDec := 0, nPrevious := 0
   LOCAL i := 0, nCode := 0, lNegate := .F., lValue := .F., xScalar := NIL
   IF !::IsConnected()
      ::cLastError := "Table is inactive"
      RETURN .F.
   ENDIF
   IF ValType(nField)!="N" .OR. ValType(cOperator)!="C"
      ::cLastError := "Expected field number and comparison operator"
      RETURN .F.
   ENDIF
   IF Int(nField)!=nField .OR. Int(nField)<1 .OR. Int(nField)>127 .OR. Int(nField)>::FieldCount()
      ::cLastError := "Invalid native filter field number"
      RETURN .F.
   ENDIF
   cName := Upper(HB_CStr(::FieldName(Int(nField))))
   IF Len(cName)<1 .OR. Len(cName)>11
      ::cLastError := "Invalid field name for native filter"
      RETURN .F.
   ENDIF
   IF At(Left(cName,1),"ABCDEFGHIJKLMNOPQRSTUVWXYZ_")==0
      ::cLastError := "Invalid leading character in filter field name"
      RETURN .F.
   ENDIF
   FOR i := 1 TO Len(cName)
      cChar := SubStr(cName,Int(i),1)
      IF At(cChar,"ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_")==0
         ::cLastError := "Invalid field name for native filter"
         RETURN .F.
      ENDIF
   NEXT
   IF Int(::FieldPos(HB_CStr(cName)))!=Int(nField)
      ::cLastError := "Ambiguous field name for native filter"
      RETURN .F.
   ENDIF
   cType := HB_CStr(::FieldType(Int(nField)))
   cOp := AllTrim(HB_CStr(cOperator))
   IF cOp=="!="
      cOp := "<>"
   ELSEIF cOp=="=="
      cOp := "="
   ENDIF
   xScalar := xValue
   IF cType=="C"
      IF (cOp!="=" .AND. cOp!="<>") .OR. ValType(xScalar)!="C"
         ::cLastError := "Character filter supports = or <> with text"
         RETURN .F.
      ENDIF
      nWidth := Int(::FieldLen(Int(nField)))
      cValue := HB_CStr(xScalar)
      IF nWidth<1 .OR. nWidth>60 .OR. Len(cValue)>nWidth
         ::cLastError := "Character filter exceeds native width 1..60"
         RETURN .F.
      ENDIF
      FOR i := 1 TO Len(cValue)
         nCode := Asc(SubStr(cValue,Int(i),1))
         IF nCode<32 .OR. nCode>126
            ::cLastError := "Character filter requires printable ASCII"
            RETURN .F.
         ENDIF
      NEXT
      cQuote := Chr(34)
      IF At(cQuote,cValue)>0
         cQuote := Chr(39)
      ENDIF
      IF At(cQuote,cValue)>0
         ::cLastError := "Character filter cannot quote this literal"
         RETURN .F.
      ENDIF
      cValue := PadR(cValue,Int(nWidth))
      cExpr := cName+"=="+cQuote+cValue+cQuote
      lNegate := cOp=="<>"
   ELSEIF cType=="L"
      IF (cOp!="=" .AND. cOp!="<>") .OR. ValType(xScalar)!="L"
         ::cLastError := "Logical filter supports = or <> with a logical value"
         RETURN .F.
      ENDIF
      lValue := xScalar==.T.
      lNegate := !lValue
      IF cOp=="<>"
         lNegate := !lNegate
      ENDIF
      cExpr := HB_CStr(cName)
   ELSEIF cType=="N"
      IF cOp!="=" .AND. cOp!="<>" .AND. cOp!="<" .AND. cOp!="<=" .AND. cOp!=">" .AND. cOp!=">="
         ::cLastError := "Unsupported numeric comparison operator"
         RETURN .F.
      ENDIF
      IF ValType(xScalar)!="N" .AND. ValType(xScalar)!="C"
         ::cLastError := "Numeric filter requires a number or decimal text"
         RETURN .F.
      ENDIF
      nWidth := Int(::FieldLen(Int(nField)))
      nDec := Int(::FieldDec(Int(nField)))
      cValue := AllTrim(HB_CStr(xScalar))
      IF nWidth<1 .OR. nWidth>16 .OR. !HrDbQueryNumber(HB_CStr(cValue),nDec)
         ::cLastError := "Numeric filter exceeds native precision or is malformed"
         RETURN .F.
      ENDIF
      IF ValType(xScalar)=="N"
         IF Val(cValue)!=xScalar
            ::cLastError := "Numeric filter would round the requested value"
            RETURN .F.
         ENDIF
      ENDIF
      cExpr := cName+cOp+cValue
   ELSE
      ::cLastError := "Only C, L and N field filters are supported"
      RETURN .F.
   ENDIF
   IF lNegate
      cExpr := ".NOT. ("+cExpr+")"
   ENDIF
   nPrevious := Int(::EnterArea())
   IF nPrevious<=0
      RETURN .F.
   ENDIF
   dbSetFilter(cExpr)
   dbGoTop()
   dbSelectArea(Int(nPrevious))
   ::cLastError := ""
RETURN .T.

METHOD ClearFilter() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   IF nPrevious<=0
      RETURN .F.
   ENDIF
   dbClearFilter()
   dbGoTop()
   dbSelectArea(Int(nPrevious))
   ::cLastError := ""
RETURN .T.

// The RDD numeric comparison uses scaled signed int64. Unlike the edit
// validator, a comparison bound need not fit a field's display width.
// A 17-digit scaled coefficient is safely below signed int64 capacity.
FUNCTION HrDbQueryNumber(cValue,nDec)
   LOCAL cText := HB_CStr(cValue), cChar := HB_CStr("")
   LOCAL i := 1, nWhole := 0, nFrac := 0, n := Len(cText)
   LOCAL lDot := .F.
   IF n<1 .OR. n>19 .OR. nDec<0 .OR. nDec>16
      RETURN .F.
   ENDIF
   IF Left(cText,1)=="-"
      i := 2
   ENDIF
   DO WHILE i<=n
      cChar := SubStr(cText,Int(i),1)
      IF cChar=="."
         IF lDot .OR. nWhole==0
            RETURN .F.
         ENDIF
         lDot := .T.
      ELSEIF At(cChar,"0123456789")>0
         IF lDot
            nFrac := nFrac+1
         ELSE
            nWhole := nWhole+1
         ENDIF
      ELSE
         RETURN .F.
      ENDIF
      i := i+1
   ENDDO
   IF nWhole<1 .OR. (lDot .AND. nFrac==0) .OR. nFrac>nDec
      RETURN .F.
   ENDIF
RETURN nWhole+nDec<=17
#endif

METHOD OrderName() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := OrdName()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD OrderNumber() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := OrdNumber()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD OrderCount() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := OrdCount()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD OrderBagName() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := OrdBagName()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD OrderBagExt() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := OrdBagExt()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD IndexKey() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := IndexKey()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD OrderFor() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := HB_CStr("")
   IF nPrevious > 0
      xResult := OrdFor()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD OrderIsUnique() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := .F.
   IF nPrevious > 0
      xResult := OrdIsUnique()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD OrderDescend() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := .F.
   IF nPrevious > 0
      xResult := OrdDescend()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD OrderKeyValue() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := NIL
   IF nPrevious > 0
      xResult := OrdKeyVal()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD OrderInfo(nInfo) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := NIL
   IF nPrevious > 0
      xResult := DbOrderInfo(Int(nInfo))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD KeyCount() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := OrdKeyCount()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD KeyNo() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := OrdKeyNo()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

// Explicit selected-order variants preserve existing no-argument callers.
METHOD KeyCountFor(xOrder) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := OrdKeyCount(xOrder)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD KeyNoFor(xOrder) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := 0
   IF nPrevious > 0
      xResult := OrdKeyNo(xOrder)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD KeyGoTo(nKey) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL xResult := .F.
   IF nPrevious > 0
      xResult := OrdKeyGoto(Int(nKey))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD SkipUnique(nDirection) CLASS TDBFTable
   LOCAL nPrevious := 0
   LOCAL xResult := .F.
   IF ValType(nDirection) == "U"
      nDirection := 1
   ENDIF
   IF ValType(nDirection) != "N"
      ::cLastError := "Unique skip requires a numeric direction"
      RETURN .F.
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      xResult := OrdSkipUnique(Int(nDirection))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD Scope(nBoundary) CLASS TDBFTable
   LOCAL nSide := Int(nBoundary)
   LOCAL nPrevious := 0
   LOCAL xResult := NIL
   IF nSide != 0 .AND. nSide != 1
      ::cLastError := "Scope boundary must be 0 or 1"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      xResult := OrdScope(nSide)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD SetScope(nBoundary, xBound) CLASS TDBFTable
   LOCAL nSide := Int(nBoundary)
   LOCAL nPrevious := 0
   LOCAL xResult := NIL
   IF nSide != 0 .AND. nSide != 1 .AND. nSide != 2
      ::cLastError := "Scope boundary must be 0, 1 or 2"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      xResult := OrdScope(nSide, xBound)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD ClearScope(nBoundary) CLASS TDBFTable
   LOCAL nSide := Int(nBoundary)
   LOCAL nPrevious := 0
   LOCAL xResult := NIL
   IF nSide != 0 .AND. nSide != 1 .AND. nSide != 2
      ::cLastError := "Scope boundary must be 0, 1 or 2"
      RETURN NIL
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      xResult := OrdScope(nSide, NIL)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN xResult

METHOD ClearIndexes() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      OrdListClear()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

// B15D: explicit physical record locks share the ownership gate with
// RLock/FLock/Unlock. Do not round a fractional record identifier.
METHOD LockRecord(nRec) CLASS TDBFTable
   LOCAL nPrevious := 0
   LOCAL lResult := .F.
   IF ValType(nRec)!="N"
      ::cLastError := "Record number must be a positive integer"
      RETURN .F.
   ENDIF
   IF Int(nRec)<1 .OR. Int(nRec)!=nRec
      ::cLastError := "Record number must be a positive integer"
      RETURN .F.
   ENDIF
   nPrevious := Int(::EnterLockArea())
   IF nPrevious > 0
      lResult := dbRLock(Int(nRec))
      dbSelectArea(Int(nPrevious))
      IF !lResult
         ::cLastError := "Record lock unavailable"
      ENDIF
   ENDIF
RETURN lResult

METHOD UnlockRecord(nRec) CLASS TDBFTable
   LOCAL nPrevious := 0
   IF ValType(nRec)!="N"
      ::cLastError := "Record number must be a positive integer"
      RETURN NIL
   ENDIF
   IF Int(nRec)<1 .OR. Int(nRec)!=nRec
      ::cLastError := "Record number must be a positive integer"
      RETURN NIL
   ENDIF
   nPrevious := Int(::EnterLockArea())
   IF nPrevious > 0
      dbRUnlock(Int(nRec))
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN NIL

// Check the open area's actual sharing mode, not the configurable DATA:
// changing lShared after Open does not change the handle's sharing mode.
// The engine still validates relations, index handles and storage.
METHOD EnterMaintenanceArea() CLASS TDBFTable
   LOCAL nPrevious := 0
   IF Int(::nOwned) != 1 .OR. Int(::nWritable) != 1
      ::cLastError := "Maintenance requires an owned writable table"
      RETURN 0
   ENDIF
   nPrevious := ::EnterArea()
   IF nPrevious > 0
      IF DbInfo(DBI_SHARED) == .T.
         dbSelectArea(Int(nPrevious))
         ::cLastError := "Maintenance requires an exclusive table"
         RETURN 0
      ENDIF
   ENDIF
RETURN nPrevious

METHOD Pack() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterMaintenanceArea())
   LOCAL lResult := .F.
   IF nPrevious > 0
      dbPack()
      dbSelectArea(Int(nPrevious))
      lResult := .T.
   ENDIF
RETURN lResult

METHOD Zap() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterMaintenanceArea())
   LOCAL lResult := .F.
   IF nPrevious > 0
      dbZap()
      dbSelectArea(Int(nPrevious))
      lResult := .T.
   ENDIF
RETURN lResult

METHOD Reindex() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterMaintenanceArea())
   LOCAL lResult := .F.
   IF nPrevious > 0
      OrdListRebuild()
      dbSelectArea(Int(nPrevious))
      lResult := .T.
   ENDIF
RETURN lResult

#ifdef HR_DBF_ORDER_MANAGEMENT
METHOD DestroyTag(cTag,cBag) CLASS TDBFTable
   LOCAL nPrevious := 0
   LOCAL lResult := .F.
   IF Int(::nWritable) != 1
      ::cLastError := "Tag removal requires an owned writable table"
      RETURN .F.
   ENDIF
   nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      lResult := OrdDestroy(HB_CStr(cTag),HB_CStr(cBag))
      dbSelectArea(Int(nPrevious))
   ENDIF
   IF !lResult
      ::cLastError := "Tag removal rejected"
   ENDIF
RETURN lResult

METHOD SetOrderDescend(lDesc) CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL lResult := .F.
   IF nPrevious > 0
      IF lDesc == .T.
         lResult := OrdDescend(NIL,NIL,.T.)
      ELSE
         lResult := OrdDescend(NIL,NIL,.F.)
      ENDIF
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN lResult

METHOD KeyCountRaw() CLASS TDBFTable
   LOCAL nPrevious := Int(::EnterArea())
   LOCAL nResult := 0
   IF nPrevious > 0
      nResult := OrdKeyCount(NIL,NIL,.T.)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN nResult
#endif

#ifdef HR_DBF_CUSTOM_ORDERS
METHOD SetOrderConditions(cFor,lDescending,lCustom) CLASS TDBFTable
   LOCAL nPrevious := 0
   LOCAL lResult := .F.
   LOCAL cText := HB_CStr(cFor)
   LOCAL lDesc := lDescending == .T.
   LOCAL lManual := lCustom == .T.
   IF Int(::nWritable) != 1
      RETURN .F.
   ENDIF
   nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      lResult := OrdCondSet(cText,NIL,.T.,NIL,NIL,NIL,NIL,NIL,NIL,NIL,lDesc,NIL,NIL,lManual)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN lResult

METHOD AddOrderKey() CLASS TDBFTable
   LOCAL nPrevious := 0
   LOCAL lResult := .F.
   IF Int(::nWritable) != 1
      RETURN .F.
   ENDIF
   nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      lResult := OrdKeyAdd()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN lResult

METHOD DeleteOrderKey() CLASS TDBFTable
   LOCAL nPrevious := 0
   LOCAL lResult := .F.
   IF Int(::nWritable) != 1
      RETURN .F.
   ENDIF
   nPrevious := Int(::EnterArea())
   IF nPrevious > 0
      lResult := OrdKeyDel()
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN lResult
#endif
