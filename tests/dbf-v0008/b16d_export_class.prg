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
   oWork:GoTo(2)
   dbSelectArea(2)
   ? "CLASS", oWork:CopyStructure("class_schema.dbf"), oWork:ExportSnapshot("class_snapshot.dbf"), Select(), oWork:RecNo()
   ? "PROTECT", oWork:CopyStructure("work.dbf"), Select()
   oWork:Close()
   oOther:Close()
RETURN NIL
