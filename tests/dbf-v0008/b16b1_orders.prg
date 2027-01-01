// Synthetic fixture supplied by check_b16b1_orders.py. No customer data.
FUNCTION Main()
   LOCAL cSaved := HB_CStr("")
   LOCAL xSaved := NIL
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   ? "EMPTY", IndexOrd(), Len(OrdKey()), Len(OrdFor()), OrdIsUnique(), OrdDescend(), ValType(OrdKeyVal())
   dbCreateIndex("alpha.ntx", "KEY")
   dbCreateIndex("amount.ntx", "NUM")
   dbCreateIndex("dates.ntx", "DAY")
   INDEX ON UPPER(KEY)+LEFT(KEY,1) TO "compound.ntx" FOR NUM > 0 UNIQUE DESCENDING
   dbCloseAll()
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   ? "SET", ValType(DbSetIndex("alpha.ntx")), ValType(DbSetIndex("amount.ntx")), ValType(DbSetIndex("dates.ntx")), ValType(DbSetIndex("compound.ntx")), OrdCount()
   dbSetOrder(1)
   GO TOP
   ? "ALPHA", IndexOrd(), OrdKey(), OrdFor(), OrdIsUnique(), OrdDescend(), ValType(OrdKeyVal()), OrdKeyVal(), RecNo()
   cSaved := OrdKey("COMPOUND")
   xSaved := OrdKeyVal()
   ? "SELECT", OrdKey(2), OrdKey("DATES"), OrdFor("COMPOUND"), OrdIsUnique("COMPOUND"), OrdDescend("COMPOUND"), IndexOrd(), RecNo()
   dbSetOrder(2)
   GO TOP
   ? "NUM", ValType(OrdKeyVal()), OrdKeyVal(), RecNo()
   dbSetOrder(3)
   GO TOP
   ? "DATE", ValType(OrdKeyVal()), DToS(OrdKeyVal()), RecNo()
   dbSetOrder(4)
   GO TOP
   ? "COMPOUND", ValType(OrdKeyVal()), OrdKeyVal(), OrdIsUnique(), OrdDescend(), RecNo()
   dbGoto(LastRec()+1)
   ? "EOF", Eof(), ValType(OrdKeyVal()), IndexOrd()
   ? "REBUILD", ValType(DbReindex()), OrdCount()
   ? "CLEAR", ValType(DbClearIndex()), IndexOrd(), OrdCount(), ValType(OrdKeyVal())
   ? "SAVED", cSaved, xSaved
   dbCloseAll()
RETURN NIL
