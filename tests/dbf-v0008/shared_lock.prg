FUNCTION Main()
   dbUseArea(.T., "DBFNTX", "products.dbf", "SHARED", .T., .F.)
   ? RLock()
   dbUnlock()
   IF FLock()
      dbAppend()
      FieldPut(1, "ABC")
      ? RecCount()
      dbCommit()
      dbUnlockAll()
   ELSE
      ? 0
   ENDIF
   dbCloseArea()
RETURN NIL
