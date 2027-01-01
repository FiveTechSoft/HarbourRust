FUNCTION Main()
   LOCAL oWork := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   oWork:cFileName := "work.dbf"
   oWork:cAlias := "WORK"
   oWork:cRDD := "DBFNTX"
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OPEN", oWork:Open(), oOther:Open()
   SET DELETED OFF
   oWork:GoTo(3)
   dbSelectArea(2)
   ? "CLASS", oWork:ExportSdf("class.sdf"), Select(), oWork:RecNo()
   ? "PROTECT", oWork:ExportSdf("class.sdf"), Select()
   oWork:Close()
   ? "CLOSED", oWork:ExportSdf("closed.sdf"), Select()
   oOther:Close()
RETURN NIL
