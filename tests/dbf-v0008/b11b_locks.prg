REQUEST DBFNTX
FUNCTION Main()
   LOCAL n := 2
   dbUseArea(.T., "DBFNTX", "peer.dbf", "PEER", .T., .F.)
   dbGoto(1)
   ? dbRLock(n)
   ? dbRLock(3)
   ? dbRLock(n)
   ? RecNo()
   ? Len(dbRLockList())
   ShowLocks()
   dbRUnlock(2)
   ? Len(dbRLockList())
   dbGoto(3)
   FieldPut(2, 99)
   dbRUnlock(3)
   ? Len(dbRLockList())
   ? dbRLock(1)
   dbUnlock()
   ? Len(dbRLockList())
   dbCloseAll()
RETURN NIL

FUNCTION ShowLocks()
   LOCAL a := dbRLockList()
   ? Len(a)
   ? a[1] + a[2]
   a[1] := 99
   ? a[1]
   ? Len(dbRLockList())
   a := dbRLockList()
   ? a[1] + a[2]
RETURN NIL
