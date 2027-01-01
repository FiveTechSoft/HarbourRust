#include "hbbuilder.ch"
// Disconnected ADO; no SQL server, credentials or production data.
FUNCTION Main()
   LOCAL oSource := TDataSource():New(TDBFTable():New())
   LOCAL oConn := TADOConnection():New()
   LOCAL a := {"A","one","B","two"}
   LOCAL oForm,oBrowse,oGrid,rs,fs,fld, cWire := HB_CStr("")
   ? "ARRAY",oSource:BindArray(a,2)
   DEFINE FORM oForm TITLE "B14D5" SIZE 400,250
   @ 10,10 BROWSE oBrowse OF oForm SIZE 150,100 DATASOURCE oSource
   @ 10,180 DBGRID oGrid OF oForm SIZE 150,100 DATASOURCE oSource
   ADD COLUMN "Name" OF oBrowse DATA "" WIDTH 80 ALIGN 0
   ADD COLUMN "Name" OF oGrid DATA "" WIDTH 80 ALIGN 0
   ? "BIND",oSource:BindBrowse(oBrowse),oSource:BindGrid(oGrid),oBrowse:RowCount(),oGrid:RowCount()
   ? "FIRST",oBrowse:GetCell(0,0),oGrid:GetCell(0,0),oBrowse:Selected(),oGrid:Selected()
   ? "NEXT",oSource:MoveNext(),oSource:RecNo(),oBrowse:Selected(),oGrid:Selected()
   ? "REJECT",oSource:BindADO(oConn,"SELECT 1",10),oSource:FieldPut(1,"NO"),oSource:GoToPage(1),oSource:FieldGet(1)
   rs := CreateObject("ADODB.Recordset")
   IF rs == NIL
      RETURN 1
   ENDIF
   fs := ComGet(rs,"Fields")
   IF fs == NIL
      ComRelease(rs)
      RETURN 2
   ENDIF
   ComCall(fs,"Append","test_value",3)
   ComSet(rs,"CursorLocation",3)
   ComSet(rs,"CursorType",3)
   ComSet(rs,"LockType",3)
   ComCall(rs,"Open")
   IF Int(ComGet(rs,"State")) != 1
      ComRelease(fs)
      ComRelease(rs)
      RETURN 3
   ENDIF
   fld := ComGet(fs,"Item",0)
   IF fld == NIL
      ComRelease(fs)
      ComCall(rs,"Close")
      ComRelease(rs)
      RETURN 4
   ENDIF
   ComCall(rs,"AddNew")
   ComSet(Int(fld),"Value",11)
   ComCall(rs,"Update")
   ComCall(rs,"AddNew")
   ComSet(Int(fld),"Value",22)
   ComCall(rs,"Update")
   ComCall(rs,"MoveFirst")
   ComRelease(fld)
   ComRelease(fs)
   cWire := HrADOSnapshot(rs,10)
   ComCall(rs,"Close")
   ComRelease(rs)
   ? "ADO",oSource:BindSnapshot(cWire,2),oSource:FieldName(1),oSource:FieldGet(1),oBrowse:GetCell(0,0),oGrid:GetCell(0,0)
   ? "ADO_NEXT",oSource:MoveNext(),oSource:FieldGet(1),oBrowse:Selected(),oGrid:Selected()
   oSource:Unbind()
   oForm:Destroy()
RETURN 0
