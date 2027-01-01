FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL nOther := 0
   ? "CLOSED", oTable:KeyCountFor("AMOUNT"), oTable:KeyNoFor(1)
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
   INDEX ON KEY TO "alpha.ntx"
   INDEX ON NUM TO "amount.ntx" DESCENDING
   oTable:AddIndex("alpha.ntx")
   oTable:AddIndex("amount.ntx")
   oTable:SetTag("ALPHA")
   dbGoto(1)
   dbSelectArea(Int(nOther))
   ? "QUERY", oTable:KeyCountFor("AMOUNT"), oTable:KeyNoFor("AMOUNT"), oTable:KeyNo(), oTable:KeyCountFor(NIL), Select() == nOther
   ? "INVALID", oTable:KeyCountFor("MISSING"), Select() == nOther
   oTable:Close()
   oOther:Close()
RETURN NIL
