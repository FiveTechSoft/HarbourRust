FUNCTION Main()
   LOCAL oOwner := TDBFTable():New()
   LOCAL oBorrow := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oSource, nCaller := 0, aLocks := {.F.}
   oOwner:cFileName := "peer.dbf"
   oOwner:cAlias := "OWNER"
   oOwner:cRDD := "DBFNTX"
   oOwner:lReadOnly := .F.
   oOwner:lShared := .T.
   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   oOther:lShared := .T.
   ? "OPEN", oOwner:Open(), oOther:Open(), oBorrow:Attach("OWNER")
   nCaller := Select()
   oOwner:GoTo(1)
   ? "LOCK", oOwner:LockRecord(1), oOwner:LockRecord(2), oOwner:LockRecord(3), oOwner:FLock()
   ? "INVALID", oOwner:LockRecord(1.5), oOwner:LockRecord(0)
   aLocks := oOwner:LockList()
   ? "LIST", Len(aLocks), aLocks[1], aLocks[2], Select()==nCaller
   ? "BORROW", oBorrow:RLock(), oBorrow:FLock(), oBorrow:LockRecord(1)
   oBorrow:Unlock()
   oBorrow:UnlockRecord(3)
   aLocks := oOwner:LockList()
   ? "BORROW_SAFE", Len(aLocks), aLocks[1], aLocks[2], Select()==nCaller
   oBorrow:Close()
   ? "OWNER", oOwner:IsConnected()
   ? "READONLY", oOther:RLock(), oOther:FLock(), oOther:LockRecord(1)
   oOther:Unlock()
   aLocks := oOther:LockList()
   ? "READONLY_SAFE", Len(aLocks), Select()==nCaller
   oSource := TDataSource():New(oOwner)
   ? "SOURCE", oSource:FieldPut(2,999), oOwner:CheckWritableExclusive()
   oOwner:FieldPut(2,11)
   oOwner:Commit()
   ? "WRITE", oOwner:FieldGet(2), Select()==nCaller
   oOwner:UnlockRecord(1.5)
   aLocks := oOwner:LockList()
   ? "INVALID_UNLOCK", Len(aLocks)
   oOwner:UnlockRecord(1)
   aLocks := oOwner:LockList()
   ? "RELEASE", Len(aLocks), aLocks[1], Select()==nCaller
   oSource:Unbind()
   oOwner:Close()
   ? "CLOSE", oOwner:IsConnected(), Select()==nCaller
   oOther:Close()
RETURN NIL
