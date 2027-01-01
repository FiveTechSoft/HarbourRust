#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource, oForm, oBrowse, oGrid, oNew, oNewBrowse
   LOCAL oDlg, oLabel, oEdit, oOK, oCancel
   LOCAL nCaller := 0, n := 0, nId := 0, lOK := .T.
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oTable:Open(), oOther:Open()
   nCaller := Select()
   oSource := TDataSource():New(oTable)
   oForm := TForm():New("B15E source",640,340)
   oBrowse := TBrowse():NewVirtual(oForm,10,10,300,180)
   oGrid := TDBGrid():NewVirtual(oForm,320,10,300,180)
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 75 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 75 ALIGN 0
   UI_OnEvent(oBrowse:hCpp,"OnChange",{|| oSource:OnBrowseSelection(Int(oBrowse:hCpp)),0})
   HrGuiVirtualProvider(oBrowse:hCpp,{|| oSource:OnVirtualCell(Int(oBrowse:hCpp)),0})
   HrGuiVirtualProvider(oGrid:hCpp,{|| oSource:OnVirtualCell(Int(oGrid:hCpp)),0})
   ? "BIND", oSource:BindBrowse(oBrowse), oSource:BindGrid(oGrid)
   // Allocate and retire 800 native slots, more than the historical limit.
   FOR n := 1 TO 160
      oDlg := TForm():NewPrivate("B15E private",360,160)
      IF n == 1
         nId := Int(oDlg:hCpp)
      ENDIF
      IF !oDlg:IsValid() .OR. Int(oDlg:hCpp) != nId
         lOK := .F.
         EXIT
      ENDIF
      oLabel := TLabel():New(oDlg,"Cell",10,10,100,25)
      oEdit := TEdit():New(oDlg,"Value",10,40,120,25)
      oOK := TButton():New(oDlg,"OK",10,80,100,25)
      oCancel := TButton():New(oDlg,"Cancel",120,80,100,25)
      IF !oLabel:IsValid() .OR. !oEdit:IsValid() .OR. !oOK:IsValid() .OR. !oCancel:IsValid()
         lOK := .F.
         EXIT
      ENDIF
      oDlg:Destroy()
      IF oDlg:IsValid() .OR. oOK:IsValid()
         lOK := .F.
         EXIT
      ENDIF
      IF !HrGuiRecyclePrivateForm(Int(oDlg:hCpp))
         lOK := .F.
         EXIT
      ENDIF
   NEXT
   ? "RECYCLE", lOK, n, oBrowse:IsValid(), oGrid:IsValid()
   oForm:Destroy()
   ? "DEAD", oForm:IsValid(), oBrowse:IsValid(), oGrid:IsValid(), HrGuiRecyclePrivateForm(Int(oForm:hCpp))
   // No explicit Unbind: library drops dead references before new binding.
   oNew := TForm():New("B15E rebind",640,340)
   oNewBrowse := TBrowse():NewVirtual(oNew,10,10,300,180)
   ADD COLUMN "Clave" OF oNewBrowse DATA "" WIDTH 75 ALIGN 0
   HrGuiVirtualProvider(oNewBrowse:hCpp,{|| oSource:OnVirtualCell(Int(oNewBrowse:hCpp)),0})
   ? "REBIND", oSource:BindBrowse(oNewBrowse), oNewBrowse:RowCount(), oSource:MoveLast()
   ? "STATE", oBrowse:IsValid(), oGrid:IsValid(), oNewBrowse:IsValid(), Select()==nCaller, oTable:IsConnected(), oSource:RecNo()
   oNew:Destroy()
   oSource:Unbind()
   oTable:Close()
   oOther:Close()
RETURN NIL
