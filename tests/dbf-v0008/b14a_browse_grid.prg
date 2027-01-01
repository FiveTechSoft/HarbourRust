// Noninteractive GUI regression: no ACTIVATE or user input required.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oForm, oBrowse, oGrid, oNoCols, nRows, nArea
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oEmpty := TDBFTable():New()
   LOCAL oClosed := TDBFTable():New()
   LOCAL oBad := TDBFTable():New()
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   oEmpty:cFileName := "empty.dbf"
   oEmpty:cAlias := "EMPTY"
   oEmpty:cRDD := "DBFNTX"
   oBad:cFileName := "bad.dbf"
   oBad:cAlias := "BAD"
   oBad:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open()
   oOther:GoTo(2)
   oTable:GoTo(2)
   nArea := Select()
   DEFINE FORM oForm TITLE "B14A" SIZE 640, 320
   @ 10, 10 BROWSE oBrowse OF oForm SIZE 300, 120
   @ 10, 320 DBGRID oGrid OF oForm SIZE 300, 120
   @ 140, 10 DBGRID oNoCols OF oForm SIZE 300, 120
   ? "GUI", oForm:IsValid(), oBrowse:IsValid(), oGrid:IsValid(), oNoCols:IsValid()
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 80 ALIGN 0
   ADD COLUMN "Numero" OF oBrowse DATA "" WIDTH 80 ALIGN 1
   ADD COLUMN "Activo" OF oBrowse DATA "" WIDTH 80 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 80 ALIGN 0
   ADD COLUMN "Numero" OF oGrid DATA "" WIDTH 80 ALIGN 1
   ADD COLUMN "Activo" OF oGrid DATA "" WIDTH 80 ALIGN 0
   nRows := oBrowse:LoadDbf(oTable)
   ? "BROWSE", nRows, oBrowse:RowCount(), oBrowse:ColCount(), AllTrim(HB_CStr(oBrowse:GetCell(0,0))), AllTrim(HB_CStr(oBrowse:GetCell(1,1))), oBrowse:GetCell(2,2), oTable:RecNo(), Select() == nArea, oOther:RecNo()
   nRows := oGrid:LoadDbf(oTable)
   ? "GRID", nRows, oGrid:RowCount(), oGrid:ColCount(), AllTrim(HB_CStr(oGrid:GetCell(0,0))), AllTrim(HB_CStr(oGrid:GetCell(1,1))), oGrid:GetCell(2,2), oTable:RecNo(), Select() == nArea, oOther:RecNo()
   oTable:GoTop()
   oTable:Skip(-1)
   nRows := oGrid:LoadDbf(oTable)
   ? "BOF", nRows, oTable:RecNo(), oTable:Bof(), oTable:Eof(), Select() == nArea
   oTable:GoBottom()
   oTable:Skip(1)
   nRows := oBrowse:LoadDbf(oTable)
   ? "EOF", nRows, oTable:RecNo(), oTable:Bof(), oTable:Eof(), Select() == nArea
   nRows := oGrid:LoadDbf(oClosed)
   ? "CLOSED", nRows, oGrid:RowCount(), Select() == nArea
   nRows := oNoCols:LoadDbf(oTable)
   ? "NO_COLS", nRows, oTable:RecNo(), oTable:Bof(), oTable:Eof(), Select() == nArea
   ? "EMPTY_OPEN", oEmpty:Open()
   dbSelectArea(Int(nArea))
   nRows := oGrid:LoadDbf(oEmpty)
   ? "EMPTY", nRows, oGrid:RowCount(), oEmpty:RecNo(), oEmpty:Bof(), oEmpty:Eof(), Select() == nArea
   oEmpty:Close()
   // A B field is outside the existing display contract: partially loaded rows clear.
   ? "BAD_OPEN", oBad:Open()
   dbSelectArea(Int(nArea))
   nRows := oGrid:LoadDbf(oBad)
   ? "PARTIAL", nRows, oGrid:RowCount(), oBad:RecNo(), oBad:Bof(), oBad:Eof(), Select() == nArea
   oBad:Close()
   // Legacy adapter still works directly against the selected area.
   dbSelectArea(Int(oTable:nArea))
   dbGoTo(2)
   nRows := HrDbBrowseLoad(oGrid:hCpp)
   ? "DIRECT", nRows, RecNo(), oGrid:RowCount()
   dbSelectArea(Int(nArea))
   ? "OTHER", oOther:RecNo(), Select() == nArea
   oTable:Close()
   oOther:Close()
   nRows := HrDbBrowseLoad(oGrid:hCpp)
   ? "NO_AREA", nRows, oGrid:RowCount()
   oForm:Destroy()
RETURN NIL
