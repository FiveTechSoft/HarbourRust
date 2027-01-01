FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL nOther := 0
   LOCAL xSaved := NIL
   xSaved := oTable:OrderKeyValue()
   ? "CLOSED", Len(oTable:OrderFor()), oTable:OrderIsUnique(), oTable:OrderDescend(), ValType(xSaved)
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OTHER", oOther:Open()
   nOther := Select()
   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   ? "WORK", oTable:Open()
   INDEX ON UPPER(KEY)+LEFT(KEY,1) TO "compound.ntx" FOR NUM > 0 UNIQUE DESCENDING
   dbSelectArea(Int(nOther))
   oTable:GoTop()
   xSaved := oTable:OrderKeyValue()
   ? "ORDER", oTable:IndexKey(), oTable:OrderFor(), oTable:OrderIsUnique(), oTable:OrderDescend(), ValType(xSaved), xSaved, Select() == nOther
   oTable:Close()
   ? "SAVED", xSaved, Select() == nOther
   oOther:Close()
RETURN NIL
