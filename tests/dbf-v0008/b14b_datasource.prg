FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource := TDataSource():New(oTable)
   LOCAL nArea, nPrev, lMove
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   lMove := oSource:MoveNext()
   ? "CLOSED", oSource:lActive, Len(HB_CStr(oSource:cTable)), oSource:RecNo(), oSource:Bof(), oSource:Eof(), oSource:FieldCount(), lMove
   ? "CLOSED_FIELD", oSource:FieldGet(1) == NIL, Len(HB_CStr(oSource:FieldName(1)))
   ? "OPEN", oTable:Open(), oOther:Open()
   oOther:GoTo(2)
   nArea := Select()
   ? "ACTIVE", oSource:lActive, oSource:cTable, oSource:RecCount(), oSource:FieldCount(), oSource:FieldName(2), Select() == nArea
   lMove := oSource:MoveFirst()
   ? "FIRST", lMove, oSource:RecNo(), AllTrim(HB_CStr(oSource:FieldGet(1)))
   lMove := oSource:MovePrev()
   ? "BOF", lMove, oSource:RecNo(), oSource:Bof(), oSource:Eof()
   oSource:MoveFirst()
   lMove := oSource:MoveNext()
   ? "NEXT", lMove, oSource:RecNo(), oSource:FieldGet(2)
   lMove := oSource:MoveLast()
   ? "LAST", lMove, oSource:RecNo(), oSource:FieldGet(2)
   lMove := oSource:MoveNext()
   ? "EOF", lMove, oSource:RecNo(), oSource:Bof(), oSource:Eof(), oSource:FieldGet(1) == NIL
   lMove := oSource:GoTo(2)
   ? "GOTO", lMove, oSource:RecNo(), oTable:RecNo(), oSource:Refresh()
   lMove := oSource:GoTo(0)
   ? "INVALID", lMove, oSource:RecNo(), oSource:LastError(), oSource:FieldGet(0) == NIL, oSource:FieldGet(4) == NIL
   nPrev := Int(oSource:EnterDataArea())
   ? "ENTER", nPrev == nArea, Alias(), RecNo()
   dbSelectArea(Int(nPrev))
   ? "OTHER", oOther:RecNo(), Select() == nArea
   ? "REBIND", oSource:Bind(oOther), oSource:cTable, oSource:RecNo(), oTable:IsConnected()
   oSource:Unbind()
   ? "UNBOUND", oSource:lActive, Len(HB_CStr(oSource:cTable)), oSource:EnterDataArea(), oOther:IsConnected(), Select() == nArea
   ? "RELINK", oSource:Bind(oTable), oSource:lActive
   oTable:Close()
   ? "OWNER_CLOSE", oSource:lActive, oSource:RecNo(), oSource:MoveFirst()
   oTable:cAlias := "WORK2"
   ? "REOPEN", oTable:Open(), oSource:lActive, oSource:cTable, oSource:RecNo()
   oSource:Unbind()
   ? "OWNER_STAYS", oTable:IsConnected(), oOther:IsConnected()
   oTable:Close()
   oOther:Close()
RETURN NIL
