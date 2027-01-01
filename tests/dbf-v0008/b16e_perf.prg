// Synthetic DBF benchmark: build an order, then query without modifying files.
FUNCTION Main()
   LOCAL n := 0
   LOCAL nHits := 0
   LOCAL nRows := 0
#ifdef HR_B16E_BUILD
#ifdef HR_B16E_CDX
   dbUseArea(.T., "DBFCDX", "work.dbf", "WORK", .F., .F.)
   INDEX ON ID TAG NUMID
#else
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .F.)
   INDEX ON ID TO "numid.ntx"
#endif
   ? LastRec()
#else
#ifdef HR_B16E_CDX
   dbUseArea(.T., "DBFCDX", "work.dbf", "WORK", .F., .T.)
   OrdSetFocus("NUMID")
#else
   dbUseArea(.T., "DBFNTX", "work.dbf", "WORK", .F., .T.)
   dbSetIndex("numid.ntx")
#endif
   nRows := LastRec()
   FOR n := 1 TO 100
      dbSeek(n)
      IF Found() .AND. ID == n
         nHits := nHits + 1
      ENDIF
   NEXT
   ? nRows, OrdKeyCount(), nHits
#endif
   dbCloseAll()
RETURN NIL
