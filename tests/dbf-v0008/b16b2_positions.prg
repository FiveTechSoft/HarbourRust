// Synthetic fixture supplied by check_b16b2_positions.py.
FUNCTION Main()
   LOCAL cName := HB_CStr("AMOUNT")
   LOCAL xSelector := NIL
#ifdef HR_B16B2_CREATE
#ifdef HR_B16B2_CDX
   dbUseArea(.T., "DBFCDX", "work.dbf", "WORK", .F., .F.)
   INDEX ON KEY TAG ALPHA
   INDEX ON NUM TAG AMOUNT DESCENDING
   INDEX ON KEY TAG UNIQUEKEY FOR NUM > 10 UNIQUE
#else
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   INDEX ON KEY TO "alpha.ntx"
   INDEX ON NUM TO "amount.ntx" DESCENDING
   INDEX ON KEY TO "uniquekey.ntx" FOR NUM > 10 UNIQUE
#endif
   dbCloseAll()
#else
   ? "CLOSED", OrdKeyCount(1), OrdKeyNo("AMOUNT")
#ifdef HR_B16B2_CDX
   dbUseArea(.T., "DBFCDX", "work.dbf", "WORK", .F., .T.)
#else
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .T.)
   dbSetIndex("alpha.ntx")
   dbSetIndex("amount.ntx")
   dbSetIndex("uniquekey.ntx")
#endif
   SET DELETED OFF
   dbSetOrder(0)
   dbGoto(2)
   ? "NATURAL", OrdKeyCount(NIL), OrdKeyNo(0), OrdKeyCount(1), OrdKeyNo("ALPHA"), OrdKeyNo(cName), IndexOrd(), RecNo()
   OrdSetFocus("AMOUNT")
   OrdScope(0, 40)
   OrdScope(1, 20)
   OrdSetFocus("ALPHA")
   dbGoto(1)
   ? "SCOPED", OrdKeyCount(cName), OrdKeyNo(cName), OrdKeyCount("UNIQUEKEY"), OrdKeyNo("UNIQUEKEY"), OrdName(), RecNo()
   ? "INVALID", OrdKeyCount("MISSING"), OrdKeyNo(99), OrdKeyCount(-1), OrdKeyNo("MISSING")
   SET DELETED ON
   ? "DELETED", OrdKeyCount("AMOUNT"), OrdKeyNo("AMOUNT"), OrdKeyCount(), OrdKeyNo(), RecNo()
   dbSetFilter({|| NUM >= 25}, "NUM >= 25")
   ? "FILTER", OrdKeyCount("AMOUNT"), OrdKeyNo("AMOUNT"), OrdKeyCount("ALPHA"), OrdKeyNo("ALPHA"), OrdKeyCount("UNIQUEKEY"), OrdKeyNo("UNIQUEKEY"), OrdName(), RecNo()
   dbClearFilter()
   SET DELETED OFF
   dbGoto(2)
   ? "EXCLUDED", OrdKeyNo("UNIQUEKEY"), OrdKeyNo("AMOUNT"), OrdKeyNo("ALPHA"), OrdName(), RecNo()
   xSelector := cName
   ? "DYNAMIC", OrdKeyCount(xSelector), OrdKeyNo(xSelector)
   OrdSetFocus("AMOUNT")
   ? "NAVIGATE", OrdKeyGoto(2), RecNo(), OrdKeyNo("AMOUNT"), OrdKeyNo("ALPHA"), OrdKeyGoto(4), RecNo(), OrdName()
   dbSeek(30)
   ? "FOUND", Found(), OrdKeyNo("ALPHA"), OrdKeyCount("UNIQUEKEY"), Found(), RecNo(), Eof(), Bof()
   dbGoto(LastRec()+1)
   ? "EOF", OrdKeyCount("ALPHA"), OrdKeyNo("ALPHA"), OrdKeyNo("AMOUNT"), Eof(), RecNo()
   dbCloseAll()
#endif
RETURN NIL
