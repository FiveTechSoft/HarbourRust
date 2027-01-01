REQUEST DBFNTX
FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "pred.dbf", "DATA", .F., .F.)
   INDEX ON NAME TO "live.ntx" FOR (ACTIVE .OR. VIP) .AND. .NOT. DELETED()
   INDEX ON NAME TO "uniq.ntx" UNIQUE
   INDEX ON NAME TO "rev.ntx" FOR (ACTIVE .OR. VIP) .AND. .NOT. DELETED() UNIQUE DESCENDING
   dbCommit()
   dbCloseArea()
RETURN NIL
