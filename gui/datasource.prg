// HarbourBuilder TDataSource contract (FiveTech Software, MIT).
// One-way retained reference, no ownership of work area.
#include "hbclass.ch"
#ifdef HR_DBF_DATASOURCE_VIRTUAL_QUERY
#include "dbinfo.ch"
#endif
CLASS TDataSource
   DATA oDatabase
   DATA lBound INIT .F.
   DATA cLastError INIT ""
   ACCESS lActive INLINE ::IsActive()
   ACCESS cTable INLINE ::SourceAlias()
   METHOD New(oDb) CONSTRUCTOR
   METHOD Bind(oDb)
   METHOD Unbind()
   METHOD IsActive()
   METHOD SourceAlias()
   METHOD LastError() INLINE ::cLastError
   METHOD CheckActive()
   METHOD EnterDataArea()
   METHOD Refresh()
   METHOD MoveFirst()
   METHOD MovePrev()
   METHOD MoveNext()
   METHOD MoveLast()
   METHOD GoTo(nRec)
   METHOD RecNo()
   METHOD RecCount()
   METHOD Bof()
   METHOD Eof()
   METHOD FieldCount()
   METHOD FieldName(nField)
   METHOD FieldGet(nField)
#ifdef HR_DBF_DATASOURCE_VIRTUAL_QUERY
   METHOD QueryReady()
   METHOD QueryAfterMove(lReload)
   METHOD SetOrder(nOrder)
   METHOD Search(xKey)
   METHOD FilterBy(nField,cOperator,xValue)
   METHOD ClearFilter()
   METHOD FilterText()
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   DATA nSnapshotKind INIT 0
   DATA cSnapshot INIT ""
   DATA cSnapshotIndex INIT ""
   DATA nSnapshotRows INIT 0
   DATA nSnapshotCols INIT 0
   DATA nSnapshotPos INIT 0
   METHOD BindArray(aCells,nCols)
#ifndef HR_DBF_ONLY
   METHOD BindADO(oConnection,cSQL,nMaxRows)
#endif
   METHOD BindSnapshot(cWire,nKind)
   METHOD ClearSnapshot()
   METHOD IsSnapshot()
   METHOD SnapshotMove(nPos)
   METHOD SnapshotField(nRow,nField)
#ifdef HR_DBF_DATASOURCE_VIEWS
   METHOD RefreshSnapshotViews()
   METHOD LoadSnapshotView(hView)
#endif
#endif
#ifdef HR_DBF_DATASOURCE_SYNC
   DATA oSyncForm
   DATA nSyncForm INIT 0
   DATA cSyncStamp INIT ""
   DATA lSyncBusy INIT .F.
   DATA lSyncValid INIT .F.
   METHOD BindForm(oForm)
   METHOD UnbindForm()
   METHOD PruneClosedControls()
   METHOD RefreshControls()
   METHOD CanNavigate()
   METHOD SaveControls()
#ifdef HR_DBF_DATASOURCE_VIEWS
   DATA oSyncBrowse
   DATA oSyncGrid
   DATA nSyncBrowse INIT 0
   DATA nSyncGrid INIT 0
   DATA cBrowseMap INIT ""
   DATA cGridMap INIT ""
   DATA nViewRecordCount INIT 0
   METHOD BindBrowse(oBrowse)
   METHOD BindGrid(oGrid)
   METHOD UnbindBrowse()
   METHOD UnbindGrid()
   METHOD RefreshViews()
   METHOD SyncViews()
   METHOD AfterMove(lReload)
   METHOD AcceptBrowseSelection()
   METHOD OnBrowseSelection(hView)
   METHOD OnGridSelection(hView)
   METHOD AcceptGridSelection()
   METHOD AcceptViewSelection(hView, cMap)
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   DATA lVirtualViews INIT .F.
   DATA nVirtualRows INIT 0
   METHOD VirtualCompatible(hView)
   METHOD RefreshVirtualViews()
   METHOD SyncVirtualViews()
   METHOD AcceptVirtualSelection(hView)
   METHOD OnVirtualCell(hView)
#ifdef HR_DBF_DATASOURCE_VIRTUAL_CRUD
   METHOD VirtualRecordReady(hView,lPosition)
   METHOD AppendViewRecord(hView)
   METHOD SaveViewRecord(hView)
   METHOD DeleteViewRecord(hView)
   METHOD RecallViewRecord(hView)
#endif
#endif
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   DATA nCellView INIT 0
   DATA nCellRow INIT -1
   DATA nCellCol INIT -1
   DATA cCellStamp INIT ""
   METHOD ViewCellStamp(hView, nRow, nCol)
#ifdef HR_DBF_DATASOURCE_VIRTUAL
#ifdef HR_DBF_DATASOURCE_VIRTUAL_EDIT
   METHOD VirtualEditHitValid(hView, nRow, nCol)
#endif
#endif
   METHOD BeginCellEdit(hView, nRow, nCol)
   METHOD CancelCellEdit()
   METHOD CommitCellEdit(xValue)
   METHOD WriteViewCell(hView, nRow, nCol, xValue)
   METHOD PromptViewCell(hView, nRow, nCol)
   METHOD SubmitCellPrompt(hDialog, hEdit)
#ifdef HR_DBF_DATASOURCE_DBLCLICK
   METHOD OnViewDblClick(hView)
#endif
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   METHOD CellTextValue(nField)
#endif
#endif
#ifdef HR_DBF_DATASOURCE_PAGING
   DATA nViewPageSize INIT 256
   DATA nViewPage INIT 0
   METHOD SetPageSize(nSize)
   METHOD PageSize() INLINE Int(::nViewPageSize)
   METHOD PageNo() INLINE Int(::nViewPage)
   METHOD PageCount()
   METHOD VisibleCount()
   METHOD GoToPage(nPage)
   METHOD PageNext()
   METHOD PagePrev()
   METHOD LoadViewPage()
#endif
#endif
#endif
#ifdef HR_DBF_DATASOURCE_EDIT
   // B14C1: explicit editing on an owned, exclusively opened DBF.
   METHOD CheckWritable()
   METHOD CheckWritableRecord()
   METHOD FieldLen(nField)
   METHOD CheckWriteResult()
   METHOD Append()
   METHOD Delete()
   METHOD Recall()
   METHOD FieldPut(nField, xValue)
   METHOD Save()
#ifdef HR_DBF_DATASOURCE_CONTROLS
#ifdef HR_DBF_DATASOURCE_POST
   METHOD PostFormControls(hForm, cExpected)
#endif
#endif
#endif
ENDCLASS
// Closed DBF is a valid binding, becomes active when its owner opens it.
METHOD New(oDb) CLASS TDataSource
   ::oDatabase := oDb
   ::lBound := .T.
   ::cLastError := ""
   IF Len(HB_CStr(oDb:cBoundAlias)) == 0
      ::cLastError := "Data source is inactive"
   ENDIF
RETURN Self

METHOD Bind(oDb) CLASS TDataSource
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   ::ClearSnapshot()
#endif
   ::oDatabase := oDb
   ::lBound := .T.
   ::cLastError := ""
   IF Len(HB_CStr(oDb:cBoundAlias)) == 0
      ::cLastError := "Data source is inactive"
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(.T.)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN .T.
#endif

METHOD Unbind() CLASS TDataSource
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::UnbindForm()
      RETURN NIL
   ENDIF
#endif
#ifdef HR_DBF_DATASOURCE_VIEWS
   ::UnbindBrowse()
   ::UnbindGrid()
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   ::ClearSnapshot()
#endif
   ::lBound := .F.
   ::oDatabase := NIL
   ::cLastError := ""
RETURN NIL

METHOD IsActive() CLASS TDataSource
   IF !::lBound
      RETURN .F.
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN .T.
   ENDIF
#endif
RETURN ::oDatabase:IsConnected()

METHOD SourceAlias() CLASS TDataSource
   IF !::IsActive()
      RETURN ""
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      IF Int(::nSnapshotKind)==1
         RETURN "ARRAY"
      ENDIF
      RETURN "ADO"
   ENDIF
#endif
RETURN HB_CStr(::oDatabase:cBoundAlias)

METHOD CheckActive() CLASS TDataSource
   IF !::IsActive()
      ::cLastError := "Data source is inactive"
      RETURN .F.
   ENDIF
   ::cLastError := ""
RETURN .T.

METHOD EnterDataArea() CLASS TDataSource
   IF !::CheckActive()
      RETURN 0
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      ::cLastError := "Snapshot is not a DBF work area"
      RETURN 0
   ENDIF
#endif
RETURN ::oDatabase:EnterArea()

METHOD Refresh() CLASS TDataSource
   LOCAL lResult := .F.
#ifdef HR_DBF_DATASOURCE_SYNC
   IF ::lSyncBusy
      ::cLastError := "Controls are synchronizing"
      RETURN .F.
   ENDIF
#endif
   IF !::CheckActive()
      RETURN .F.
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
#ifdef HR_DBF_DATASOURCE_VIEWS
      RETURN ::RefreshViews()
#else
      RETURN .T.
#endif
   ENDIF
#endif
   lResult := ::oDatabase:Refresh()
   IF !lResult
      ::cLastError := "Data source refresh failed"
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF lResult
#ifdef HR_DBF_DATASOURCE_VIEWS
      RETURN ::AfterMove(.T.)
#else
      RETURN ::RefreshControls()
#endif
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIEWS
   ::cBrowseMap := ""
   ::cGridMap := ""
#endif
   ::lSyncValid := .F.
   ::cSyncStamp := ""
#endif
RETURN lResult

METHOD MoveFirst() CLASS TDataSource
   IF !::CheckActive()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN ::SnapshotMove(1)
   ENDIF
#endif
   ::oDatabase:GoTop()
#ifdef HR_DBF_DATASOURCE_SYNC
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(.F.)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN .T.
#endif

METHOD MovePrev() CLASS TDataSource
   IF !::CheckActive()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN ::SnapshotMove(Int(::nSnapshotPos)-1)
   ENDIF
#endif
   ::oDatabase:Skip(-1)
#ifdef HR_DBF_DATASOURCE_SYNC
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(.F.)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN .T.
#endif

METHOD MoveNext() CLASS TDataSource
   IF !::CheckActive()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN ::SnapshotMove(Int(::nSnapshotPos)+1)
   ENDIF
#endif
   ::oDatabase:Skip(1)
#ifdef HR_DBF_DATASOURCE_SYNC
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(.F.)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN .T.
#endif

METHOD MoveLast() CLASS TDataSource
   IF !::CheckActive()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN ::SnapshotMove(Int(::nSnapshotRows))
   ENDIF
#endif
   ::oDatabase:GoBottom()
#ifdef HR_DBF_DATASOURCE_SYNC
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(.F.)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN .T.
#endif

METHOD GoTo(nRec) CLASS TDataSource
   IF !::CheckActive()
      RETURN .F.
   ENDIF
   IF Int(nRec) < 1
      ::cLastError := "Record number must be positive"
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      IF Int(nRec)>Int(::nSnapshotRows)
         ::cLastError := "Snapshot row out of range"
         RETURN .F.
      ENDIF
      RETURN ::SnapshotMove(Int(nRec))
   ENDIF
#endif
   ::oDatabase:GoTo(Int(nRec))
#ifdef HR_DBF_DATASOURCE_SYNC
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(.F.)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN .T.
#endif

METHOD RecNo() CLASS TDataSource
   IF !::IsActive()
      RETURN 0
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN Int(::nSnapshotPos)
   ENDIF
#endif
RETURN ::oDatabase:RecNo()

METHOD RecCount() CLASS TDataSource
   IF !::IsActive()
      RETURN 0
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN Int(::nSnapshotRows)
   ENDIF
#endif
RETURN ::oDatabase:RecCount()

METHOD Bof() CLASS TDataSource
   IF !::IsActive()
      RETURN .T.
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN Int(::nSnapshotRows)==0 .OR. Int(::nSnapshotPos)<1
   ENDIF
#endif
RETURN ::oDatabase:Bof()

METHOD Eof() CLASS TDataSource
   IF !::IsActive()
      RETURN .T.
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN Int(::nSnapshotRows)==0 .OR. Int(::nSnapshotPos)>Int(::nSnapshotRows)
   ENDIF
#endif
RETURN ::oDatabase:Eof()

METHOD FieldCount() CLASS TDataSource
   IF !::IsActive()
      RETURN 0
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN Int(::nSnapshotCols)
   ENDIF
#endif
RETURN ::oDatabase:FieldCount()

METHOD FieldName(nField) CLASS TDataSource
   IF !::IsActive()
      RETURN ""
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      IF Int(nField)<1 .OR. Int(nField)>Int(::nSnapshotCols)
         RETURN ""
      ENDIF
      RETURN HrSnapValue(HB_CStr(::cSnapshot),HB_CStr(::cSnapshotIndex),Int(nField))
   ENDIF
#endif
   IF Int(nField) < 1 .OR. Int(nField) > ::oDatabase:FieldCount()
      RETURN ""
   ENDIF
RETURN ::oDatabase:FieldName(Int(nField))

METHOD FieldGet(nField) CLASS TDataSource
#ifdef HR_DATASOURCE_UNIVERSAL
   LOCAL xResult := NIL
   IF !::IsActive()
      RETURN NIL
   ENDIF
   IF ::IsSnapshot()
      xResult := ::SnapshotField(Int(::nSnapshotPos),Int(nField))
   ELSEIF !::oDatabase:Eof() .AND. Int(nField)>=1 .AND. Int(nField)<=::oDatabase:FieldCount()
      xResult := ::oDatabase:FieldGet(Int(nField))
   ENDIF
RETURN xResult
#else
   IF !::IsActive()
      RETURN NIL
   ENDIF
   IF ::oDatabase:Eof()
      RETURN NIL
   ENDIF
   IF Int(nField) < 1 .OR. Int(nField) > ::oDatabase:FieldCount()
      RETURN NIL
   ENDIF
RETURN ::oDatabase:FieldGet(Int(nField))
#endif

#ifdef HR_DBF_DATASOURCE_EDIT
// Check the live owner and open mode through TDBFTable. Do not infer
// write access from mutable lReadOnly/lShared configuration properties.
METHOD CheckWritable() CLASS TDataSource
#ifdef HR_DBF_DATASOURCE_SYNC
   IF ::lSyncBusy
      ::cLastError := "Controls are synchronizing"
      RETURN .F.
   ENDIF
#endif
   IF !::CheckActive()
      RETURN .F.
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      ::cLastError := "Array and ADO snapshots are read-only"
      RETURN .F.
   ENDIF
#endif
   IF !::oDatabase:CheckWritableExclusive()
      ::cLastError := HB_CStr(::oDatabase:LastError())
      RETURN .F.
   ENDIF
RETURN .T.

METHOD CheckWritableRecord() CLASS TDataSource
   IF !::CheckWritable()
      RETURN .F.
   ENDIF
   IF ::oDatabase:Bof() .OR. ::oDatabase:Eof()
      ::cLastError := "No positioned record to edit"
      RETURN .F.
   ENDIF
   IF ::oDatabase:RecNo() < 1 .OR. ::oDatabase:RecNo() > ::oDatabase:RecCount()
      ::cLastError := "No positioned record to edit"
      RETURN .F.
   ENDIF
RETURN .T.

// Width metadata follows the same live-table ownership as FieldGet.
METHOD FieldLen(nField) CLASS TDataSource
   IF !::IsActive()
      RETURN 0
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN 0
   ENDIF
#endif
   IF Int(nField) < 1 .OR. Int(nField) > ::oDatabase:FieldCount()
      RETURN 0
   ENDIF
RETURN ::oDatabase:FieldLen(Int(nField))

// Legacy mutation wrappers return NIL. The existing motor reports fatal
// errors itself; this status only covers their normal returns and local
// guard errors. It is not a transaction or a catch for native I/O errors.
METHOD CheckWriteResult() CLASS TDataSource
   IF !::IsActive()
      ::cLastError := "Data source is inactive"
      RETURN .F.
   ENDIF
   IF Len(HB_CStr(::oDatabase:LastError())) > 0
      ::cLastError := HB_CStr(::oDatabase:LastError())
      RETURN .F.
   ENDIF
   ::cLastError := ""
RETURN .T.

METHOD Append() CLASS TDataSource
   IF !::CheckWritable()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
   ::oDatabase:Append()
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CheckWriteResult()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(.T.)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN ::CheckWriteResult()
#endif

// Match HarbourBuilder: after marking, advance within the current order;
// return to the last visible record when advancing reaches EOF.
METHOD Delete() CLASS TDataSource
   IF !::CheckWritableRecord()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
   ::oDatabase:Delete()
   IF !::CheckWriteResult()
      RETURN .F.
   ENDIF
   ::oDatabase:Skip(1)
   IF ::oDatabase:Eof()
      ::oDatabase:GoBottom()
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CheckWriteResult()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(.T.)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN ::CheckWriteResult()
#endif

METHOD Recall() CLASS TDataSource
   IF !::CheckWritableRecord()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
   ::oDatabase:Recall()
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CheckWriteResult()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(.T.)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN ::CheckWriteResult()
#endif

METHOD FieldPut(nField, xValue) CLASS TDataSource
   LOCAL cType := HB_CStr("")
   LOCAL cValueType := HB_CStr("")
   LOCAL xScalar := NIL
   IF !::CheckWritableRecord()
      RETURN .F.
   ENDIF
   IF ValType(nField) != "N"
      ::cLastError := "Field number must be an integer"
      RETURN .F.
   ENDIF
   IF Int(nField) != nField
      ::cLastError := "Field number must be an integer"
      RETURN .F.
   ENDIF
   IF Int(nField) < 1 .OR. Int(nField) > ::oDatabase:FieldCount()
      ::cLastError := "Field number is out of range"
      RETURN .F.
   ENDIF
   cType := HB_CStr(::oDatabase:FieldType(Int(nField)))
   xScalar := xValue
   cValueType := HB_CStr(ValType(xScalar))
   // Common scalar contract, without implicit text/numeric conversion
   // or NIL blanks (those differ between native and external engines).
   // Date-to-Dyn method arguments are not yet supported in this profile.
   IF cType == "F"
      cType := "N"
   ENDIF
   IF cType != "C" .AND. cType != "N" .AND. cType != "L"
      ::cLastError := "Unsupported editable DBF field type"
      RETURN .F.
   ENDIF
   IF cValueType != cType
      ::cLastError := "Value type does not match DBF field"
      RETURN .F.
   ENDIF
   // Preserve the validated string/logical kind explicitly; pass numeric
   // scalars as-is to retain decimal precision.
   IF cType == "C"
      ::oDatabase:FieldPut(Int(nField), HB_CStr(xScalar))
   ELSEIF cType == "L"
      IF xScalar == .T.
         ::oDatabase:FieldPut(Int(nField), .T.)
      ELSE
         ::oDatabase:FieldPut(Int(nField), .F.)
      ENDIF
   ELSE
      ::oDatabase:FieldPut(Int(nField), xScalar)
   ENDIF
RETURN ::CheckWriteResult()

// Save asks the owner to flush its own area; no other table is committed.
// FieldPut/Append/Delete/Recall are immediate, not staged edits.
METHOD Save() CLASS TDataSource
   IF !::CheckWritable()
      RETURN .F.
   ENDIF
   ::oDatabase:Commit()
RETURN ::CheckWriteResult()

#ifdef HR_DBF_DATASOURCE_CONTROLS
#ifdef HR_DBF_DATASOURCE_POST
METHOD PostFormControls(hForm, cExpected) CLASS TDataSource
   LOCAL aField := {}, aMode := {}, aText := {}, aCheck := {}
   LOCAL h, mode, fld, xValue, i := 0, j := 0, n, nPrevious, nRecord := 0
   AAdd(aField, 0)
   AAdd(aMode, 0)
   AAdd(aText, "")
   AAdd(aCheck, 0)
   IF !::CheckWritableRecord()
      RETURN -1
   ENDIF
   nRecord := Int(::RecNo())
   nPrevious := Int(::EnterDataArea())
   IF !HrDbStampMatches(hForm, Int(nPrevious), cExpected)
      ::cLastError := "Refresh the form before saving"
      RETURN -1
   ENDIF
   // Stage ALL writable controls and validate width/types before writing.
   HrGuiError()
   h := HrGuiDbNext(hForm, 0)
   IF HrGuiError() != 0 .OR. h == NIL
      ::cLastError := "Invalid form binding"
      RETURN -1
   ENDIF
   DO WHILE h != 0
      mode := Int(HrGuiDbMode(h))
      fld := Int(HrGuiDbField(h))
      IF HrGuiError() != 0
         ::cLastError := "Invalid form binding"
         RETURN -1
      ENDIF
      IF mode == 2 .OR. mode == 3 .OR. mode == 4
         FOR j := 2 TO Len(aField)
            IF aField[j] == fld
               ::cLastError := "Duplicate writable field binding"
               RETURN -1
            ENDIF
         NEXT
         IF mode == 4
            xValue := UI_GetProp(h, "lChecked")
            IF HrGuiError() != 0 .OR. ValType(xValue) != "L"
               ::cLastError := "Invalid checkbox value"
               RETURN -1
            ENDIF
            AAdd(aText, "")
            IF xValue == .T.
               AAdd(aCheck, 1)
            ELSE
               AAdd(aCheck, 0)
            ENDIF
         ELSE
            xValue := UI_GetProp(h, "cText")
            IF HrGuiError() != 0 .OR. ValType(xValue) != "C"
               ::cLastError := "Invalid text control value"
               RETURN -1
            ENDIF
            IF Len(HB_CStr(xValue)) > ::FieldLen(Int(fld))
               ::cLastError := "Control text exceeds DBF field width"
               RETURN -1
            ENDIF
            AAdd(aText, HB_CStr(xValue))
            AAdd(aCheck, 0)
         ENDIF
         AAdd(aField, Int(fld))
         AAdd(aMode, Int(mode))
      ENDIF
      h := HrGuiDbNext(hForm, h)
      IF HrGuiError() != 0 .OR. h == NIL
         ::cLastError := "Invalid form binding"
         RETURN -1
      ENDIF
   ENDDO
   // Recheck after reading the controls before the first write.
   nPrevious := Int(::EnterDataArea())
   IF !HrDbStampMatches(hForm, Int(nPrevious), cExpected)
      ::cLastError := "Record or form binding changed"
      RETURN -1
   ENDIF
   n := Len(aField)-1
   IF n == 0
      RETURN 0
   ENDIF
   FOR i := 2 TO Len(aField)
      IF ::RecNo() != nRecord
         ::cLastError := "Record changed during save"
         RETURN -1
      ENDIF
      IF aMode[i] == 4
         IF aCheck[i] == 1
            IF !::FieldPut(Int(aField[i]), .T.)
               RETURN -1
            ENDIF
         ELSE
            IF !::FieldPut(Int(aField[i]), .F.)
               RETURN -1
            ENDIF
         ENDIF
      ELSE
         IF !::FieldPut(Int(aField[i]), HB_CStr(aText[i]))
            RETURN -1
         ENDIF
      ENDIF
   NEXT
   IF !::Save()
      RETURN -1
   ENDIF
RETURN n
#endif
#endif
#endif

#ifdef HR_DBF_DATASOURCE_SYNC
// Retain the form, which keeps only a boolean claim, not a source reference.
// Controls are borrowed. A destroyed window may no longer block DB navigation
// or hold the source bound forever. No DBF close or implicit save is performed.
METHOD PruneClosedControls() CLASS TDataSource
   IF ::lSyncBusy
      RETURN NIL
   ENDIF
   IF Int(::nSyncForm) > 0
      IF !HrGuiIsAlive(Int(::nSyncForm))
         ::UnbindForm()
      ENDIF
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIEWS
   IF Int(::nSyncBrowse) > 0
      IF !HrGuiIsAlive(Int(::nSyncBrowse))
         ::UnbindBrowse()
      ENDIF
   ENDIF
   IF Int(::nSyncGrid) > 0
      IF !HrGuiIsAlive(Int(::nSyncGrid))
         ::UnbindGrid()
      ENDIF
   ENDIF
#endif
RETURN NIL

METHOD BindForm(oForm) CLASS TDataSource
   LOCAL nHandle := 0
   ::PruneClosedControls()
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      ::cLastError := "DBF form controls require a DBF source"
      RETURN .F.
   ENDIF
#endif
   IF ::lSyncBusy .OR. Int(::nSyncForm) > 0
      ::cLastError := "Unbind the existing form first"
      RETURN .F.
   ENDIF
   IF !::CheckActive()
      RETURN .F.
   ENDIF
   IF !oForm:IsValid()
      ::cLastError := "Invalid form"
      RETURN .F.
   ENDIF
   IF oForm:lDataSourceBound
      ::cLastError := "Form already bound to a data source"
      RETURN .F.
   ENDIF
   nHandle := Int(oForm:hCpp)
   IF nHandle <= 0
      ::cLastError := "Invalid form"
      RETURN .F.
   ENDIF
   ::oSyncForm := oForm
   oForm:lDataSourceBound := .T.
   oForm:cDbEditStamp := ""
   ::nSyncForm := nHandle
   IF !::RefreshControls()
      oForm:lDataSourceBound := .F.
      ::oSyncForm := NIL
      ::nSyncForm := 0
      ::cSyncStamp := ""
      ::lSyncValid := .F.
      RETURN .F.
   ENDIF
RETURN .T.

METHOD UnbindForm() CLASS TDataSource
   IF ::lSyncBusy
      ::cLastError := "Controls are synchronizing"
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   ::CancelCellEdit()
#endif
   IF Int(::nSyncForm) > 0
      ::oSyncForm:lDataSourceBound := .F.
      ::oSyncForm := NIL
   ENDIF
   ::nSyncForm := 0
   ::cSyncStamp := ""
   ::lSyncValid := .F.
RETURN .T.

// Explicit refresh is also the discard/reload operation; never writes DBF.
METHOD RefreshControls() CLASS TDataSource
   LOCAL nPrevious := 0, nResult := -1
   ::PruneClosedControls()
   IF ::lSyncBusy
      ::cLastError := "Controls are synchronizing"
      RETURN .F.
   ENDIF
   IF Int(::nSyncForm) == 0
      RETURN .T.
   ENDIF
   ::lSyncValid := .F.
   ::cSyncStamp := ""
   IF !::CheckActive()
      RETURN .F.
   ENDIF
   ::lSyncBusy := .T.
   nPrevious := Int(::EnterDataArea())
   IF nPrevious > 0
      ::cSyncStamp := HrDbEditStamp(Int(::nSyncForm))
      nResult := HrDbRefreshBound(Int(::nSyncForm), Int(nPrevious))
   ENDIF
   ::lSyncBusy := .F.
   IF nResult < 0
      ::cSyncStamp := ""
      ::cLastError := "Form refresh failed; detach or refresh controls"
      RETURN .F.
   ENDIF
   ::lSyncValid := .T.
   ::cLastError := ""
RETURN .T.

METHOD CanNavigate() CLASS TDataSource
   LOCAL nPrevious := 0, lClean := .F.
   ::PruneClosedControls()
   IF ::lSyncBusy
      ::cLastError := "Controls are synchronizing"
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIEWS
   IF Int(::nSyncBrowse) > 0 .OR. Int(::nSyncGrid) > 0
      IF (Int(::nSyncBrowse) > 0 .AND. Len(HB_CStr(::cBrowseMap)) == 0) .OR. (Int(::nSyncGrid) > 0 .AND. Len(HB_CStr(::cGridMap)) == 0) .OR. ::RecCount() != Int(::nViewRecordCount)
         ::cLastError := "Refresh or detach the stale views"
         RETURN .F.
      ENDIF
   ENDIF
#endif
   IF Int(::nSyncForm) == 0
      RETURN .T.
   ENDIF
   IF !::lSyncValid
      ::cLastError := "Refresh or detach controls before navigation"
      RETURN .F.
   ENDIF
   nPrevious := Int(::EnterDataArea())
   IF nPrevious > 0
      lClean := HrDbControlsClean(Int(::nSyncForm))
      IF lClean .AND. Len(HB_CStr(::cSyncStamp)) > 0
         lClean := HrDbEditStamp(Int(::nSyncForm)) == HB_CStr(::cSyncStamp)
      ENDIF
      dbSelectArea(Int(nPrevious))
   ENDIF
   IF !lClean
      ::cLastError := "Unsaved or stale controls; save, refresh or detach"
      RETURN .F.
   ENDIF
RETURN .T.

// B14D1 owns the validation and the only field writes.
METHOD SaveControls() CLASS TDataSource
   LOCAL nResult := -1
   IF ::lSyncBusy .OR. Int(::nSyncForm) == 0 .OR. !::lSyncValid
      ::cLastError := "No synchronized form to save"
      RETURN -1
   ENDIF
   nResult := ::PostFormControls(Int(::nSyncForm), HB_CStr(::cSyncStamp))
   ::cSyncStamp := ""
   ::lSyncValid := .F.
   IF nResult < 0
      RETURN -1
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIEWS
   IF !::AfterMove(.T.)
#else
   IF !::RefreshControls()
#endif
#ifdef HR_DBF_DATASOURCE_VIEWS
      ::cLastError := "DBF saved, but display refresh failed"
#else
      ::cLastError := "DBF saved, but form refresh failed"
#endif
      RETURN -2
   ENDIF
RETURN nResult
#endif

#ifdef HR_DBF_DATASOURCE_VIEWS
// One Browse and one DBGrid per source; references run only source -> view.
// The declarative DATASOURCE clause registers scoped native OnChange.
METHOD BindBrowse(oBrowse) CLASS TDataSource
   ::PruneClosedControls()
   IF ::lSyncBusy .OR. Int(::nSyncBrowse) > 0 .OR. oBrowse:lBrowseSourceBound
      ::cLastError := "Browse already bound or source busy"
      RETURN .F.
   ENDIF
   IF !::CheckActive() .OR. !oBrowse:IsValid()
      RETURN .F.
   ENDIF
   IF Int(oBrowse:hCpp) <= 0
      ::cLastError := "Invalid Browse"
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF !::VirtualCompatible(Int(oBrowse:hCpp))
      RETURN .F.
   ENDIF
   ::lVirtualViews := HrGuiVirtualMode(Int(oBrowse:hCpp))==.T.
#endif
   ::oSyncBrowse := oBrowse
   ::nSyncBrowse := Int(oBrowse:hCpp)
   oBrowse:lBrowseSourceBound := .T.
   IF !::RefreshViews()
      ::UnbindBrowse()
      RETURN .F.
   ENDIF
RETURN .T.

METHOD BindGrid(oGrid) CLASS TDataSource
   ::PruneClosedControls()
   IF ::lSyncBusy .OR. Int(::nSyncGrid) > 0 .OR. oGrid:lGridSourceBound
      ::cLastError := "Grid already bound or source busy"
      RETURN .F.
   ENDIF
   IF !::CheckActive() .OR. !oGrid:IsValid()
      RETURN .F.
   ENDIF
   IF Int(oGrid:hCpp) <= 0
      ::cLastError := "Invalid Grid"
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF !::VirtualCompatible(Int(oGrid:hCpp))
      RETURN .F.
   ENDIF
   ::lVirtualViews := HrGuiVirtualMode(Int(oGrid:hCpp))==.T.
#endif
   ::oSyncGrid := oGrid
   ::nSyncGrid := Int(oGrid:hCpp)
   oGrid:lGridSourceBound := .T.
   IF !::RefreshViews()
      ::UnbindGrid()
      RETURN .F.
   ENDIF
RETURN .T.

METHOD UnbindBrowse() CLASS TDataSource
   IF ::lSyncBusy
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   ::CancelCellEdit()
#endif
   IF Int(::nSyncBrowse) > 0
#ifdef HR_DBF_DATASOURCE_VIRTUAL
      IF ::lVirtualViews .AND. HrGuiIsAlive(Int(::nSyncBrowse))
         HrGuiVirtualCount(Int(::nSyncBrowse),0)
      ENDIF
#endif
      ::oSyncBrowse:lBrowseSourceBound := .F.
      ::oSyncBrowse := NIL
   ENDIF
   ::nSyncBrowse := 0
   ::cBrowseMap := ""
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF Int(::nSyncGrid)==0
      ::lVirtualViews := .F.
      ::nVirtualRows := 0
   ENDIF
#endif
#ifdef HR_DBF_DATASOURCE_PAGING
   IF Int(::nSyncGrid) == 0
      ::nViewPage := 0
   ENDIF
#endif
RETURN .T.

METHOD UnbindGrid() CLASS TDataSource
   IF ::lSyncBusy
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   ::CancelCellEdit()
#endif
   IF Int(::nSyncGrid) > 0
#ifdef HR_DBF_DATASOURCE_VIRTUAL
      IF ::lVirtualViews .AND. HrGuiIsAlive(Int(::nSyncGrid))
         HrGuiVirtualCount(Int(::nSyncGrid),0)
      ENDIF
#endif
      ::oSyncGrid:lGridSourceBound := .F.
      ::oSyncGrid := NIL
   ENDIF
   ::nSyncGrid := 0
   ::cGridMap := ""
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF Int(::nSyncBrowse)==0
      ::lVirtualViews := .F.
      ::nVirtualRows := 0
   ENDIF
#endif
#ifdef HR_DBF_DATASOURCE_PAGING
   IF Int(::nSyncBrowse) == 0
      ::nViewPage := 0
   ENDIF
#endif
RETURN .T.

// Full reload (current page when paging is enabled) only after data changes, explicit refresh or attachment.
// Uses the existing loader and physical RecNo map, with caller area restored.
METHOD RefreshViews() CLASS TDataSource
#ifdef HR_DBF_DATASOURCE_PAGING
   ::PruneClosedControls()
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF ::lVirtualViews
      RETURN ::RefreshVirtualViews()
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN ::RefreshSnapshotViews()
   ENDIF
#endif
   IF !::LoadViewPage()
      RETURN .F.
   ENDIF
RETURN ::SyncViews()
#else
   LOCAL nPrevious := 0
   ::PruneClosedControls()
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN ::RefreshSnapshotViews()
   ENDIF
#endif
   IF ::lSyncBusy
      ::cLastError := "Controls are synchronizing"
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   ::CancelCellEdit()
#endif
   IF Int(::nSyncBrowse) == 0 .AND. Int(::nSyncGrid) == 0
      RETURN .T.
   ENDIF
   ::cBrowseMap := ""
   ::cGridMap := ""
   IF !::CheckActive()
      RETURN .F.
   ENDIF
   ::lSyncBusy := .T.
   IF Int(::nSyncBrowse) > 0
      nPrevious := Int(::EnterDataArea())
      ::cBrowseMap := HrDbBrowseMapBound(Int(::nSyncBrowse), Int(nPrevious))
   ENDIF
   IF Int(::nSyncGrid) > 0
      nPrevious := Int(::EnterDataArea())
      ::cGridMap := HrDbBrowseMapBound(Int(::nSyncGrid), Int(nPrevious))
   ENDIF
   ::lSyncBusy := .F.
   ::nViewRecordCount := ::RecCount()
RETURN ::SyncViews()
#endif

// Motion only updates the selected native row (no full DBF traversal).
METHOD SyncViews() CLASS TDataSource
   LOCAL nRec := 0, lOk := .T.
   ::PruneClosedControls()
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF ::lVirtualViews
      RETURN ::SyncVirtualViews()
   ENDIF
#endif
   IF ::lSyncBusy
      RETURN .F.
   ENDIF
   IF Int(::nSyncBrowse) == 0 .AND. Int(::nSyncGrid) == 0
      RETURN .T.
   ENDIF
   IF !::CheckActive()
      RETURN .F.
   ENDIF
   IF ::RecCount() != Int(::nViewRecordCount)
      ::cLastError := "Refresh stale view map"
      RETURN .F.
   ENDIF
   IF !::Eof() .AND. !::Bof()
      nRec := Int(::RecNo())
   ENDIF
#ifdef HR_DBF_DATASOURCE_PAGING
   // The cache stores only this page's physical record identifiers.
   // Re-materialize only if the current visible record lies outside it.
   IF nRec > 0
#ifdef HR_DATASOURCE_UNIVERSAL
      IF !::IsSnapshot()
#endif
      IF (Int(::nSyncBrowse) > 0 .AND. HrDbBrowseMapRow(HB_CStr(::cBrowseMap), Int(nRec)) < 0) .OR. (Int(::nSyncGrid) > 0 .AND. HrDbBrowseMapRow(HB_CStr(::cGridMap), Int(nRec)) < 0)
         IF Int(::oDatabase:KeyNo()) > 0
            IF !::LoadViewPage()
               RETURN .F.
            ENDIF
         ENDIF
      ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
      ENDIF
#endif
   ENDIF
#endif
   ::lSyncBusy := .T.
   IF Int(::nSyncBrowse) > 0
      IF !HrDbBrowseSyncSelection(Int(::nSyncBrowse), HB_CStr(::cBrowseMap), Int(nRec))
         ::cBrowseMap := ""
         lOk := .F.
      ENDIF
   ENDIF
   IF Int(::nSyncGrid) > 0
      IF !HrDbBrowseSyncSelection(Int(::nSyncGrid), HB_CStr(::cGridMap), Int(nRec))
         ::cGridMap := ""
         lOk := .F.
      ENDIF
   ENDIF
   ::lSyncBusy := .F.
   IF !lOk
      ::cLastError := "View synchronization failed; refresh or detach"
   ENDIF
RETURN lOk

METHOD AfterMove(lReload) CLASS TDataSource
   LOCAL lForm := .F.
   LOCAL cError := HB_CStr("")
   LOCAL lViews := .F.
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   ::CancelCellEdit()
#endif
   lForm := ::RefreshControls()
   cError := HB_CStr(::cLastError)
   IF lReload
      lViews := ::RefreshViews()
   ELSE
      lViews := ::SyncViews()
   ENDIF
   IF !lForm
      ::cLastError := cError
   ENDIF
RETURN lForm .AND. lViews

METHOD OnBrowseSelection(hView) CLASS TDataSource
   IF Int(hView) == Int(::nSyncBrowse)
      ::AcceptBrowseSelection()
   ENDIF
RETURN 0

METHOD OnGridSelection(hView) CLASS TDataSource
   IF Int(hView) == Int(::nSyncGrid)
      ::AcceptGridSelection()
   ENDIF
RETURN 0

METHOD AcceptBrowseSelection() CLASS TDataSource
RETURN ::AcceptViewSelection(Int(::nSyncBrowse), HB_CStr(::cBrowseMap))

METHOD AcceptGridSelection() CLASS TDataSource
RETURN ::AcceptViewSelection(Int(::nSyncGrid), HB_CStr(::cGridMap))

// Native selection is zero based; the map is physical RecNo. Ignore
// same-record notifications (including those generated by synchronization).
// If B14D2A refuses to move, restore visual selection, not form values.
METHOD AcceptViewSelection(hView, cMap) CLASS TDataSource
   LOCAL nRow := -1, nRec := 0, nRows := -1
   LOCAL cError := HB_CStr("")
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF ::lVirtualViews
      RETURN ::AcceptVirtualSelection(Int(hView))
   ENDIF
#endif
   IF ::lSyncBusy .OR. hView <= 0
      RETURN .F.
   ENDIF
   IF !::CheckActive()
      RETURN .F.
   ENDIF
   IF Len(HB_CStr(cMap)) == 0 .OR. ::RecCount() != Int(::nViewRecordCount)
      ::cLastError := "Refresh stale view map"
      RETURN .F.
   ENDIF
   HrGuiError()
   nRows := HrGuiBrowseRowCount(Int(hView))
   IF HrGuiError() != 0 .OR. nRows != Int((Len(HB_CStr(cMap))-1)/11)
      ::cLastError := "Invalid view rows"
      RETURN .F.
   ENDIF
   nRow := HrGuiBrowseGetSelected(Int(hView))
   IF HrGuiError() != 0
      ::cLastError := "Invalid view selection"
      RETURN .F.
   ENDIF
   nRec := HrDbBrowseMapRec(HB_CStr(cMap), Int(nRow))
   IF nRec <= 0
      RETURN .F.
   ENDIF
   IF nRec == ::RecNo() .AND. !::Eof() .AND. !::Bof()
      RETURN .T.
   ENDIF
   IF !::GoTo(Int(nRec))
      cError := HB_CStr(::cLastError)
      ::SyncViews()
      ::cLastError := cError
      RETURN .F.
   ENDIF
RETURN .T.
#endif

#ifdef HR_DBF_DATASOURCE_CELL_EDIT
// B14D3: a view-cell edit is a one-cell transaction proposal, not an
// engine transaction. Resolve the physical DBF record from the current
// view, never row+1. No cursor movement is permitted here.
METHOD ViewCellStamp(hView, nRow, nCol) CLASS TDataSource
   LOCAL cMap := HB_CStr(""), cType := HB_CStr(""), cText := HB_CStr("")
   LOCAL nField := 0, nRec := 0, xValue, xShown
   LOCAL cVirtualStamp := HB_CStr("")
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   LOCAL cExact := HB_CStr("")
#endif
#ifdef HR_DBF_DATASOURCE_VIRTUAL
#ifndef HR_DBF_DATASOURCE_VIRTUAL_EDIT
   IF ::lVirtualViews
      ::cLastError := "Virtual cell editing not supported; use record/form editing"
      RETURN ""
   ENDIF
#endif
#endif
   IF !::CheckWritableRecord()
      RETURN ""
   ENDIF
   IF !::CanNavigate()
      RETURN ""
   ENDIF
   IF hView <= 0 .OR. nRow < 0 .OR. nCol < 0
      ::cLastError := "Invalid cell coordinates"
      RETURN ""
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIRTUAL
#ifdef HR_DBF_DATASOURCE_VIRTUAL_EDIT
   IF ::lVirtualViews
      IF !::VirtualEditHitValid(Int(hView), Int(nRow), Int(nCol))
         RETURN ""
      ENDIF
      IF Int(HrGuiBrowseGetSelected(Int(hView))) != nRow .OR. HrGuiError() != 0
         ::cLastError := "Select the record before editing"
         RETURN ""
      ENDIF
      // Virtual rows are visible ordinals, not physical RecNo. Current
      // positioning must still match the selected ordinal on every stamp.
      // No KeyGoTo here: a stale cell must not silently move the write target.
      IF Int(::oDatabase:KeyNo()) != nRow+1
         ::cLastError := "Selected virtual ordinal has changed; refresh views"
         RETURN ""
      ENDIF
      nRec := Int(::RecNo())
      cVirtualStamp := HB_CStr(Str(Int(nRow))) + ":" + HB_CStr(Str(Int(::nVirtualRows))) + ":" + HB_CStr(Str(Int(::oDatabase:OrderNumber()))) + ":" + HB_CStr(::oDatabase:OrderBagName()) + ":" + HB_CStr(::oDatabase:OrderName()) + ":"
   ELSE
#endif
#endif
      IF Int(hView) == Int(::nSyncBrowse)
         cMap := HB_CStr(::cBrowseMap)
      ELSEIF Int(hView) == Int(::nSyncGrid)
         cMap := HB_CStr(::cGridMap)
      ELSE
         ::cLastError := "View not bound to this data source"
         RETURN ""
      ENDIF
      IF Len(cMap) == 0 .OR. ::RecCount() != Int(::nViewRecordCount)
         ::cLastError := "Refresh stale view map"
         RETURN ""
      ENDIF
      HrGuiError()
      IF HrGuiBrowseRowCount(Int(hView)) != Int((Len(cMap)-1)/11) .OR. HrGuiError() != 0
         ::cLastError := "Invalid view rows"
         RETURN ""
      ENDIF
      IF HrGuiBrowseGetSelected(Int(hView)) != nRow .OR. HrGuiError() != 0
         ::cLastError := "Select the record before editing"
         RETURN ""
      ENDIF
      IF nCol >= UI_BrowseColCount(Int(hView)) .OR. HrGuiError() != 0
         ::cLastError := "Invalid view column"
         RETURN ""
      ENDIF
      nRec := HrDbBrowseMapRec(cMap, Int(nRow))
#ifdef HR_DBF_DATASOURCE_VIRTUAL
#ifdef HR_DBF_DATASOURCE_VIRTUAL_EDIT
   ENDIF
#endif
#endif
   IF nRec <= 0 .OR. nRec != ::RecNo() .OR. ::oDatabase:Deleted()
      ::cLastError := "Cell no longer identifies a writable current record"
      RETURN ""
   ENDIF
   nField := Int(nCol)+1
   IF nField > ::FieldCount()
      ::cLastError := "Invalid DBF field"
      RETURN ""
   ENDIF
   cType := HB_CStr(::oDatabase:FieldType(Int(nField)))
   xValue := ::FieldGet(Int(nField))
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   IF (cType == "N" .OR. cType == "F") .AND. ValType(xValue) == "N"
      cText := HrDbDisplay(xValue)
      cExact := HB_CStr(cText)
   ELSEIF cType == "D" .AND. ValType(xValue) == "D"
      cText := HrDbDisplay(xValue)
      cExact := DToS(xValue)
   ELSEIF (cType == "C" .OR. cType == "M") .AND. ValType(xValue) == "C"
      cText := HB_CStr(xValue)
      cExact := HB_CStr(cText)
      IF cType == "M" .AND. !HrDbValidCellMemo(cExact)
         ::cLastError := "Memo exceeds the safe editor limit or contains unsupported bytes"
         RETURN ""
      ENDIF
   ELSEIF cType == "L" .AND. ValType(xValue) == "L"
      cText := "No"
      IF xValue == .T.
         cText := "Si"
      ENDIF
      cExact := HB_CStr(cText)
   ELSE
      ::cLastError := "Unsupported editable DBF field type"
      RETURN ""
   ENDIF
#else
   IF (cType != "C" .AND. cType != "L") .OR. ValType(xValue) != cType
      ::cLastError := "Cell editing supports C and L fields only"
      RETURN ""
   ENDIF
   IF cType == "C"
      cText := HB_CStr(xValue)
   ELSE
      IF xValue == .T.
         cText := "Si"
      ELSE
         cText := "No"
      ENDIF
   ENDIF
#endif
   xShown := UI_BrowseGetCell(Int(hView), Int(nRow), Int(nCol))
   IF HrGuiError() != 0 .OR. ValType(xShown) != "C"
      ::cLastError := "Invalid view cell"
      RETURN ""
   ENDIF
   IF RTrim(HB_CStr(xShown)) != RTrim(cText)
      ::cLastError := "Cell is stale; refresh views before editing"
      RETURN ""
   ENDIF
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   cText := cExact
#endif
#ifdef HR_DBF_DATASOURCE_VIRTUAL
#ifdef HR_DBF_DATASOURCE_VIRTUAL_EDIT
   IF ::lVirtualViews
      IF ::RecNo() != nRec .OR. Int(::oDatabase:KeyNo()) != nRow+1 .OR. ::oDatabase:Bof() .OR. ::oDatabase:Eof()
         ::cLastError := "Virtual row changed during validation"
         RETURN ""
      ENDIF
   ENDIF
#endif
#endif
   // Last component is the exact field content (including trailing spaces).
RETURN cVirtualStamp + HB_CStr(::SourceAlias()) + ":" + HB_CStr(Str(Int(::oDatabase:nArea))) + ":" + HB_CStr(Str(Int(nRec))) + ":" + HB_CStr(Str(Int(::RecCount()))) + ":" + HB_CStr(Str(Int(nField))) + ":" + HB_CStr(::FieldName(Int(nField))) + ":" + cType + ":" + HB_CStr(Str(Int(::FieldLen(Int(nField))))) + ":" + cText

#ifdef HR_DBF_DATASOURCE_VIRTUAL
#ifdef HR_DBF_DATASOURCE_VIRTUAL_EDIT
// Shared fail-closed coordinate validation for clicked and selected cells.
METHOD VirtualEditHitValid(hView, nRow, nCol) CLASS TDataSource
   LOCAL nRows := 0, nCols := 0
   IF !::lVirtualViews .OR. hView<=0 .OR. nRow<0 .OR. nCol<0
      ::cLastError := "Invalid virtual cell coordinates"
      RETURN .F.
   ENDIF
   IF hView==Int(::nSyncBrowse)
      IF HB_CStr(::cBrowseMap)!="|"
         ::cLastError := "Refresh stale virtual views"
         RETURN .F.
      ENDIF
   ELSEIF hView==Int(::nSyncGrid)
      IF HB_CStr(::cGridMap)!="|"
         ::cLastError := "Refresh stale virtual views"
         RETURN .F.
      ENDIF
   ELSE
      ::cLastError := "View not bound to this data source"
      RETURN .F.
   ENDIF
   IF ::RecCount()!=Int(::nViewRecordCount) .OR. Int(::oDatabase:KeyCount())!=Int(::nVirtualRows)
      ::cLastError := "Refresh stale virtual views"
      RETURN .F.
   ENDIF
   HrGuiError()
   nRows := Int(HrGuiBrowseRowCount(Int(hView)))
   IF HrGuiError()!=0 .OR. nRows!=Int(::nVirtualRows) .OR. nRow>=nRows
      ::cLastError := "Invalid virtual view rows"
      RETURN .F.
   ENDIF
   nCols := Int(UI_BrowseColCount(Int(hView)))
   IF HrGuiError()!=0 .OR. nCol>=nCols .OR. nCol>=::FieldCount()
      ::cLastError := "Invalid virtual view column"
      RETURN .F.
   ENDIF
RETURN .T.
#endif
#endif

METHOD BeginCellEdit(hView, nRow, nCol) CLASS TDataSource
   LOCAL cStamp := HB_CStr("")
   IF Int(::nCellView) != 0
      ::cLastError := "Finish or cancel the current cell edit"
      RETURN .F.
   ENDIF
   IF ValType(nRow) != "N" .OR. ValType(nCol) != "N"
      ::cLastError := "Cell coordinates must be integers"
      RETURN .F.
   ENDIF
   IF Int(nRow) != nRow .OR. Int(nCol) != nCol
      ::cLastError := "Cell coordinates must be integers"
      RETURN .F.
   ENDIF
   cStamp := ::ViewCellStamp(Int(hView), Int(nRow), Int(nCol))
   IF Len(cStamp) == 0
      RETURN .F.
   ENDIF
   ::nCellView := Int(hView)
   ::nCellRow := Int(nRow)
   ::nCellCol := Int(nCol)
   ::cCellStamp := cStamp
RETURN .T.

METHOD CancelCellEdit() CLASS TDataSource
   ::nCellView := 0
   ::nCellRow := -1
   ::nCellCol := -1
   ::cCellStamp := ""
RETURN 0

// Result: 1 committed+reloaded, -1 rejected before write, -2 write
// occurred but save/reload failed (no rollback). Invalid value may retry.
METHOD CommitCellEdit(xValue) CLASS TDataSource
   LOCAL nField := 0, cType := HB_CStr(""), cStamp := HB_CStr("")
   LOCAL xScalar := NIL
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   LOCAL cText := HB_CStr(""), nWidth := 0, nDec := 0
   LOCAL nPrevious := 0, lWritten := .F.
#endif
   xScalar := xValue
   IF Int(::nCellView) <= 0
      ::cLastError := "No pending cell edit"
      RETURN -1
   ENDIF
   cStamp := ::ViewCellStamp(Int(::nCellView), Int(::nCellRow), Int(::nCellCol))
   IF Len(cStamp) == 0 .OR. cStamp != HB_CStr(::cCellStamp)
      ::CancelCellEdit()
      ::cLastError := "Cell edit is stale or controls are dirty"
      RETURN -1
   ENDIF
   nField := Int(::nCellCol)+1
   cType := HB_CStr(::oDatabase:FieldType(Int(nField)))
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   IF cType == "N" .OR. cType == "F" .OR. cType == "D" .OR. cType == "M"
      IF cType == "N" .OR. cType == "F"
         nWidth := Int(::oDatabase:FieldLen(Int(nField)))
         nDec := Int(::oDatabase:FieldDec(Int(nField)))
         IF ValType(xScalar) == "N"
            // Check that the scalar-to-text boundary round trips its value.
            // Reject formatting loss instead of silently rounding an amount.
            cText := AllTrim(HB_CStr(xScalar))
            IF At("*", cText) > 0 .OR. Val(cText) != xScalar
               ::cLastError := "Numeric value exceeds field width or precision"
               RETURN -1
            ENDIF
         ELSEIF ValType(xScalar) == "C"
            cText := AllTrim(HB_CStr(xScalar))
         ELSE
            ::cLastError := "Expected a number or decimal text"
            RETURN -1
         ENDIF
         IF !HrDbValidCellNumber(cText, Int(nWidth), Int(nDec))
            ::cLastError := "Numeric value exceeds field width or precision, or is malformed"
            RETURN -1
         ENDIF
         ::CancelCellEdit()
         lWritten := ::FieldPut(Int(nField), Val(cText))
      ELSEIF cType == "D"
         IF ValType(xScalar) == "D"
            cText := AllTrim(DToS(xScalar))
         ELSEIF ValType(xScalar) == "C"
            cText := AllTrim(HB_CStr(xScalar))
         ELSE
            ::cLastError := "Expected a date or AAAAMMDD"
            RETURN -1
         ENDIF
         IF Len(cText) > 0 .AND. DToS(SToD(cText)) != cText
            ::cLastError := "Invalid calendar date; use AAAAMMDD"
            RETURN -1
         ENDIF
         // Typed date to native FieldPut here; the owner restores the caller area.
         nPrevious := Int(::EnterDataArea())
         IF nPrevious <= 0
            RETURN -1
         ENDIF
         ::CancelCellEdit()
         FieldPut(Int(nField), SToD(cText))
         dbSelectArea(Int(nPrevious))
         lWritten := ::CheckWriteResult()
      ELSEIF cType == "M"
         IF ValType(xScalar) != "C"
            ::cLastError := "Expected memo text"
            RETURN -1
         ENDIF
         cText := HB_CStr(xScalar)
         IF !HrDbValidCellMemo(cText)
            ::cLastError := "Memo exceeds 2048 bytes or contains NUL/Ctrl-Z"
            RETURN -1
         ENDIF
         nPrevious := Int(::EnterDataArea())
         IF nPrevious <= 0
            RETURN -1
         ENDIF
         ::CancelCellEdit()
         FieldPut(Int(nField), cText)
         dbSelectArea(Int(nPrevious))
         lWritten := ::CheckWriteResult()
      ENDIF
      IF !lWritten .OR. !::Save()
         RETURN -2
      ENDIF
      IF !::AfterMove(.T.)
         ::cLastError := "Cell saved but display refresh failed"
         RETURN -2
      ENDIF
      RETURN 1
   ENDIF
#endif
   IF ValType(xScalar) != cType
      ::cLastError := "Value type does not match the cell"
      RETURN -1
   ENDIF
   IF cType == "C"
      IF Len(HB_CStr(xScalar)) > ::FieldLen(Int(nField))
         ::cLastError := "Text exceeds DBF field width"
         RETURN -1
      ENDIF
   ENDIF
   ::CancelCellEdit()
   IF cType == "C"
      IF !::FieldPut(Int(nField), HB_CStr(xScalar))
         RETURN -2
      ENDIF
   ELSEIF xScalar == .T.
      IF !::FieldPut(Int(nField), .T.)
         RETURN -2
      ENDIF
   ELSE
      IF !::FieldPut(Int(nField), .F.)
         RETURN -2
      ENDIF
   ENDIF
   IF !::Save()
      RETURN -2
   ENDIF
   IF !::AfterMove(.T.)
      ::cLastError := "Cell saved but display refresh failed"
      RETURN -2
   ENDIF
RETURN 1

METHOD WriteViewCell(hView, nRow, nCol, xValue) CLASS TDataSource
   LOCAL nResult := -1, xScalar := NIL
   xScalar := xValue
   IF !::BeginCellEdit(Int(hView), nRow, nCol)
      RETURN -1
   ENDIF
   IF ValType(xScalar) == "C"
      nResult := ::CommitCellEdit(HB_CStr(xScalar))
   ELSEIF ValType(xScalar) == "L"
      IF xScalar == .T.
         nResult := ::CommitCellEdit(.T.)
      ELSE
         nResult := ::CommitCellEdit(.F.)
      ENDIF
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   ELSEIF ValType(xScalar) == "N"
      nResult := ::CommitCellEdit(xScalar)
   ELSEIF ValType(xScalar) == "D"
      nResult := ::CommitCellEdit(DToS(xScalar))
#endif
   ELSE
      ::cLastError := "Unsupported editable DBF value"
   ENDIF
   ::CancelCellEdit()
RETURN nResult

// Modal direct editor on the selected view cell. Existing native TForm /
// TEdit / TButton; no new ABI or independent application data store.
METHOD PromptViewCell(hView, nRow, nCol) CLASS TDataSource
   LOCAL oDlg, oEdit, oLabel, oOk, oCancel, nResult := 0, cText := HB_CStr("")
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   LOCAL cType := HB_CStr(""), cLabel := HB_CStr(""), nEditHandle := 0
   LOCAL nHeight := 160, nButtonY := 86
#endif
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 PROMPT_ENTER"
#endif
   IF !::BeginCellEdit(Int(hView), nRow, nCol)
#ifdef HR_DBF_B14D6_TRACE
      ? "TRACE B14D6 BEGIN_CELL_REJECTED", ::cLastError
#endif
      RETURN -1
   ENDIF
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 BEGIN_CELL_OK"
#endif
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
   cType := HB_CStr(::oDatabase:FieldType(Int(nCol)+1))
   cText := ::CellTextValue(Int(nCol)+1)
   cLabel := HB_CStr(::FieldName(Int(nCol)+1))
   IF cType == "M"
      nHeight := 270
      nButtonY := 196
   ELSEIF cType == "D"
      cLabel := cLabel+" (AAAAMMDD)"
   ENDIF
   oDlg := TForm():NewPrivate("Editar celda", 360, Int(nHeight))
   IF !oDlg:IsValid()
      ::CancelCellEdit()
      RETURN -1
   ENDIF
   oLabel := TLabel():New(oDlg, cLabel, 12, 12, 320, 24)
   IF cType == "M"
      nEditHandle := Int(UI_MemoNew(oDlg:hCpp, cText, 12, 44, 320, 138))
   ELSE
      nEditHandle := Int(UI_EditNew(oDlg:hCpp, RTrim(cText), 12, 44, 320, 28))
   ENDIF
   oOk := TButton():New(oDlg, "Guardar", 110, Int(nButtonY), 100, 30)
   oCancel := TButton():New(oDlg, "Cancelar", 224, Int(nButtonY), 108, 30)
   UI_OnEvent(oOk:hCpp, "OnClick", {|| ::SubmitCellPrompt(Int(oDlg:hCpp), Int(nEditHandle)), 0})
#else
   cText := HB_CStr(UI_BrowseGetCell(Int(hView), Int(nRow), Int(nCol)))
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 CELL_TEXT_OK"
#endif
   oDlg := TForm():NewPrivate("Editar celda", 360, 160)
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 FORM_NEW_OK"
#endif
   IF !oDlg:IsValid()
      ::CancelCellEdit()
      RETURN -1
   ENDIF
   oLabel := TLabel():New(oDlg, HB_CStr(::FieldName(Int(nCol)+1)), 12, 12, 320, 24)
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 LABEL_OK"
#endif
   oEdit := TEdit():New(oDlg, RTrim(cText), 12, 44, 320, 28)
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 EDIT_OK"
#endif
   oOk := TButton():New(oDlg, "Guardar", 110, 86, 100, 30)
   oCancel := TButton():New(oDlg, "Cancelar", 224, 86, 108, 30)
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 BUTTONS_OK"
#endif
   UI_OnEvent(oOk:hCpp, "OnClick", {|| ::SubmitCellPrompt(Int(oDlg:hCpp), Int(oEdit:hCpp)), 0})
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 SAVE_EVENT_OK"
#endif
#endif
   UI_OnEvent(oCancel:hCpp, "OnClick", {|| oDlg:End(0), 0})
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 CANCEL_EVENT_OK"
#endif
   oDlg:Center()
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 CENTER_OK"
#endif
   nResult := oDlg:ShowModal()
   IF oDlg:IsValid()
      oDlg:Destroy()
   ENDIF
   HrGuiRecyclePrivateForm(Int(oDlg:hCpp))
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 MODAL_RETURNED"
#endif
   ::CancelCellEdit()
RETURN nResult

METHOD SubmitCellPrompt(hDialog, hEdit) CLASS TDataSource
   LOCAL cText := HB_CStr(""), cType := HB_CStr(""), nResult := -1
   IF Int(::nCellView) <= 0
      MsgStop("La celda ya no es valida.")
      HrGuiEndModal(Int(hDialog), -1)
      RETURN 0
   ENDIF
   HrGuiError()
   cText := HB_CStr(UI_GetProp(Int(hEdit), "cText"))
   IF HrGuiError() != 0
      MsgStop("No se pudo leer la entrada.")
      RETURN 0
   ENDIF
   cType := HB_CStr(::oDatabase:FieldType(Int(::nCellCol)+1))
   IF cType == "L"
      cText := Upper(AllTrim(cText))
      IF cText == "SI" .OR. cText == "S" .OR. cText == "T"
         nResult := ::CommitCellEdit(.T.)
      ELSEIF cText == "NO" .OR. cText == "N" .OR. cText == "F"
         nResult := ::CommitCellEdit(.F.)
      ELSE
         MsgStop("Escriba Si o No.")
         RETURN 0
      ENDIF
   ELSE
      nResult := ::CommitCellEdit(cText)
   ENDIF
   IF nResult == -1
      MsgStop(HB_CStr(::cLastError))
      IF Int(::nCellView) <= 0
         HrGuiEndModal(Int(hDialog), -1)
      ENDIF
   ELSE
      IF nResult == -2
         MsgStop(HB_CStr(::cLastError))
      ENDIF
      HrGuiEndModal(Int(hDialog), Int(nResult))
   ENDIF
RETURN 0
#ifdef HR_DBF_DATASOURCE_EXTENDED_CELLS
// Exact editor text is taken from the live field, not a displayed/truncated cell.
METHOD CellTextValue(nField) CLASS TDataSource
   LOCAL cType := HB_CStr(""), xValue
   LOCAL cText := HB_CStr("")
   IF !::IsActive()
      RETURN ""
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN ""
   ENDIF
#endif
   IF ::oDatabase:Bof() .OR. ::oDatabase:Eof() .OR. nField < 1 .OR. nField > ::FieldCount()
      RETURN ""
   ENDIF
   cType := HB_CStr(::oDatabase:FieldType(Int(nField)))
   xValue := ::FieldGet(Int(nField))
   IF cType == "D"
      cText := DToS(xValue)
   ELSEIF cType == "N" .OR. cType == "F"
      cText := AllTrim(HrDbDisplay(xValue))
   ELSEIF cType == "L"
      cText := "No"
      IF xValue == .T.
         cText := "Si"
      ENDIF
   ELSE
      cText := HB_CStr(xValue)
   ENDIF
RETURN cText

// The caller has checked identity, selected row, dirty guard and writable area.
// Validate the *whole* value before calling immediate-write DBF operations.
// Decimal text only: no grouping, exponents, ambiguous separators or rounding.
// Limit coefficient to 13 decimal digits to retain safe double conversion.
FUNCTION HrDbValidCellNumber(cValue, nWidth, nDec)
   LOCAL cText := HB_CStr(cValue), cChar := HB_CStr("")
   LOCAL n := Len(cText), i := 1, nWhole := 0, nFrac := 0, nSign := 0
   LOCAL lDot := .F.
   IF n == 0 .OR. n > 15 .OR. nDec < 0 .OR. nDec > 12 .OR. nWidth < 1
      RETURN .F.
   ENDIF
   IF Left(cText,1) == "-"
      nSign := 1
      i := 2
   ENDIF
   DO WHILE i <= n
      cChar := SubStr(cText,Int(i),1)
      IF cChar == "."
         IF lDot .OR. nWhole == 0
            RETURN .F.
         ENDIF
         lDot := .T.
      ELSEIF At(cChar, "0123456789") > 0
         IF lDot
            nFrac := nFrac + 1
         ELSE
            nWhole := nWhole + 1
         ENDIF
      ELSE
         RETURN .F.
      ENDIF
      i := i + 1
   ENDDO
   IF nWhole == 0 .OR. (lDot .AND. nFrac == 0) .OR. nFrac > nDec
      RETURN .F.
   ENDIF
   IF nWhole+nDec > 13
      RETURN .F.
   ENDIF
   IF nDec > 0
      RETURN nSign+nWhole+1+nDec <= nWidth
   ENDIF
RETURN nSign+nWhole <= nWidth

// Win32 edit/list-view getter returns at most 4095 UTF-16 units. A 2048-byte
// UTF-8 limit allows safe retrieval and explicit oversized-input rejection.
// DBT treats Ctrl-Z as a terminator, so both it and NUL must be rejected.
FUNCTION HrDbValidCellMemo(cValue)
   LOCAL cText := HB_CStr(cValue)
RETURN Len(cText) <= 2048 .AND. At(Chr(0), cText) == 0 .AND. At(Chr(26), cText) == 0

#endif
#endif

#ifdef HR_DBF_DATASOURCE_PAGING
// The bound view uses a fixed-size materialized page, not a Win32
// owner-data list. There is no global row-count cap with this route.
METHOD SetPageSize(nSize) CLASS TDataSource
   LOCAL nOld := Int(::nViewPageSize)
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF ::lVirtualViews
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN .F.
   ENDIF
#endif
   IF ValType(nSize) != "N"
      ::cLastError := "Page size must be integer 1..1000"
      RETURN .F.
   ENDIF
   IF Int(nSize) != nSize .OR. Int(nSize) < 1 .OR. Int(nSize) > 1000
      ::cLastError := "Page size must be integer 1..1000"
      RETURN .F.
   ENDIF
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
   ::nViewPageSize := Int(nSize)
   IF !::RefreshViews()
      ::nViewPageSize := nOld
      RETURN .F.
   ENDIF
RETURN .T.

METHOD VisibleCount() CLASS TDataSource
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN ::RecCount()
   ENDIF
#endif
   IF !::IsActive()
      RETURN 0
   ENDIF
RETURN Int(::oDatabase:KeyCount())

METHOD PageCount() CLASS TDataSource
   LOCAL nCount := Int(::VisibleCount())
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF ::lVirtualViews
      RETURN 0
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN 0
   ENDIF
#endif
   IF nCount == 0
      RETURN 0
   ENDIF
RETURN Int((nCount-1)/Int(::nViewPageSize))+1

METHOD GoToPage(nPage) CLASS TDataSource
   LOCAL nKey := 0, nPages := 0
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF ::lVirtualViews
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN .F.
   ENDIF
#endif
   IF !::CheckActive() .OR. !::CanNavigate()
      RETURN .F.
   ENDIF
   IF Int(::nSyncBrowse) == 0 .AND. Int(::nSyncGrid) == 0
      ::cLastError := "Bind a Browse or DBGrid first"
      RETURN .F.
   ENDIF
   IF ValType(nPage) != "N"
      ::cLastError := "Page number must be an integer"
      RETURN .F.
   ENDIF
   nPages := Int(::PageCount())
   IF Int(nPage) != nPage .OR. Int(nPage) < 1 .OR. Int(nPage) > nPages
      ::cLastError := "Page number out of range"
      RETURN .F.
   ENDIF
   nKey := (Int(nPage)-1)*Int(::nViewPageSize)+1
   IF !::oDatabase:KeyGoTo(Int(nKey))
      ::cLastError := "Visible ordinal not available; refresh views"
      RETURN .F.
   ENDIF
RETURN ::AfterMove(.T.)

METHOD PageNext() CLASS TDataSource
RETURN ::GoToPage(Int(::nViewPage)+1)

METHOD PagePrev() CLASS TDataSource
RETURN ::GoToPage(Int(::nViewPage)-1)

// Materialize at most nViewPageSize rows per view, aligned to the
// visible ordinal of the cursor. OrdKeyCount/No/Goto respect the native
// engine's order, scopes and deleted-record visibility.
METHOD LoadViewPage() CLASS TDataSource
   LOCAL nPrevious := 0, nCount := 0, nKey := 0, nPage := 0
   LOCAL nFirst := 1, nRows := 0, nSize := Int(::nViewPageSize)
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF ::lVirtualViews
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN .F.
   ENDIF
#endif
   IF ::lSyncBusy
      ::cLastError := "Controls are synchronizing"
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   ::CancelCellEdit()
#endif
   IF Int(::nSyncBrowse) == 0 .AND. Int(::nSyncGrid) == 0
      ::nViewPage := 0
      RETURN .T.
   ENDIF
   ::cBrowseMap := ""
   ::cGridMap := ""
   ::nViewPage := 0
   IF !::CheckActive()
      RETURN .F.
   ENDIF
   ::lSyncBusy := .T.
   nCount := Int(::oDatabase:KeyCount())
   IF nCount > 0
      nKey := Int(::oDatabase:KeyNo())
      IF nKey < 1
         nKey := 1
         IF ::Eof() .AND. !::Bof()
            nKey := nCount
         ENDIF
      ENDIF
      IF nKey > nCount
         ::lSyncBusy := .F.
         ::cLastError := "Visible ordinal changed; refresh views"
         RETURN .F.
      ENDIF
      nPage := Int((nKey-1)/nSize)+1
      nFirst := (nPage-1)*nSize+1
      nRows := nCount-nFirst+1
      IF nRows > nSize
         nRows := nSize
      ENDIF
   ENDIF
   IF Int(::nSyncBrowse) > 0
      nPrevious := Int(::EnterDataArea())
      ::cBrowseMap := HrDbBrowsePageBound(Int(::nSyncBrowse), Int(nPrevious), Int(nFirst), Int(nRows))
   ENDIF
   IF Int(::nSyncGrid) > 0
      nPrevious := Int(::EnterDataArea())
      ::cGridMap := HrDbBrowsePageBound(Int(::nSyncGrid), Int(nPrevious), Int(nFirst), Int(nRows))
   ENDIF
   ::lSyncBusy := .F.
   // Fail closed: don't accept selection from a partially refreshed page.
   IF (Int(::nSyncBrowse) > 0 .AND. Len(HB_CStr(::cBrowseMap)) != nRows*11+1) .OR. (Int(::nSyncGrid) > 0 .AND. Len(HB_CStr(::cGridMap)) != nRows*11+1)
      ::cBrowseMap := ""
      ::cGridMap := ""
      ::cLastError := "Page load failed; refresh or detach"
      RETURN .F.
   ENDIF
   ::nViewPage := nPage
   ::nViewRecordCount := ::RecCount()
RETURN .T.
#endif

#ifdef HR_DATASOURCE_UNIVERSAL
METHOD IsSnapshot() CLASS TDataSource
RETURN Int(::nSnapshotKind)>0

METHOD ClearSnapshot() CLASS TDataSource
   ::nSnapshotKind := 0
   ::cSnapshot := ""
   ::cSnapshotIndex := ""
   ::nSnapshotRows := 0
   ::nSnapshotCols := 0
   ::nSnapshotPos := 0
RETURN NIL

// Flat string array, row-major. Consumes array at the current hbc ABI;
// rebind with a fresh array; no retained array alias.
METHOD BindArray(aCells,nCols) CLASS TDataSource
   LOCAL nc := Int(nCols), nr := 0, n := Len(aCells), i := 0
   LOCAL cData := HB_CStr(""), cPart := HB_CStr(""), cItem := ""
   IF nc<1 .OR. nc>128
      ::cLastError := "Invalid array column count"
      RETURN .F.
   ENDIF
   nr := Int(n/nc)
   IF nr*nc!=n .OR. nr>10000 .OR. (nr+1)*nc>200000
      ::cLastError := "Array shape or snapshot limit"
      RETURN .F.
   ENDIF
   FOR i:=1 TO nc
      cItem := "FIELD"+AllTrim(HB_CStr(Str(i,10)))
      cData := cData+HrSnapPack(HB_CStr(cItem),.F.)
   NEXT
   FOR i:=1 TO n
      cItem := ""+aCells[i]
      cPart := cPart+HrSnapPack(HB_CStr(cItem),.F.)
      IF Len(cData)+Len(cPart)>8388588
         ::cLastError := "Array snapshot byte limit"
         RETURN .F.
      ENDIF
      IF Len(cPart)>=4096
         cData := cData+cPart
         cPart := ""
      ENDIF
   NEXT
RETURN ::BindSnapshot(HB_CStr(Str(nr,10))+HB_CStr(Str(nc,10))+cData+cPart,1)

#ifndef HR_DBF_ONLY
METHOD BindADO(oConnection,cSQL,nMaxRows) CLASS TDataSource
   LOCAL cWire := HB_CStr("")
   IF nMaxRows < 1 .OR. nMaxRows > 10000
      ::cLastError := "Invalid ADO snapshot row limit"
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF ::lSyncBusy .OR. Int(::nSyncForm)>0
      ::cLastError := "Detach DBF form before changing source type"
      RETURN .F.
   ENDIF
#endif
   cWire := oConnection:SnapshotQuery(HB_CStr(cSQL),Int(nMaxRows))
   IF Len(cWire)==0
      ::cLastError := "ADO query, conversion or snapshot limit failed"
      RETURN .F.
   ENDIF
RETURN ::BindSnapshot(cWire,2)
#endif

// Validate new snapshot before replacing the existing source.
METHOD BindSnapshot(cWire,nKind) CLASS TDataSource
   LOCAL c := HB_CStr(cWire), cIndex := HB_CStr("")
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF ::lVirtualViews
      ::cLastError := "Detach virtual DBF views before binding snapshot"
      RETURN .F.
   ENDIF
#endif
   IF nKind!=1 .AND. nKind!=2
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF ::lSyncBusy .OR. Int(::nSyncForm)>0
      ::cLastError := "Detach DBF form before changing source type"
      RETURN .F.
   ENDIF
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
   cIndex := HrSnapIndex(c)
   IF Len(cIndex)==0
      ::cLastError := "Invalid or oversized snapshot"
      RETURN .F.
   ENDIF
   ::nSnapshotRows := Int(Val(SubStr(c,1,10)))
   ::nSnapshotCols := Int(Val(SubStr(c,11,10)))
   ::cSnapshot := c
   ::cSnapshotIndex := cIndex
   ::nSnapshotPos := 0
   IF Int(::nSnapshotRows)>0
      ::nSnapshotPos := 1
   ENDIF
   ::nSnapshotKind := nKind
#ifdef HR_DBF_DATASOURCE_PAGING
   ::nViewPage := 0
#endif
   ::oDatabase := NIL
   ::lBound := .T.
   ::cLastError := ""
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::RefreshViews()
#else
RETURN .T.
#endif

METHOD SnapshotMove(nPos) CLASS TDataSource
   LOCAL n := Int(nPos)
   IF !::IsSnapshot()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
   IF n<0
      n := 0
   ENDIF
   IF n>Int(::nSnapshotRows)+1
      n := Int(::nSnapshotRows)+1
   ENDIF
   IF Int(::nSnapshotRows)==0
      n := 0
   ENDIF
   ::nSnapshotPos := n
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::SyncViews()
#else
RETURN .T.
#endif

METHOD SnapshotField(nRow,nField) CLASS TDataSource
   LOCAL nCell := 0, xResult := NIL
   IF nRow<1 .OR. nRow>Int(::nSnapshotRows) .OR. nField<1 .OR. nField>Int(::nSnapshotCols)
      RETURN NIL
   ENDIF
   nCell := Int(nRow)*Int(::nSnapshotCols)+Int(nField)
   IF HrSnapNull(HB_CStr(::cSnapshot),HB_CStr(::cSnapshotIndex),nCell)
      RETURN NIL
   ENDIF
   xResult := HrSnapValue(HB_CStr(::cSnapshot),HB_CStr(::cSnapshotIndex),nCell)
RETURN xResult

#ifdef HR_DBF_DATASOURCE_VIEWS
METHOD RefreshSnapshotViews() CLASS TDataSource
   IF ::lSyncBusy
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   ::CancelCellEdit()
#endif
   IF Int(::nSyncBrowse)==0 .AND. Int(::nSyncGrid)==0
      RETURN .T.
   ENDIF
   IF !::CheckActive()
      RETURN .F.
   ENDIF
   ::lSyncBusy := .T.
   IF Int(::nSyncBrowse)>0
      ::cBrowseMap := HrSnapBrowseLoad(Int(::nSyncBrowse),HB_CStr(::cSnapshot),HB_CStr(::cSnapshotIndex),Int(::nSnapshotRows),Int(::nSnapshotCols))
   ENDIF
   IF Int(::nSyncGrid)>0
      ::cGridMap := HrSnapBrowseLoad(Int(::nSyncGrid),HB_CStr(::cSnapshot),HB_CStr(::cSnapshotIndex),Int(::nSnapshotRows),Int(::nSnapshotCols))
   ENDIF
   ::lSyncBusy := .F.
   IF (Int(::nSyncBrowse)>0 .AND. Len(HB_CStr(::cBrowseMap))!=Int(::nSnapshotRows)*11+1) .OR. (Int(::nSyncGrid)>0 .AND. Len(HB_CStr(::cGridMap))!=Int(::nSnapshotRows)*11+1)
      ::cBrowseMap := ""
      ::cGridMap := ""
      ::cLastError := "Snapshot view load failed; refresh or detach"
      RETURN .F.
   ENDIF
   ::nViewRecordCount := ::RecCount()
RETURN ::SyncViews()

METHOD LoadSnapshotView(hView) CLASS TDataSource
   LOCAL cMap := HB_CStr("")
   IF !::IsSnapshot()
      RETURN -1
   ENDIF
   cMap := HrSnapBrowseLoad(Int(hView),HB_CStr(::cSnapshot),HB_CStr(::cSnapshotIndex),Int(::nSnapshotRows),Int(::nSnapshotCols))
   IF Len(cMap)==0
      RETURN -1
   ENDIF
RETURN Int((Len(cMap)-1)/11)
#endif
#endif

#ifdef HR_DBF_DATASOURCE_VIEWS
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
#ifdef HR_DBF_DATASOURCE_DBLCLICK
// B14D6: clicking a report-view subitem need not select its row unless
// LVS_EX_FULLROWSELECT is enabled. The validated hit is authoritative for
// choosing the row, but not for bypassing the existing DBF edit guards.
METHOD OnViewDblClick(hView) CLASS TDataSource
   LOCAL nRow := Int(HrGuiBrowseDblRow(Int(hView)))
   LOCAL nCol := Int(HrGuiBrowseDblCol(Int(hView)))
   LOCAL nSelected := -1, nRows := 0, nRec := 0
   LOCAL cMap := HB_CStr("")
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 DBL_ENTER", nRow, nCol
   ? "TRACE B14D6 DBL_STATE", Int(hView), Int(::nSyncBrowse), Int(::nSyncGrid), ::lSyncBusy, Int(::nCellView)
#endif
   IF ::lSyncBusy .OR. Int(::nCellView) > 0 .OR. nRow < 0 .OR. nCol < 0
      RETURN 0
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIRTUAL
   IF ::lVirtualViews
#ifdef HR_DBF_DATASOURCE_VIRTUAL_EDIT
      IF !::CheckActive() .OR. !::CanNavigate()
         RETURN 0
      ENDIF
      IF !::VirtualEditHitValid(Int(hView), nRow, nCol)
         RETURN 0
      ENDIF
      nSelected := Int(HrGuiBrowseGetSelected(Int(hView)))
      IF HrGuiError() != 0
         RETURN 0
      ENDIF
      IF nSelected != nRow
         IF !HrGuiBrowseSelect(Int(hView), nRow) .OR. HrGuiError()!=0
            ::cLastError := "Cannot select clicked virtual row"
            RETURN 0
         ENDIF
      ENDIF
      IF !::AcceptVirtualSelection(Int(hView))
         RETURN 0
      ENDIF
      IF Int(::oDatabase:KeyNo()) != nRow+1 .OR. !::SyncVirtualViews()
         ::cLastError := "Clicked virtual row changed during navigation"
         RETURN 0
      ENDIF
      ::PromptViewCell(Int(hView), nRow, nCol)
#endif
      RETURN 0
   ENDIF
#endif
   IF Int(hView) == Int(::nSyncBrowse)
      cMap := HB_CStr(::cBrowseMap)
   ELSEIF Int(hView) == Int(::nSyncGrid)
      cMap := HB_CStr(::cGridMap)
   ELSE
      RETURN 0
   ENDIF
   IF !::CheckActive() .OR. !::CanNavigate()
#ifdef HR_DBF_B14D6_TRACE
      ? "TRACE B14D6 NAV_REJECTED", ::cLastError
#endif
      RETURN 0
   ENDIF
   IF Len(cMap) == 0 .OR. Int(::RecCount()) != Int(::nViewRecordCount)
      ::cLastError := "Refresh stale view map"
      RETURN 0
   ENDIF
   HrGuiError()
   nRows := Int(HrGuiBrowseRowCount(Int(hView)))
   IF HrGuiError() != 0 .OR. nRows != Int((Len(cMap)-1)/11) .OR. nRow >= nRows
      ::cLastError := "Invalid view rows"
      RETURN 0
   ENDIF
   IF nCol >= Int(UI_BrowseColCount(Int(hView))) .OR. HrGuiError() != 0
      ::cLastError := "Invalid view column"
      RETURN 0
   ENDIF
   nRec := Int(HrDbBrowseMapRec(cMap, nRow))
   IF nRec <= 0
      ::cLastError := "Invalid mapped record"
      RETURN 0
   ENDIF
   nSelected := Int(HrGuiBrowseGetSelected(Int(hView)))
   IF HrGuiError() != 0
      ::cLastError := "Invalid view selection"
      RETURN 0
   ENDIF
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 HIT_SELECTION", nRow, nSelected, nRec
#endif
   // Do not depend on the ListView's single-click selection behavior.
   // Use the existing selection operation, which clears old row state.
   IF nSelected != nRow
      IF !HrGuiBrowseSelect(Int(hView), nRow)
         ::cLastError := "Cannot select clicked row"
         RETURN 0
      ENDIF
      IF HrGuiError() != 0
         ::cLastError := "Cannot select clicked row"
         RETURN 0
      ENDIF
   ENDIF
   // Reuse the same physical-map navigation and stale/dirty policy as
   // OnChange. The editor validates the displayed contents again.
   IF !::AcceptViewSelection(Int(hView), cMap)
#ifdef HR_DBF_B14D6_TRACE
      ? "TRACE B14D6 SELECTION_REJECTED", ::cLastError
#endif
      RETURN 0
   ENDIF
   IF Int(::RecNo()) != nRec .OR. Int(HrGuiBrowseGetSelected(Int(hView))) != nRow
      ::cLastError := "Clicked row changed during navigation"
      RETURN 0
   ENDIF
#ifdef HR_DBF_B14D6_TRACE
   ? "TRACE B14D6 SELECTION_OK"
#endif
   ::PromptViewCell(Int(hView), nRow, nCol)
RETURN 0
#endif
#endif
#endif

#ifdef HR_DBF_DATASOURCE_VIRTUAL
METHOD VirtualCompatible(hView) CLASS TDataSource
   LOCAL lVirtual := .F.
   HrGuiError()
   lVirtual := HrGuiVirtualMode(Int(hView))==.T.
   IF HrGuiError()!=0
      ::cLastError := "Invalid Browse/Grid handle"
      RETURN .F.
   ENDIF
   IF Int(::nSyncBrowse)>0 .OR. Int(::nSyncGrid)>0
      IF lVirtual!=::lVirtualViews
         ::cLastError := "Cannot mix paged and virtual views on one source"
         RETURN .F.
      ENDIF
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF lVirtual .AND. ::IsSnapshot()
      ::cLastError := "Virtual views require a DBF source"
      RETURN .F.
   ENDIF
#endif
RETURN .T.

METHOD RefreshVirtualViews() CLASS TDataSource
   LOCAL nCount := 0, lOk := .T.
   IF ::lSyncBusy .OR. !::CheckActive()
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   ::CancelCellEdit()
#endif
   nCount := Int(::oDatabase:KeyCount())
   IF nCount<0 .OR. nCount>100000000
      ::cLastError := "Virtual count exceeds Win32 capacity"
      RETURN .F.
   ENDIF
   ::lSyncBusy := .T.
   ::nVirtualRows := nCount
   ::nViewRecordCount := ::RecCount()
   ::cBrowseMap := ""
   ::cGridMap := ""
   ::nViewPage := 0
   IF Int(::nSyncBrowse)>0
      IF UI_BrowseColCount(Int(::nSyncBrowse))<1 .OR. UI_BrowseColCount(Int(::nSyncBrowse))>::FieldCount()
         lOk := .F.
      ELSEIF HrGuiVirtualCount(Int(::nSyncBrowse),nCount)==.T.
         ::cBrowseMap := "|"
      ELSE
         lOk := .F.
      ENDIF
   ENDIF
   IF Int(::nSyncGrid)>0
      IF UI_BrowseColCount(Int(::nSyncGrid))<1 .OR. UI_BrowseColCount(Int(::nSyncGrid))>::FieldCount()
         lOk := .F.
      ELSEIF HrGuiVirtualCount(Int(::nSyncGrid),nCount)==.T.
         ::cGridMap := "|"
      ELSE
         lOk := .F.
      ENDIF
   ENDIF
   IF !lOk
      ::nVirtualRows := 0
      ::cBrowseMap := ""
      ::cGridMap := ""
      IF Int(::nSyncBrowse)>0
         HrGuiVirtualCount(Int(::nSyncBrowse),0)
      ENDIF
      IF Int(::nSyncGrid)>0
         HrGuiVirtualCount(Int(::nSyncGrid),0)
      ENDIF
      ::cLastError := "Virtual view setup failed"
   ENDIF
   ::lSyncBusy := .F.
   IF !lOk
      RETURN .F.
   ENDIF
RETURN ::SyncVirtualViews()

METHOD SyncVirtualViews() CLASS TDataSource
   LOCAL nRow := -1, lOk := .T.
   IF ::lSyncBusy .OR. !::CheckActive()
      RETURN .F.
   ENDIF
   IF ::RecCount()!=Int(::nViewRecordCount)
      ::cLastError := "Refresh stale virtual views"
      RETURN .F.
   ENDIF
   IF !::Eof() .AND. !::Bof()
      nRow := Int(::oDatabase:KeyNo())-1
   ENDIF
   IF nRow>=Int(::nVirtualRows)
      nRow := -1
   ENDIF
   ::lSyncBusy := .T.
   IF Int(::nSyncBrowse)>0
      IF Len(HB_CStr(::cBrowseMap))==0 .OR. HrGuiBrowseRowCount(Int(::nSyncBrowse))!=Int(::nVirtualRows)
         lOk := .F.
      ELSEIF HrGuiBrowseGetSelected(Int(::nSyncBrowse))!=nRow
         IF HrGuiBrowseSelect(Int(::nSyncBrowse),nRow)!=.T.
            lOk := .F.
         ENDIF
      ENDIF
   ENDIF
   IF Int(::nSyncGrid)>0
      IF Len(HB_CStr(::cGridMap))==0 .OR. HrGuiBrowseRowCount(Int(::nSyncGrid))!=Int(::nVirtualRows)
         lOk := .F.
      ELSEIF HrGuiBrowseGetSelected(Int(::nSyncGrid))!=nRow
         IF HrGuiBrowseSelect(Int(::nSyncGrid),nRow)!=.T.
            lOk := .F.
         ENDIF
      ENDIF
   ENDIF
   ::lSyncBusy := .F.
   IF !lOk
      ::cBrowseMap := ""
      ::cGridMap := ""
      ::cLastError := "Virtual selection synchronization failed"
   ENDIF
RETURN lOk

METHOD AcceptVirtualSelection(hView) CLASS TDataSource
   LOCAL nRow := -1, cError := HB_CStr("")
   IF ::lSyncBusy .OR. !::CheckActive()
      RETURN .F.
   ENDIF
   IF hView<=0 .OR. (hView!=Int(::nSyncBrowse) .AND. hView!=Int(::nSyncGrid))
      RETURN .F.
   ENDIF
   IF HrGuiBrowseRowCount(Int(hView))!=Int(::nVirtualRows) .OR. ::RecCount()!=Int(::nViewRecordCount)
      ::cLastError := "Refresh stale virtual views"
      RETURN .F.
   ENDIF
   nRow := Int(HrGuiBrowseGetSelected(Int(hView)))
   IF nRow<0 .OR. nRow>=Int(::nVirtualRows)
      RETURN .F.
   ENDIF
   IF !::CanNavigate()
      cError := HB_CStr(::cLastError)
      ::SyncVirtualViews()
      ::cLastError := cError
      RETURN .F.
   ENDIF
   IF !::Eof() .AND. !::Bof() .AND. Int(::oDatabase:KeyNo())==nRow+1
      RETURN .T.
   ENDIF
   IF !::oDatabase:KeyGoTo(nRow+1)
      ::SyncVirtualViews()
      ::cLastError := "Visible ordinal changed; refresh virtual views"
      RETURN .F.
   ENDIF
RETURN ::AfterMove(.F.)

#ifdef HR_DBF_DATASOURCE_VIRTUAL_CRUD
// Record CRUD deliberately reuses the source's standard edit paths. The
// caller only identifies its bound view, never a physical record number.
// Fail closed when the displayed selection and positioned DBF disagree.
METHOD VirtualRecordReady(hView,lPosition) CLASS TDataSource
   LOCAL nRow := -1, nCount := 0, nSelected := -1
   IF !::lVirtualViews .OR. hView<=0
      ::cLastError := "Record CRUD requires a bound virtual view"
      RETURN .F.
   ENDIF
   IF Int(hView)!=Int(::nSyncBrowse) .AND. Int(hView)!=Int(::nSyncGrid)
      ::cLastError := "View is not bound to this data source"
      RETURN .F.
   ENDIF
#ifdef HR_DBF_DATASOURCE_CELL_EDIT
   IF Int(::nCellView)>0
      ::cLastError := "Finish or cancel the cell edit before record CRUD"
      RETURN .F.
   ENDIF
#endif
   IF !::CheckWritable()
      RETURN .F.
   ENDIF
   nCount := Int(::oDatabase:KeyCount())
   IF Int(::RecCount())!=Int(::nViewRecordCount) .OR. nCount!=Int(::nVirtualRows)
      ::cLastError := "Refresh stale virtual views"
      RETURN .F.
   ENDIF
   IF (Int(::nSyncBrowse)>0 .AND. Len(HB_CStr(::cBrowseMap))==0) .OR. (Int(::nSyncGrid)>0 .AND. Len(HB_CStr(::cGridMap))==0)
      ::cLastError := "Refresh stale virtual views"
      RETURN .F.
   ENDIF
   HrGuiError()
   IF HrGuiVirtualMode(Int(hView))!=.T. .OR. HrGuiBrowseRowCount(Int(hView))!=nCount .OR. HrGuiError()!=0
      ::cLastError := "Invalid or stale virtual view"
      RETURN .F.
   ENDIF
   IF lPosition
      IF !::CheckWritableRecord()
         RETURN .F.
      ENDIF
      nRow := Int(::oDatabase:KeyNo())-1
      nSelected := Int(HrGuiBrowseGetSelected(Int(hView)))
      IF HrGuiError()!=0 .OR. nRow<0 .OR. nRow>=nCount .OR. nSelected!=nRow
         ::cLastError := "Select and synchronize the positioned record first"
         RETURN .F.
      ENDIF
   ENDIF
RETURN .T.

METHOD AppendViewRecord(hView) CLASS TDataSource
   IF !::VirtualRecordReady(Int(hView),.F.)
      RETURN .F.
   ENDIF
   // Append, CanNavigate (including dirty-form guard), and AfterMove are
   // already implemented on the source. A blank record is immediate.
RETURN ::Append()

METHOD SaveViewRecord(hView) CLASS TDataSource
   IF !::VirtualRecordReady(Int(hView),.T.)
      RETURN -1
   ENDIF
   // SaveControls stages and validates the entire bound form; it must
   // be allowed to run when that form is dirty. Its stamp rejects the
   // wrong record or changed contents before writing.
RETURN ::SaveControls()

METHOD DeleteViewRecord(hView) CLASS TDataSource
   IF !::VirtualRecordReady(Int(hView),.T.)
      RETURN .F.
   ENDIF
   IF ::oDatabase:Deleted()
      ::cLastError := "Record is already deleted"
      RETURN .F.
   ENDIF
RETURN ::Delete()

METHOD RecallViewRecord(hView) CLASS TDataSource
   IF !::VirtualRecordReady(Int(hView),.T.)
      RETURN .F.
   ENDIF
   IF !::oDatabase:Deleted()
      ::cLastError := "Record is not deleted"
      RETURN .F.
   ENDIF
RETURN ::Recall()
#endif

METHOD OnVirtualCell(hView) CLASS TDataSource
   LOCAL nRow := 0, nCol := 0, nPrevious := 0, cText := HB_CStr("")
   IF !::lVirtualViews .OR. !::IsActive()
      RETURN 0
   ENDIF
   IF hView<=0 .OR. (hView!=Int(::nSyncBrowse) .AND. hView!=Int(::nSyncGrid))
      RETURN 0
   ENDIF
   IF ::RecCount()!=Int(::nViewRecordCount)
      RETURN 0
   ENDIF
   nRow := Int(HrGuiVirtualRow(Int(hView)))
   nCol := Int(HrGuiVirtualCol(Int(hView)))
   IF nRow<0 .OR. nRow>=Int(::nVirtualRows) .OR. nCol<0 .OR. nCol>=::FieldCount()
      RETURN 0
   ENDIF
   nPrevious := Int(::oDatabase:EnterArea())
   cText := HrDbVirtualCell(nPrevious,nRow,nCol)
   HrGuiVirtualText(Int(hView),cText)
RETURN 0
#endif

#ifdef HR_DBF_DATASOURCE_VIRTUAL_QUERY
// One route for both the visible ordinal and the physical DBF cursor. Do
// not install an independent GUI filter, cache or sorting index.
METHOD QueryReady() CLASS TDataSource
   IF !::CheckActive()
      RETURN .F.
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      ::cLastError := "Indexed query requires a DBF source"
      RETURN .F.
   ENDIF
#endif
#ifdef HR_DBF_DATASOURCE_SYNC
   IF !::CanNavigate()
      RETURN .F.
   ENDIF
#endif
RETURN .T.

METHOD QueryAfterMove(lReload) CLASS TDataSource
#ifdef HR_DBF_DATASOURCE_SYNC
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN ::AfterMove(lReload)
#else
RETURN ::RefreshControls()
#endif
#else
RETURN .T.
#endif

METHOD SetOrder(nOrder) CLASS TDataSource
   IF !::QueryReady()
      RETURN .F.
   ENDIF
   IF ValType(nOrder)!="N"
      ::cLastError := "Order must be an integer"
      RETURN .F.
   ENDIF
   IF Int(nOrder)!=nOrder .OR. Int(nOrder)<0 .OR. Int(nOrder)>::oDatabase:OrderCount()
      ::cLastError := "Order is not available"
      RETURN .F.
   ENDIF
   ::oDatabase:SetOrder(Int(nOrder))
   IF Int(::oDatabase:OrderNumber())!=Int(nOrder)
      ::cLastError := "Native order selection failed"
      RETURN .F.
   ENDIF
   ::oDatabase:GoTop()
RETURN ::QueryAfterMove(.T.)

METHOD Search(xKey) CLASS TDataSource
   LOCAL lFound := .F., xScalar := NIL
   IF !::QueryReady()
      RETURN .F.
   ENDIF
   IF Int(::oDatabase:OrderNumber())<=0
      ::cLastError := "Search requires an active index"
      RETURN .F.
   ENDIF
   xScalar := xKey
   IF ValType(xScalar)!="C" .OR. HB_CStr(::oDatabase:OrderInfo(DBOI_KEYTYPE))!="C"
      ::cLastError := "Quick search requires a character index and text key"
      RETURN .F.
   ENDIF
   IF Len(HB_CStr(xScalar))==0 .OR. Len(HB_CStr(xScalar))>Int(::oDatabase:OrderInfo(DBOI_KEYSIZE))
      ::cLastError := "Empty or oversized index search key"
      RETURN .F.
   ENDIF
   lFound := ::oDatabase:Seek(HB_CStr(xScalar))
   // Native Seek positions at EOF on a miss: synchronize both views, so
   // no stale selection can be mistaken for a record available to edit.
   IF !::QueryAfterMove(.F.)
      RETURN .F.
   ENDIF
   IF !lFound
      ::cLastError := "Search key not found in visible order"
      RETURN .F.
   ENDIF
RETURN .T.

METHOD FilterBy(nField,cOperator,xValue) CLASS TDataSource
   LOCAL xScalar := NIL, lApplied := .F.
   IF !::QueryReady()
      RETURN .F.
   ENDIF
   IF ValType(nField)!="N" .OR. ValType(cOperator)!="C"
      ::cLastError := "Expected field number and comparison operator"
      RETURN .F.
   ENDIF
   IF Int(nField)!=nField
      ::cLastError := "Expected integer filter field number"
      RETURN .F.
   ENDIF
   xScalar := xValue
   IF ValType(xScalar)=="C"
      lApplied := ::oDatabase:FilterBy(Int(nField),HB_CStr(cOperator),HB_CStr(xScalar))
   ELSEIF ValType(xScalar)=="N"
      lApplied := ::oDatabase:FilterBy(Int(nField),HB_CStr(cOperator),xScalar)
   ELSEIF ValType(xScalar)=="L"
      IF xScalar==.T.
         lApplied := ::oDatabase:FilterBy(Int(nField),HB_CStr(cOperator),.T.)
      ELSE
         lApplied := ::oDatabase:FilterBy(Int(nField),HB_CStr(cOperator),.F.)
      ENDIF
   ELSE
      ::cLastError := "Only C, L and N filters are supported"
      RETURN .F.
   ENDIF
   IF !lApplied
      ::cLastError := HB_CStr(::oDatabase:LastError())
      RETURN .F.
   ENDIF
RETURN ::QueryAfterMove(.T.)

METHOD ClearFilter() CLASS TDataSource
   IF !::QueryReady()
      RETURN .F.
   ENDIF
   IF !::oDatabase:ClearFilter()
      ::cLastError := HB_CStr(::oDatabase:LastError())
      RETURN .F.
   ENDIF
RETURN ::QueryAfterMove(.T.)

METHOD FilterText() CLASS TDataSource
   IF !::IsActive()
      RETURN ""
   ENDIF
#ifdef HR_DATASOURCE_UNIVERSAL
   IF ::IsSnapshot()
      RETURN ""
   ENDIF
#endif
RETURN HB_CStr(::oDatabase:FilterText())
#endif
