#include "hbbuilder.ch"
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oEdge := TDBFTable():New()
   LOCAL oSource := TDataSource():New(oTable)
   LOCAL nCaller := 0
#ifdef HR_B15C_GUI_TEST
   LOCAL oForm,oBrowse,oGrid
#endif
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "CLOSED",oSource:Search("B"),oSource:FilterBy(1,"=","B"),oSource:SetOrder(1)
   ? "OPEN",oTable:Open(),oOther:Open()
   nCaller := Select()
   oTable:CreateIndex("work.ntx","KEY")
   oTable:SetOrder(0)
   oTable:GoTop()
#ifdef HR_B15C_GUI_TEST
   DEFINE FORM oForm TITLE "B15C virtual query" SIZE 640,340
   @ 10,10 BROWSE oBrowse OF oForm SIZE 300,120 VIRTUAL DATASOURCE oSource
   @ 10,320 DBGRID oGrid OF oForm SIZE 300,120 VIRTUAL DATASOURCE oSource
   ADD COLUMN "Clave" OF oBrowse DATA "" WIDTH 90 ALIGN 0
   ADD COLUMN "Clave" OF oGrid DATA "" WIDTH 90 ALIGN 0
   ? "GUI_BIND",oSource:BindBrowse(oBrowse),oSource:BindGrid(oGrid),oBrowse:RowCount(),oGrid:RowCount(),oBrowse:Selected(),oGrid:Selected()
#endif
   ? "NO_ORDER",oSource:Search("B"),oSource:RecNo(),oSource:SetOrder(99),oSource:RecNo()
   ? "ORDER",oSource:SetOrder(1),oSource:RecNo(),AllTrim(HB_CStr(oSource:FieldGet(1))),Select()==nCaller
   ? "SEEK",oSource:Search("B"),oSource:RecNo(),oTable:KeyNo()
#ifdef HR_B15C_GUI_TEST
   ? "GUI_SEEK",oBrowse:Selected(),oGrid:Selected(),AllTrim(HB_CStr(oBrowse:GetCell(Int(oBrowse:Selected()),0)))
#endif
   ? "MISS",oSource:Search("ZZ"),oSource:Eof(),oTable:KeyNo()
#ifdef HR_B15C_GUI_TEST
   ? "GUI_MISS",oBrowse:Selected(),oGrid:Selected()
#endif
   ? "FIL_C",oSource:FilterBy(1,"=","B"),oTable:KeyCount(),oSource:RecNo(),Len(oSource:FilterText())>0,Select()==nCaller
#ifdef HR_B15C_GUI_TEST
   ? "GUI_FIL",oBrowse:RowCount(),oGrid:RowCount(),oBrowse:Selected(),oGrid:Selected(),AllTrim(HB_CStr(oGrid:GetCell(0,0)))
#endif
   ? "FIL_MISS",oSource:Search("BC"),oSource:Eof()
   ? "FIL_HIT",oSource:Search("B"),oSource:RecNo()
   ? "INVALID",oSource:FilterBy(100,"=","B"),oSource:FilterBy(1,">","B"),oSource:FilterBy(1,"=","TOO"),oSource:FilterBy(1,"=",Chr(34)+Chr(39))
   ? "INVALID2",oSource:FilterBy(1,"=",Chr(1)),oSource:FilterBy(2,">=","2.999"),oSource:FilterBy(2,">=","1.OR..T."),oTable:KeyCount(),oSource:RecNo()
   ? "CLEAR",oSource:ClearFilter(),Len(oSource:FilterText()),oTable:KeyCount(),oSource:RecNo()
   ? "FIL_N",oSource:FilterBy(2,">=","20.00"),oTable:KeyCount(),oSource:RecNo()
#ifdef HR_B15C_GUI_TEST
   ? "GUI_NUM",oBrowse:RowCount(),oGrid:RowCount(),AllTrim(HB_CStr(oBrowse:GetCell(0,0))),AllTrim(HB_CStr(oGrid:GetCell(2,0)))
#endif
   ? "FIL_NUMERIC",oSource:FilterBy(2,">=",21.75),oTable:KeyCount(),oSource:RecNo()
   ? "FIL_L",oSource:FilterBy(3,"=",.F.),oTable:KeyCount(),oSource:RecNo()
   ? "FIL_NE",oSource:FilterBy(1,"<>","A"),oTable:KeyCount(),oSource:RecNo()
   ? "EMPTY",oSource:FilterBy(1,"=","Z"),oTable:KeyCount(),oSource:Eof(),oSource:Bof()
#ifdef HR_B15C_GUI_TEST
   ? "GUI_EMPTY",oBrowse:RowCount(),oGrid:RowCount(),oBrowse:Selected(),oGrid:Selected()
#endif
   ? "NATURAL",oSource:ClearFilter(),oSource:SetOrder(0),oSource:RecNo(),AllTrim(HB_CStr(oSource:FieldGet(1))),oTable:KeyCount()
#ifdef HR_B15C_GUI_TEST
   ? "GUI_NATURAL",oBrowse:RowCount(),oGrid:RowCount(),oBrowse:Selected(),oGrid:Selected(),AllTrim(HB_CStr(oGrid:GetCell(0,0)))
#endif
   ? "OTHER",Select()==nCaller,RecNo(),FieldGet(1),Len(DbFilter())
   oSource:Unbind()
#ifdef HR_B15C_GUI_TEST
   ? "GUI_UNBIND",oBrowse:RowCount(),oGrid:RowCount()
   oForm:Destroy()
#endif
   oTable:Close()
   oOther:Close()
   oEdge:cFileName := "edge.dbf"
   oEdge:cAlias := "EDGE"
   oEdge:cRDD := "DBFNTX"
   ? "EDGE_OPEN",oEdge:Open()
   ? "EDGE_MAX",oEdge:FilterBy(1,"<>","A"),oEdge:KeyCount(),oEdge:RecNo()
   ? "EDGE_REJECT",oEdge:FilterBy(2,"=","A"),oEdge:FilterBy(4,"=","A"),oEdge:KeyCount(),oEdge:RecNo()
   ? "EDGE_N",oEdge:FilterBy(3,"<","123456789012345.67"),oEdge:KeyCount(),oEdge:FilterBy(3,"<","1234567890123456.78"),oEdge:KeyCount()
   ? "EDGE_CLEAR",oEdge:ClearFilter(),oEdge:KeyCount()
   oEdge:Close()
RETURN NIL
