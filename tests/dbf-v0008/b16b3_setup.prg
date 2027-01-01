FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "ntx.dbf", "NTXTEST", .F., .F.)
   INDEX ON KEY TO "alpha.ntx"
   INDEX ON KEY TO "zeta.ntx" DESCENDING
   INDEX ON NUM TO "amount.ntx"
   INDEX ON DAY TO "day.ntx"
   dbCloseAll()
   dbUseArea(.T., "DBFCDX", "cdx.dbf", "CDXTEST", .F., .F.)
   INDEX ON KEY TAG ALPHA
   INDEX ON KEY TAG ZETA DESCENDING
   INDEX ON NUM TAG AMOUNT
   INDEX ON DAY TAG DAY
   dbCloseAll()
RETURN NIL
