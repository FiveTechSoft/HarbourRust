#include "dbinfo.ch"
#include "dbstruct.ch"
FUNCTION Main()
   LOCAL nInfo := DBS_NAME
   LOCAL nField := 2
   LOCAL nRec := 2
   LOCAL cSaved := ""
   ? "EMPTY", RecSize(), DbFieldInfo(DBS_NAME,1) == NIL, DbRecordInfo(DBRI_DELETED) == NIL
   dbUseArea(.T.,"DBFNTX","first.dbf","FIRST",.F.,.T.)
   ? "FIELDS", DbFieldInfo(nInfo,nField), DbFieldInfo(DBS_TYPE,nField), DbFieldInfo(DBS_LEN,nField), DbFieldInfo(DBS_DEC,nField)
   ? "SIZE", RecSize(), DbInfo(DBI_GETRECSIZE), DbRecordInfo(DBRI_RECSIZE)
   ? "RECORD", DbRecordInfo(DBRI_DELETED), DbRecordInfo(DBRI_DELETED,nRec), DbRecordInfo(DBRI_RECNO,nRec), DbRecordInfo(DBRI_LOCKED,nRec), RecNo()
   ? "FLAGS", DbRecordInfo(DBRI_UPDATED), DbRecordInfo(DBRI_ENCRYPTED), DbRecordInfo(DBRI_RECNO,NIL), DbRecordInfo(DBRI_RECNO,0)
   cSaved := HB_CStr(DbRecordInfo(DBRI_RAWRECORD,nRec))
   ? "RAW", Len(cSaved), Left(cSaved,1), RecNo(), cSaved == "*A    10.5020260101F"
   ? "INVALID", DbFieldInfo(DBS_NAME,0)==NIL, DbFieldInfo(DBS_TYPE,99)==NIL, DbRecordInfo(DBRI_DELETED,99)==NIL, DbRecordInfo(DBRI_LOCKED,-1)==NIL
   dbGoTo(3)
   ? "EOF", Eof(), DbRecordInfo(DBRI_DELETED), DbRecordInfo(DBRI_RECNO), RecSize()
   dbUseArea(.T.,"DBFCDX","second.dbf","SECOND",.T.,.F.)
   ? "SHARED", DbRecordInfo(DBRI_LOCKED,1), dbRLock(2), DbRecordInfo(DBRI_LOCKED,2), DbRecordInfo(DBRI_LOCKED,1), RecNo()
   dbRUnlock(2)
   ? "UNLOCK", DbRecordInfo(DBRI_LOCKED,2), Len(dbRLockList())
   ? "FLOCK", FLock(), DbRecordInfo(DBRI_LOCKED,2), DbInfo(DBI_ISFLOCK)
   dbUnlock()
   dbCloseAll()
   ? "CLOSED", RecSize(), Len(cSaved), Left(cSaved,1)
RETURN NIL
