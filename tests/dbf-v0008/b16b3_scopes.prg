FUNCTION Main()
   ? "NTX"
   dbUseArea(.T., "DBFNTX", "ntx.dbf", "NTXTEST", .F., .T.)
   dbSetIndex("alpha.ntx")
   dbSetIndex("zeta.ntx")
   dbSetIndex("amount.ntx")
   dbSetIndex("day.ntx")
   CheckScopes()
   dbCloseAll()
   ? "CDX"
   dbUseArea(.T., "DBFCDX", "cdx.dbf", "CDXTEST", .F., .T.)
   CheckScopes()
   dbCloseAll()
   ? "CLOSED", ValType(OrdScope(2, "B")), ValType(OrdScope(2, NIL))
RETURN NIL

FUNCTION CheckScopes()
   LOCAL nOrd := 2
   LOCAL cBound := "B"
   LOCAL xSaved := NIL
   LOCAL nRecord := 0
   OrdSetFocus("ALPHA")
   dbGoTo(1)
   nRecord := RecNo()
   OrdScope(0, "A")
   OrdScope(1, "D")
   ? "BOTH", ValType(OrdScope(nOrd, cBound)), OrdScope(0), OrdScope(1), OrdKeyCount(), RecNo() == nRecord, Eof(), Bof()
   cBound := "Z"
   ? "OWN", OrdScope(0), OrdScope(1)
   xSaved := OrdScope(0)
   GO TOP
   ? "TOP", RecNo(), OrdKeyNo()
   GO BOTTOM
   ? "BOTTOM", RecNo(), OrdKeyNo()
   ? "SEEK", dbSeek("A"), Eof(), dbSeek("B"), Found()
   OrdSetFocus("ZETA")
   ? "ISOLATED", ValType(OrdScope(0)), ValType(OrdScope(1)), OrdKeyCount(), OrdDescend()
   dbGoTo(4)
   ? "INACTIVE", OrdKeyCount("ALPHA"), OrdKeyNo("ALPHA"), OrdName(), RecNo()
   ? "DESC", ValType(OrdScope(2, "B")), OrdKeyCount()
   GO TOP
   ? "DESC-TOP", OrdKeyVal()
   GO BOTTOM
   ? "DESC-BOTTOM", OrdKeyVal()
   OrdSetFocus("ALPHA")
   dbGoTo(4)
   ? "INACTIVE-DESC", OrdKeyCount("ZETA"), OrdKeyNo("ZETA"), OrdName(), RecNo()
   ? "UNCHANGED", OrdScope(0), OrdScope(1), OrdKeyCount()
   ? "CLEAR", ValType(OrdScope(2, NIL)), ValType(OrdScope(0)), ValType(OrdScope(1)), OrdKeyCount(), xSaved
   OrdSetFocus("ZETA")
   ? "PERSIST", OrdScope(0), OrdScope(1), OrdKeyCount()
   OrdScope(2, "Z")
   GO TOP
   ? "EMPTY", OrdKeyCount(), Eof(), Bof()
   OrdSetFocus("AMOUNT")
   ? "NUM", ValType(OrdScope(2, -3.25)), OrdScope(0), OrdScope(1), OrdKeyCount()
   GO TOP
   ? "NUMTOP", OrdKeyVal()
   ? "NUMCLEAR", ValType(OrdScope(2, NIL)), OrdKeyCount()
   OrdSetFocus("DAY")
   ? "DAY", ValType(OrdScope(2, SToD("20260102"))), DToS(OrdScope(0)), DToS(OrdScope(1)), OrdKeyCount()
   ? "DAYCLEAR", ValType(OrdScope(2, NIL)), OrdKeyCount()
   dbSetOrder(0)
   ? "NATURAL", ValType(OrdScope(2, "B")), ValType(OrdScope(2, NIL)), OrdKeyCount()
RETURN NIL
