// V0004: explicit binding to the current DBF work area, C/L fields only.
// Form handles are numeric. No writes occur during Refresh or navigation.
FUNCTION HrDbRefresh(hForm)
   LOCAL h, mode, fld, value, n := 0
   h := HrGuiDbNext(hForm, 0)
   DO WHILE h != 0
      mode := HrGuiDbMode(h)
      fld := Int(HrGuiDbField(h))
      IF fld < 1 .OR. fld > FCount()
         RETURN -1
      ENDIF
      IF Eof()
         IF mode == 4
            UI_SetProp(h, "lChecked", .F.)
         ELSE
            UI_SetProp(h, "cText", "")
         ENDIF
      ELSE
         value := FieldGet(fld)
         IF mode == 4
            IF ValType(value) != "L"
               RETURN -1
            ENDIF
            UI_SetProp(h, "lChecked", value)
         ELSE
            IF ValType(value) != "C"
               RETURN -1
            ENDIF
            UI_SetProp(h, "cText", value)
         ENDIF
      ENDIF
      n := n + 1
      h := HrGuiDbNext(hForm, h)
   ENDDO
RETURN n

#ifdef HR_DBF_DATASOURCE_CONTROLS
// Preflight every live control registered to this form before changing any
// caption/value. Check schema even at EOF, where FieldGet is not meaningful.
FUNCTION HrDbCheckRefresh(hForm)
   LOCAL h, mode, fld, cType, value
   HrGuiError()
   IF !Used()
      RETURN .F.
   ENDIF
   h := HrGuiDbNext(hForm, 0)
   IF HrGuiError() != 0 .OR. h == NIL
      RETURN .F.
   ENDIF
   DO WHILE h != 0
      mode := HrGuiDbMode(h)
      fld := HrGuiDbField(h)
      IF HrGuiError() != 0 .OR. mode == NIL .OR. fld == NIL
         RETURN .F.
      ENDIF
      fld := Int(fld)
      IF fld < 1 .OR. fld > FCount()
         RETURN .F.
      ENDIF
      cType := FieldType(Int(fld))
      IF mode == 4
         IF cType != "L"
            RETURN .F.
         ENDIF
      ELSEIF mode == 1 .OR. mode == 2 .OR. mode == 3
         IF cType != "C"
            RETURN .F.
         ENDIF
      ELSE
         RETURN .F.
      ENDIF
      IF !Eof()
         value := FieldGet(Int(fld))
         IF ValType(value) != cType
            RETURN .F.
         ENDIF
      ENDIF
      h := HrGuiDbNext(hForm, h)
      IF HrGuiError() != 0 .OR. h == NIL
         RETURN .F.
      ENDIF
   ENDDO
RETURN .T.

// The source selects its own work area and supplies the prior area.
// Reuse the V4 display routine after successful preflight. Native GUI
// errors during the update itself are reported, not rolled back.
FUNCTION HrDbRefreshBound(hForm, nPrevious)
   LOCAL nResult := -1
   IF nPrevious > 0
      IF HrDbCheckRefresh(hForm)
         nResult := HrDbRefresh(hForm)
         IF HrGuiError() != 0
            nResult := -1
         ENDIF
      ENDIF
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN nResult

#ifdef HR_DBF_DATASOURCE_POST
// A length-delimited, exact snapshot of the current record and the live
// bindings. No GUI text is stored here: it may legitimately change.
// The engine's alias/area identity limit still applies to external replacement.
FUNCTION HrDbEditStamp(hForm)
   LOCAL cStamp := HB_CStr("")
   LOCAL h, mode, fld, v
   IF !HrDbCheckRefresh(hForm)
      RETURN ""
   ENDIF
   IF Bof() .OR. Eof() .OR. Deleted()
      RETURN ""
   ENDIF
   cStamp := HB_CStr(Alias()) + ":" + HB_CStr(Str(Select())) + ":" + HB_CStr(Str(RecNo())) + ":" + HB_CStr(Str(RecCount()))
   h := HrGuiDbNext(hForm, 0)
   DO WHILE h != 0
      mode := Int(HrGuiDbMode(h))
      fld := Int(HrGuiDbField(h))
      cStamp := cStamp + ":" + HB_CStr(Str(Int(h))) + ":" + HB_CStr(Str(Int(mode))) + ":" + HB_CStr(Str(Int(fld))) + ":" + HB_CStr(FieldName(Int(fld))) + ":" + HB_CStr(Str(FieldLen(Int(fld))))
      v := FieldGet(Int(fld))
      IF mode == 4
         IF v == .T.
            cStamp := cStamp + ":T"
         ELSE
            cStamp := cStamp + ":F"
         ENDIF
      ELSE
         cStamp := cStamp + ":" + HB_CStr(Str(Len(HB_CStr(v)))) + ":" + HB_CStr(v)
      ENDIF
      h := HrGuiDbNext(hForm, h)
   ENDDO
   IF HrGuiError() != 0
      RETURN ""
   ENDIF
RETURN cStamp

// Compare while the intended area is selected; always restore the caller.
FUNCTION HrDbStampMatches(hForm, nPrevious, cExpected)
   LOCAL lResult := .F.
   IF nPrevious > 0
      IF Len(HB_CStr(cExpected)) > 0
         lResult := HrDbEditStamp(hForm) == HB_CStr(cExpected)
      ENDIF
      dbSelectArea(Int(nPrevious))
   ENDIF
RETURN lResult


#endif

#ifdef HR_DBF_DATASOURCE_SYNC
// Compare writable controls with the positioned record. Ignore display-only
// labels and DBF character padding, but retain meaningful leading spaces.
FUNCTION HrDbControlsClean(hForm)
   LOCAL h, mode, fld, xValue, v
   IF !HrDbCheckRefresh(hForm)
      RETURN .F.
   ENDIF
   h := HrGuiDbNext(hForm, 0)
   DO WHILE h != 0
      mode := Int(HrGuiDbMode(h))
      fld := Int(HrGuiDbField(h))
      IF HrGuiError() != 0
         RETURN .F.
      ENDIF
      IF mode == 4
         xValue := UI_GetProp(h, "lChecked")
         IF HrGuiError() != 0 .OR. ValType(xValue) != "L"
            RETURN .F.
         ENDIF
         v := .F.
         IF !Eof()
            v := FieldGet(Int(fld))
         ENDIF
         IF xValue != v
            RETURN .F.
         ENDIF
      ELSEIF mode == 2 .OR. mode == 3
         xValue := UI_GetProp(h, "cText")
         IF HrGuiError() != 0 .OR. ValType(xValue) != "C"
            RETURN .F.
         ENDIF
         v := ""
         IF !Eof()
            v := FieldGet(Int(fld))
         ENDIF
         IF RTrim(HB_CStr(xValue)) != RTrim(HB_CStr(v))
            RETURN .F.
         ENDIF
      ENDIF
      h := HrGuiDbNext(hForm, h)
      IF HrGuiError() != 0 .OR. h == NIL
         RETURN .F.
      ENDIF
   ENDDO
RETURN .T.
#endif

#endif

FUNCTION HrDbPost(hForm)
   LOCAL h, mode, fld, value, n := 0
   IF Eof()
      RETURN -1
   ENDIF
   h := HrGuiDbNext(hForm, 0)
   // Validate field types before making any writes.
   DO WHILE h != 0
      fld := Int(HrGuiDbField(h))
      mode := HrGuiDbMode(h)
      IF fld < 1 .OR. fld > FCount()
         RETURN -1
      ENDIF
      value := FieldGet(fld)
      IF mode == 4
         IF ValType(value) != "L"
            RETURN -1
         ENDIF
      ELSE
         IF ValType(value) != "C"
            RETURN -1
         ENDIF
      ENDIF
      h := HrGuiDbNext(hForm, h)
   ENDDO
   h := HrGuiDbNext(hForm, 0)
   DO WHILE h != 0
      fld := Int(HrGuiDbField(h))
      mode := HrGuiDbMode(h)
      IF mode == 2 .OR. mode == 3
         value := UI_GetProp(h, "cText")
         FieldPut(Int(fld), value)
         n := n + 1
      ELSEIF mode == 4
         value := UI_GetProp(h, "lChecked")
         FieldPut(Int(fld), value)
         n := n + 1
      ENDIF
      h := HrGuiDbNext(hForm, h)
   ENDDO
   dbCommit()
RETURN n

FUNCTION HrDbMove(hForm, op)
   IF op == 1
      dbGoTop()
   ELSEIF op == 2
      dbSkip(-1)
      IF Bof()
         dbGoTop()
      ENDIF
   ELSEIF op == 3
      dbSkip()
      IF Eof()
         dbGoBottom()
      ENDIF
   ELSEIF op == 4
      dbGoBottom()
   ELSEIF op == 5
      dbAppend()
   ELSEIF op == 6
      IF !Eof()
         dbDelete()
         dbCommit()
      ENDIF
   ELSEIF op == 7
      IF HrDbPost(hForm) < 0
         RETURN -1
      ENDIF
   ELSE
      RETURN -1
   ENDIF
RETURN HrDbRefresh(hForm)

FUNCTION HrDbNavFirst()
   HrDbMove(HrGuiActiveForm(), 1)
RETURN 0
FUNCTION HrDbNavPrev()
   HrDbMove(HrGuiActiveForm(), 2)
RETURN 0
FUNCTION HrDbNavNext()
   HrDbMove(HrGuiActiveForm(), 3)
RETURN 0
FUNCTION HrDbNavLast()
   HrDbMove(HrGuiActiveForm(), 4)
RETURN 0
FUNCTION HrDbNavAppend()
   HrDbMove(HrGuiActiveForm(), 5)
RETURN 0
FUNCTION HrDbNavDelete()
   IF MsgYesNo("Marcar el registro actual como borrado?")
      HrDbMove(HrGuiActiveForm(), 6)
   ENDIF
RETURN 0
FUNCTION HrDbNavSave()
   IF HrDbMove(HrGuiActiveForm(), 7) < 0
      MsgInfo("No se pudo actualizar el registro")
   ENDIF
RETURN 0

FUNCTION HrDbNavigatorNew(parent, x, y)
   LOCAL b
   b := UI_ButtonNew(parent, "|<", x, y, 78, 28)
   UI_OnEvent(b, "OnClick", { || HrDbNavFirst() })
   b := UI_ButtonNew(parent, "<", x+82, y, 78, 28)
   UI_OnEvent(b, "OnClick", { || HrDbNavPrev() })
   b := UI_ButtonNew(parent, ">", x+164, y, 78, 28)
   UI_OnEvent(b, "OnClick", { || HrDbNavNext() })
   b := UI_ButtonNew(parent, ">|", x+246, y, 78, 28)
   UI_OnEvent(b, "OnClick", { || HrDbNavLast() })
   b := UI_ButtonNew(parent, "Nuevo", x+328, y, 78, 28)
   UI_OnEvent(b, "OnClick", { || HrDbNavAppend() })
   b := UI_ButtonNew(parent, "Borrar", x+410, y, 78, 28)
   UI_OnEvent(b, "OnClick", { || HrDbNavDelete() })
   b := UI_ButtonNew(parent, "Guardar", x+492, y, 78, 28)
   UI_OnEvent(b, "OnClick", { || HrDbNavSave() })
RETURN b
