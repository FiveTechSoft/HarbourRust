#include "dbinfo.ch"

// Three independent areas plus a borrowed binding. Only temporary fixtures.
FUNCTION Main()
   LOCAL oTable := TDBFTable():New()
   LOCAL oOther := TDBFTable():New()
   LOCAL oShared := TDBFTable():New()
   LOCAL oBorrow := TDBFTable():New()
   LOCAL aStruct := oTable:Structure()
   LOCAL aLocks := oTable:LockList()
   LOCAL xBound := NIL
   LOCAL cFilter := HB_CStr("")
   LOCAL nOther := 0

   ? "CLOSED", Len(aStruct), Len(aLocks), oTable:Pack(), oTable:KeyCount()
   ? "CLOSED_META", oTable:DbInfo(DBI_ALIAS) == NIL, oTable:OrderCount()

   oOther:cFileName := "other.dbf"
   oOther:cAlias := "OTHER"
   oOther:cRDD := "DBFNTX"
   ? "OTHER", oOther:Open()
   nOther := Select()
   oOther:GoTop()

   oTable:cFileName := "work.dbf"
   oTable:cAlias := "WORK"
   oTable:cRDD := "DBFNTX"
   oTable:lReadOnly := .F.
   ? "WORK", oTable:Open()
   dbSelectArea(Int(nOther))
   aStruct := oTable:Structure()
   ? "STRUCT", Len(aStruct), aStruct[1][1], aStruct[1][2], aStruct[1][3], aStruct[1][4]
   ? "STRUCT2", aStruct[2][1], aStruct[2][2], aStruct[2][3], aStruct[2][4]
   ? "META", oTable:RddName(), oTable:DbInfo(DBI_ALIAS), oTable:DbInfo(DBI_FCOUNT), oTable:DbInfo(DBI_SHARED), oTable:DbInfo(DBI_ISREADONLY)
   cFilter := oTable:FilterText()
   ? "FILTER", Len(cFilter)
   ? "AREA", Select() == nOther, RecNo(), FieldGet(1)
   ? "READONLY", oOther:Pack(), oOther:Zap(), oOther:Reindex(), oOther:LockRecord(1)

   oTable:CreateIndex("main.ntx", "KEY")
   oTable:SetOrder(1)
   ? "ORDER", Upper(oTable:OrderName()), oTable:OrderNumber(), oTable:OrderCount(), Upper(oTable:OrderBagName()), Upper(oTable:OrderBagExt()), oTable:IndexKey()
   ? "ORDER_INFO", oTable:OrderInfo(DBOI_EXPRESSION), oTable:OrderInfo(DBOI_KEYCOUNT)
   ? "KEYS", oTable:KeyCount(), oTable:KeyGoTo(3), oTable:RecNo(), oTable:KeyNo()
   oTable:SetScope(0, "B")
   oTable:SetScope(1, "D")
   ? "SCOPE", oTable:Scope(0), oTable:Scope(1), oTable:KeyCount()
   oTable:GoTop()
   ? "SCOPE_TOP", oTable:RecNo(), oTable:KeyNo(), oTable:KeyGoTo(2), oTable:RecNo(), oTable:KeyNo()
   oTable:Scope(2)
   ? "BAD_SCOPE", oTable:LastError()
   xBound := oTable:ClearScope(0)
   ? "CLEAR_TOP", xBound, oTable:KeyCount()
   xBound := oTable:ClearScope(1)
   ? "CLEAR_BOTTOM", xBound, oTable:KeyCount(), Select() == nOther

   oShared:cFileName := "shared.dbf"
   oShared:cAlias := "SHARED"
   oShared:cRDD := "DBFNTX"
   oShared:lReadOnly := .F.
   oShared:lShared := .T.
   ? "SHARED", oShared:Open()
   dbSelectArea(Int(nOther))
   // The open handle remains shared, regardless of subsequent DATA edits.
   oShared:lShared := .F.
   ? "NO_MAINT", oShared:Pack(), oShared:Zap(), oShared:Reindex()
   ? "SHARED_ERROR", oShared:LastError()
   ? "LOCK", oShared:LockRecord(2), oShared:LockRecord(3), oShared:LockRecord(0)
   aLocks := oShared:LockList()
   ? "LOCKS", Len(aLocks), aLocks[1] + aLocks[2]
   ? "BORROW", oBorrow:Attach("SHARED"), oBorrow:LockRecord(1), oBorrow:Pack()
   oBorrow:UnlockRecord(2)
   oBorrow:Close()
   aLocks := oShared:LockList()
   ? "BORROW_SAFE", Len(aLocks), oShared:IsConnected()
   oShared:UnlockRecord(2)
   aLocks := oShared:LockList()
   ? "UNLOCK", Len(aLocks), aLocks[1], Select() == nOther
   oShared:UnlockRecord(3)
   aLocks := oShared:LockList()
   ? "UNLOCK_ALL", Len(aLocks)
   oShared:Close()

   // Destructive operations run only on WORK, never on OTHER or SHARED.
   oTable:GoTo(1)
   oTable:Delete()
   ? "PACK", oTable:Pack(), oTable:RecCount()
   ? "REINDEX", oTable:Reindex(), oTable:Seek("A"), oTable:RecNo()
   ? "ZAP", oTable:Zap(), oTable:RecCount(), oTable:Eof()
   oTable:Append()
   oTable:FieldPut(1, "X")
   oTable:FieldPut(2, 77)
   oTable:FieldPut(3, .T.)
   oTable:Commit()
   ? "AFTER_ZAP", oTable:RecCount(), oTable:Seek("X"), oTable:FieldGet(2)
   oTable:ClearIndexes()
   ? "NO_ORDER", oTable:OrderCount(), Select() == nOther
   oTable:Close()
   ? "OWNED", aStruct[1][1], aStruct[2][3], oTable:IsConnected()
   aStruct := oTable:Structure()
   ? "EMPTY_AGAIN", Len(aStruct), Select() == nOther, RecNo(), FieldGet(1)
   oOther:Close()
RETURN NIL
