// Original HarbourBuilder cIndexFile property; two owned read-only tables.
FUNCTION Main()
   LOCAL oNtx := TDBFTable():New()
   LOCAL oCdx := TDBFTable():New()
   LOCAL nOld := 0
   oNtx:cFileName := "ixwrite.dbf"
   oNtx:cAlias := "IXW"
   oNtx:cRDD := "DBFNTX"
   oNtx:cIndexFile := "ixwrite.ntx"
   ? oNtx:Open()
   nOld := Select()
   oCdx:cFileName := "ixw_cdx.dbf"
   oCdx:cAlias := "IXC"
   oCdx:cRDD := "DBFCDX"
   oCdx:cIndexFile := "ixw_tag.cdx"
   ? oCdx:Open()
   dbSelectArea(Int(nOld))
   ? oCdx:Seek("K00003")
   ? oCdx:RecNo()
   ? oCdx:Found()
   ? oNtx:Seek("K00007")
   ? oNtx:RecNo()
   ? oNtx:Found()
   ? oCdx:Seek("MISSING")
   ? oCdx:Eof()
   ? Select() == nOld
   oCdx:Close()
   ? Used()
   ? oCdx:Open()
   dbSelectArea(Int(nOld))
   ? oCdx:Seek("K00005")
   ? oCdx:RecNo()
   ? Select() == nOld
   oCdx:Close()
   oNtx:Close()
   ? !Used()
RETURN NIL
