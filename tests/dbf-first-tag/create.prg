PROCEDURE FirstTagSmoke()
   dbUseArea(.T., "DBFCDX", "ledger.dbf", "LEDGER", .F., .F.)
   INDEX ON NAME TAG BYNAME
   ? RecNo(), NAME
   SKIP
   ? RecNo(), NAME
   SKIP
   ? RecNo(), NAME
   CLOSE
RETURN NIL
