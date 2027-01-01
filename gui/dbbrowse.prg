// Read-only DBF -> native Browse/DBGrid adapter (shared native kind 6).
// Existing columns in field order. Coordinates in the GUI are zero-based.
// Returns visible row count or -1. Preflight failures leave old rows alone;
// failures after clearing attempt to clear all partial rows.
// Restores the target table's RecNo/BOF/EOF, not Found() or related cursors.
#ifdef HR_DBF_DATASOURCE_VIEWS
#ifdef HR_DBF_DATASOURCE_PAGING
// nFirst is a 1-based visible ordinal; zero preserves the legacy bulk loader.
FUNCTION HrDbBrowseLoadRange(h, nFirst, nLimit)
#else
FUNCTION HrDbBrowseLoadCore(h)
#endif
#else
FUNCTION HrDbBrowseLoad(h)
#endif
   LOCAL nc, old, row := 0, col := 0, v, result := 0
   LOCAL lOldBof := .F., lOldEof := .F.
#ifdef HR_DBF_DATASOURCE_VIEWS
   LOCAL cMap := HB_CStr("|"), cPart := HB_CStr("")
#endif
   // HrGuiError is a consumptive latch; isolate this operation.
   HrGuiError()
   IF !Used()
#ifdef HR_DBF_DATASOURCE_VIEWS
      RETURN ""
#else
      RETURN -1
#endif
   ENDIF
   nc := UI_BrowseColCount(h)
   IF HrGuiError() != 0
#ifdef HR_DBF_DATASOURCE_VIEWS
      RETURN ""
#else
      RETURN -1
#endif
   ENDIF
   IF nc == NIL
#ifdef HR_DBF_DATASOURCE_VIEWS
      RETURN ""
#else
      RETURN -1
#endif
   ENDIF
   IF nc < 1 .OR. nc > FCount()
#ifdef HR_DBF_DATASOURCE_VIEWS
      RETURN ""
#else
      RETURN -1
#endif
   ENDIF
   old := RecNo()
   lOldBof := Bof()
   lOldEof := Eof()
   HrGuiBrowseUpdate(h, .T.)
   IF HrGuiError() != 0
#ifdef HR_DBF_DATASOURCE_VIEWS
      RETURN ""
#else
      RETURN -1
#endif
   ENDIF
   HrGuiBrowseClear(h)
   IF HrGuiError() != 0
      HrGuiBrowseUpdate(h, .F.)
#ifdef HR_DBF_DATASOURCE_VIEWS
      RETURN ""
#else
      RETURN -1
#endif
   ENDIF
#ifdef HR_DBF_DATASOURCE_PAGING
   IF nFirst > 0
      // Empty visible set is legal and leaves a zero-row GUI.
      IF nLimit > 0
         IF !OrdKeyGoto(Int(nFirst))
            result := -1
         ENDIF
      ELSE
         dbGoTop()
      ENDIF
   ELSE
      dbGoTop()
   ENDIF
   DO WHILE !Eof() .AND. result >= 0
      IF nFirst > 0 .AND. row >= nLimit
         EXIT
      ENDIF
#else
   dbGoTop()
   DO WHILE !Eof()
#endif
      IF row >= 10000
         result := -1
         EXIT
      ENDIF
      col := 0
      DO WHILE col < nc
         v := FieldGet(col + 1)
         IF ValType(v) == "C"
            UI_BrowseSetCell(h, row, col, v)
         ELSEIF ValType(v) == "L"
            IF v
               UI_BrowseSetCell(h, row, col, "Si")
            ELSE
               UI_BrowseSetCell(h, row, col, "No")
            ENDIF
         ELSEIF ValType(v) == "D" .OR. ValType(v) == "N"
            IF FieldType(col + 1) == "B"
               result := -1
               EXIT
            ENDIF
            UI_BrowseSetCell(h, row, col, HrDbDisplay(v))
         ELSE
            result := -1
            EXIT
         ENDIF
         IF HrGuiError() != 0
            result := -1
            EXIT
         ENDIF
         col := col + 1
      ENDDO
      IF result < 0
         EXIT
      ENDIF
#ifdef HR_DBF_DATASOURCE_VIEWS
      cPart := cPart + HB_CStr(Str(Int(RecNo()), 10)) + "|"
      IF Len(cPart) >= 1408
         cMap := cMap + cPart
         cPart := ""
      ENDIF
#endif
      row := row + 1
      dbSkip()
   ENDDO
   // dbGoto(LastRec()+1) sets BOTH flags in the native engine, so
   // re-establish boundary states through navigation when only one is set.
   IF lOldBof .AND. !lOldEof
      dbGoTop()
      dbSkip(-1)
   ELSEIF lOldEof .AND. !lOldBof
      dbGoBottom()
      dbSkip()
   ELSE
      dbGoto(Int(old))
   ENDIF
   IF RecNo() != old .OR. Bof() != lOldBof .OR. Eof() != lOldEof
      result := -1
   ENDIF
   IF result < 0
      HrGuiBrowseClear(h)
   ENDIF
   HrGuiBrowseUpdate(h, .F.)
   IF HrGuiError() != 0
      result := -1
   ENDIF
   UI_BrowseRefresh(h)
   IF HrGuiError() != 0
      result := -1
   ENDIF
   IF result < 0
      HrGuiBrowseClear(h)
#ifdef HR_DBF_DATASOURCE_VIEWS
      RETURN ""
#else
      RETURN -1
#endif
   ENDIF
#ifdef HR_DBF_DATASOURCE_VIEWS
RETURN cMap + cPart
#else
RETURN row
#endif

#ifdef HR_DBF_DATASOURCE_VIEWS
#ifdef HR_DBF_DATASOURCE_PAGING
FUNCTION HrDbBrowseLoadCore(h)
RETURN HrDbBrowseLoadRange(h, 0, 0)

// Explicit page route. Never traverse or materialize the complete row set.
FUNCTION HrDbBrowsePageBound(h, nPrevious, nFirst, nLimit)
   LOCAL cMap := HB_CStr("")
   IF nPrevious > 0
      IF nFirst > 0 .AND. nLimit >= 0 .AND. nLimit <= 1000
         cMap := HrDbBrowseLoadRange(h, Int(nFirst), Int(nLimit))
      ENDIF
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN cMap
#endif
// "|" is a successful empty view; "" is a failed load.
// A row maps to its exact physical RecNo, not its order position.
FUNCTION HrDbBrowseLoad(h)
   LOCAL cMap := HB_CStr(HrDbBrowseLoadCore(h))
   IF Len(cMap) == 0
      RETURN -1
   ENDIF
RETURN Int((Len(cMap)-1)/11)

FUNCTION HrDbBrowseMapBound(h, nPrevious)
   LOCAL cMap := HB_CStr("")
   IF nPrevious > 0
      cMap := HrDbBrowseLoadCore(h)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN cMap

FUNCTION HrDbBrowseMapRow(cMap, nRec)
   LOCAL nPos := 0, cKey := HB_CStr("")
   IF nRec < 1 .OR. Len(HB_CStr(cMap)) < 12
      RETURN -1
   ENDIF
   cKey := "|" + HB_CStr(Str(Int(nRec),10)) + "|"
   nPos := At(cKey, HB_CStr(cMap))
   IF nPos <= 0
      RETURN -1
   ENDIF
RETURN Int((nPos-1)/11)

FUNCTION HrDbBrowseMapRec(cMap, nRow)
   LOCAL cText := HB_CStr("")
   IF Len(HB_CStr(cMap)) == 0 .OR. nRow < 0 .OR. nRow >= Int((Len(HB_CStr(cMap))-1)/11)
      RETURN 0
   ENDIF
   cText := SubStr(HB_CStr(cMap), 2+Int(nRow)*11, 10)
RETURN Int(Val(cText))

FUNCTION HrDbBrowseSyncSelection(h, cMap, nRec)
   LOCAL nRow := -1, nRows := -1, nSelected := -2
   IF Len(HB_CStr(cMap)) == 0
      RETURN .F.
   ENDIF
   HrGuiError()
   nRows := HrGuiBrowseRowCount(h)
   IF HrGuiError() != 0 .OR. nRows != Int((Len(HB_CStr(cMap))-1)/11)
      RETURN .F.
   ENDIF
   nRow := HrDbBrowseMapRow(cMap, nRec)
   nSelected := HrGuiBrowseGetSelected(h)
   IF HrGuiError() != 0
      RETURN .F.
   ENDIF
   // Avoid spurious native notifications, especially empty list views.
   IF nSelected != nRow
      HrGuiBrowseSelect(h, Int(nRow))
      IF HrGuiError() != 0
         RETURN .F.
      ENDIF
   ENDIF
RETURN .T.
#endif



// Shared class adapter. EnterArea() already selects the intended DBF;
// nPrevious is the caller's saved area, including a possibly unused area.
FUNCTION HrDbBrowseLoadBound(h, nPrevious)
   LOCAL nRows := -1
   IF nPrevious > 0
      nRows := HrDbBrowseLoad(h)
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN nRows

#ifdef HR_DBF_DATASOURCE_VIRTUAL
// Read only one requested cell. The RDD supplies the ordinal mapping.
// Restore the table's cursor and caller work area, including boundaries.
// No UI access in this function; also used in the Linux DBF gate.
FUNCTION HrDbVirtualCell(nPrevious,nRow,nCol)
   LOCAL nOld := 0, lOldBof := .F., lOldEof := .F.
   LOCAL cText := HB_CStr(""), v := NIL
   IF nPrevious<=0
      RETURN ""
   ENDIF
   IF !Used() .OR. nRow<0 .OR. nCol<0 .OR. nCol>=FCount()
      dbSelectArea(Int(nPrevious))
      RETURN ""
   ENDIF
   nOld := Int(RecNo())
   lOldBof := Bof()
   lOldEof := Eof()
   IF OrdKeyGoto(Int(nRow)+1) .AND. !Eof() .AND. !Bof()
      v := FieldGet(Int(nCol)+1)
      IF ValType(v)=="C" .OR. ValType(v)=="M"
         cText := HB_CStr(v)
      ELSEIF ValType(v)=="L"
         cText := "No"
         IF v
            cText := "Si"
         ENDIF
      ELSEIF ValType(v)=="N" .OR. ValType(v)=="D"
         IF FieldType(Int(nCol)+1)!="B"
            cText := HrDbDisplay(v)
         ENDIF
      ENDIF
   ENDIF
   IF lOldBof .AND. !lOldEof
      dbGoTop()
      dbSkip(-1)
   ELSEIF lOldEof .AND. !lOldBof
      dbGoBottom()
      dbSkip()
   ELSE
      dbGoto(Int(nOld))
   ENDIF
   IF RecNo()!=nOld .OR. Bof()!=lOldBof .OR. Eof()!=lOldEof
      cText := ""
   ENDIF
   dbSelectArea(Int(nPrevious))
RETURN cText
#endif
