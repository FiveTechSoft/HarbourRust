// Edit through the existing TDataSource/TDBFTable. Temporary DBFs only.
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oShared := TDBFTable():New()
   LOCAL oBorrow := TDBFTable():New()
   LOCAL oSource := TDataSource():New(oTable)
   LOCAL nOther := 0
   LOCAL lResult := .F.

   // Inactive or unbound source must never invoke a write.
   ? "CLOSED", oSource:Append(), oSource:Delete(), oSource:Recall(), oSource:FieldPut(1, "XX"), oSource:Save()
   ? "CLOSED_ERROR", oSource:LastError()
   oSource:Unbind()
   ? "UNBOUND", oSource:Append(), oSource:Save()

   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OTHER", oOther:Open()
   oOther:GoTo(2)
   nOther := Select()

   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   ? "WORK", oTable:Open()
   dbSelectArea(Int(nOther))
   SET DELETED OFF
   oTable:lReadOnly := .T.
   oTable:lShared := .T.
   ? "BIND", oSource:Bind(oTable), oSource:CheckWritable(), Select() == nOther

   // Configurable DATA does not change the open handle mode.
   oOther:lReadOnly := .F.
   oSource:Bind(oOther)
   ? "READONLY", oSource:CheckWritable(), oSource:Append(), oSource:Delete(), oSource:Recall(), oSource:FieldPut(1, "XX"), oSource:Save()
   ? "READONLY_ERROR", oSource:LastError()

   oShared:cFileName := "shared.dbf"
   oShared:cAlias := "SHARED"
   oShared:cRDD := "DBFNTX"
   oShared:lReadOnly := .F.
   oShared:lShared := .T.
   ? "SHARED", oShared:Open()
   oShared:lShared := .F.
   dbSelectArea(Int(nOther))
   oSource:Bind(oShared)
   ? "SHARED_DENY", oSource:CheckWritable(), oSource:Append(), oSource:Delete(), oSource:Recall(), oSource:FieldPut(1, "XX"), oSource:Save()
   ? "SHARED_ERROR", oSource:LastError()
   oShared:Close()

   ? "BORROW", oBorrow:Attach("WORK")
   oSource:Bind(oBorrow)
   ? "BORROW_DENY", oSource:CheckWritable(), oSource:Append(), oSource:Delete(), oSource:Recall(), oSource:FieldPut(1, "XX"), oSource:Save()
   oBorrow:Close()
   ? "BORROW_OWNER", oTable:IsConnected(), Select() == nOther

   oSource:Bind(oTable)
   oSource:MoveFirst()
   lResult := oSource:FieldPut(0, "XX")
   ? "INVALID_FIELD", lResult, oSource:LastError()
   lResult := oSource:FieldPut(6, "XX")
   ? "INVALID_FIELD2", lResult, oSource:LastError()
   lResult := oSource:FieldPut(2, "WRONG")
   ? "INVALID_TYPE", lResult, oSource:LastError()
   lResult := oSource:FieldPut(4, "20261229")
   ? "UNSUPPORTED_TYPE", lResult, oSource:LastError()
   ? "UNCHANGED", oSource:FieldGet(1), oSource:FieldGet(2)

   ? "EDIT", oSource:FieldPut(1, "AA"), oSource:FieldPut(2, 41), oSource:FieldPut(3, .F.), oSource:FieldPut(5, 2.50)
   ? "EDIT_VALUES", oSource:FieldGet(1), oSource:FieldGet(2), oSource:FieldGet(3), oSource:FieldGet(5), Select() == nOther

   oSource:MovePrev()
   ? "BOF", oSource:Bof(), oSource:FieldPut(1, "XX"), oSource:Delete(), oSource:Recall(), oSource:LastError()
   oSource:MoveLast()
   oSource:MoveNext()
   ? "EOF", oSource:Eof(), oSource:FieldPut(1, "XX"), oSource:Delete(), oSource:Recall(), oSource:LastError()
   ? "SAVE_EOF", oSource:Save(), Len(HB_CStr(oSource:LastError()))

   ? "APPEND", oSource:Append(), oSource:RecCount(), oSource:RecNo()
   ? "APPEND_VALUES", oSource:FieldPut(1, "DD"), oSource:FieldPut(2, 77), oSource:FieldPut(3, .T.), oSource:FieldPut(5, 8.75)
   // Delete with SET DELETED OFF at the tail: advancing reaches EOF;
   // the source falls back to the last record as HarbourBuilder does.
   ? "DELETE_TAIL", oSource:Delete(), oSource:RecNo(), oTable:Deleted()
   ? "RECALL_TAIL", oSource:Recall(), oTable:Deleted()
   oSource:GoTo(2)
   ? "DELETE_MIDDLE", oSource:Delete(), oSource:RecNo()
   oSource:GoTo(2)
   ? "RECALL_MIDDLE", oTable:Deleted(), oSource:Recall(), oTable:Deleted()
   oSource:GoTo(3)
   ? "DELETE_PERSIST", oSource:Delete(), oSource:RecNo()
   ? "SAVE", oSource:Save(), Len(HB_CStr(oSource:LastError())), Select() == nOther
   ? "OTHER_CURSOR", oOther:RecNo(), oOther:FieldGet(1), Select() == nOther

   oTable:Close()
   ? "OWNER_CLOSED", oSource:Save(), oSource:lActive
   oTable:lReadOnly := .T.
   oTable:lShared := .F.
   ? "REOPEN", oTable:Open(), oSource:lActive, oSource:CheckWritable()
   dbSelectArea(Int(nOther))
   oSource:GoTo(1)
   ? "PERSIST_FIRST", oSource:FieldGet(1), oSource:FieldGet(2), oSource:FieldGet(3), oSource:FieldGet(5)
   oSource:GoTo(3)
   ? "PERSIST_DELETE", oTable:Deleted()
   oSource:GoTo(4)
   ? "PERSIST_LAST", oSource:FieldGet(1), oSource:FieldGet(2), oSource:FieldGet(3), oSource:FieldGet(5), oTable:Deleted(), oSource:RecCount(), Select() == nOther
   oSource:Unbind()
   ? "OWNER_STAYS", oTable:IsConnected(), oOther:IsConnected()
   oTable:Close()
   oOther:Close()
RETURN NIL
