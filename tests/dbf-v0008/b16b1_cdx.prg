FUNCTION Main()
   LOCAL xSaved := NIL
   dbUseArea(.T., "DBFCDX", "work.dbf", "WORK", .F., .F.)
   dbCreateIndex("alpha.cdx", "KEY")
   dbCreateIndex("amount.cdx", "NUM")
   dbCreateIndex("dates.cdx", "DAY")
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "work.dbf", "WORK", .F., .F.)
   dbSetIndex("alpha.cdx")
   dbSetIndex("amount.cdx")
   dbSetIndex("dates.cdx")
   dbSetOrder(1)
   GO TOP
   ? "CDX-C", IndexOrd(), OrdKey(), Len(OrdFor()), OrdIsUnique(), OrdDescend(), OrdKeyVal(), RecNo()
   dbSetOrder(2)
   GO TOP
   ? "CDX-N", OrdKey("AMOUNT"), ValType(OrdKeyVal()), OrdKeyVal(), RecNo()
   dbSetOrder(3)
   GO TOP
   xSaved := OrdKeyVal()
   ? "CDX-D", OrdKey(3), ValType(xSaved), DToS(xSaved), RecNo()
   ? "CDX-R", ValType(DbReindex()), OrdCount()
   ? "CDX-CLEAR", ValType(DbClearIndex()), OrdCount(), IndexOrd(), ValType(OrdKeyVal())
   dbCloseAll()
   ? "CDX-SAVED", ValType(xSaved), DToS(xSaved)
   dbUseArea(.T., "DBFCDX", "struct.dbf", "STRUCT", .F., .F.)
   INDEX ON UPPER(KEY)+LEFT(KEY,1) TAG COMPOUND FOR NUM > 0 UNIQUE DESCENDING
   INDEX ON NUM TAG AMOUNT
   OrdSetFocus("COMPOUND")
   GO TOP
   ? "TAG", OrdKey(), OrdFor(), OrdIsUnique(), OrdDescend(), OrdKeyVal(), RecNo(), OrdCount()
   ? "INACTIVE", OrdKeyVal("AMOUNT"), ValType(OrdKeyVal("AMOUNT")), IndexOrd(), RecNo()
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "struct.dbf", "STRUCT", .F., .T.)
   OrdSetFocus("COMPOUND")
   GO TOP
   ? "REOPEN", OrdKeyVal(), OrdIsUnique(), OrdDescend(), OrdCount()
   dbCloseAll()
RETURN NIL
