// Noninteractive: both controls load from one borrowed DBF source.
// Refresh from source is explicit; no retained GUI/source reference.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oForm, oBrowse, oGrid, oSource, nCaller, nRows
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open()
   oTable:GoTo(2)
   oOther:GoTo(2)
   nCaller := Select()
   oSource := TDataSource():New(oTable)
   DEFINE FORM oForm TITLE "B14B" SIZE 640, 320
   @ 10, 10 BROWSE oBrowse OF oForm SIZE 300, 120
   @ 10, 320 DBGRID oGrid OF oForm SIZE 300, 120
   ? "GUI", oForm:IsValid(), oBrowse:IsValid(), oGrid:IsValid()
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Numero" OF oBrowse DATA "" WIDTH 90 ALIGN 1
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Numero" OF oGrid DATA "" WIDTH 90 ALIGN 1
   nRows := oBrowse:LoadFromDataSource(oSource)
   ? "BROWSE", nRows, oBrowse:RowCount(), AllTrim(HB_CStr(oBrowse:GetCell(0,0))), oTable:RecNo(), Select()==nCaller
   nRows := oGrid:LoadFromDataSource(oSource)
   ? "GRID", nRows, oGrid:RowCount(), AllTrim(HB_CStr(oGrid:GetCell(1,1))), oOther:RecNo(), Select()==nCaller
   oSource:Unbind()
   nRows := oGrid:LoadFromDataSource(oSource)
   ? "UNBOUND", nRows, oGrid:RowCount(), oTable:IsConnected(), Select()==nCaller
   oSource:Bind(oOther)
   nRows := oGrid:LoadFromDataSource(oSource)
   ? "REBOUND", nRows, oGrid:RowCount(), AllTrim(HB_CStr(oGrid:GetCell(0,0))), oOther:RecNo(), Select()==nCaller
   oOther:Close()
   nRows := oBrowse:LoadFromDataSource(oSource)
   ? "CLOSED", nRows, oBrowse:RowCount(), oTable:IsConnected()
   oSource:Unbind()
   oTable:Close()
   oForm:Destroy()
RETURN NIL
