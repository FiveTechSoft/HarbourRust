// B14D5: scalar, read-only snapshot codec for array/ADO sources.
// No retained array/COM pointer in the source: DATA array support is not yet
// implemented by hbc. Fixed-size offset directory gives random access.
FUNCTION HrSnapPack(cValue, lNull)
   LOCAL c := HB_CStr(cValue)
   IF lNull
      RETURN HB_CStr("U0000000000")
   ENDIF
RETURN "C" + HB_CStr(Str(Len(c),10)) + c

FUNCTION HrSnapIndex(cWire)
   LOCAL c := HB_CStr(cWire), cIndex := HB_CStr(""), cPart := HB_CStr("")
   LOCAL nr := 0, nc := 0, n := 0, p := 21, i := 0, width := 0
   LOCAL tag := HB_CStr(""), cLen := HB_CStr("")
   IF Len(c) < 20 .OR. Len(c) > 8388608
      RETURN ""
   ENDIF
   nr := Int(Val(SubStr(c,1,10)))
   nc := Int(Val(SubStr(c,11,10)))
   IF nr < 0 .OR. nr > 10000 .OR. nc < 1 .OR. nc > 128
      RETURN ""
   ENDIF
   IF SubStr(c,1,10) != HB_CStr(Str(nr,10)) .OR. SubStr(c,11,10) != HB_CStr(Str(nc,10))
      RETURN ""
   ENDIF
   n := (nr+1)*nc
   // Limit directory to ~2 MiB in addition to the payload.
   IF n > 200000
      RETURN ""
   ENDIF
   FOR i:=1 TO n
      IF p+10 > Len(c)
         RETURN ""
      ENDIF
      tag := SubStr(c,p,1)
      cLen := SubStr(c,p+1,10)
      width := Int(Val(cLen))
      IF tag == "U"
         IF cLen != "0000000000"
            RETURN ""
         ENDIF
      ELSEIF tag == "C"
         IF width < 0 .OR. cLen != HB_CStr(Str(width,10))
            RETURN ""
         ENDIF
      ELSE
         RETURN ""
      ENDIF
      IF p+10+width > Len(c)
         RETURN ""
      ENDIF
      cPart := cPart + HB_CStr(Str(p,10))
      IF Len(cPart) >= 1000
         cIndex := cIndex + cPart
         cPart := ""
      ENDIF
      p := p+11+width
   NEXT
   IF p != Len(c)+1
      RETURN ""
   ENDIF
RETURN cIndex+cPart

FUNCTION HrSnapOffset(cIndex, nCell)
   LOCAL p := 0
   IF nCell < 1 .OR. nCell > Int(Len(HB_CStr(cIndex))/10)
      RETURN 0
   ENDIF
   p := Int(Val(SubStr(HB_CStr(cIndex),1+(Int(nCell)-1)*10,10)))
RETURN p

FUNCTION HrSnapValue(cWire,cIndex,nCell)
   LOCAL p := HrSnapOffset(HB_CStr(cIndex),Int(nCell)), width := 0
   IF p <= 0
      RETURN ""
   ENDIF
   width := Int(Val(SubStr(HB_CStr(cWire),p+1,10)))
   IF width == 0
      RETURN ""
   ENDIF
RETURN SubStr(HB_CStr(cWire),p+11,width)

FUNCTION HrSnapNull(cWire,cIndex,nCell)
   LOCAL p := HrSnapOffset(HB_CStr(cIndex),Int(nCell))
   IF p <= 0
      RETURN .T.
   ENDIF
RETURN SubStr(HB_CStr(cWire),p,1) == "U"

#ifdef HR_DBF_DATASOURCE_VIEWS
// Same mapping shape as B14D2B. Render existing columns in field order.
FUNCTION HrSnapBrowseLoad(h,cWire,cIndex,nRows,nCols)
   LOCAL nc := 0, i := 0, j := 0, k := 0, lOk := .T.
   LOCAL cMap := HB_CStr("|"), cPart := HB_CStr(""), c := HB_CStr("")
   HrGuiError()
   nc := UI_BrowseColCount(Int(h))
   IF HrGuiError()!=0 .OR. nc < 1 .OR. nc > nCols
      RETURN ""
   ENDIF
   HrGuiBrowseUpdate(Int(h),.T.)
   IF HrGuiError()!=0
      RETURN ""
   ENDIF
   HrGuiBrowseClear(Int(h))
   IF HrGuiError()!=0
      lOk := .F.
   ENDIF
   FOR i := 1 TO nRows
      IF !lOk
         EXIT
      ENDIF
      FOR j := 1 TO nc
         k := i*nCols+j
         IF HrSnapNull(HB_CStr(cWire),HB_CStr(cIndex),Int(k))
            c := "NULL"
         ELSE
            c := HrSnapValue(HB_CStr(cWire),HB_CStr(cIndex),Int(k))
         ENDIF
         UI_BrowseSetCell(Int(h),i-1,j-1,c)
         IF HrGuiError()!=0
            lOk := .F.
            EXIT
         ENDIF
      NEXT
      IF lOk
         cPart := cPart + HB_CStr(Str(i,10)) + "|"
         IF Len(cPart)>=1408
            cMap := cMap+cPart
            cPart := ""
         ENDIF
      ENDIF
   NEXT
   IF !lOk
      HrGuiBrowseClear(Int(h))
   ENDIF
   HrGuiBrowseUpdate(Int(h),.F.)
   IF HrGuiError()!=0
      lOk := .F.
   ENDIF
   UI_BrowseRefresh(Int(h))
   IF HrGuiError()!=0
      lOk := .F.
   ENDIF
   IF !lOk
      HrGuiBrowseClear(Int(h))
      RETURN ""
   ENDIF
RETURN cMap+cPart
#endif

#ifndef HR_DBF_ONLY
// Caller owns rs and closes it. Retain only Fields/Field handles during
// the traversal; release every acquired handle even on validation failure.
// Snapshot text retains exact COM string conversions; NULL is tagged.
FUNCTION HrADOSnapshot(rs,nLimit)
   LOCAL fs, fld, v, xEof, xCount
   LOCAL aFields[128], nHeld := 0, nc := 0, nr := 0, j := 0, nField := 0
   LOCAL lOk := .T., cData := HB_CStr(""), cPart := HB_CStr(""), c := HB_CStr("")
   fs := ComGet(rs,"Fields")
   IF fs == NIL
      RETURN ""
   ENDIF
   xCount := ComGet(fs,"Count")
   IF xCount == NIL
      ComRelease(fs)
      RETURN ""
   ENDIF
   nc := Int(xCount)
   IF nc < 1 .OR. nc > 128
      ComRelease(fs)
      RETURN ""
   ENDIF
   FOR j:=1 TO nc
      fld := ComGet(fs,"Item",j-1)
      IF fld == NIL
         lOk := .F.
         EXIT
      ENDIF
      aFields[j] := Int(fld)
      nHeld := nHeld+1
      v := ComGet(fld,"Name")
      IF v == NIL .OR. ValType(v)!="C"
         lOk := .F.
         EXIT
      ENDIF
      cData := cData + HrSnapPack(HB_CStr(v),.F.)
   NEXT
   DO WHILE lOk
      xEof := ComGet(rs,"EOF")
      IF xEof == NIL .OR. ValType(xEof)!="L"
         lOk := .F.
         EXIT
      ENDIF
      IF xEof
         EXIT
      ENDIF
      IF nr >= nLimit .OR. (nr+2)*nc > 200000
         lOk := .F.
         EXIT
      ENDIF
      FOR j:=1 TO nc
         nField := Int(aFields[j])
         v := ComGet(nField,"Value")
         IF v == NIL
            IF !Empty(HB_CStr(ComError()))
               lOk := .F.
               EXIT
            ENDIF
            cPart := cPart + HrSnapPack(HB_CStr(""),.T.)
         ELSEIF ValType(v)=="C" .OR. ValType(v)=="N" .OR. ValType(v)=="D"
            cPart := cPart + HrSnapPack(HB_CStr(v),.F.)
         ELSEIF ValType(v)=="L"
            c := "FALSE"
            IF v
               c := "TRUE"
            ENDIF
            cPart := cPart + HrSnapPack(c,.F.)
         ELSE
            lOk := .F.
            EXIT
         ENDIF
         IF Len(cData)+Len(cPart)>8388588
            lOk := .F.
            EXIT
         ENDIF
      NEXT
      IF !lOk
         EXIT
      ENDIF
      IF Len(cPart)>=4096
         cData := cData+cPart
         cPart := ""
      ENDIF
      nr := nr+1
      ComCall(rs,"MoveNext")
      IF !Empty(HB_CStr(ComError()))
         lOk := .F.
      ENDIF
   ENDDO
   FOR j:=1 TO nHeld
      nField := Int(aFields[j])
      ComRelease(nField)
   NEXT
   ComRelease(fs)
   IF !lOk
      RETURN ""
   ENDIF
RETURN HB_CStr(Str(nr,10))+HB_CStr(Str(nc,10))+cData+cPart
#endif
