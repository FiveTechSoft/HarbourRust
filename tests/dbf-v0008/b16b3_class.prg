FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL nOther := 0
   LOCAL xResult := NIL
   LOCAL xOther := NIL
   xResult := oTable:SetScope(2, "B")
   xOther := oTable:ClearScope(2)
   ? "CLOSED", ValType(xResult), ValType(xOther)
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OTHER", oOther:Open()
   nOther := Select()
   oTable:cFileName := "ntx.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   ? "WORK", oTable:Open()
   oTable:AddIndex("alpha.ntx")
   dbSelectArea(Int(nOther))
   xResult := oTable:SetScope(2, "B")
   ? "SET", ValType(xResult), oTable:Scope(0), oTable:Scope(1), oTable:KeyCount(), Select() == nOther
   xResult := oTable:Scope(2)
   ? "GETTER", ValType(xResult), Len(HB_CStr(oTable:cLastError)) > 0, Select() == nOther
   xResult := oTable:ClearScope(2)
   ? "CLEAR", ValType(xResult), oTable:KeyCount(), Select() == nOther
   xResult := oTable:Scope(0)
   xOther := oTable:Scope(1)
   ? "CLEARED", ValType(xResult), ValType(xOther)
   oTable:Close()
   oOther:Close()
RETURN NIL
