// Real indexed DBF, both native controls. Native test driver sends mouse
// messages to these disposable windows; no app-level editor plumbing.
#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oSource, oForm, oBrowse, oGrid
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   ? "OPEN", oTable:Open()
   oTable:CreateIndex("work.ntx","KEY")
   oTable:SetOrder(1)
   oTable:GoTo(1)
   oSource := TDataSource():New(oTable)
   DEFINE FORM oForm TITLE "B14D6 HarbourRust gate" SIZE 640, 340
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,180 DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,180 DATASOURCE oSource
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Cat" OF oBrowse DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Activo" OF oBrowse DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Num" OF oBrowse DATA "" WIDTH 60 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Cat" OF oGrid DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Activo" OF oGrid DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Num" OF oGrid DATA "" WIDTH 60 ALIGN 0
   ? "BIND", oSource:BindBrowse(oBrowse), oSource:BindGrid(oGrid)
   ? "ORDER", AllTrim(HB_CStr(oBrowse:GetCell(0,0))), AllTrim(HB_CStr(oGrid:GetCell(1,0)))
#ifdef HR_DBF_B14D6_PROBE_DIRECT
   // Test-only entry to the same library editor, without NM_DBLCLK.
   oSource:MoveFirst()
   @ 220,10 BUTTON "Probar editor directo" OF oForm SIZE 240,32 ACTION oBrowse:PromptDbCell(oSource,1)
#endif
   oForm:Center()
   ACTIVATE FORM oForm
   oSource:Unbind()
   oTable:Close()
   ? "END"
RETURN NIL
