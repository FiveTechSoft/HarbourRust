// B14D5 cross-platform core: flat string snapshot, DBF rebind, invalid input.
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oSource := TDataSource():New(oTable)
   LOCAL aCells := {"ANA","|x:|","BETA",""}
   LOCAL aBad := {"X","Y","Z"}
   LOCAL cWire := HB_CStr("")
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   ? "ARRAY", oSource:BindArray(aCells,2), oSource:cTable, oSource:RecCount(), oSource:FieldCount(), oSource:FieldName(2)
   ? "FIRST", oSource:RecNo(), oSource:FieldGet(1), oSource:FieldGet(2)
   ? "COPY", oSource:FieldGet(1)
   ? "NEXT", oSource:MoveNext(), oSource:RecNo(),oSource:FieldGet(1),Len(HB_CStr(oSource:FieldGet(2)))
   ? "EOF", oSource:MoveNext(), oSource:Eof(),oSource:FieldGet(1)==NIL
   ? "BACK", oSource:MovePrev(),oSource:RecNo(),oSource:FieldGet(1)
   ? "BAD", oSource:BindArray(aBad,2),oSource:RecNo(),oSource:FieldGet(1)
   ? "WRITE", oSource:FieldPut(1,"NO"),oSource:Append(),oSource:Delete(),oSource:Save()
   // Null and delimiter preservation; simulate detached ADO wire, not COM.
   cWire := HB_CStr(Str(1,10))+HB_CStr(Str(2,10))+HrSnapPack(HB_CStr("NAME"),.F.)+HrSnapPack(HB_CStr("FLAG"),.F.)+HrSnapPack(HB_CStr("a|:b"),.F.)+HrSnapPack(HB_CStr(""),.T.)
   ? "WIRE", oSource:BindSnapshot(cWire,2),oSource:cTable,oSource:FieldName(1),oSource:FieldGet(1),oSource:FieldGet(2)==NIL
   ? "BAD_WIRE", oSource:BindSnapshot("malformed",2),oSource:FieldGet(1)
   ? "DBF", oTable:Open(),oSource:Bind(oTable),oSource:cTable,oSource:FieldGet(1),oSource:RecCount()
   ? "DBF_NEXT", oSource:MoveNext(),oSource:FieldGet(1)
   // Empty snapshot can be represented by a valid header without rows.
   cWire := HB_CStr(Str(0,10))+HB_CStr(Str(1,10))+HrSnapPack(HB_CStr("EMPTY"),.F.)
   ? "EMPTY", oSource:BindSnapshot(cWire,1),oSource:Bof(),oSource:Eof(),oSource:RecCount(),oSource:MoveFirst()
   oSource:Unbind()
   ? "UNBOUND", oSource:IsActive(),oTable:IsConnected()
   oTable:Close()
RETURN NIL
