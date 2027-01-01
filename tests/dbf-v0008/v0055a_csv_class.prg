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
   ? "CLASS", oWork:ExportCsv("class.csv"), Select(), oWork:RecNo()
   ? "PROTECT", oWork:ExportCsv("class.csv"), Select()
   oWork:Close()
   ? "CLOSED", oWork:ExportCsv("closed.csv"), Select()
   oOther:Close()
RETURN NIL
